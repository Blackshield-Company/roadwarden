Scriptname RWD_RoadScript extends Quest
{Roadwarden: rare encounters on the stretch of road you just traveled.

The script drops a few markers along the player's route while they travel outdoors
(about one every 400 units, eight in all). Most encounters spawn at one of those
markers. A marker is a spot the player just walked through, so it is reachable
ground and out of the way, and it is never inside a city, town, home, camp or
dungeon. Ambushes first try random points behind, left or right, checking the
location rules and a temporary probe actor's
height, rest, drift, loaded state and line of sight to the player. If no point
passes, the old rolled-sector marker search and then any-marker search apply.

Encounters: 1 ambush, 2 merchant in trouble, 3 deserters, 4 wounded courier.
A merchant or courier you helped, or a band of deserters you paid or scared
off, may add one context line (hostiles nearby, or your active quest). It is
read once at that moment; see SpeakContext.
Everything is tuned with RWD_* globals. Set RWD_ForceNext to 1-4 to trigger
one on the next tick (it still waits for a valid spot outside combat).}

; ---------------------------------------------------------------------------
; Settings (globals)
; ---------------------------------------------------------------------------
GlobalVariable Property RWD_Enabled Auto
GlobalVariable Property RWD_CheckSeconds Auto
GlobalVariable Property RWD_ChancePct Auto
GlobalVariable Property RWD_CooldownHours Auto
GlobalVariable Property RWD_MinLevel Auto
GlobalVariable Property RWD_QuietSeconds Auto
GlobalVariable Property RWD_SpawnMinDist Auto
GlobalVariable Property RWD_SpawnMaxDist Auto
GlobalVariable Property RWD_CallMinDist Auto
GlobalVariable Property RWD_CallMaxDist Auto
GlobalVariable Property RWD_CleanupDist Auto
GlobalVariable Property RWD_ExpireHours Auto
GlobalVariable Property RWD_TalkDistance Auto
GlobalVariable Property RWD_WeightAmbush Auto
GlobalVariable Property RWD_WeightMerchant Auto
GlobalVariable Property RWD_WeightDeserters Auto
GlobalVariable Property RWD_WeightCourier Auto
GlobalVariable Property RWD_MaxHostiles Auto
GlobalVariable Property RWD_LevelMod Auto
GlobalVariable Property RWD_RewardBase Auto
GlobalVariable Property RWD_TollBase Auto
GlobalVariable Property RWD_IntimidateSpeech Auto
GlobalVariable Property RWD_PursuitPct Auto
GlobalVariable Property RWD_Notify Auto
GlobalVariable Property RWD_ForceNext Auto
GlobalVariable Property RWD_EncounterCount Auto
GlobalVariable Property RWD_Debug Auto
{1: log every check and why it was rejected to the Papyrus log (prefix [Roadwarden] RWD_).}
GlobalVariable Property RWD_TownRadius Auto
{No encounters (and no markers) within this many units of a TownMarkers reference. 0 turns the check off.}

; ---------------------------------------------------------------------------
; Records
; ---------------------------------------------------------------------------
ActorBase[] Property Highwaymen Auto
{Melee and archer highwaymen (leveled bandit templates).}
ActorBase[] Property Merchants Auto
ActorBase[] Property Deserters Auto
{One per side; a band is always from one side.}
ActorBase Property Courier Auto
ActorBase Property Wolf Auto
Form Property XMarker Auto
MiscObject Property Gold001 Auto
FormList Property RWD_HealingPotions Auto
FormList Property RWD_HealingSpells Auto
Keyword[] Property AvoidLocationTypes Auto
{No encounters (and no markers) inside these: cities, towns, settlements, homes, player houses. Interiors (dungeons, inns, forts inside) are always excluded.}
Keyword Property LocTypeOrcStronghold Auto
{0.1.3: Orc strongholds are excluded like AvoidLocationTypes. A separate property because saves keep the old array value; new properties are filled from the plugin.}
FormList Property RWD_AvoidLocations Auto
{Populated places whose location type is not reliable (College of Winterhold, towns, stables, Orc strongholds and their mines, Bilegulch Mine, ...). Everything inside them is excluded too.}
ObjectReference[] Property TownMarkers Auto
{Map markers just outside the walled cities and the College. Nothing within RWD_TownRadius of them.}
Quest Property MQ101 Auto

; Context lines (after 0.1.3). Read once when a merchant or courier thanks you; nothing polls.
GlobalVariable Property RWD_ContextLines Auto
{1: a merchant or courier you helped may warn you about hostiles nearby or remark on your active quest. 0: off.}
GlobalVariable Property RWD_ContextRadius Auto
{How far (units) around you the warning looks for hostiles. A handful of samples, once, at the moment of thanks.}
Faction Property BanditFaction Auto
Quest[] Property ContextQuestsDragons Auto
{Main quest, Helgen excluded.}
Quest[] Property ContextQuestsWar Auto
{Civil War quests.}
Quest[] Property ContextQuestsCompanions Auto
Quest[] Property ContextQuestsCollege Auto
Message Property RWD_MsgContextDragons Auto
Message Property RWD_MsgContextWar Auto
Message Property RWD_MsgContextCompanions Auto
Message Property RWD_MsgContextCollege Auto

Message Property RWD_MsgAmbush Auto
Message Property RWD_MsgMerchantHeard Auto
Message Property RWD_MsgMerchantThanks Auto
Message Property RWD_MsgDesertersHeard Auto
Message Property RWD_MsgDeserters Auto
Message Property RWD_MsgDesertersPaid Auto
Message Property RWD_MsgDesertersCowed Auto
Message Property RWD_MsgDesertersBluff Auto
Message Property RWD_MsgNoGold Auto
Message Property RWD_MsgCourierHeard Auto
Message Property RWD_MsgCourier Auto
Message Property RWD_MsgNoPotion Auto
Message Property RWD_MsgNoSpell Auto
Message Property RWD_MsgCourierThanks Auto
Message Property RWD_MsgPursuers Auto

