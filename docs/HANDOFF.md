# Handoff — 010 (implemented, awaiting manual approval)

Branch `milestone/010`, committed locally. Nothing pushed or merged. Do not start 011 until approved.

- Content, checks, limitations and playtest steps: `docs/PROMPT_010_REPORT.md`.
- Forest: `resources/world/wilds_data.gd`, `scripts/world/wilds_host.gd` and `wilds_content.gd`, `resources/world/bestiary.gd`, `scripts/combat/beast.gd`.
- Descents: `resources/dungeon/wilds_generator.gd`, `scripts/dungeon/climate.gd`, `wild_boss.gd`, `mother_bloom.gd`, `spore_king.gd`; per-dungeon wording in `resources/world/dungeons.gd`.
- Art: `art_source/wilds.py`, `beasts.py`, `dens.py` (with `dens_rooms.py`, `dens_bosses.py`); then Godot `--import`, `python art_source/import_settings.py`, `--import`.
- Check: `tests/010/test.gd` (add `--fixed-fps 60` headless) and `bash tests/009a/batch.sh`.

---

## Earlier: 009C

Branch `milestone/009c`. Nothing pushed or merged. Do not start 010 until approved.

- Content, rewards, controls, limitations and playtest steps: `docs/PROMPT_009C_REPORT.md`.
- Data: `resources/world/town_data.gd` (residents, quests, projects, decorations, doorways, mysteries). Saved IDs: never rename.
- Logic: `scripts/world/town.gd` (ledger), `nowhere_town.gd` (the city's life), `decorator.gd`, `townsfolk.gd`, `scripts/menus/town_panel.gd`.
- Art: `art_source/nowhere_folk.py` and `nowhere_town.py`, built by `python art_source/nowhere.py`.
- Check: `bash tests/009a/batch.sh` (includes `tests/009b/test.gd` and `tests/009c/test.gd`).

---

## Earlier: 009B (taken as confirmed when 009C was requested)

Branch `milestone/009b`.

- Status, decisions, limitations and playtest steps: `docs/PROMPT_009B_REPORT.md`.
- City layout and art: `art_source/nowhere*.py`; after changes run `python art_source/nowhere.py`, then Godot `--import`, `python art_source/import_settings.py`, `--import`.
- In play: `scripts/world/nowhere_host.gd` (doors, keepers, expeditions, map data) and `nowhere_content.gd` (scenery, collision, rooms).
- Check: `bash tests/009a/batch.sh` (includes `tests/009b/test.gd`).
- Restore point: tag `restore/pre-009b`.
- Open: traversal is shorter than the target (see the report).

---

## Earlier: 009A

Branch `milestone/009a`, committed. Nothing pushed or merged. Do not start 009B until approved.

- Details, migration, limitations and playtest steps: `docs/PROMPT_009A_REPORT.md`.
- Plans and canon: the blueprints listed in `AGENTS.md`.
- Check: `bash tests/009a/batch.sh` (about 20 minutes). Since the last fixes only the affected suites were re-run, not the full set.
- Restore points: tags `restore/pre-009a` and `legacy/prototype-overworld`.
- Developer access to the prototype: backquote, then `teleport forgotten`.
- Scripted runs that keep the default save folder neither read nor write the player's settings.
- Test runs overwrite tracked screenshots; restore them with `git checkout -- 'tests/*.png'`.

**Before 009B:** manual playtest (especially Nobody, Puddle and Brick actions), and confirm which artwork Nowhere follows; the repo has no separate city concept sheet.

---

## Earlier: 008 (awaiting manual approval)

Committed as `cef0cb7` on `milestone/008`.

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
