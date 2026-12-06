# Changelog

All notable changes to this project are documented here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.6] - 2026-12-06

Still early beta. 0.1.6 has not been playtested in game.

### Changed
- Ambushes now first roll a candidate uniformly behind, left or right of your facing (plus/minus 30 degrees of jitter), at the usual spawn distance, so a straight road no longer limits them to walked-through markers. Each of up to 4 tries is validated before it can spawn an ambush:
  - **Real checks:** the candidate passes the same `WhyNotSpot` location and town rules as every marker, both before the probe and again on the final point. A temporary probe NPC is spawned at the candidate marker after that marker is lifted 100 units, never on the player. It is made invisible and neutralized at once (ghost, combat stopped, aggression 0) so it cannot flash, bump or start a fight. After 0.5 seconds and another 0.2-second rest sample, its resting height must be within -250/+250 units of yours and its vertical movement between samples no more than 8 units. Its 3D must be loaded, it must be enabled and alive, its horizontal drift from the intended point no more than 150 units, and `probe.HasLOS(player)` must report a clear line of sight. That is a real engine ray from the NPC; the player's camera-clipped LOS check is not used. If the quest stops during a wait, the probe and marker are deleted.
  - **Approximations, not guarantees:** there is no base-game water query, so only water deep enough to put the probe below the height window is rejected; shallow water at road level is not detected. Rocks and terrain are only inferred from LOS, height and push-out drift. Navmesh is not checked: base-game Papyrus has no navmesh query, so an off-mesh ambusher may stand still or fight at range. True water and navmesh checks would need SKSE/PapyrusExtender, which Roadwarden does not require.
  - **Fallback and cleanup:** if no candidate passes in 4 tries, the old behavior applies: a walked-through marker on a freshly rolled side, then any-direction marker (mostly behind on a straight road). Probe NPCs are deleted on every outcome; an accepted point is a temporary marker deleted when the encounter ends. Validation adds up to about 3 seconds in the worst case. The probe waits abort if combat starts or the player is no longer roadside.
- The four encounter notices are now vague:
  - `Footsteps somewhere nearby. Highwaymen!`
  - `Someone is shouting for help somewhere nearby.`
  - `Someone calls out somewhere nearby: "Hold there, traveler!"`
  - `A faint cry for help comes from somewhere nearby.`
  Merchant, deserters and courier still use the farthest marker as before.

## [0.1.5] - 2026-12-05

Still early beta. This release changes the encounter hints so they say "behind you" instead of naming the road, since encounters can happen off-road. 0.1.5 itself has not been playtested in game yet.

### Changed
- Encounter hints no longer say the cry or the footsteps come from "the road" behind you. They now say "behind you" only: "Footsteps behind you. Highwaymen!", "Someone is shouting for help behind you.", "Someone calls out behind you: \"Hold there, traveler!\"", and "A faint cry for help comes from behind you." Encounters can fire off-road (on ground you just walked), so naming a road was misleading. Dialogue that talks about a roadblock or the roadside is unchanged.

## [0.1.4] - 2026-12-03

Still early beta. This release adds context-aware encounter lines, lets the wounded courier move on after he is helped, and ships the lowercase Data-folder fix from main. 0.1.4 itself has not been playtested in game yet.

### Added
- Context lines. When a merchant or courier you helped thanks you, or after you pay or scare off a band of deserters, they may add one remark: a warning that points the way to hostiles close by ("Bandits, not far"), or, if nothing hostile is near, a line about your active quest when it is part of the main quest, the Civil War, the Companions or the College of Winterhold. It is a single look at that moment (a few samples of nearby actors, a check of a fixed list of vanilla quests), with no background polling and no vanilla records edited. A fight with the deserters, or the courier's attackers coming back, skips the line. `set RWD_Notify to 0` silences them as well as the encounter hints. New settings: `RWD_ContextLines` (1 on, 0 off) and `RWD_ContextRadius` (4000). 6 new records (2 globals, 4 messages, FormIDs 0x837 to 0x83C); existing FormIDs unchanged. Safe on existing saves: the new script properties are filled from the plugin when the save loads.

### Fixed
- After you heal the wounded courier (potion or healing spell), he now moves on instead of standing where he was until you walked far enough away for the cleanup. Once the encounter is over, including after any attackers who come back are dead, he walks off away from you and fades out once he is out of your sight. He never disappears while you are looking at him; if he stays in view, the usual cleanup still removes him. The walk runs on a small new script on the courier (`RWD_CourierScript`), so the encounter controller never waits on it. Leaving the courier unhelped works as before. No new records and no FormIDs changed.
- The FOMOD now installs its Data folders in lowercase (`scripts/`, `seq/`, `sound/`, `sound/voice/`). The game opens them by their lowercase names. On Linux (Proton), a Data folder that also holds a capitalised copy of one of them from another mod is read only from the exact-case folder, so the compiled scripts, the SEQ file or the voice files could go unread. Nothing changes on Windows, where folder case does not matter. No FormIDs changed.

## [0.1.3] - 2026-11-17

Still early beta. This release addresses a tester report (Antaresan) from playing 0.1.2 in game: a merchant encounter, with its wolves, fired at Bilegulch Mine behind the forge. 0.1.3 itself has not been playtested in game yet.

