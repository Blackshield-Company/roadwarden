# Design notes (v0.1.6, early beta)

## Records (61, FormIDs 0x800-0x83C, ESL-flagged, Skyrim.esm only, no overrides)

| EditorID | Type | Purpose |
|---|---|---|
| `RWD_RoadQuest` | QUST (Start Game Enabled, Run Once) | Controller (`RWD_RoadScript`). Alias 0 = player (`RWD_PlayerAliasScript`: resets the real-time clock on load). In `SEQ/Roadwarden.seq`. |
| `RWD_Highwayman`, `RWD_HighwayArcher` | NPC_ | Template `LCharBanditMeleeAny` / `LCharBanditMissile`, everything but the name from the template. |
| `RWD_DeserterImperial`, `RWD_DeserterSons` | NPC_ | Template `LCharSoldierImperial` / `LCharSoldierSons` for traits, stats, spells, gear, attack data and keywords. They have their own name, the `RWD_DeserterFaction` faction, unaggressive AI and no packages, so they don't carry the soldier factions (guards and soldiers don't take sides). |
| `RWD_MerchantM`, `RWD_MerchantF` | NPC_ | Template `WEMerchantMiscMaleCommoner` / `...FemaleCommoner` for looks and gear. Protected, cowardly, class Citizen, no factions or packages. |
| `RWD_Courier` | NPC_ | Template `LvlWERoadCourier`, same setup as the merchants, plus `RWD_CourierScript` (walks him on after he has been helped). |
| `RWD_DeserterFaction` | FACT | Hidden, no relations. Only there so the deserters aren't factionless. |
| `RWD_HealingPotions` | FLST | `RestoreHealth01`-`06`. |
| `RWD_HealingSpells` | FLST | Healing, Fast Healing, Close Wounds, Grand Healing, Healing Hands, Heal Other. |
| `RWD_AvoidLocations` | FLST | Populated Skyrim.esm locations not reliably tagged City/Town/Settlement/Dwelling (College of Winterhold, towns, stables, the Orc strongholds and their mines, Bilegulch Mine, ...); every location under them counts too. The Dawnguard/Dragonborn ones are looked up by FormID at runtime. |
| `RWD_Msg*` | MESG (19) | Hints (notifications) and choice boxes. `RWD_MsgContext*` (4) are the active-quest lines. |
| `RWD_*` settings | GLOB (30) | See the README. |

Wolves are the vanilla `LvlWolf`. The markers are the vanilla `XMarker` static, placed by script.

## Controller loop

`OnUpdate` runs every 5 real seconds while nothing is happening, and every 2 seconds while an encounter is running. It uses no `RegisterForUpdate` loop, only `RegisterForSingleUpdate`, so the script can't stack.

1. **Breadcrumbs.** If the player is outdoors, not in an avoided location (type keyword, `RWD_AvoidLocations` or anything under them) and not within `RWD_TownRadius` of a town map marker, and has moved 400+ units since the last marker, the oldest of eight `XMarker` references is moved to the player. The references are created once with `PlaceAtMe(XMarker, 1, abForcePersist = True)`.
2. **Check.** At most every `RWD_CheckSeconds`, if the player can take an encounter (see below), roll `RWD_ChancePct`, pick a kind by weight, and pick a spot. Merchants, deserters and couriers use the farthest marker in the right distance band that is in the player's worldspace, in an attached (loaded) cell, and itself passes the same location and town-radius rules (so markers from an older save or dropped just before an exclusion applied are skipped). Ambushes first run `PickSideSpot`; if it returns None, the original sector-rolled marker search and then any-direction marker search run unchanged. No validated side point and no fallback marker means no encounter. A forced one (`RWD_ForceNext`) stays queued until a spot turns up.
3. **Can start** when the player is not in combat, not sitting, outdoors, not in an avoided location, controls enabled, MQ101 not running, level >= `RWD_MinLevel`, at least `RWD_QuietSeconds` since the player was last seen in combat, and the game-time cooldown is over. A forced encounter skips the last three conditions.
4. **Spawn** with `PlaceActorAtMe(base, RWD_LevelMod)` at the walked-through marker or validated temporary side marker. Ambush: `StartCombat(player)`. Merchant: attackers `StartCombat(merchant)`. Deserters and courier: nothing until the player is within `RWD_TalkDistance`.
5. **Tick** while running:
   - Merchant: when every attacker is dead, the merchant is alive and the player is within 1.5x talk distance, pay the reward.
   - Deserters: when the player is within talk distance, show the toll box. If any deserter is in combat first, they all turn hostile (`SetActorValue("Aggression", 2)` + `StartCombat`). Paying or a successful intimidation (`Speechcraft >= RWD_IntimidateSpeech`) fades them out.
   - Courier: show the choice box. It loops until the player helps or leaves, and it checks the potion list and the known healing spells.
   - Helped courier: once the encounter is done (any pursuers dead, player out of combat), a script-placed `XMarker` is put on a breadcrumb on the far side of him (or 2500 units further along the line from the player through him) and `RWD_CourierScript.MoveOn` starts `PathToReference` on the courier's own update, so the latent walk never blocks the controller. After 5 seconds, once he is at least 512 units away and the player has no line of sight to him (`HasLOS`), he is faded out (`Disable(True)` + `Delete`). A courier who was left unhelped stays where he is until the normal cleanup.
