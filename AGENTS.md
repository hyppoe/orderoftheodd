# Order of the Odd — permanent project instructions
Read docs/ART_DIRECTION.md, docs/PROMPT_001_SCOPE.md, docs/GAME_VISION.md, docs/PROMPT_002_REPORT.md, docs/PROMPT_003_REPORT.md, docs/PROMPT_004_REPORT.md and docs/PROMPT_005A_REPORT.md before any implementation. These are creative authority; later explicit user decisions supersede them.

## Permanent art hierarchy · Prompt 005A

1. **Vampy's Big Day!** is the primary authority. Study references/vampy/gameplay_005a.png first. It supersedes earlier conflicting art rules. Use references/vampy/dialogue_reference.webp for the bubble and lettering. Draw an expressive cartoon world with naturally uneven contours, simple shapes, muted earth colors, broad flat fills, minimal shading, long directional shadows and soft ambient lighting. Pixel edges should be barely noticeable during normal play. Apply this to characters, title and UI.
2. **Cult of the Lamb** guides combat feel, environmental composition, dungeon presentation and village atmosphere.
3. **Nobody Saves the World** guides dungeon architecture, character abilities, progression and exploration.

Draw the irregularities into the silhouettes and brushwork, including manufactured objects and buildings. Avoid ruler-straight construction, symmetric repeats, heavy pixelation, dithering, texture noise and distortion shaders. Keep collisions clean. Create original artwork and keep references out of production and exports.

## Production checks

- Keep the 640 × 360 logical coordinate system with native canvas rendering. Use art_source/illustrate.py for the new illustrated layers and tests/art.gd for visual checks. Retain the before captures. Prompt 005B requires manual artistic approval. Preserve the earlier milestone boundaries.
- Dialogue fidelity is a release gate, not optional polish. Inspect the supplied reference before touching UI.
- Build incrementally; preserve existing systems. Do not implement later features during Prompt 001. Mark provisional choices and placeholder art. Test actual gameplay and report untested work honestly.
- The developer approved the foundation for Prompt 002. Preserve the peaceful clearing. Keep the clearing, Nowhere and interiors peaceful. Combat is enabled in the training grove and designated forest areas. Keep Puddle grounded throughout sprinting. Use scripts/combat for shared mechanics, resources/combat for tuning and tests/play.gd, tests/battle.gd and tests/route.gd for regression checks. Prompt 003 adds a seamless outdoor region. Keep the original arrival and training routes. Use scripts/region, resources/region, tests/explore.gd, tests/walk.gd and tests/loops.gd for regional changes. Preserve stable discovery keys and the shallow crossing restriction. Keep the lore notes private. Keep dungeon templates in resources/dungeon, visit state in scripts/dungeon and the shared atlas in scripts/map. Regenerate chart assets after outdoor geometry changes. Keep unvisited secrets off both maps. Run tests/roots.gd alongside the earlier checks to exercise the Prompt 004 archive.
- Prompt 005B opens the chamber beyond Neat Rows and makes validated seeded runs the live Rotten Roots route. Keep curio stacks, rewards and combat state scoped to the run. Keep the Gardener's introduction and sprout world flags in region memory. Regenerate illustrations and audio with `python art_source/illustrate.py --005b`. Run tests/seeds.gd, tests/curios.gd and tests/runs.gd.
- Prompt 006A adds permanent-game progression semantics. State lives in `main.progression` and is injected as `prefs.progression`. Keep permanent progression, overworld memory and the dungeon checkpoint separate within each slot. Use the current save schema and preserve unknown stable IDs.

## Permanent animation standard

- Give menus, maps, dialogue, tooltips, notifications, drafts, pause and results intentional entrance and exit motion. Use the shared timing and easing in `scripts/transitions/motion.gd`. Keep most UI motion between 150 and 500 ms. Use longer motion for major transitions and respect reduced-motion settings where applicable.
- Run UI motion while gameplay is paused. Hold gameplay input through modal dismissal and screen wipes. Guard against repeat inputs and overlapping transitions. Preserve seamless outdoor movement, smooth camera follow, grounded Puddle movement and legibility at 640 × 360.

## Permanent progression and save contract

- Use `resources/characters/order.gd` for kit tuning, `resources/progression/odd.gd` for the roster and progression catalog, and `resources/progression/mastery.gd` for event-based Mastery Points. Keep character, move, ability, challenge, milestone and accomplishment IDs stable. A playable guest needs a functional profile and an unlock. Store character Mastery separately from save-wide Accomplishments. See [characters](docs/CHARACTERS.md) and [progression](docs/PROGRESSION.md).
- Model `scripts/progression/state.gd`. Store `scraps` (nonnegative int), `stars`, `facts`, `claims`, `completed` (string-key sets with true values), `counters` (challenge ID to bounded int), `mp` (hero ID to int), `globals` and `abilities` (IDs to levels, missing means zero), `selected` (hero ID to preset index 0–2), `loadouts` (hero ID to three dictionaries of three `active` and three `passive` string IDs each, empty string means empty), and `run_serial` (monotone int). Derive ranks from MP using `POINTS = [0,100,250,450,700,1000]`. Migrate older thresholds through the save codec. Do not store notices, node references, cooldowns or curio effects with permanent progression.
- Claim keys are `milestone/<id>`, `run/<progression_id>`, and `woods/<authored hostile ID>`. The run claim is terminal for any outcome. Track the run serial, claim ledger, payout and removal of the checkpoint in one slot transaction. Victory retains the full bank and defeat or abandonment uses the retention configured in resources/dungeon/difficulty.gd. Tier and accomplishment claim keys are `tier/<id>` and `accomplishment/<id>`. Tier, hero, ability, room and accomplishment IDs stay stable across saves.


- Capture run state at room entry. Commit staged dungeon mastery and discovery rewards when crossing into the next room or winning. Keep curio stacks, cooldowns, ultimate charge, RNG, eligible persistent summons as data and the unbanked purse in the run snapshot. Keep live nodes, projectiles and transient effects out of checkpoints. Run tests/progression.gd, tests/keeps.gd and tests/order.gd for progression, slots, suspension and character kits. Regenerate original 007A character layers via `python art_source/illustrate.py --007a`. Wait for manual gameplay approval before Prompt 007B.

## Permanent character animation standard · Prompt 007B
- Characters must feel individually alive, not reskins. Give each its own idle, movement, sprint, dodge, attack, ability, ultimate, damage and recovery animation. Important actions show anticipation, execution, impact and recovery. Never differentiate actions only by colour or damage.
- Animate from the body's own physicality (Toaster launches toast from the appliance, Brick rearranges its stones, Turtle retracts and spins the shell, Zombie lurches). Preserve approved animations and silhouettes.
- Effects and world art use uneven drawn contours (`scripts/art/organic.gd`, drawn soil in `scripts/combat/earth.gd`), never bare circles, ellipses, rectangles or triangles. Keep collision geometry unchanged.
- 007B art is generated by `art_source/007b.py` (no dependencies). Run tests/kits007b.gd and tests/mastery007b.gd for the newer guests, Mole and mastery pacing; see docs/HANDOFF.md.