### Fixed
- Encounters could fire in Orc strongholds and at Bilegulch Mine. Every encounter now skips locations tagged Orc Stronghold, the same way it skips cities, towns, settlements, dwellings and player houses. The keyword is a new script property (`LocTypeOrcStronghold`) rather than an addition to `AvoidLocationTypes`, so it also takes effect on saves upgraded from 0.1.2, which keep their old `AvoidLocationTypes` value.
- Bilegulch Mine is excluded explicitly. It is not one of the four strongholds and not Mor Khazgur's mine: it is a separate Orc bandit mine in Falkreath Hold, northwest of Falkreath, built on a cut stronghold (Makbur), with a forge and stronghold-style buildings.

### Added
- `RWD_AvoidLocations` now also lists Dushnikh Yal (and Dushnikh Mine and Burguk's Longhouse), Mor Khazgur (and Mor Khazgur Mine and Larak's Longhouse), Narzulbur (and Gloombound Mine and Mauhulakh's Longhouse), Largashbur (and its longhouse; it has no mine) and Bilegulch Mine, so they are excluded even if a location is missing the keyword or is not under its stronghold.

## [0.1.2] - 2026-10-29

Still early beta and still not playtested in game.

### Fixed
- An ambush could fire on the College of Winterhold grounds (by the statue) and in other populated places whose location is not tagged City, Town, Settlement or Dwelling. These are now excluded explicitly, together with every location inside them.
- Markers dropped before the update (or before you walked into an excluded place) are checked again when a spot is picked, so an old marker in a town or by the College can no longer be used.

### Added
- `RWD_AvoidLocations` form list (Skyrim.esm): College of Winterhold, Winterhold, Dawnstar, Morthal, Falkreath, Riverwood, Solitude (and the Solitude docks, sawmill, Katla's Farm and stables), Windhelm, Whiterun, Markarth and Riften (and their stables), Sky Haven Temple, High Hrothgar, Ivarstead, Rorikstead, Dragon Bridge, Karthwasten, Shor's Stone, Kynesgrove and Old Hroldan.
- Fort Dawnguard (Dawnguard.esm) and Raven Rock, Thirsk Mead Hall, Skaal Village and Tel Mithryn (Dragonborn.esm), looked up by FormID at runtime, so the plugin still has Skyrim.esm as its only master.
- `RWD_TownRadius` (default 2500 units): no encounters this close to the map markers outside Whiterun, Solitude, Windhelm, Markarth, Riften, Winterhold and the College. `set RWD_TownRadius to 0` turns it off.
- With `RWD_Debug 1`, a location reject now names the rule: `keyword`, `location list` or `near town`.

## [0.1.1] - 2026-10-10

Still early beta and still not playtested in game; this release targets reports of "installed, never saw an event".

### Fixed
- Riding a horse no longer blocks encounters. The sit check now ignores being mounted (`IsOnMount`), so mounted travel counts.
- Encounters were filtered out of large stretches of road. Locations tagged Habitation, Dungeon, Bandit Camp or Military Fort are no longer excluded (their outdoor areas cover much of the road network); interiors are still always excluded, as are cities, towns, settlements, dwellings and player houses.

### Changed
- More frequent: one check every 45 seconds (was 60) with a 15% chance (was 10%), and 4 game hours between encounters (was 8). If an existing save still shows the old values (`show RWD_ChancePct`), set `RWD_CheckSeconds 45`, `RWD_ChancePct 15`, `RWD_CooldownHours 4` to match.
- Description: spawn distance is about 20 to 50 m (10 to 25 m for deserters and the courier); fast travel and carriages never trigger encounters.

### Added
- "Roadwarden active" notification and a Papyrus log line when the controller starts and on every save load, with the current settings.
- `RWD_Debug` (default 0): set to 1 to log every check and why it was skipped (combat, sitting, location, controls, Helgen, level, quiet period, cooldown, failed roll, no marker in range).

## [0.1.0] - 2026-10-06

Early beta. First public release. It passes every automated check in the build (Papyrus compile, plugin validation, round trip, SEQ check, FOMOD schema, cross-mod compatibility check) but has not been playtested in game yet. Please report problems on the Nexus page or on GitHub.

### Added
- Four road encounters. Each one spawns on the stretch of road you just traveled, outdoors, outside cities, towns, homes, camps, dungeons and forts, and never while you are in combat:
  - **Ambush:** highwaymen come up the road behind you.
  - **Merchant in trouble:** a traveling merchant is attacked by highwaymen or wolves. Save them and they pay you.
  - **Deserters:** a band of Imperial or Stormcloak deserters demands a toll. Pay, intimidate them (Speech 50), or fight.
  - **Wounded courier:** heal them with a potion or a healing spell for a reward. Sometimes the attackers come back.
- Encounters scale with your level: leveled bandit, soldier and wolf templates, plus 2 to 4 attackers depending on your level.
- Encounters are rare (one check a minute while you travel, 10% chance, 8 game hours of cooldown) and wait 2 minutes after any fight.
- About 26 console globals for frequency, distances, rewards, difficulty and a debug trigger (`RWD_ForceNext`).
- `SEQ/Roadwarden.seq` for the Start Game Enabled controller quest.
- FOMOD installer with optional Papyrus sources.
