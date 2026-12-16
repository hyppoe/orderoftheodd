# Order of the Odd — permanent project instructions
Read docs/ART_DIRECTION.md, docs/PROMPT_001_SCOPE.md, docs/GAME_VISION.md, docs/PROMPT_002_REPORT.md, docs/PROMPT_003_REPORT.md, docs/PROMPT_004_REPORT.md and docs/PROMPT_005A_REPORT.md before any implementation. These are creative authority; later explicit user decisions supersede them.

## Permanent world blueprint · Prompt 009A
Before world, dungeon, city, progression or story work, read the relevant blueprint: docs/WORLD_BLUEPRINT.md, docs/NOWHERE_BLUEPRINT.md, docs/DUNGEON_BLUEPRINT.md, docs/PROGRESSION_BLUEPRINT.md, docs/DEVELOPMENT_ROADMAP.md, and for story only docs/NARRATIVE_BIBLE.md and docs/LORE_BIBLE.md. They separate canon, targets, implemented work and future content; do not build future content unasked. Spoilers and puzzle solutions never enter player-facing content or exported builds.
- Stars: add reward IDs in `resources/progression/stars.gd` only when their content ships; grant with `award_star`; count with `star_count()`.
- World: regions, dungeons and buildings are defined in `resources/world/`; their IDs are permanent. New regions follow the content contract in the world blueprint. The prototype overworld is preserved as The Forgotten Beginning; do not rebuild on top of it.
- Settings live in `scripts/menus/settings.gd` and the pause panel in `scripts/menus/pause.gd`; extend those.
- Run tests/009a/world.gd, pause.gd and sheets.gd after touching these.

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


## Permanent rendering, animation and interface standard · Prompt 007E
- Art is clean, high-resolution, hand-drawn cartoon illustration by default. Never ship native-pixel art. New art is authored as vectors (the `art_source/vector/PIL` stand-in turns generator drawing calls into SVG) and imported as DPITexture/mipmapped SVG; regenerate from source rather than upscaling bitmaps. Default texture filter is linear-mipmap.
- Pixelation is an optional, reversible **post-process** (Graphics setting: Off default / Subtle / Classic, `shaders/pixelate.gdshader`, persisted in `user://settings.cfg`). Never bake it into assets. Menus stay sharp.
- Movement uses eight-frame idle/walk/sprint cycles per character (`order_<id>_move.svg`, 8 columns × 3 rows; generators emit them through `Phase`/`tw()` tweened frames). Walk/sprint playback advances by distance travelled (`Actor.STRIDE`), not by time, so feet do not slide. Pigeon and Moth visibly fly in every state.
- Character attacks, dodges and ultimates use dedicated drawn frames (at least anticipation, two execution/impact poses and recovery). Effects are drawn art with their own frames: swings gather, strike and break up, and each fighter leaves a recognisable mark (`art_source/brush.py`, `effects.py`). Route new circles, stains and strokes through `scripts/art/organic.gd` (`dot`, `pool`, `ring`, `brush`), never `draw_circle`/`draw_polyline`/flat polygons; no translucent hitbox shapes.
- Interfaces: every ability has its own illustrated icon (`art_source/icons.py` → `assets/illustrated/icons/`); the Abilities screen is the build panel (`scripts/progression/build_panel.gd`). All player-facing text uses the hand-lettered face: `Ink.write` for headings, `Ink.body` for copy (009A removed the second font). Preserve the 007D tree layout and interaction.
- Before marking visuals complete, inspect rendered captures; keep `docs/PROMPT_007E_REPORT.md` honest about anything not yet covered.

### Art direction for every new drawing (Vampy's Big Day is the quality benchmark; copy nothing from it)
The game must look like a professionally illustrated cartoon world, not a set of vector primitives. This applies to environments, characters, effects, objects, decorations and interface art.
- **Author each silhouette.** Place contour points by hand (`art_source/world.py`: `spline`, `scallop`, `crown`, `Art.shape`). No bare circles, ovals, semicircles, rectangles or mirrored curves. Two sides of a thing never match.
- **Never fake it with randomness.** Noise, jitter or wobbly lines are not hand drawing; asymmetry comes from deliberate shape choices (a leaning post, one fatter lobe, a chipped end). Seeded variation may only choose *between* drawn shapes or nudge placement.
- **Line:** thinner and weighted, heavier on the lower right with a slow swell, tapering on detail strokes (`inkline.py` `outline`/`taper`; it re-inks older generator output). No thick uniform outlines.
- **Form:** one light from upper left; a flat lit face over a shaded tone, plus a few purposeful interior marks (grain, leaf ticks, creases). Keep the muted earthy palette.
- **Proportion:** objects are scaled to the characters that use them; intentionally oversized things must read as intentional.
- **Ground and shadow:** roads swell and narrow with grass over their edges, detail gathers in clusters rather than grids, cast shadows are drawn contours (`ground.py`), never skewed polygons.
- Redraws keep canvas size, anchor and footprint so collision and placement do not move. Preserve approved character designs.
- Build with `python art_source/build.py` (order matters: `vectorize` overwrites what `world`, `sites`, `rooms`, `ground` and `inkline` produce), then Godot `--import`, `python art_source/import_settings.py`, `--import` again. Inspect a render before calling art finished.

## Permanent character switching standard · Prompt 008
- One roster, one progression state. Switching goes through `main.switch_guest` and `Fighter.take_form`; never build a second character manager. The wheel is `scripts/menus/wheel.gd`, arrivals are `scripts/characters/transform.gd`.
- A switch must never heal, refresh a cooldown, move charge or resources between guests, duplicate a summon or reward, or place a shape where it cannot stand. Health carries as a share of maximum. New per-guest resources are stored per guest.
- Free in peace; a cooldown applies only while fighting. Refused mid-action, stunned or burrowed, and inside a dungeon run, which stays bound to its guest unless the user decides otherwise.
- A new guest needs a portrait on the wheel, its own arrival effect, and entries in `resources/environment/traits.gd`.

## Permanent environmental interaction standard · Prompt 008
- Puzzles are built from `scripts/environment/` (`mechanism`, `passage`, `movable`, `terrain`, `spitter`, one `circuit` per arena), configured in the editor. Do not write a script per puzzle; extend a component when a new kind is needed.
- A capability is an extension of the guest's existing kit. Abilities carry tags; the body-only tags in `Traits.EXCLUSIVE` must never come from an ability.
- Never open a way through world boundaries or plain collision. Every required route must stay possible: pockets reached by a body-only route have a way out anyone can use, movables stay on tracks, timed barriers wait while occupied, and reset recovers a stranded guest.
- Permanent state lives in region memory flags `env.<area>.<id>`, rewards in the claim ledger `env/<area>/<id>`. IDs stay stable across saves. Testing areas run in the developer sandbox and never write a slot.
- Feedback is drawn, not written: a recognisable mark on the object, motion when it answers, a small refusal shake when it does not. No floating solutions or tutorial text.
- Run `tests/008/test.gd` after touching any of this.
