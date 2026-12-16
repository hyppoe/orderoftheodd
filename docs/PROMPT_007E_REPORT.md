# Prompt 007E — The Illustrated World

Branch `milestone/007e`, from the 007D restoration commit `4cf5d9f`. Committed locally as the 007E restoration point at the start of Prompt 008; not pushed or merged.
Manual gameplay approval is still outstanding. The known gaps are listed under *Incomplete and limitations*.

## Rendering decisions
- All art is vector (SVG), imported as DPITexture or mipmapped texture, so it stays crisp at any window size.
- The 640 × 360 logical canvas, camera framing, anchors and collision shapes are unchanged.
- **Pixelation** is a screen-space setting (Off by default, Subtle, Classic), stored in `user://settings.cfg`. It never touches assets; menus above it stay sharp.
- Art direction is now a permanent rule in `AGENTS.md` / `CLAUDE.md`: authored organic contours, thin weighted line, one light, no primitive shapes and no random "wobble".

## Artistic refinement (second pass)
| Area | Change |
|---|---|
| Line work | `inkline.py` replaces uniform outlines with a thinner weighted brush line across the generated art |
| Trees, plants, rocks, props, buildings, teapot, spoon | Redrawn by hand (`world.py`) at their old footprints |
| Ground | Roads with living edges, clustered litter and tufts (`ground.py`); drawn cast shadows replace parallelograms |
| Interiors | All five rooms redrawn: bowed boards, a different window in each, shelves, woven rugs, room dressing (`rooms.py`) |
| Expedition keepsakes | 14 code-drawn polygon landmarks replaced by drawn objects with a discovered state (`sites.py`) |
| Signpost, grove mug | Redrawn |
| Menu panels | Bowed, hand-cut outlines; Settings laid out as a two-column panel; pause panel |

## Coverage checklist

### Characters: movement and action frames
| Character | Idle / walk / sprint | Dedicated action frames |
|---|---|---|
| Nobody, Puddle | 8 frames, five views (existing sheets; footfalls now follow distance) | **new** dodge, attack, ability, hurt (Puddle's dodge stays its liquid change) |
| Rat, Clown, Magician | 8 frames | **new** dodge, attack, ability, ultimate, hurt, recover |
| Toaster, Turtle, Zombie, Mole, Pigeon, Moth, Mermaid, Ghost, DJ, Necromancer, Hyppoe | 8 frames; Pigeon and Moth fly in every state | dodge, attack, ability, ultimate, hurt, recover (from 007B–D, reused) |
| Brick | articulated rig (moves every frame) | **new** `act_brick.svg`: dodge, jab, cross, keystone, demolition, stone orbit, tremor line, borrowed power, ultimate, hurt, recover; six frames each, every stone, chip and the core posed separately (`art_source/brick_act.py`) |

Action rows are **four key poses** each (gather, strike, follow-through, settle), not long interpolated sequences.

### Effects
- Swings in three frames with a distinct mark per fighter: plain, brick, turtle (shell plates), zombie, mole, pigeon (feathers), ghost, water. Also bite, wave and splash frames.
- Rings, droplets, ground stains and brush strokes across every combat field now use drawn art (`brush.py`, `organic.gd`).
- Cards, juggling props, balloons, jack-in-the-box, confetti, toast, crumbs, limbs, zaps, dust rings, hands and stars are individual drawings (`effects.py`).
- Gardener: churned-earth warnings, brushed wedge, thorned roots, clod trail, sprout.

### Environment
Woods clearing, grove, village and wild region, pond, all five interiors: covered above.

### Interface
| Screen | State |
|---|---|
| Abilities / loadout | Build panel: slots, library, details, three loadouts, click and drag-and-drop, refusal feedback, mouse and keyboard; 154 ability icons |
| Mastery | Portrait, rank, rank-tick progress bar, next reward, challenge rows with ability icons and tallies |
| Milestones, Accomplishments | Readable body text, drawn progress bars |
| Settings, pause, panels, notices | Restyled panels and layout |
| Unlock tree | Preserved as approved in 007D |
| Dungeon reward / inventory / tier screens | Inherit the new panels and art; **no layout redesign** |

## Performance
Windowed 1920 × 1080, vsync off, RTX 5070 Laptop GPU, Compatibility renderer. `tests/007e/bench.gd`.

| Scene | Average | p95 | p99 | Worst |
|---|---|---|---|---|
| Woods, quiet | 1.85 ms | 2.50 | 2.90 | 3.76 |
| 36 enemies, attacking | 2.25 ms | 3.23 | 3.89 | 34.95 (one frame) |
| Same, Classic pixelation | 2.26 ms | 3.24 | 3.67 | 4.19 |

185 draw calls, about 524 MB video memory. Fullscreen (1920 × 1200) confirmed. Lower-end hardware was not measured.

## Test results
Full batch before the 007E commit: all suites pass (order, progression, keeps, mastery007b, roots, curios, explore, navigation, loops, route, walk, seeds, runs, kits007b/c/d, tree007d, build007e, fit, play, art).

## Visual evidence (`tests/007e/`)
`render-1080-*.png` (scenes), `env-before.png` / `env-after.png` (objects), `sites.png`, `room.png`, `swings.png`,
`sheet_*.png` (action sheets), `kitgrid1.png`, `kitgrid2.png` (combat), `bossgrid.png`, `menugrid.png`, `build/`,
`pixel-*.png`, `fullscreen-crowd.png`.

## Incomplete and limitations
1. **Quality bar is a judgement for you.** The scenery and effects are far less mechanical than before, but they are drawn by code from hand-placed points. They are not the work of an illustrator and may still fall short of Vampy's Big Day in places.
2. Character designs from 007A–D were kept; they received the finer line and new action frames, not repainting.
3. Action animations are four key poses per action (six for Brick). Specials share one "ability" row per character (Mole and Pigeon have an extra move row).
4. Brick moves with its per-stone rig rather than a drawn movement sheet, by design. Its action frames are side-facing (mirrored for left), so a punch aimed up or down is shown side-on.
5. Tier and inventory screens were redesigned at the start of 008; reward selection keeps its three-card layout with new rarity marks.
6. Curios, lamp, jar, box and rake were redrawn at the start of 008 (`art_source/fixtures.py`). Bells and Brick's pieces keep their earlier drawings.
7. Effect art in a few spells and ultimates still layers many small repeated pieces and can look busy.
8. No movement or combat video was recorded in this pass.
9. Audio is unchanged and muted. Feel, readability in long fights and timing still need manual play.

## Manual verification wanted
- Play each guest once: attack, dodge, both specials, ultimate.
- Walk the village, pond and all five interiors.
- Fight the Gardener and confirm the warnings read clearly.
- Abilities screen with mouse and with keyboard; Settings with each pixelation level, windowed and fullscreen.