; ---------------------------------------------------------------------------
; Constants and state
; ---------------------------------------------------------------------------
Int Property ENC_NONE = 0 AutoReadOnly
Int Property ENC_AMBUSH = 1 AutoReadOnly
Int Property ENC_MERCHANT = 2 AutoReadOnly
Int Property ENC_DESERTERS = 3 AutoReadOnly
Int Property ENC_COURIER = 4 AutoReadOnly

Int Property SECTOR_BEHIND = 0 AutoReadOnly
Int Property SECTOR_LEFT = 1 AutoReadOnly
Int Property SECTOR_RIGHT = 2 AutoReadOnly

Int Property SIDE_TRIES = 4 AutoReadOnly
Float Property SIDE_SETTLE = 0.5 AutoReadOnly
Float Property SIDE_REST_WAIT = 0.2 AutoReadOnly
Float Property SIDE_MAX_DROP = 250.0 AutoReadOnly
Float Property SIDE_MAX_RISE = 250.0 AutoReadOnly
Float Property SIDE_MAX_DRIFT = 150.0 AutoReadOnly
Float Property SIDE_REST_DELTA = 8.0 AutoReadOnly
Float Property SIDE_JITTER = 30.0 AutoReadOnly
Float Property SIDE_LIFT = 100.0 AutoReadOnly

Int Property STAGE_OPEN = 0 AutoReadOnly
Int Property STAGE_FIGHT = 1 AutoReadOnly
Int Property STAGE_DONE = 2 AutoReadOnly

Int Property CRUMB_COUNT = 8 AutoReadOnly
Int Property MAX_ACTORS = 6 AutoReadOnly
Float Property CRUMB_SPACING = 400.0 AutoReadOnly
Float Property IDLE_TICK = 5.0 AutoReadOnly
Float Property ACTIVE_TICK = 2.0 AutoReadOnly
Float Property COURIER_WALK_DIST = 2500.0 AutoReadOnly
Float Property COURIER_FADE_MIN_DIST = 512.0 AutoReadOnly
Float Property COURIER_FADE_DELAY = 5.0 AutoReadOnly
Int Property CONTEXT_SAMPLES = 6 AutoReadOnly

ObjectReference[] crumbs
Int crumbNext = 0
Actor[] hostiles
Actor victim
ObjectReference anchor
Int encType = 0
Int encStage = 0
Float encStart = 0.0
Float nextAllowed = 0.0
Float lastCombat = -100000.0
Float lastCheck = 0.0
String rejectReason = ""
Location[] dlcAvoid ; RWD_AvoidLocations for Dawnguard/Dragonborn, looked up at runtime so they are not masters
Location lastHere
String lastHereWhy = ""
Bool hereChecked = False
Bool courierHelped = False ; the player healed the courier, so he moves on when it's over
Bool courierWalking = False
Float courierLeftAt = 0.0
ObjectReference walkTarget ; where a helped courier walks to (an XMarker placed by script)
ObjectReference sideSpot ; an XMarker placed by script for the validated side point
Actor sideProbe ; temporary validation actor; cleaned up if the quest stops mid-wait

Event OnInit()
	crumbs = new ObjectReference[8]
	hostiles = new Actor[6]
	CacheDlcLocations()
	Announce("started")
	RegisterForSingleUpdate(15.0)
EndEvent

Event OnStop()
	ReleaseSideProbe()
	ReleaseSideSpot()
EndEvent

; Startup/load heartbeat so players (and bug reports) can tell the controller is running.
Function Announce(String asWhy)
	Debug.Trace("[Roadwarden] RWD_ controller " + asWhy + " (v0.1.3): enabled=" + RWD_Enabled.GetValueInt() + " chance=" + RWD_ChancePct.GetValueInt() + "% every " + RWD_CheckSeconds.GetValueInt() + "s, cooldown " + RWD_CooldownHours.GetValue() + "h, encounters so far " + RWD_EncounterCount.GetValueInt())
	If RWD_Notify.GetValueInt() != 0
		Debug.Notification("Roadwarden active")
	EndIf
EndFunction

Function DebugLog(String asText)
	If RWD_Debug && RWD_Debug.GetValueInt() != 0
		Debug.Trace("[Roadwarden] RWD_ " + asText)
	EndIf
EndFunction

Bool Function Reject(String asReason)
	rejectReason = asReason
	Return False
EndFunction

; The real-time clock restarts with the game, so reset everything measured in it.
Function GameLoaded()
	lastCombat = -100000.0
	lastCheck = Utility.GetCurrentRealTime()
	If !crumbs
		crumbs = new ObjectReference[8]
	EndIf
	If !hostiles
		hostiles = new Actor[6]
	EndIf
	CacheDlcLocations()
	Announce("loaded")
	RegisterForSingleUpdate(IDLE_TICK)
EndFunction

Event OnUpdate()
	Actor player = Game.GetPlayer()
	Float now = Utility.GetCurrentRealTime()
	If now < lastCheck
		lastCheck = now
	EndIf
	If player.IsInCombat()
		lastCombat = now
	EndIf
	If encType != ENC_NONE
		Tick(player)
	ElseIf RWD_Enabled.GetValueInt() != 0
		DropCrumb(player)
		Float interval = RWD_CheckSeconds.GetValue()
		If interval < 10.0
			interval = 10.0
		EndIf
		If RWD_ForceNext.GetValueInt() > 0 || now - lastCheck >= interval
			lastCheck = now
			TryStart(player, now)
		EndIf
	EndIf
	If encType != ENC_NONE
		RegisterForSingleUpdate(ACTIVE_TICK)
	Else
		RegisterForSingleUpdate(IDLE_TICK)
	EndIf
EndEvent

; ---------------------------------------------------------------------------
; Where and when
; ---------------------------------------------------------------------------

Bool Function IsRoadside(Actor player)
	Return WhyNotRoadside(player) == ""
