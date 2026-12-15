# Handoff — 007B

Branch `milestone/007b`, uncommitted. Restoration point: tag `v0.7a` (`b6de627`). Awaiting manual gameplay approval; do not start 007C.

## Done
- Toaster, Brick, Turtle, Zombie: art, kits, unlocks, exploration spots, saves.
- Mole: Scramble dodge, Surprise Excavation with steerable underground travel, drawn soil.
- Mastery catalogue rebuilt for all ten guests and paced by model.
- Art pass: room windows, rugs and boxy props, dungeon bells, training dummy, effect rings, dots and eruptions.
- Report: `docs/PROMPT_007B_REPORT.md`.

## Where things live
- `art_source/007b.py` regenerates all 007B SVGs (`python art_source/007b.py`, then `--import`).
- `scripts/combat/guest_field.gd` (four kits), `earth.gd` (soil), `scripts/characters/brick_rig.gd`.
- Mastery targets: `resources/progression/mastery.gd` (`PACE` multipliers per guest and rank).

## Tests
Console Godot, from the project root: `-s tests/<name>.gd`. `kits007b`, `art` and `fit` need a window; the rest run `--headless`.
`art.gd` needs `-- check`. `tests/shots_007b.gd -- after` retakes comparison captures into `tests/007b/`; `tests/record007b.gd` records the clip. Last full run: all passing (see the report).

## Outstanding
- Manual play: feel of the four kits and Mole, real mastery timing, art approval.
- Decided by the user: Toaster unlocks at Turtle rank B until the Mermaid exists, then revisit (`interim` in `resources/progression/odd.gd`).
