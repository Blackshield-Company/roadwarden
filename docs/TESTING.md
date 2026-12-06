# Testing checklist (v0.1.6, early beta)

Automated (every `./build.sh`):

- [x] Papyrus compiles.
- [x] Ambush-direction source checks (`tools/tests/test_ambush_direction.py`).
- [x] Plugin validation: ESL range, Skyrim.esm only, every form link resolves, every script property is filled and its record type matches, SEQ contents, byte-exact round trip.
- [x] FOMOD schema.
- [x] Cross-mod check (`tools/modkit/Modkit.Compat`) with every released mod of the series.

In game (not done yet; please help). On load you should see "Roadwarden active"; `getqr RWD_RoadQuest` should print 1. `set RWD_Debug to 1` logs every check and its reject reason. The fastest way to test is the debug trigger: walk along a road for 20 or 30 seconds (so markers exist along your route), then `set RWD_ForceNext to <1-4>`. The encounter starts on the next 5-second tick once there is a marker in range.

Useful: `help "Highwayman" 4`, `help "Deserter" 4`, `help "Traveling Merchant" 4`, `help "Wounded Courier" 4` list the actor FormIDs (they load as FE xxx 8xx). `show RWD_EncounterCount` counts encounters.

1. **Ambush** (`set RWD_ForceNext to 1`)
   - [ ] "Footsteps somewhere nearby. Highwaymen!" and 2 to 4 "Highwayman" / "Highway Archer" actors attack from a walked-through marker.
   - [ ] On a bend, repeat the ambush: it can come from your left or right as well as from behind. With `RWD_Debug 1`, the log reports the rolled sector and whether the fallback was used.
   - [ ] They are level-appropriate and drop bandit loot.
2. **Merchant** (`2`)
   - [ ] "Someone is shouting for help somewhere nearby." A "Traveling Merchant" fights or flees from highwaymen or wolves.
   - [ ] The attackers can't kill the merchant (Protected).
   - [ ] After the last attacker dies, walking up to the merchant shows the thanks box with a gold amount, and the gold is added.
3. **Deserters** (`3`)
   - [ ] "Someone calls out somewhere nearby: \"Hold there, traveler!\"" "Imperial Deserter" or "Stormcloak Deserter" actors stand at a nearby walked-through marker.
   - [ ] Walking within about 7 m opens the toll box with an amount. Test each option:
     - [ ] Pay with enough gold: the gold is removed, they fade out. Pay without enough: "You don't have enough gold" and they attack.
     - [ ] Intimidate with Speech 50+: they fade out. Below 50: they laugh and attack.
     - [ ] Fight: they attack.
   - [ ] Attacking one before talking turns all of them hostile without a box.
4. **Courier** (`4`)
   - [ ] "A faint cry for help comes from somewhere nearby." A "Wounded Courier" at about a quarter of their health.
   - [ ] The box offers potion, healing spell or leave. Without a potion or spell, a notification shows and the box comes back.
   - [ ] Helping heals the courier and shows the thanks box with gold. About 40% of the time: "The courier's attackers have caught up!" and highwaymen attack.
   - [ ] After helping (and after any attackers are dead), the courier walks away from you within a few seconds. Turn away or walk on: he fades out once he is out of sight, never while you are looking at him. The log shows `courier moved on out of sight`.
   - [ ] Choosing Leave: the courier stays where he is and is removed by the normal cleanup.
   - [ ] **Context lines.** With bandits from a nearby camp in range (or spawn one: `player.placeatme 3DECD` about 30 m away, out of combat), help the courier: after his thanks, a notification says he points a direction and "Bandits, not far". Check the direction against where the bandit is.
   - [ ] With nothing hostile near and Before the Storm (MQ102) set active in the journal: the dragons line shows. Set a Companions or College quest active instead: that line shows. With a quest outside those lists active: no line.
   - [ ] When the courier's attackers come back (`set RWD_PursuitPct to 100`), only the pursuit notice shows, no extra warning.
   - [ ] Merchant: after the reward box, the same warning or quest line can follow.
   - [ ] Deserters, after you pay or intimidate them (Speech 50+): the same warning or quest line can follow ("A deserter points..."). If they turn hostile (fight, failed intimidate, not enough gold, or you attack first), there is no line.
   - [ ] `set RWD_ContextLines to 0`: no context lines. `set RWD_ContextRadius to 0`: quest lines only. `set RWD_Notify to 0`: no context lines either, even with `RWD_ContextLines` at 1.
   - [ ] Load a 0.1.3 save made in the middle of a courier encounter: no Papyrus errors, the line (or nothing) shows after thanks.
5. **Rules**
   - [ ] All four encounter notices say "somewhere nearby"; none gives away the encounter's direction.
   - [ ] Encounters, including ambushes from the side, use only walked-through markers: nothing spawns in water or inside a rock.
   - [ ] Nothing happens in towns, cities, settlements, homes or interiors, during combat, or within 2 minutes after a fight (normal mode, `RWD_ForceNext 0`).
   - [ ] With `RWD_Debug 1`, `set RWD_ForceNext to 1` on the College of Winterhold grounds (by the statue), at Whiterun stables and in Raven Rock: no encounter, and the log says `not roadside (location list: ...)` or `(near town: ...)`.
   - [ ] Same at Dushnikh Yal, Narzulbur (and by Gloombound Mine) and outside Bilegulch Mine behind the forge: no encounter, and the log says `not roadside (keyword ...)` or `(location list: ...)`.
   - [ ] Repeat the Dushnikh Yal check on a save made with 0.1.2 and loaded with 0.1.3: the log still says `not roadside (keyword ...)` for the Orc Stronghold keyword.
   - [ ] After an encounter, walking about 90 m away removes the leftover actors (check with `prid <id>` that they are gone).
   - [ ] Save and reload during an encounter: it keeps running and cleans up afterwards.
   - [ ] `set RWD_Enabled to 0`: no new encounters.
   - [ ] On horseback, `set RWD_ForceNext to 1` still starts an ambush.
6. **With Contract Hunter** (optional)
   - [ ] Let a Dread warrant lapse and make sure the avengers and a Roadwarden encounter don't arrive together. Roadwarden should stay quiet for 2 minutes after the avengers' fight.

When reporting a bug, include the encounter type, your level, what you saw, and the Papyrus log lines containing `RWD_` (enable Papyrus logging in `Skyrim.ini`: `[Papyrus] bEnableLogging=1`, `bEnableTrace=1`).