EndFunction

; "" when the player stands somewhere an encounter may happen, otherwise the rule that says no.
String Function WhyNotRoadside(Actor player)
	If player.IsInInterior() || !player.GetWorldSpace()
		Return "interior"
	EndIf
	; The location rarely changes, so its verdict is cached until it does.
	Location here = player.GetCurrentLocation()
	If !hereChecked || here != lastHere
		lastHere = here
		lastHereWhy = LocationRule(here)
		hereChecked = True
	EndIf
	If lastHereWhy != ""
		Return lastHereWhy
	EndIf
	Return NearTownRule(player)
EndFunction

; Same rules for a marker: it may have been dropped before an exclusion existed (older
; saves) or before the player crossed into a place. Reuses the player's cached verdict
; when the marker is in the same location, which is the usual case.
String Function WhyNotSpot(ObjectReference akSpot)
	Location loc = akSpot.GetCurrentLocation()
	String why
	If hereChecked && loc == lastHere
		why = lastHereWhy
	Else
		why = LocationRule(loc)
	EndIf
	If why != ""
		Return why
	EndIf
	Return NearTownRule(akSpot)
EndFunction

String Function LocationRule(Location here)
	If !here
		Return ""
	EndIf
	Int i = 0
	While i < AvoidLocationTypes.Length
		If here.HasKeyword(AvoidLocationTypes[i])
			Return "keyword " + AvoidLocationTypes[i] + " on " + here
		EndIf
		i += 1
	EndWhile
	If LocTypeOrcStronghold && here.HasKeyword(LocTypeOrcStronghold)
		Return "keyword " + LocTypeOrcStronghold + " on " + here
	EndIf
	If RWD_AvoidLocations
		Int n = RWD_AvoidLocations.GetSize()
		i = 0
		While i < n
			If IsInside(here, RWD_AvoidLocations.GetAt(i) as Location)
				Return "location list: " + here + " in " + RWD_AvoidLocations.GetAt(i)
			EndIf
			i += 1
		EndWhile
	EndIf
	If dlcAvoid
		i = 0
		While i < dlcAvoid.Length
			If IsInside(here, dlcAvoid[i])
				Return "location list: " + here + " in " + dlcAvoid[i]
			EndIf
			i += 1
		EndWhile
	EndIf
	Return ""
EndFunction

; akPlace.IsChild(akHere): is akHere somewhere under akPlace (any depth)?
Bool Function IsInside(Location akHere, Location akPlace)
	Return akPlace && (akHere == akPlace || akPlace.IsChild(akHere))
EndFunction

String Function NearTownRule(ObjectReference akRef)
	If !RWD_TownRadius || !TownMarkers
		Return ""
	EndIf
	Float radius = RWD_TownRadius.GetValue()
	If radius <= 0.0
		Return ""
	EndIf
	WorldSpace ws = akRef.GetWorldSpace()
	Int i = 0
	While i < TownMarkers.Length
		ObjectReference m = TownMarkers[i]
		If m && m.GetWorldSpace() == ws && m.GetDistance(akRef) < radius
			Return "near town: " + m + " within " + (radius as Int) + " units"
		EndIf
		i += 1
	EndWhile
	Return ""
EndFunction

; Base-game DLC records by FormID; None if a file is missing.
Function CacheDlcLocations()
	dlcAvoid = new Location[5]
	dlcAvoid[0] = Game.GetFormFromFile(0x004C1F, "Dawnguard.esm") as Location ; DLC1HunterHQLocation (Fort Dawnguard)
	dlcAvoid[1] = Game.GetFormFromFile(0x0143B9, "Dragonborn.esm") as Location ; DLC2RavenRockLocation
	dlcAvoid[2] = Game.GetFormFromFile(0x0143BA, "Dragonborn.esm") as Location ; DLC2ThirskMeadHallLocation
	dlcAvoid[3] = Game.GetFormFromFile(0x0143BB, "Dragonborn.esm") as Location ; DLC2SkaalVillageLocation
	dlcAvoid[4] = Game.GetFormFromFile(0x0143BC, "Dragonborn.esm") as Location ; DLC2TelMithrynLocation
	If !LocTypeOrcStronghold
		LocTypeOrcStronghold = Game.GetFormFromFile(0x0130E9, "Skyrim.esm") as Keyword ; fallback if the property was not filled
	EndIf
	hereChecked = False
EndFunction

Function DropCrumb(Actor player)
	If !IsRoadside(player)
		Return
	EndIf
	Int last = crumbNext - 1
	If last < 0
		last = CRUMB_COUNT - 1
	EndIf
	ObjectReference prev = crumbs[last]
	If prev && prev.GetWorldSpace() == player.GetWorldSpace() && prev.GetDistance(player) < CRUMB_SPACING
		Return
	EndIf
	If crumbs[crumbNext]
		crumbs[crumbNext].MoveTo(player)
	Else
		crumbs[crumbNext] = player.PlaceAtMe(XMarker, 1, True)
	EndIf
	crumbNext += 1
	If crumbNext >= CRUMB_COUNT
		crumbNext = 0
	EndIf
EndFunction

