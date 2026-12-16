# Prompt 009C report: A Place to Call Home

Date: 2026-12-16. Branch: `milestone/009c`. Nothing is pushed or merged.

009B was taken as confirmed by the instruction to begin 009C.

## What was built

### Residents
Nine residents, plus Ratchet and Lefty at their counters. Eight are newly drawn (`art_source/nowhere_folk.py`), each with idle, blink and talk frames.

| Resident | Where | After restoration | Offers |
|---|---|---|---|
| Quill | Town Hall | | Restoration ledger |
| Mortar | East, beside the Inn | North by the Archive after the Inn; the square after the Archive | |
| Sergeant Pincushion | Training Grounds | | Loadout talk, drill quest |
| Posy | Square, by the stall | | Garden shop, water quest |
| Orrin | North road | | Lamp quest |
| Pim | South-west of the fountain | | Bridge quest |
| Old Bell | East of the fountain | | Hints at older days |
| Marlow | Outside the Inn | Keeps the Inn | Key quest |
| Index | Behind the Archive's shut door once found | Reads at the Archive desk | |

Each has a first meeting, rotating lines, reactions to restorations or their quest, and a few form-specific remarks.

### Services
- **Home:** trophy stand, bed (journal, as before), decorating chest.
- **Odd Shop:** Lefty sells indoor pieces and ornaments for Scraps, with preview, description and owned count.
- **Posy's stall:** plants and garden furniture.
- **Workshop:** unchanged. Ratchet still sells the permanent upgrades.
- **Training Grounds:** unchanged dummies, which pay nothing, plus Pincushion.
- **Town Hall:** the ledger lists each project's needs, cost, what you have and who is waiting.

### Restoration
| Project | Needs | What changes |
|---|---|---|
| Odd Inn | "Somewhere to Sleep", 30 Scraps | Boards come down, bunting, lamps and window boxes; enterable; Marlow moves in |
| The Archive | "Overdue", 2 Stars kept, 40 Scraps | Same kind of exterior change; enterable; Index opens a reading desk |

Stars are a requirement only and are not spent. Wardrobe, Laboratory, Observatory and Curiosity Shop are listed as "later" and cannot be started.

### Decoration
18 pieces: armchair, tea table, bookcase, apricot lamp, framed moon, patchwork map, stone owl (Lefty); potted fern, topiary, flower barrow, garden bench, street lantern (Posy); paper lantern, drill banner, humming box, bird bath (quest rewards); gardener's cup and keystone (trophies).

Zones: home floor, home wall, home garden, and two areas beside the fountain square. Placement is refused when it would overlap, leave the zone, crowd a door, resident or spawn point, or wall something in. Turning mirrors the piece. Rearranging is free.

### Quests
| Quest | Giver | What you do | Reward |
|---|---|---|---|
| Lights Out | Orrin | Wake three lamps in order: moon, bell, star | 1 Star, 10 Scraps, paper lantern |
| Somewhere to Sleep | Marlow | Recover the spare key from the east water | 1 Star, 10 Scraps |
| Overdue | a voice at the Archive's back hatch | Pull the bell rope, then reach the hatch before it drops | 1 Star, 10 Scraps |
| Four Straw Soldiers | Pincushion | Strike all four dummies within 8 s | 1 Star, 12 Scraps, drill banner |
| The Humming Bridge | Pim | Listen at the bridges for the loud one | 1 Star, 10 Scraps, humming box |
| Thirsty Beds | Posy | Solve three linked valves (turn all three once) | 1 Star, 12 Scraps, bird bath |

**Stars:** 6 of the 40 budgeted for side quests, under `quest/lamps`, `quest/keys`, `quest/overdue`, `quest/drill`, `quest/hum` and `quest/water`. Each pays once. No quest needs another region.

### Lost Doorways
Four: South gardens, Workshop lane, Woods road, Eastern verge. Touch one to wake it; awake doorways are pinned on the map and any of them offers travel to the others. Travel is refused in a fight, in a training or wild screen, during a run, while wading or in a mole tunnel, and to any region that is not built, discovered and within your Stars. All four current doorways are in Nowhere.

### Mysteries
Five, kept at the Archive desk once found: a tune from the bridge, the clock's hands, a guestbook photograph, a catalogue card, and a name Posy cannot recall. None explains itself.

## Controls
| Action | Keyboard and mouse | Controller |
|---|---|---|
| Talk, use, choose | E | A in menus |
| Close a board | Esc | B |
| Decorating: move | WASD or mouse | Left stick |
| Set down or lift | Space, Enter or left click | A |
| Turn | R or right click | Y |
| Choose a stored piece | Q, E or wheel | Shoulders |
| Store | X, Delete or Backspace | X |
| Done | Esc | B |

## Changes to earlier behaviour
- Lefty sells decorations instead of opening the Scrap upgrade screen, which stays at the Workshop.
- The Town Hall ledger opens the restoration board instead of a list of building states.
- `tests/009b/test.gd` was updated for both, and skips the two rooms that now start shut.

## Saves
Region memory gained `town` (owned pieces and their placement). Saves without it still load. Old saves receive trophies they have already earned. New permanent IDs are listed in `resources/world/town_data.gd`; do not rename them.

## Test results
One full run of `tests/009a/batch.sh`: all 27 suites exited cleanly, including 009B (264 checks) and 009C (260). Afterwards the region rule was moved into its own function and four checks were added for it; `009c` (264), `009b` (264) and `009a-world` were re-run and passed. The full suite was not repeated after that change.

`tests/009c/test.gd` covers residents, reachability, quests, restoration, shops, decorating, doorway restrictions and save round-trips. Screenshots come from `tests/009c/shots.gd`; residents, boards, restored buildings, the home and the garden puzzle were inspected.

## Limitations
- Residents walk short fixed routes; there are no daily schedules.
- Restored buildings keep their painted exterior apart from the added pieces; the Archive still has one boarded side window.
- Decorations turn by mirroring, so there are two facings.
- No doorway exists outside Nowhere, so travel to another region has not been run; the rule that refuses it is tested against a stand-in region.
- Overdue gives six seconds to get from the rope to the hatch. Any guest can do it, but the timing has not been felt by hand.
- Quest difficulty and prices have not been tuned by play.

## Manual verification
1. Start or load a game and talk to everyone on the square.
2. Take "Somewhere to Sleep" from Marlow by the Inn, find the key, then restore the Inn at Town Hall.
3. Buy a piece from Lefty and one from Posy; decorate Home and the garden. Try to block the doorway.
4. Do the lamp, bridge and water quests; listen for how readable each clue is.
5. Wake two doorways and travel between them.
6. Quit and reload; check placements, restorations and quest states.
7. Try the decorating screen with a controller.

## Checkpoint
Branch `milestone/009c`, started from `milestone/009b` (`dd659c2`). Do not merge or begin 010 without approval.
