# Proposed repository structure
AGENTS.md — permanent creative instructions
README.md — setup and status
project.godot — to be created during implementation
assets/characters, environment, ui, fonts, audio — original runtime assets
scenes/menus, world, characters, ui — reusable Godot scenes
scripts/ — gameplay and shared controllers
resources/ — data-driven character/item/dialogue definitions
shaders/ — optional rendering effects
tests/ — smoke tests and acceptance checks
docs/ — creative specifications; future private lore bible
references/ — non-runtime visual studies; exclude from exports

Proposed modular systems: character controller, animation/morph state, interaction, dialogue/audio, camera, menus, later combat, dungeon generation, items, puzzles, progression, saves. Keep private lore solutions out of shipped assets except intentional puzzle content. Use Git, incremental commits and playtests. Windows initial target proposed; platform not finalized.

See PROMPT_002_REPORT.md for the shared fighter, health, gesture, enemy and projectile scripts, combat resources and regression tests.

Prompt 003 shares combat_field.gd between the grove and outdoor region. See PROMPT_003_REPORT.md for the layout, occupants, environmental state, audio and route tests.
Prompt 004 adds scripts/map, scripts/dungeon, resources/dungeon and assets/roots. See PROMPT_004_REPORT.md for the graph contract, map generation and tests.