Bool Function CanStart(Actor player, Float now, Bool abForced)
	If player.IsInCombat()
		Return Reject("in combat")
	EndIf
	; Riding counts as travel; only real sitting (chairs, benches, carriages) blocks.
	If player.GetSitState() != 0 && !player.IsOnMount()
		Return Reject("sitting")
	EndIf
	String notRoadside = WhyNotRoadside(player)
	If notRoadside != ""
		Return Reject("not roadside (" + notRoadside + ")")
	EndIf
	If !Game.IsMovementControlsEnabled() || !Game.IsFightingControlsEnabled()
		Return Reject("controls disabled")
	EndIf
	If MQ101 && MQ101.IsRunning() && !MQ101.IsCompleted()
		Return Reject("Helgen (MQ101) running")
	EndIf
	If abForced
		Return True
	EndIf
	If player.GetLevel() < RWD_MinLevel.GetValueInt()
		Return Reject("player level below RWD_MinLevel")
	EndIf
	; Leave room after any fight (Contract Hunter's avengers, dragons, anything).
	If now - lastCombat < RWD_QuietSeconds.GetValue()
		Return Reject("quiet period after combat")
	EndIf
	If Utility.GetCurrentGameTime() < nextAllowed
		Return Reject("cooldown")
	EndIf
	Return True
EndFunction

; Farthest marker within [afMin, afMax] that is in a loaded cell of the player's worldspace
; and passes the roadside rules itself (only checked for markers that would become the best).
ObjectReference Function PickSpot(Actor player, Float afMin, Float afMax, Int aiSector = -1)
	ObjectReference best = None
	Float bestDist = 0.0
	Int i = 0
	While i < CRUMB_COUNT
		ObjectReference c = crumbs[i]
		If c && c.GetWorldSpace() == player.GetWorldSpace()
			Float d = c.GetDistance(player)
			If d >= afMin && d <= afMax && d > bestDist && InSector(aiSector, player.GetHeadingAngle(c))
				Cell crumbCell = c.GetParentCell()
				If crumbCell && crumbCell.IsAttached()
					String why = WhyNotSpot(c)
					If why == ""
						best = c
						bestDist = d
					Else
						DebugLog("marker skipped: " + why)
					EndIf
				EndIf
			EndIf
		EndIf
		i += 1
	EndWhile
	Return best
EndFunction

Float Function SectorCenter(Int aiSector)
	If aiSector == SECTOR_BEHIND
		Return 180.0
	ElseIf aiSector == SECTOR_LEFT
		Return -90.0
	Else
		Return 90.0
	EndIf
EndFunction

Bool Function SideProbeOk(Float afDz, Float afDrift, Bool abLoaded, Bool abLOS, Float afRestDelta)
	Return abLoaded && abLOS && afDz >= -SIDE_MAX_DROP && afDz <= SIDE_MAX_RISE && afDrift <= SIDE_MAX_DRIFT && afRestDelta <= SIDE_REST_DELTA
EndFunction

; Roll a true side point, then validate it with a temporary actor before using it.
ObjectReference Function PickSideSpot(Actor player)
	Int tries = 0
	Int sector = 0
	Float rel = 0.0
	Float dist = 0.0
	Float wa = 0.0
	Float x = 0.0
	Float y = 0.0
	Float z = 0.0
	Float z1 = 0.0
	Float z2 = 0.0
	Float dz = 0.0
	Float drift = 0.0
	Float rest = 0.0
	Float driftX = 0.0
	Float driftY = 0.0
	Bool loaded = False
	Bool los = False
	String why = ""
	While tries < SIDE_TRIES
		tries += 1
		sector = Utility.RandomInt(0, 2)
		rel = SectorCenter(sector) + Utility.RandomFloat(-SIDE_JITTER, SIDE_JITTER)
		dist = Utility.RandomFloat(RWD_SpawnMinDist.GetValue(), RWD_SpawnMaxDist.GetValue())
		wa = player.GetAngleZ() + rel
		x = player.GetPositionX() + dist * Math.Sin(wa)
		y = player.GetPositionY() + dist * Math.Cos(wa)
		z = player.GetPositionZ() + SIDE_LIFT

		If !sideSpot
			sideSpot = player.PlaceAtMe(XMarker, 1, True)
		EndIf
		If !sideSpot
			DebugLog("side pre-filter could not place marker, try=" + tries)
			ReleaseSideSpot()
			Return None
		EndIf
		sideSpot.SetPosition(x, y, player.GetPositionZ())
		why = WhyNotSpot(sideSpot)
		If why != ""
			DebugLog("side pre-filter rejected: sector=" + sector + " try=" + tries + " reason=" + why)
		Else
			; Lift the marker, then spawn the probe there so it never appears on the player.
			sideSpot.SetPosition(x, y, z)
			sideProbe = sideSpot.PlaceActorAtMe(Highwaymen[0], LevelMod())
			If !sideProbe
				DebugLog("side probe creation failed: sector=" + sector + " try=" + tries)
			Else
				NeutralizeProbe(sideProbe)
				Utility.Wait(SIDE_SETTLE)
				If SideWaitAborted("after settle")
					Return None
				EndIf
				z1 = sideProbe.GetPositionZ()
				Utility.Wait(SIDE_REST_WAIT)
				If SideWaitAborted("after rest")
					Return None
				EndIf
				z2 = sideProbe.GetPositionZ()
				rest = Math.abs(z2 - z1)
				dz = z2 - player.GetPositionZ()
				driftX = sideProbe.GetPositionX() - x
				driftY = sideProbe.GetPositionY() - y
				drift = Math.sqrt(driftX * driftX + driftY * driftY)
				loaded = sideProbe.Is3DLoaded() && !sideProbe.IsDisabled() && !sideProbe.IsDead()
				los = sideProbe.HasLOS(player)
				If player.IsInCombat() || !IsRoadside(player)
					DebugLog("side spawn aborted after probe waits: sector=" + sector + " try=" + tries)
					ReleaseSideProbe()
					ReleaseSideSpot()
					Return None
				EndIf
				If !SideProbeOk(dz, drift, loaded, los, rest)
					DebugLog("side probe rejected: dz=" + dz + " drift=" + drift + " rest=" + rest + " loaded=" + loaded + " los=" + los + " sector=" + sector + " try=" + tries)
					ReleaseSideProbe()
				Else
					sideSpot.SetPosition(sideProbe.GetPositionX(), sideProbe.GetPositionY(), z2 + 5.0)
					ReleaseSideProbe()
					why = WhyNotSpot(sideSpot)
					If why != ""
						DebugLog("side final gate rejected: sector=" + sector + " try=" + tries + " reason=" + why)
					Else
						DebugLog("side spawn accepted: sector=" + sector + " try=" + tries + " dz=" + dz + " inSector=" + InSector(sector, player.GetHeadingAngle(sideSpot)))
						Return sideSpot
					EndIf
				EndIf
			EndIf
		EndIf
	EndWhile
	ReleaseSideSpot()
	Return None
EndFunction

Function NeutralizeProbe(Actor akProbe)
	If !akProbe
		Return
	EndIf
	akProbe.SetAlpha(0.0)
	akProbe.SetGhost(True)
	akProbe.StopCombat()
	akProbe.SetActorValue("Aggression", 0.0)
EndFunction

; True when the quest is stopping mid-wait; the probe and marker are already released.
Bool Function SideWaitAborted(String asWhen)
	If IsRunning() && !IsStopping()
		Return False
	EndIf
	DebugLog("side spawn aborted, quest stopping (" + asWhen + ")")
	ReleaseSideProbe()
	ReleaseSideSpot()
	Return True
EndFunction

Function ReleaseSideProbe()
	If sideProbe
		RemoveActor(sideProbe)
		sideProbe = None
	EndIf
EndFunction

Function ReleaseSideSpot()
	If sideSpot
		sideSpot.Delete()
		sideSpot = None
	EndIf
EndFunction

Int Function PickKind()
	Int wA = Max0(RWD_WeightAmbush.GetValueInt())
	Int wM = Max0(RWD_WeightMerchant.GetValueInt())
	Int wD = Max0(RWD_WeightDeserters.GetValueInt())
	Int wC = Max0(RWD_WeightCourier.GetValueInt())
	Int total = wA + wM + wD + wC
	If total <= 0
		Return ENC_NONE
	EndIf
	Int roll = Utility.RandomInt(1, total)
	If roll <= wA
		Return ENC_AMBUSH
	ElseIf roll <= wA + wM
		Return ENC_MERCHANT
	ElseIf roll <= wA + wM + wD
		Return ENC_DESERTERS
	EndIf
	Return ENC_COURIER
EndFunction

Int Function Max0(Int aiValue)
	If aiValue < 0
		Return 0
	EndIf
	Return aiValue
EndFunction

Function TryStart(Actor player, Float now)
	Int forced = RWD_ForceNext.GetValueInt()
	If !CanStart(player, now, forced > 0)
		DebugLog("check rejected: " + rejectReason)
		Return
	EndIf
	If forced <= 0 && Utility.RandomInt(1, 100) > RWD_ChancePct.GetValueInt()
		DebugLog("check rejected: roll failed (" + RWD_ChancePct.GetValueInt() + "%)")
		Return
	EndIf
	Int kind = forced
	If kind < ENC_AMBUSH || kind > ENC_COURIER
		kind = PickKind()
	EndIf
	If kind == ENC_NONE
		Return
	EndIf
	ObjectReference spot
	If kind == ENC_DESERTERS || kind == ENC_COURIER
		; These call out and wait, so they start closer.
		spot = PickSpot(player, RWD_CallMinDist.GetValue(), RWD_CallMaxDist.GetValue())
	ElseIf kind == ENC_AMBUSH
		spot = PickSideSpot(player)
		If spot
			DebugLog("side spawn")
		Else
			DebugLog("side failed, marker fallback")
			Int sector = Utility.RandomInt(0, 2)
			spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), RWD_SpawnMaxDist.GetValue(), sector)
			Int fallback = 0
			If !spot
				spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), RWD_SpawnMaxDist.GetValue())
				fallback = 1
			EndIf
			DebugLog("ambush sector " + sector + " (0 behind, 1 left, 2 right), fallback=" + fallback)
		EndIf
	Else
		spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), RWD_SpawnMaxDist.GetValue())
	EndIf
	If !spot
		DebugLog("check rejected: no marker in range yet (keep moving)")
		Return ; a forced encounter stays queued until there is a spot
	EndIf
	RWD_ForceNext.SetValueInt(0)
	StartEncounter(kind, spot, player)