6. **End** when the player changes worldspace or is more than `RWD_CleanupDist` from the spot. It also ends when the encounter has gone stale (`RWD_ExpireHours`) and the player is out of sight, but never while the player is in combat nearby. Living actors are disabled and deleted. Dead ones are flagged for deletion, so the bodies stay lootable until their cell unloads. After `anchor` is cleared, `ReleaseSideSpot` deletes a validated ambush's temporary marker. `ClearActors` deliberately does not release it because `StartEncounter` calls `ClearActors` before assigning the new anchor.

## Why behind the player

Vanilla world encounters use Story Manager nodes and hand-placed encounter markers along the roads. Roadwarden can't add either without the Creation Kit (placing markers is a world edit, and the brief rules those out). Walked-through markers remain the spawn points for merchants, deserters and couriers, and the ambush fallback: they are ground the player actually crossed. The limitation is directional: on a straight road, most or all of those markers lie behind the player.

`PickSideSpot` therefore tries true side points before using that fallback. Each try rolls sector 0 (behind), 1 (left) or 2 (right) uniformly. `SectorCenter` returns 180, -90 or 90 degrees respectively, and `Utility.RandomFloat(-30, 30)` adds jitter. Distance comes from the usual `RWD_SpawnMinDist`/`RWD_SpawnMaxDist` range. With `wa = player.GetAngleZ() + rel`, the intended horizontal position is `player XY + dist * (Math.Sin(wa), Math.Cos(wa))`; this is the same clockwise-heading convention as `GetHeadingAngle`. The loop is bounded by `SIDE_TRIES = 4`.

### Real validation checks

1. **Location and town rules, twice.** The script creates or reuses a temporary force-persistent `XMarker`, moves it to the intended XY at player height, and calls `WhyNotSpot`. A rejection advances to the next try without creating a probe. After the probe passes, the marker is moved to the probe's measured XY and `z2 + 5.0`, the probe is removed, and `WhyNotSpot` runs again. Only an empty final rejection string returns the marker.
2. **Height and rest.** The candidate marker is lifted 100 units, then a temporary actor made from `Highwaymen[0]` is spawned there with `sideSpot.PlaceActorAtMe` (never on the player). It is made transparent and neutralized at once (`SetAlpha(0.0)`, `SetGhost(True)`, `StopCombat()`, aggression 0). If the quest stops mid-wait, `OnStop` and a post-wait `IsRunning` check delete the probe. After `SIDE_SETTLE = 0.5` seconds, `z1` is sampled; after `SIDE_REST_WAIT = 0.2` more seconds, `z2` is sampled. `SideProbeOk` requires `z2 - player Z` to be within -250/+250 units and `Math.abs(z2 - z1) <= 8`, so a probe falling by more than 8 units between samples fails. This is a measured height/rest window, not a terrain query.
3. **Line of sight.** `probe.HasLOS(player)` must be true. A non-player actor's call is a real engine ray to the player. `player.HasLOS` is camera-clipped and is not used for this validation. The unrelated courier cleanup still uses player LOS to avoid fading him out while watched.
4. **Loaded, enabled, alive and not pushed away.** `probe.Is3DLoaded() && !probe.IsDisabled() && !probe.IsDead()` must hold. Horizontal drift is `Math.sqrt((probe X - intended X)^2 + (probe Y - intended Y)^2)` and must be at most 150 units. This detects substantial engine push-out, not every collision problem.

