![roadwarden](.github/preview.png)

# Roadwarden

The roads of Skyrim get a little less empty. Roadwarden is a small Skyrim Special Edition mod that adds four rare, level-scaled road encounters: a highwaymen ambush, a merchant in trouble, deserters demanding a toll, and a wounded courier. All four are script-driven and use no world edits.

**Status: v0.1.6, early beta.** The local build passes Papyrus compile, plugin validation, a byte-exact round trip and the SEQ check. The FOMOD schema check is skipped when xmllint is not installed, and the cross-mod compatibility check (`collisions-ci`) runs in CI, not in the local build. A tester has played 0.1.2 in game, which led to earlier fixes. Version 0.1.6 itself has not been playtested in game yet. Expect rough edges and please report what you find. See [docs/TESTING.md](docs/TESTING.md).

- Game: Skyrim Special Edition / Anniversary Edition 1.6.x (1.5.97 also works). Runs on Windows, and on Linux through Proton.
- Requirements: just the base game. No SKSE, SkyUI, DLC or Creation Club content.
- Plugin: `Roadwarden.esp`, ESL-flagged, with Skyrim.esm as its only master. **It edits no vanilla records and places nothing in the world.** Encounters are spawned by script and cleaned up after you move on.
- Works with the rest of the series ([Blackshield Company](https://github.com/Blackshield-Company/blackshield-company), [Bounties of Oblivion](https://github.com/Blackshield-Company/bounties-of-oblivion), [Contract Hunter](https://github.com/Blackshield-Company/contract-hunter), [Steel Oath](https://github.com/Blackshield-Company/steel-oath), [Ember Smithing](https://github.com/Blackshield-Company/ember-smithing), [The Gray-Mane Debt](https://github.com/Blackshield-Company/the-gray-mane-debt), [Blackshield Codex](https://github.com/Blackshield-Company/blackshield-codex), [War Banners](https://github.com/Blackshield-Company/war-banners)). It has its own prefix (`RWD_`), records, globals and files, and it is checked by loading all the plugins together (see [tools/modkit](tools/modkit/README.md)).

## Install

1. Download the mod zip from [Releases](https://github.com/Blackshield-Company/roadwarden/releases), or build it from source as described below. GitHub's source-code archives are not installable mod packages.
2. In Mod Organizer 2 or Vortex, install the zip through its FOMOD installer and enable `Roadwarden.esp`. The Papyrus source files option is only for development; players can skip it.
3. For a manual install, copy the **contents** of `00 Core/` into Skyrim Special Edition's `Data/` directory, preserving `Scripts/` and `SEQ/`, and enable `Roadwarden.esp` in your plugin list. Do not copy the enclosing `00 Core` folder itself.

This remains an early beta, and 0.1.6 has not yet been playtested in game; see [docs/TESTING.md](docs/TESTING.md) before testing in game.

## The encounters

| Encounter | What happens | Outcome |
|---|---|---|
| **Ambush** | "Footsteps somewhere nearby. Highwaymen!" 2 to 4 highwaymen (leveled bandits, every third one an archer) attack from behind, left or right. | Fight. Loot. |
| **Merchant in trouble** | Someone shouts for help somewhere nearby. A traveling merchant is being attacked by highwaymen or a wolf pack. | Kill the attackers and go to the merchant for a reward (`(50 + 10 x level) x 1.5` gold). The merchant can't be killed by the attackers, only by you. |
| **Deserters** | "Hold there, traveler!" A band of Imperial or Stormcloak deserters waits on the road and demands a toll (`50 + 5 x level` gold) when you get close. | **Pay** (they leave), **intimidate** (they leave if your Speech is 50+, otherwise they attack), or **fight**. Attack them first and there is no talk. |
| **Wounded courier** | A faint cry for help comes from somewhere nearby. A courier with an arrow wound sits at a walked-through marker. | Give a healing potion or use a healing spell you know for a reward (`50 + 10 x level` gold), or leave. 40% of the time the attackers come back after you help. |

### Context lines

When a merchant or courier you helped thanks you, or after you pay or scare off a band of deserters, they may add one remark about what's around you:

- **Hostiles nearby:** if something hostile is close (within `RWD_ContextRadius`, 4000 units by default), they point it out and say which way: "The courier points up the road ahead. 'Bandits, not far. Watch yourself.'" (A deserter uses the same form: "A deserter points off to your right. ...") Bandits are named as bandits; anything else hostile is "trouble" (that can include a predator, or a guard who is hostile to you, for example because you have a bounty). Your followers and the encounter's own actors don't count.
- **Your active quest:** otherwise, if the quest you have active in the journal is part of the main quest, the Civil War (the early war quests CW00A through CW03), the Companions or the College of Winterhold, they say a line about it.
- Otherwise they say nothing more.

It's a one-off look at that moment: a few samples of nearby actors and a check of a short list of vanilla quests. Nothing polls in the background, nothing is edited. If the courier's attackers come back, the warning is skipped because they are the news. If the deserters turn hostile (you fight, fail to intimidate, or can't pay), there is no line. `set RWD_ContextLines to 0` turns the lines off. `set RWD_Notify to 0` silences them as well (the same switch as the encounter hints).

How many attackers depends on your level: 2 below level 12, 3 from 12, and 4 from 25 (`RWD_MaxHostiles` sets the cap). The actors come from vanilla leveled templates (bandits, Imperial and Stormcloak soldiers, wolves, the world-encounter merchants and road couriers), so they scale with you the same way vanilla encounters do.

## When and where

- **Where:** around the stretch of road you **just traveled**. While you travel outdoors, the mod quietly drops a marker about every 400 units and keeps the last eight. Merchants, deserters and couriers spawn at those walked-through markers. Ambushes and merchants start 1500 to 3500 units away; an ambush first validates a random point behind, left or right, even when no marker lies on that side. If no point passes, it falls back to a marker on a rolled side and then to any marker. Deserters and couriers call out and wait 700 to 1800 units away.
- **Never** in interiors, cities, towns, settlements, homes, inns, player houses, bandit camps, dungeons or forts, or in Orc strongholds (and their mines) or Bilegulch Mine, or in populated places such as the College of Winterhold grounds, stables, Sky Haven Temple, High Hrothgar, Fort Dawnguard, Raven Rock and the Skaal Village, or right outside a walled city's gate. Never during the Helgen opening or while you're in combat, sitting, or have your controls locked by a scene.
- **Rare:** one check every 45 seconds while you travel (on foot or on horseback), with a 15% chance per check. There are at least 4 game hours between encounters, and no encounter for 2 minutes after any fight. Fast travel and carriages never trigger encounters.
- **Cleanup:** once you're more than 6000 units away (or 4 game hours have passed and you're out of sight), living encounter actors are removed and bodies are flagged so they disappear when their cell unloads. Validation probes are deleted immediately, and an accepted ambush point's temporary marker is deleted when the encounter ends.

### Ambush side-point validation

Each try rolls behind, left or right uniformly, adds up to plus/minus 30 degrees of jitter around that sector's center, and picks the usual 1500-to-3500-unit spawn distance. There are at most 4 tries. A candidate is used only after all of these **real checks** pass:

1. **Location and town rules:** the same `WhyNotSpot` check as every walked-through marker runs before a probe is created and again on the final measured point.
2. **Height and rest:** the candidate marker is lifted 100 units and the probe is spawned there (never on the player), then made invisible and neutralized so it cannot flash or start combat. After a 0.5-second settle and a further 0.2-second sample, its height relative to you must be in the -250/+250-unit window, and its vertical movement between the two samples must be at most 8 units. A probe still falling by more than 8 units between those samples fails.
3. **Line of sight:** `probe.HasLOS(player)` must be clear. This is a real engine ray from the probe NPC to you. The player's own `HasLOS` is clipped to the camera and is not used.
4. **Loaded and not pushed away:** the probe's 3D must be loaded, it must be enabled and alive, and its horizontal drift from the intended point must be no more than 150 units.

The final marker is placed at the probe's measured horizontal position and 5 units above its resting height. The probe is not added to the encounter's hostile list. Every probe is deleted, including on rejection and early abort; an accepted temporary marker is deleted when the encounter ends. After the probe waits, combat starting or the player no longer being roadside aborts validation. Four full tries add about 3 seconds of delay in the worst case.

These checks have important **approximations**:

- **Water:** base-game Papyrus has no water query. Only a point well below road level is rejected by the height window; shallow water at road level is **not detected**.
- **Rocks and terrain:** burial is only inferred from line of sight, the height window and push-out drift. A buried probe normally fails one of them, but this is not a guarantee.
- **Navmesh:** **not checked**. Base-game Papyrus has no navmesh query, so a candidate is not proven to be on the navmesh; an off-mesh ambusher may stand still or fight at range. True navmesh and water checks would need SKSE/PapyrusExtender, which Roadwarden does not require.

If all 4 tries fail, the old marker behavior applies unchanged: a walked-through marker on a newly rolled side, then any-direction marker. On a straight road that fallback is still mostly behind you. Merchant, deserter and courier selection is unchanged.

### With Contract Hunter

Contract Hunter's Blood-Sworn Avengers also appear outdoors, outside towns, and only when you're not in combat. To keep the two from piling up:

- Roadwarden waits `RWD_QuietSeconds` (2 minutes) after **any** fight before it tries an encounter, so it won't fire right after the avengers.
- Roadwarden's hostile encounters put you in combat quickly, and Contract Hunter holds its avengers while you're in combat.
- The two mods don't share any records or globals.

The one case that can still overlap: an hourly avenger check lands while you walk back toward a deserter band or a courier you haven't reached yet. Both encounters then run at the same time. It's survivable, just busy.

### Settings (console)

```
set RWD_Enabled to 0            ; pause new encounters (a running one finishes)
set RWD_ChancePct to 10         ; % chance per check
set RWD_CheckSeconds to 60      ; real seconds between checks (minimum 10)
set RWD_CooldownHours to 8      ; game hours between encounters
set RWD_QuietSeconds to 120     ; real seconds to wait after any fight
set RWD_MinLevel to 3           ; no encounters below this level
set RWD_WeightAmbush to 35      ; relative weights; set one to 0 to turn it off
set RWD_WeightMerchant to 25
set RWD_WeightDeserters to 20
set RWD_WeightCourier to 20
set RWD_MaxHostiles to 4        ; cap on attackers (1-6)
set RWD_LevelMod to 1           ; 0 easy, 1 medium, 2 hard, 3 very hard (vanilla leveled-actor modifier)
set RWD_RewardBase to 50        ; base reward gold (plus 10 per level)
set RWD_TollBase to 50          ; base deserter toll (plus 5 per level)
set RWD_IntimidateSpeech to 50  ; Speech needed to cow the deserters
set RWD_PursuitPct to 40        ; % chance the courier's attackers come back
set RWD_Notify to 1             ; 0 hides the encounter hints and the context lines
set RWD_SpawnMinDist to 1500    ; distances in units
set RWD_SpawnMaxDist to 3500
set RWD_CallMinDist to 700
set RWD_CallMaxDist to 1800
set RWD_TalkDistance to 500
set RWD_CleanupDist to 6000
set RWD_ExpireHours to 4
set RWD_TownRadius to 2500     ; no encounters this close to the walled cities' and the College's map markers (0 = off)
set RWD_ForceNext to 1          ; debug: 1 ambush, 2 merchant, 3 deserters, 4 courier on the next tick
set RWD_Debug to 1              ; debug: log every check and the reason it was skipped (Papyrus log, RWD_)
set RWD_ContextLines to 1       ; 1: a merchant or courier you helped, or deserters you paid or scared off, may warn about nearby hostiles or remark on your active quest; 0: off
set RWD_ContextRadius to 4000   ; how far that warning looks for hostiles (units; 0 = no warning, quest lines only)
```

`RWD_EncounterCount` counts the encounters you've had.

## Known issues (early beta)

- Validated side ambushes do not require a walked-through marker, but validation is approximate: shallow water at road level is not detected, burial in rocks or terrain is inferred rather than queried, and navmesh is not checked. An off-mesh ambusher may stand still or fight at range. If validation fails, the marker fallback on a straight road is still mostly behind you.
- The markers follow wherever you walk, roads or not, so a marker-based "road" encounter can turn up in the wilderness you just crossed. A validated side ambush can instead use nearby ground you have not walked on, subject to the limits above.
- Deserters, merchants and couriers have no AI packages: they stand where they spawned. The merchant runs from the fight (cowardly). A courier you helped walks off on his own and fades out once he is out of sight.
- No voiced lines. The encounter text comes up as notifications and message boxes, so a box can open in the middle of exploring when you walk up to a courier or the deserters.
- The courier's "wound" is 75% of their health taken away, with no injured animation.
- Highwaymen use the vanilla bandit leveled lists, so they look and fight like bandits.
- The nearby-hostiles warning samples a few random actors around you once (base-game Papyrus has no "find every hostile" call), so it can miss an enemy that is there. It never invents one. Anything hostile that is not in the bandit faction is called "trouble", including predators and guards who have turned on you (for example because you have a bounty). The quest lines only know the main quest, the Civil War (CW00A through CW03), the Companions and the College; later Civil War quests and other active quests get no line.

## Building

`./build.sh` on Linux builds the release zip from this repo. Papyrus is compiled with the open-source [papyrus-compiler](https://github.com/russo-2025/papyrus-compiler), the plugin is generated from C# with [Mutagen](https://github.com/Mutagen-Modding/Mutagen), and everything is validated. You need .NET SDK 9+, python3, curl and, optionally, xmllint. See [tools/modkit/README.md](tools/modkit/README.md).

## Layout

```
src/plugin/Roadwarden.Generator/   C# generator (actors, lists, messages, controller quest, settings)
src/plugin/formids.json            pinned FormIDs
src/papyrus/                       controller and player alias scripts
fomod/                             FOMOD installer config
tools/modkit/                      shared build tooling (Mutagen helpers, validator, Papyrus, FOMOD, compat check)
docs/                              design notes, testing checklist, Nexus page
```

## Credits

- Built with [Mutagen](https://github.com/Mutagen-Modding/Mutagen) and [russo-2025/papyrus-compiler](https://github.com/russo-2025/papyrus-compiler).
- All actors are based on vanilla Skyrim.esm templates. The mod ships no Bethesda assets.

## Support

Donations are optional. Nothing in the mod is gated on them.

- GitHub Sponsors: https://github.com/sponsors/synthalorian
- Ko-fi: https://ko-fi.com/synthalorian

## License

MIT (code and text in this repository). See [LICENSE](LICENSE).

## Support

Donations are optional. Nothing in the mod is gated on them.

- GitHub Sponsors: https://github.com/sponsors/synthalorian
- Ko-fi: https://ko-fi.com/synthalorian

<p><img src="docs/knight-a.gif" width="64" height="56" alt="Knight A, the Blackshield Company mascot"><br><sub>A <a href="https://github.com/synthalorian">Blackshield Company</a> mod.</sub></p>