EndFunction

; ---------------------------------------------------------------------------
; Spawning
; ---------------------------------------------------------------------------

Int Function HostileCount(Actor player)
	Int level = player.GetLevel()
	Int n = 2
	If level >= 25
		n = 4
	ElseIf level >= 12
		n = 3
	EndIf
	Int cap = RWD_MaxHostiles.GetValueInt()
	If cap > MAX_ACTORS
		cap = MAX_ACTORS
	EndIf
	If cap < 1
		cap = 1
	EndIf
	If n > cap
		n = cap
	EndIf
	Return n
EndFunction

Int Function LevelMod()
	Int m = RWD_LevelMod.GetValueInt()
	If m < 0
		Return 0
	ElseIf m > 3
		Return 3
	EndIf
	Return m
EndFunction

Actor Function Spawn(ObjectReference akAt, ActorBase akBase, Int aiSlot)
	Actor a = akAt.PlaceActorAtMe(akBase, LevelMod())
	If a && aiSlot >= 0
		hostiles[aiSlot] = a
	EndIf
	Return a
EndFunction

Function SpawnHighwaymen(ObjectReference akAt, Int aiCount, Actor akTarget)
	Int i = 0
	While i < aiCount
		ActorBase base = Highwaymen[0]
		If i % 3 == 2
			base = Highwaymen[1] ; every third one is an archer
		EndIf
		Actor a = Spawn(akAt, base, FreeSlot())
		If a && akTarget
			a.StartCombat(akTarget)
		EndIf
		i += 1
	EndWhile
EndFunction

Int Function FreeSlot()
	Int i = 0
	While i < MAX_ACTORS
		If !hostiles[i]
			Return i
		EndIf
		i += 1
	EndWhile
	Return -1
EndFunction

