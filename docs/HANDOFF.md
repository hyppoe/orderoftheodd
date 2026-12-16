# Handoff — 008 (implemented, awaiting manual approval)

Branch `milestone/008`, on the 007E restoration commit `f46e840`. **008 is not committed.** Nothing pushed or merged. Stop here until approved; do not start 009.

- Details, coverage, results and limitations: `docs/PROMPT_008_REPORT.md`.
- Play it: Tab opens the wheel; backquote then `/teleport proving` opens the testing ground.
- Check: `tests/008/test.gd` (headless or windowed), `tests/008/batch.sh` for the full set, `tests/008/perf.gd` (windowed) for frame time.
- `references/nobody_saves_the_world/Build menu refernences.webp` is reference art from another game: keep it out of commits.

---

## Earlier: 007E (implemented, committed)

Branch `milestone/007e`, committed locally as the 007E restoration point.

- Details, coverage and limitations: `docs/PROMPT_007E_REPORT.md`.
- Regenerate art with `python art_source/build.py`, then Godot `--import`, `python art_source/import_settings.py`, `--import`.
- Test runs overwrite tracked screenshots; restore them with `git checkout -- 'tests/*.png'`.

---

## Earlier: 007D (implemented, awaiting manual approval)

Branch `milestone/007d`. 007C is approved and committed (`e0b2be0`); `v0.7a` is the older restore point. 007D is **not committed**. Nothing pushed or merged.

## Design decisions
- All 17 guests playable. Kits, numbers and spell decisions are in `docs/PROMPT_007D_REPORT.md`.
- The Odd is its own control (`scripts/progression/tree_view.gd`); node positions are `ROSTER_TREE.at` in `resources/progression/odd.gd`.
- Sprite rows that would spill out of a cell are fitted with `contain()` in `art_source/007b.py` (`FIT` tables in `007c.py`, `007d.py`).
- 007E holds: de-pixelation, high-resolution rendering, attack and effect overhaul, environment consistency.

## Status
- [x] DJ, Necromancer, Hyppoe; tree rebuild; movement overhaul; tests and captures.
- [ ] Manual gameplay approval. Stop here until then; do not start 007E.

## Resume
- New tests: `tests/kits007d.gd` and `tests/tree007d.gd` (windowed), `tests/record007d.gd` (movie).
- Regenerate art from the repo root: `007b.py`, `007c.py`, `007d.py`, `007d_motion.py`, then Godot `--import`.
- Test runs overwrite tracked screenshots; restore them with `git checkout -- 'tests/*.png'`.
- `play`'s "window" check fails on this laptop for 007B too.
