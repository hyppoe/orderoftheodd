# Prompt 009A report: the foundation

Date: 2026-12-15. Branch: `milestone/009a`. Nothing is pushed or merged.

## Changes

**Fixes**
- Typography: every player-facing interface uses the hand-lettered face. Long text shrinks slightly, then wraps.
- Character frames: 175 frames touched a sheet edge (Rat, Zombie and others). Sheets are now padded by `art_source/pad.py`; the audit reports 0.
- Nobody, Puddle and Brick action sheets had never loaded (a `.tres` property order error). They load now.
- Pause menu: Resume, Settings, Controls, Return to Title, plus Abandon inside a run. Settings persist, and closing a menu does not trigger an attack.

**Foundation**
- Region definitions, 12 connections and gating (`resources/world/regions.gd`), with a region host and exits. No permanent region is built.
- Weighted, permanent Stars with persistent reward IDs, 360 in total (`resources/progression/stars.gd`).
- Registries for 30 dungeons and 15 buildings. Only Rotten Roots is implemented.
- Blueprints for world, Nowhere, dungeons and progression; narrative and lore bibles; roadmap. `AGENTS.md` and `CLAUDE.md` point to them.

**Preservation**
- The prototype overworld is unchanged in play and reachable with the developer console (backquote, then `teleport forgotten`). Its secret entrance is not implemented.
- Audio is unchanged and muted.

## Test results

The full run covered 22 existing suites and 3 new ones. `order`, `keeps` and `runs` failed, and `roots` passed while logging script errors.

| Problem | Cause | Fix |
|---|---|---|
| Pause errors in dungeons (`keeps`, `roots`) | The dungeon never created the pause panel | Created in `room.gd` |
| Flash Flood not transforming (`order`) | Puddle's newly loaded action frames covered the transformation | No drawn frame for Flash Flood |
| Entry fog (`runs`) | Test runs wrote to the real settings file and turned the minimap off | Scripted runs no longer read or write it |

After the fixes, `order`, `keeps`, `roots`, `runs`, `navigation`, `play`, `009a-pause`, `009a-world` and `009a-sheets` pass. `play` failed once in a chained run and passed alone; the cause was not confirmed. The full suite has not been re-run since the fixes.

Run everything with `bash tests/009a/batch.sh`. `fit` prints no pass line; exit code 0 means success.

## Save compatibility and migration

Old saves load, and Stars are migrated on load:

- Each cleared Rotten Roots tier becomes that tier's first-clear reward.
- The Gardener's milestone Star is folded into the Standard first clear. It is not counted twice.
- Unknown reward keys are kept but not counted.
- Running the migration again changes nothing.

An older build reading a 009A save counts each Star key as 1, so totals there will be wrong.

## Known limitations

- New journeys still start in the prototype; `Regions.START` is not used yet.
- The map, interactions and circuits are not connected to the region host.
- No controller button opens the pause menu.
- Developer-only text still uses the engine font.
- Only Rotten Roots has completion records, and its enemy roster differs from the dungeon blueprint.
- The repository has no separate concept sheet for the Nowhere city. Confirm which artwork 009B should follow.
- Standard main dungeons alone do not meet later region requirements (6 Stars before the Dustlands needs 8; 39 before the Last Hours needs 75), so progress depends on optional content.
- The six prototype discovery Stars count inside the 20 hidden-discovery budget. This is open to change.

## Manual testing

Automated tests do not replace these checks. Start the game:

```powershell
& "C:\Tools\Godot_v4.8-stable_win64.exe" --path "C:\Game Dev\Order of the Od"
```

1. Read the title, settings, journal, wheel, dungeon tier and run summary screens.
2. Play every action of all 17 characters, especially Nobody, Puddle and Brick. Zombie's hand throw raises the cane arm across the face; decide whether that reads well.
3. Pause and resume in the overworld and inside a Rotten Roots run.
4. Change settings, including fullscreen, then restart and check they held.
5. Load an existing save and compare its Star count with your progress.

## Git checkpoints

| Ref | Contents |
|---|---|
| `restore/pre-009a` | Prompt 008 work, before 009A (`cef0cb7`) |
| `593534e` | Font, character frames, pause menu |
| `legacy/prototype-overworld` | Prototype overworld before world changes |
| `ba696ef` | Regions, Stars, registries |
| `e2ec8be` | Blueprints and canon |
| `884d943` | Test failure fixes |

## Readiness for 009B

The architecture and documents 009B needs are in place. Before starting: confirm the concept artwork, and do the manual checks above. `docs/HANDOFF.md` has not been updated for 009A yet.