Function StartEncounter(Int aiKind, ObjectReference akSpot, Actor player)
	ClearActors()
	anchor = akSpot
	encType = aiKind
	encStage = STAGE_OPEN
	courierHelped = False
	courierWalking = False
	encStart = Utility.GetCurrentGameTime()
	nextAllowed = encStart + RWD_CooldownHours.GetValue() / 24.0
	RWD_EncounterCount.SetValue(RWD_EncounterCount.GetValue() + 1.0)
	Int n = HostileCount(player)
	Debug.Trace("[Roadwarden] RWD_ encounter " + aiKind + " with " + n + " hostiles at " + akSpot.GetDistance(player) + " units")

	If aiKind == ENC_AMBUSH
		SpawnHighwaymen(akSpot, n, player)
		encStage = STAGE_FIGHT
		Notify(RWD_MsgAmbush)
	ElseIf aiKind == ENC_MERCHANT
		victim = akSpot.PlaceActorAtMe(Merchants[Utility.RandomInt(0, Merchants.Length - 1)])
		If Utility.RandomInt(0, 1) == 0
			Int i = 0
			While i < n
				Actor w = Spawn(akSpot, Wolf, FreeSlot())
				If w
					w.StartCombat(victim)
				EndIf
				i += 1
			EndWhile
		Else
			SpawnHighwaymen(akSpot, n, victim)
		EndIf
		encStage = STAGE_FIGHT
		Notify(RWD_MsgMerchantHeard)
	ElseIf aiKind == ENC_DESERTERS
		ActorBase side = Deserters[Utility.RandomInt(0, Deserters.Length - 1)]
		Int i = 0
		While i < n
			Spawn(akSpot, side, FreeSlot())
			i += 1
		EndWhile
		Notify(RWD_MsgDesertersHeard)
	ElseIf aiKind == ENC_COURIER
		victim = akSpot.PlaceActorAtMe(Courier)
		If victim
			victim.DamageActorValue("Health", victim.GetActorValue("Health") * 0.75)
		EndIf
		Notify(RWD_MsgCourierHeard)
	EndIf
EndFunction

Function Notify(Message akMsg)
	If RWD_Notify.GetValueInt() != 0
		akMsg.Show()
	EndIf
EndFunction

; ---------------------------------------------------------------------------
; Running encounter
; ---------------------------------------------------------------------------

Function Tick(Actor player)
	; Ends quietly once the player has moved on or changed worldspace. A stale
	; encounter (RWD_ExpireHours) also ends, but never right in front of the player.
	If !anchor || player.GetWorldSpace() != anchor.GetWorldSpace()
		EndEncounter()
		Return
	EndIf
	Float d = anchor.GetDistance(player)
	Bool stale = Utility.GetCurrentGameTime() > encStart + RWD_ExpireHours.GetValue() / 24.0
	If d > RWD_CleanupDist.GetValue() || (stale && d > RWD_SpawnMinDist.GetValue())
		If !player.IsInCombat()
			EndEncounter()
		EndIf
		Return
	EndIf
	If encStage == STAGE_DONE
		If encType == ENC_COURIER && courierHelped
			TickCourierLeaving(player)
		EndIf
		Return
	EndIf
	If encType == ENC_AMBUSH
		If AllHostilesDead()
			encStage = STAGE_DONE
		EndIf
	ElseIf encType == ENC_MERCHANT
		TickMerchant(player)
	ElseIf encType == ENC_DESERTERS
		TickDeserters(player)
	ElseIf encType == ENC_COURIER
		TickCourier(player)
	EndIf
EndFunction

Function TickMerchant(Actor player)
	If !victim || victim.IsDead()
		encStage = STAGE_DONE
		Return
	EndIf
	If !AllHostilesDead()
		Return
	EndIf
	If victim.GetDistance(player) <= RWD_TalkDistance.GetValue() * 1.5 && !player.IsInCombat()
		Int gold = RewardGold(player, 1.5)
		player.AddItem(Gold001, gold, True)
		RWD_MsgMerchantThanks.Show(gold as Float)
		encStage = STAGE_DONE
		SpeakContext(player, "The merchant")
	EndIf
EndFunction

Function TickDeserters(Actor player)
	If encStage == STAGE_FIGHT
		If AllHostilesDead()
			encStage = STAGE_DONE
		EndIf
		Return
	EndIf
	If AllHostilesDead()
		encStage = STAGE_DONE
		Return
	EndIf
	; Someone threw the first punch: no more talking.
	If AnyHostileInCombat()
		TurnHostile(player)
		Return
	EndIf
	Actor nearest = NearestHostile(player)
	If !nearest || nearest.GetDistance(player) > RWD_TalkDistance.GetValue() || player.IsInCombat()
		Return
	EndIf
	Int toll = RWD_TollBase.GetValueInt() + 5 * player.GetLevel()
	Int choice = RWD_MsgDeserters.Show(toll as Float)
	If choice == 0
		If player.GetItemCount(Gold001) >= toll
			player.RemoveItem(Gold001, toll)
			SendAway()
			RWD_MsgDesertersPaid.Show()
			SpeakContext(player, "A deserter")
		Else
			RWD_MsgNoGold.Show()
			TurnHostile(player)
		EndIf
	ElseIf choice == 1
		If player.GetActorValue("Speechcraft") >= RWD_IntimidateSpeech.GetValue()
			SendAway()
			RWD_MsgDesertersCowed.Show()
			SpeakContext(player, "A deserter")
		Else
			RWD_MsgDesertersBluff.Show()
			TurnHostile(player)
		EndIf
	Else
		TurnHostile(player)
	EndIf
EndFunction

Function TurnHostile(Actor player)
	Int i = 0
	While i < MAX_ACTORS
		Actor a = hostiles[i]
		If a && !a.IsDead()
			a.SetActorValue("Aggression", 2.0)
			a.StartCombat(player)
		EndIf
		i += 1
	EndWhile
	encStage = STAGE_FIGHT
EndFunction

; Paid or cowed: they fade out and are cleaned up.
Function SendAway()
	Int i = 0
	While i < MAX_ACTORS
		Actor a = hostiles[i]
		If a && !a.IsDead()
			a.Disable(True)
			a.Delete()
			hostiles[i] = None
		EndIf
		i += 1
	EndWhile
	encStage = STAGE_DONE
