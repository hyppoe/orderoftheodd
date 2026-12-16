# Progression blueprint

World-scale progression approved in 009A. Character mastery, loadouts and Scraps spending are unchanged: see [progression](PROGRESSION.md) and [characters](CHARACTERS.md).

## Stars
Permanent, never spent. Saves hold reward IDs; counts are derived in `resources/progression/stars.gd`.

### Dungeon first clears (per difficulty, per save)
| Standard | Challenging | Severe | Nightmare | Peculiar | Per dungeon |
|---:|---:|---:|---:|---:|---:|
| 3 | 1 | 1 | 1 | 2 | 8 |

Repeat clears pay Scraps and never Stars.

### Budget
| Source | Stars | Reward ID | Implemented |
|---|---:|---|---|
| Standard clears | 90 | `dungeon/<id>/standard` | Rotten Roots (3) |
| Higher difficulties | 150 | `dungeon/<id>/<tier>` | Rotten Roots (5) |
| Side quests | 40 | `quest/<id>` | none |
| Overworld puzzles | 30 | `puzzle/<id>` | none |
| Hidden discoveries | 20 | `secret/<id>` | 6, in the prototype |
| Mini-dungeons | 20 | `mini/<id>` | none |
| Selected accomplishments | 10 | `accomplishment/<id>` | 3 |
| **Total** | **360** | | |

New sources are listed in `stars.gd` when their content ships; an unlisted ID cannot be granted.

The six prototype discoveries (`Nowhere`, `patched`, `rain`, `puddle.key`, `roots.pickled_pea`, `odd.two_c`) keep their Stars and are **counted inside the 20 hidden discoveries**, leaving 14 for new ones. This allocation was made during 009A and is open to change.

## Region requirements
Nowhere 0, Discarded Woods 0, Dustlands 8, Rustworks 15, Broken Carnival 15, Forgotten Sea 25, Forgotten Frost 38, Paperwilds 50, Last Hours 75. Higher difficulties are never mandatory for the ordinary storyline. Story events may require specific victories independently of geographic access.

**For 018 balancing** (arithmetic from the approved numbers):
- Standard clears of main dungeons alone give 6 Stars before the Dustlands (needs 8), 27 before Forgotten Frost (38), 33 before The Paperwilds (50) and 39 before The Last Hours (75).
- So ordinary progress depends on optional dungeons, quests, puzzles and other side content. Either that is intended, or thresholds or budgets need tuning once those sources exist.

## Cosmetic milestones (planned, nothing awarded yet)
25 Bronze trophy · 50 Silver · 100 Gold · 150 exclusive cosmetics · 200 Platinum · 250 home decorations · 300 legendary cosmetics · 360 Completionist accomplishment.

## Save compatibility (009A)
The slot format and version are unchanged. On load, deterministically and repeatably:
- `tier/<tier>` Star keys, and any recorded `tier_clears`, become `dungeon/rotten_roots/<tier>` (so Standard is now 3 and Peculiar 2).
- The `roots.gardener` milestone Star is folded into the Standard clear; a save with a victory but no tier record receives Standard.
- Every other key is kept. Unknown keys are kept and not counted.

Limitations: a save written by 009A and opened by an older build counts each reward as one Star. Rotten Roots is the only dungeon with completion records, so `tier_clears` stays keyed by difficulty alone; a second dungeon needs its own completion record.