After the waits and measurements, validation aborts the whole attempt if `player.IsInCombat()` or `!IsRoadside(player)`. The probe is removed with the existing `RemoveActor` helper on rejection, final-gate evaluation and early abort; it is never stored in `hostiles[]`. Failed tries retain the marker for reuse. Exhausting all four tries, or aborting, releases it. A successful marker survives `ClearActors`, becomes the encounter anchor and is released only by `EndEncounter` after the anchor is cleared. Four full validation passes contain 2.8 seconds of scripted waits, so the worst-case added delay is about 3 seconds including overhead.

### What the checks cannot prove

- **Water is approximate.** There is no vanilla base-game water query. A point well below the player's road level can fail the -250/+250 height window, but shallow water at road level is not detected. No check is named or treated as a water test.
- **Rocks and terrain are approximate.** A probe buried in a rock or under terrain normally fails LOS, the height window or the push-out drift limit, but those are stand-ins rather than a geometry query and do not guarantee clearance.
- **Navmesh is not checked.** Vanilla base-game Papyrus has no navmesh query. A validated candidate is not proven to be on the navmesh, so an ambusher placed off-mesh may stand still or fight at range. `PathToReference` is latent movement, not a query, and is not used as one.

True navmesh and water checks would need SKSE/PapyrusExtender. Roadwarden does not require either and still has only Skyrim.esm as a master.

If none of the 4 candidates passes, `TryStart` logs `side failed, marker fallback` and runs the original logic: roll a sector, take the farthest qualifying walked-through marker in that sector, then make an any-direction `PickSpot` call if needed. On a straight road that fallback is still mostly behind. Merchant, deserters and courier selection remains unchanged.

## Contract Hunter

`CHT_HunterScript.TrySendAvengers` refuses while the player is in combat or in a safe location, and it ticks hourly. The avengers can't be read from outside without a master dependency, so Roadwarden doesn't depend on Contract Hunter. It uses the quiet period after any combat instead. See the README for the remaining overlap case.

## Context lines

`SpeakContext` runs once, right after the merchant's or courier's thanks box, or after you pay or scare off a band of deserters (`SendAway`, then the paid or cowed notice), and shows at most one line:

1. `WarnAboutHostiles`: up to six `Game.FindRandomActorFromRef(player, RWD_ContextRadius)` samples. The first living, enabled actor that is hostile to the player (`IsHostileToActor`), not a teammate and not one of the encounter's own actors wins. `BanditFaction` decides "Bandits" or "Trouble"; `GetHeadingAngle` gives the direction (ahead, right, left, behind). Sampling is the cheapest base-game way to look around without SKSE or a scan quest; it can miss an enemy but cannot report one that isn't there.
2. `ActiveQuestLine`: `Quest.IsActive()` over four fixed arrays of Skyrim.esm quests (MQ102-MQ305, CW00A-CW03 only, C00-C06, and MG01-MG05 plus MG07 and MG08). The first group with an active quest picks its message. Later Civil War quests are not in the list, and MG06 is not in the College list.

The courier skips the warning when his attackers come back (the pursuit notice already covers it). Deserters skip it if the encounter turns into a fight (you choose fight, fail to intimidate, can't pay, or attack first). `SendAway` clears the deserters from `hostiles[]` before the sample, so they are not reported as nearby trouble. `SpeakContext` also returns when `RWD_Notify` is 0, and the quest line goes through `Notify()`, so the same switch that hides encounter hints silences context lines (the hostile warning is a `Debug.Notification`, not a message record). Anything hostile and not in `BanditFaction` is named "Trouble", which can include a predator or a bounty-hostile guard. Everything is guarded for None, so an old save whose script has not yet seen the new properties, or a load order where one of those quests was removed, just shows nothing. No polling: the encounter ticks are unchanged. No new records for the deserter hook: it reuses `SpeakContext` and the existing messages.

## Save safety

All state lives in script variables of one quest. Uninstalling mid-game leaves at most eight orphaned breadcrumb markers, any temporary courier/side marker, and the current encounter's actors. Before uninstalling, set `RWD_Enabled` to 0 and walk away from any running encounter so it cleans up.