EndFunction

Function TickCourier(Actor player)
	If encStage == STAGE_FIGHT
		If AllHostilesDead()
			encStage = STAGE_DONE
		EndIf
		Return
	EndIf
	If !victim || victim.IsDead()
		encStage = STAGE_DONE
		Return
	EndIf
	If victim.GetDistance(player) > RWD_TalkDistance.GetValue() || player.IsInCombat()
		Return
	EndIf
	Bool asking = True
	While asking
		Int choice = RWD_MsgCourier.Show()
		If choice == 0
			Form potion = FindPotion(player)
			If potion
				player.RemoveItem(potion, 1)
				CourierHelped(player)
				asking = False
			Else
				RWD_MsgNoPotion.Show()
			EndIf
		ElseIf choice == 1
			If KnowsHealing(player)
				CourierHelped(player)
				asking = False
			Else
				RWD_MsgNoSpell.Show()
			EndIf
		Else
			encStage = STAGE_DONE
			asking = False
		EndIf
	EndWhile
EndFunction

Function CourierHelped(Actor player)
	victim.RestoreActorValue("Health", 10000.0)
	Int gold = RewardGold(player, 1.0)
	player.AddItem(Gold001, gold, True)
	RWD_MsgCourierThanks.Show(gold as Float)
	courierHelped = True
	encStage = STAGE_DONE
	If Utility.RandomInt(1, 100) <= RWD_PursuitPct.GetValueInt()
		ObjectReference spot = PickSpot(player, RWD_SpawnMinDist.GetValue(), RWD_SpawnMaxDist.GetValue())
		If !spot
			spot = anchor
		EndIf
		SpawnHighwaymen(spot, HostileCount(player), player)
		Notify(RWD_MsgPursuers)
		encStage = STAGE_FIGHT
		Return ; the pursuers are the news; no extra line on top of them
	EndIf
	SpeakContext(player, "The courier")
EndFunction

; ---------------------------------------------------------------------------
; Context lines (after 0.1.3)
; ---------------------------------------------------------------------------

; One remark from the NPC you just dealt with, at most: a warning if something
; hostile is close, otherwise a line about the quest you have active, otherwise
; nothing. It runs once, at the moment of thanks (merchant, courier) or after
; you pay or scare off a band of deserters. A fight skips it. A missing property
; (an old save before the plugin filled it, or a record another mod removed)
; just skips.
Function SpeakContext(Actor player, String asWho)
	If !RWD_ContextLines || RWD_ContextLines.GetValueInt() == 0
		Return
	EndIf
	; Same gate as encounter hints: RWD_Notify 0 silences context lines too.
	If !RWD_Notify || RWD_Notify.GetValueInt() == 0
		Return
	EndIf
	If WarnAboutHostiles(player, asWho)
		Return
	EndIf
	Message line = ActiveQuestLine()
	If line
		Notify(line)
		DebugLog("context: quest line")
	EndIf
EndFunction

; A few random actors around the player, sampled once. Only a living, enabled,
; hostile actor that is not one of ours and not a follower counts.
Bool Function WarnAboutHostiles(Actor player, String asWho)
	Float radius = 4000.0
	If RWD_ContextRadius
		radius = RWD_ContextRadius.GetValue()
	EndIf
	If radius <= 0.0
		Return False
	EndIf
	Actor found = None
	Int i = 0
	While i < CONTEXT_SAMPLES && !found
		Actor a = Game.FindRandomActorFromRef(player, radius)
		If a && a != player && a != victim && !IsOurs(a) && !a.IsDead() && !a.IsDisabled() && !a.IsPlayerTeammate() && a.IsHostileToActor(player)
			found = a
		EndIf
		i += 1
	EndWhile
	If !found
		Return False
	EndIf
	String what = "Trouble"
	If BanditFaction && found.IsInFaction(BanditFaction)
		what = "Bandits"
	EndIf
	Debug.Notification(asWho + " points " + DirectionWord(player, found) + ". '" + what + ", not far. Watch yourself.'")
	DebugLog("context: warned about " + found + " at " + (found.GetDistance(player) as Int) + " units")
	Return True
EndFunction

Bool Function IsOurs(Actor akActor)
	Int i = 0
	While i < MAX_ACTORS
		If hostiles[i] == akActor
			Return True
		EndIf
		i += 1
	EndWhile
	Return False
EndFunction

; GetHeadingAngle: 0 is straight ahead of the player, positive is clockwise (to the right).
String Function DirectionWord(Actor player, ObjectReference akOther)
	Float a = player.GetHeadingAngle(akOther)
	If a >= -45.0 && a <= 45.0
		Return "up the road ahead"
	ElseIf a > 45.0 && a <= 135.0
		Return "off to your right"
	ElseIf a < -45.0 && a >= -135.0
		Return "off to your left"
	EndIf
	Return "back the way you came"
EndFunction

Bool Function InSector(Int aiSector, Float afHeadingAngle)
	Return aiSector < 0 || (aiSector == SECTOR_BEHIND && (afHeadingAngle > 135.0 || afHeadingAngle < -135.0)) || (aiSector == SECTOR_LEFT && afHeadingAngle >= -135.0 && afHeadingAngle < -45.0) || (aiSector == SECTOR_RIGHT && afHeadingAngle > 45.0 && afHeadingAngle <= 135.0)
EndFunction

Message Function ActiveQuestLine()
	If AnyActive(ContextQuestsDragons)
		Return RWD_MsgContextDragons
	ElseIf AnyActive(ContextQuestsWar)
		Return RWD_MsgContextWar
	ElseIf AnyActive(ContextQuestsCompanions)
		Return RWD_MsgContextCompanions
	ElseIf AnyActive(ContextQuestsCollege)
		Return RWD_MsgContextCollege
	EndIf
	Return None
EndFunction

