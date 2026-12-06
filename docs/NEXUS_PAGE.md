# Nexus Mods page: Roadwarden

Early beta: v0.1.6. A tester has played 0.1.2 in game, but 0.1.6 itself has not been playtested in game yet. The page says this at the top. The exact upload-form values are in [NEXUS_FIELDS.md](NEXUS_FIELDS.md).

## Page settings

- **Game:** Skyrim Special Edition
- **Mod name:** Roadwarden
- **Version:** 0.1.6 (early beta)
- **Category:** Gameplay
- **Suggested tags:** Gameplay, Combat, Encounters, Immersion, Bandits, Lore-Friendly, ESL, No SKSE, Scripted
- **Requirements:** none.
- **Permissions (suggested):** the source is on GitHub under MIT, so allow modification and conversions with credit, but not re-uploads of the archive itself.
- **File to upload:** `Roadwarden-0.1.6.zip` (FOMOD) as the main file, named "Roadwarden".

## Description (paste into the BBCode editor)

```bbcode
[center][size=6][b]ROADWARDEN[/b][/size]
[size=3][i]The road is never as empty as it looks.[/i][/size]

[size=3][color=#e0a030][b]EARLY BETA (v0.1.6)[/b]: a tester has played 0.1.2 in game, but 0.1.6 itself hasn't been playtested in game yet. Please report bugs in the Bugs tab or on GitHub, ideally with your Papyrus log.[/color][/size][/center]

[line]

[size=4][b]Summary[/b][/size]
Four rare, level-scaled encounters for the roads of Skyrim. They are script-driven, with no world edits and no SKSE. They turn up around the stretch you just traveled, never in towns and never while you're fighting, and they clean up after themselves. Ambushes can validate a point to your true left, right or behind instead of relying only on a walked-through marker.

[size=4][b]The encounters[/b][/size]
[list]
[*][b]Ambush:[/b] "Footsteps somewhere nearby. Highwaymen!" Two to four highwaymen (an archer among them) attack from behind, left or right.
[*][b]Merchant in trouble:[/b] a cry for help. A traveling merchant is attacked by highwaymen or wolves. Kill the attackers and the merchant pays you.
[*][b]Deserters:[/b] "Hold there, traveler!" Imperial or Stormcloak deserters want a road toll. [b]Pay[/b], [b]intimidate[/b] them (Speech 50), or [b]fight[/b].
[*][b]Wounded courier:[/b] heal them with a potion or a healing spell for a reward. Sometimes the attackers come back.
[/list]
Leveled bandit, soldier and wolf templates, plus 2 to 4 attackers depending on your level.

[size=4][b]When and where[/b][/size]
[list]
[*]Only outdoors, about 20 to 50 m away (deserters and the courier call out from about 10 to 25 m). Merchants, deserters and couriers use ground you just walked or rode through. Ambushes first try validated points uniformly behind, left or right, even on a straight road with no marker on that side, then fall back to the old marker search.
[*]Never in cities, towns, settlements, homes, Orc strongholds (or Bilegulch Mine) or any interior (inns, dungeons, forts inside). Never during Helgen, in combat, or within 2 minutes after a fight. Riding a horse counts as travel.
[*]Rare: one check every 45 seconds while you travel, a 15% chance, and at least 4 game hours between encounters.
[*]Fast travel and carriages skip the road, so they never trigger encounters. You only meet people on roads you actually walk or ride.
[*]Leftover actors are removed once you've moved on. Validation probes are deleted, and an accepted ambush's temporary marker is deleted when the encounter ends.
[/list]

[size=4][b]Ambush validation: real checks and limits[/b][/size]
Each candidate is rolled uniformly behind, left or right of your facing, with plus/minus 30 degrees of jitter, at the usual spawn distance. Up to 4 tries can pass only through all of these checks:
[list]
[*][b]Location and towns (real):[/b] the same rules as every walked-through marker run before the probe and again on the final point. Towns, cities and the other excluded locations cannot be bypassed by a side spawn.
[*][b]Height and rest (real measurements):[/b] a temporary probe NPC is dropped 100 units above the candidate. Its resting height must be within -250/+250 units of yours, and it must move no more than 8 units vertically between samples 0.2 seconds apart, so a probe falling by more than 8 units between samples fails.
[*][b]Line of sight (real):[/b] the probe NPC must have a clear line of sight to you. This is a real engine ray from the NPC. Your own player LOS check is camera-clipped and is not used.
[*][b]Loaded and not pushed away (real):[/b] the probe's 3D must load, it must be enabled and alive, and it must not have drifted more than 150 units horizontally from where it was placed.
[/list]
[b]These are not water, terrain or navmesh guarantees.[/b] Base-game Papyrus has no water query: only water deep enough to fail the height window is rejected, while shallow water at road level is not detected. Rocks and buried terrain are inferred from LOS, height and push-out drift, not queried directly. Navmesh is [b]not checked[/b]: a candidate is not proven to be on the navmesh, so an off-mesh ambusher may stand still or fight at range. True water and navmesh checks would need SKSE/PapyrusExtender, which Roadwarden does not require.

If no candidate passes in 4 tries, the old behavior applies: a walked-through marker on a rolled side, then any marker, so the fallback is mostly behind on a straight road. Probe NPCs are deleted on every path. A validated point is a temporary marker deleted when the encounter ends. Validation adds up to about 3 seconds in the worst case and aborts if combat starts or you are no longer roadside.

[size=4][b]Requirements[/b][/size]
[list]
[*]Skyrim Special Edition or Anniversary Edition (1.5.97 or 1.6.x). Works on Steam under Proton on Linux.
[*]Nothing else. No SKSE, no PapyrusExtender, no SkyUI, no DLC, no Creation Club content.
[/list]

[size=4][b]Installation[/b][/size]
Install with [b]Mod Organizer 2[/b] or [b]Vortex[/b] (FOMOD installer) and enable [b]Roadwarden.esp[/b]. It's ESL-flagged, so it doesn't take a full load-order slot. Safe to add mid-playthrough.

[size=4][b]Compatibility[/b][/size]
[list]
[*][b]No edits to vanilla records and nothing placed in the world.[/b] Skyrim.esm is the only master.
[*]Works alongside vanilla world encounters and other encounter mods (they don't share anything; you may just meet more people on the road).
[*][b]Contract Hunter:[/b] Roadwarden stays quiet for 2 minutes after any fight, and Contract Hunter's avengers wait while you're in combat, so the two don't stack up.
[*]Compatible with the rest of my mods (Blackshield Company, Bounties of Oblivion, Contract Hunter, Steel Oath, Ember Smithing, The Gray-Mane Debt, Blackshield Codex, War Banners), checked by loading all plugins together.
[/list]

[size=4][b]Settings (console)[/b][/size]
[code]set RWD_ChancePct to 10 / set RWD_CooldownHours to 8 / set RWD_MaxHostiles to 4
set RWD_WeightAmbush to 35   (also RWD_WeightMerchant, RWD_WeightDeserters, RWD_WeightCourier; 0 turns one off)
set RWD_LevelMod to 1        (0 easy ... 3 very hard)
set RWD_Enabled to 0         (pause)
set RWD_ForceNext to 1       (debug: 1 ambush, 2 merchant, 3 deserters, 4 courier)
set RWD_Debug to 1           (debug: log every check and why it was skipped, Papyrus log lines with RWD_)[/code]
You'll see "Roadwarden active" when a game loads; that means the mod is running.
The full list is in the README on GitHub.

[size=4][b]Uninstalling[/b][/size]
Set [code]RWD_Enabled to 0[/code] and walk away from any running encounter so it cleans up. As with any scripted mod, prefer not to remove it mid-playthrough.

[size=4][b]Known issues / early beta limits[/b][/size]
[list]
[*]Ambush validation cannot query water or navmesh. Shallow road-level water is not detected, and an off-mesh ambusher may stand still or fight at range. Rock/terrain clearance is inferred, not guaranteed. If the 4 tries fail, the old marker fallback is mostly behind on a straight road.
[*]Walked-through markers follow wherever you go, so a marker-based "road" encounter can happen in the wilderness you just crossed. A validated side ambush can use nearby unwalked ground, subject to the limits above.
[*]No voiced lines: the encounters talk through notifications and message boxes.
[*]The courier's wound is lost health only, with no injured animation.
[/list]

[size=4][b]Source[/b][/size]
Open source (MIT): [url=https://github.com/Blackshield-Company/roadwarden]github.com/Blackshield-Company/roadwarden[/url]

[size=4][b]Credits[/b][/size]
[list]
[*][url=https://github.com/Mutagen-Modding/Mutagen]Mutagen[/url] by Noggog and contributors, which generates the plugin from code.
[*][url=https://github.com/russo-2025/papyrus-compiler]papyrus-compiler[/url] by russo-2025, the open-source Papyrus compiler.
[*][url=https://github.com/GandaG/fomod-schema]FOMOD schema[/url] by GandaG.
[*]Bethesda Game Studios for Skyrim.
[/list]
```
