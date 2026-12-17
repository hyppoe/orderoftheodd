# Prompt 010 report: Discarded Woods

Date: 2026-12-16. Branch: `milestone/010`. Nothing is pushed or merged.

## What was built

### Forest
One connected region past Nowhere: branching paths and shortcuts, a stream, a broken span, a dozen named landmarks, a safe camp, three Lost Doorways, the three dungeon entrances, and shut ways toward Rustworks and Broken Carnival. The map and minimap follow the real layout. The temporary Rotten Roots stair in Nowhere is now grown shut.

### Monsters and overworld combat
Enemy camps, ambushes, elites, guarded chests and one miniboss (the Hollow Stag). Stalker, thornback, husk, mire and mantis were added, and the grub, spore and stump redrawn. Every attack is telegraphed. Cleared camps stay cleared until the game is reloaded; a camp leader pays Scraps once.

### Dungeons
| Dungeon | Enemies | Mechanic | Boss |
|---|---|---|---|
| Rotten Roots | redrawn grub, spore, stump | unchanged | The Gardener, unchanged |
| The Overgrown Conservatory | Venus Biter, Pollen Wisp, Walking Flowerpot, Vine Strangler | poison growth; a shutter wheel lets daylight in to burn it and hurt monsters | Mother Bloom: seeds pods, eats those left standing and grows; daylight makes her flinch |
| Beneath the Mushrooms | Sporeling, Mushroom Knight, Fungal Mimic, Puffball | drifting spores slow, quicken monsters and darken sight; a struck glowcap clears them | The Spore King: calls and drives its colony; puts out the light late in the fight |

Each new dungeon has its own room paintings, doorways, props, order puzzle, secret room and two boss phase changes. All three run on the existing generator skeleton, run system, tiers, curios and rewards.

Higher tiers change behaviour: monsters gain follow-up attacks and rushes, growth and spore clouds become larger, more frequent or start to follow, waves are added, and bosses gain blows and chains.

### Quests, secrets and narrative
Five errands including "Something in the Roots", three hidden finds, name trees, candles, guarded chests, environmental puzzles opened by particular abilities, and short records of the Fading in the Archive.

## Rewards
- First clears give the usual tier Stars and Scraps per dungeon.
- New Star IDs are in `resources/progression/stars.gd`; no existing ID changed.
- The Dustlands' eight Stars need no higher difficulty: the two main dungeons on Standard give 6 and the chapter quest 2. Optional content gives many more.

## Checks
- `tests/010/test.gd`: 589 checks, no failures. It covers forest reachability, camps, errands and Stars, doorways, all seventeen forms in the forest, and for each of the three dungeons: valid layouts over many seeds at all five tiers, monsters and air in each fighting room, the puzzle, every branch room, boss phases and varied blows, victory, Stars, journal entry, and suspend and resume.
- Full regression (`tests/009a/batch.sh`): passes. Four suites needed updating for the new world and were changed, not worked around:
  - `009a/world` and `009b`: three dungeons are now playable, and Rustworks is the unbuilt region.
  - `009c`: Woods doorways and lore are no longer counted as Nowhere's.
  - `keeps`: waits for the Woods to load after a run.
- One code change came out of it: coming up from a descent, the guards at its door stand down, so you never arrive in a fight.

## Visual check
Screenshots of the forest areas, dungeon rooms and both bosses were inspected. Fixed along the way: tiled-looking paving, doorways drawn as white squares, a missing shutter wheel, small bosses, attack names over a boss's head, and the action prompt printing over the Scraps counter.

Screenshot scripts: `tests/010/shots.gd` (forest) and `tests/010/dungeon_shots.gd`.

## Limitations
- **No one has played it.** Automated boss fights use an invincible guest, so difficulty, pacing and combat feel are unjudged.
- The new dungeons share the Roots' map shape and floor outline.
- The Rotten Roots rooms and the Gardener are not repainted, and look older than the new dungeons.
- Plant growth appears only as sprouting poison patches and Mother Bloom's pods.
- Character-specific puzzles are in the forest; the dungeon puzzles are the same for every guest.
- All seventeen forms load in the forest; they were not each played through a dungeon.
- No new music or sound.

## Manual playtest
1. From Nowhere, take a Lost Doorway or walk to the forest gate (developer console: `/teleport woods`).
2. Fight a few camps; check that warnings give you time to move.
3. Talk to Wren, Hobb and Tallow and follow one errand to the end.
4. Play each dungeon on Standard, then one on a higher tier. Judge boss fairness and whether the spore darkness is too much or too little.
5. Suspend a run with F5 and resume it.
6. Open the map (M) in the forest and in a dungeon.