; Quest.IsActive: the quest is the one set active (tracked) in the journal.
Bool Function AnyActive(Quest[] akQuests)
	If !akQuests
		Return False
	EndIf
	Int i = 0
	While i < akQuests.Length
		If akQuests[i] && akQuests[i].IsActive()
			Return True
		EndIf
		i += 1
	EndWhile
	Return False
EndFunction

; A courier the player helped walks on once the encounter is over (after any pursuers are
; dead) and fades out once he is out of the player's sight. Never in front of the player:
; if he stays in view, the normal cleanup (RWD_CleanupDist, RWD_ExpireHours) still applies.
Function TickCourierLeaving(Actor player)
	If !victim || victim.IsDead() || player.IsInCombat()
		Return
	EndIf
	Float now = Utility.GetCurrentRealTime()
	If !courierWalking
		courierWalking = True
		courierLeftAt = now
		SendCourierOff(player)
		Return
	EndIf
	If now < courierLeftAt
		courierLeftAt = now ; the real-time clock restarted with a loaded save
	EndIf
	If now - courierLeftAt < COURIER_FADE_DELAY || victim.GetDistance(player) < COURIER_FADE_MIN_DIST || player.HasLOS(victim)
		Return
	EndIf
	Debug.Trace("[Roadwarden] RWD_ courier moved on out of sight")
	victim.Disable(True)
	victim.Delete()
	victim = None
	DeleteWalkTarget()
EndFunction

; Walk target: copied from a marker on the far side of the courier (ground the player
; walked through), otherwise a point COURIER_WALK_DIST further along the line from the
; player through the courier. The walk runs on the courier's own script (RWD_CourierScript).
Function SendCourierOff(Actor player)
	DeleteWalkTarget()
	walkTarget = victim.PlaceAtMe(XMarker)
	If !walkTarget
		Return
	EndIf
	Float courierDist = victim.GetDistance(player)
	ObjectReference best = None
	Float bestDist = 0.0
	Int i = 0
	While i < CRUMB_COUNT
		ObjectReference c = crumbs[i]
		If c && c.GetWorldSpace() == player.GetWorldSpace()
			Float d = c.GetDistance(player)
			If d > courierDist && d > bestDist && c.GetDistance(victim) >= COURIER_WALK_DIST * 0.5
				Cell crumbCell = c.GetParentCell()
				If crumbCell && crumbCell.IsAttached()
					best = c
					bestDist = d
				EndIf
			EndIf
		EndIf
		i += 1
	EndWhile
	If best
		walkTarget.MoveTo(best)
	ElseIf courierDist > 1.0
		Float k = COURIER_WALK_DIST / courierDist
		walkTarget.MoveTo(victim, (victim.GetPositionX() - player.GetPositionX()) * k, (victim.GetPositionY() - player.GetPositionY()) * k, 0.0)
	EndIf
	RWD_CourierScript walker = victim as RWD_CourierScript
	If walker
		walker.MoveOn(walkTarget)
	EndIf
EndFunction

Function DeleteWalkTarget()
	If walkTarget
		walkTarget.Delete()
		walkTarget = None
	EndIf
EndFunction

Form Function FindPotion(Actor player)
	Int i = 0
	Int n = RWD_HealingPotions.GetSize()
	While i < n
		Form p = RWD_HealingPotions.GetAt(i)
		If p && player.GetItemCount(p) > 0
			Return p
		EndIf
		i += 1
	EndWhile
	Return None
EndFunction

Bool Function KnowsHealing(Actor player)
	Int i = 0
	Int n = RWD_HealingSpells.GetSize()
	While i < n
		Form s = RWD_HealingSpells.GetAt(i)
		If s && player.HasSpell(s)
			Return True
		EndIf
		i += 1
	EndWhile
	Return False
EndFunction

Int Function RewardGold(Actor player, Float afMult)
	Return ((RWD_RewardBase.GetValue() + 10.0 * player.GetLevel()) * afMult) as Int
EndFunction

; ---------------------------------------------------------------------------
; Helpers
; ---------------------------------------------------------------------------

Bool Function AllHostilesDead()
	Int i = 0
	While i < MAX_ACTORS
		If hostiles[i] && !hostiles[i].IsDead()
			Return False
		EndIf
		i += 1
	EndWhile
	Return True
EndFunction

Bool Function AnyHostileInCombat()
	Int i = 0
	While i < MAX_ACTORS
		If hostiles[i] && !hostiles[i].IsDead() && hostiles[i].IsInCombat()
			Return True
		EndIf
		i += 1
	EndWhile
	Return False
EndFunction

Actor Function NearestHostile(Actor player)
	Actor best = None
	Float bestDist = 0.0
	Int i = 0
	While i < MAX_ACTORS
		Actor a = hostiles[i]
		If a && !a.IsDead()
			Float d = a.GetDistance(player)
			If !best || d < bestDist
				best = a
				bestDist = d
			EndIf
		EndIf
		i += 1
	EndWhile
	Return best
EndFunction

; Living spawns are removed; bodies are flagged for deletion and vanish when their cell unloads.
Function ClearActors()
	Int i = 0
	While i < MAX_ACTORS
		If hostiles[i]
			RemoveActor(hostiles[i])
			hostiles[i] = None
		EndIf
		i += 1
	EndWhile
	If victim
		RemoveActor(victim)
		victim = None
	EndIf
	DeleteWalkTarget()
EndFunction

Function RemoveActor(Actor akActor)
	If !akActor.IsDead()
		akActor.Disable()
	EndIf
	akActor.Delete()
EndFunction

Function EndEncounter()
	Debug.Trace("[Roadwarden] RWD_ encounter " + encType + " ended (stage " + encStage + ")")
	ClearActors()
	encType = ENC_NONE
	encStage = STAGE_OPEN
	courierHelped = False
	courierWalking = False
	anchor = None
	ReleaseSideProbe()
	ReleaseSideSpot()
EndFunction
