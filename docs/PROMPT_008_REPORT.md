# Prompt 008 — More Than One Way

Branch `milestone/008`, from the 007E restoration commit. **008 is not committed, pushed or merged.**
Status: awaiting manual gameplay approval.

## 007E carried over
- Brick: `act_brick.svg`, eleven action rows of six frames; each stone, chip, flower and the core is posed separately. Timing, damage, collision and abilities are unchanged.
- Curios, lamp, jar, box and rake redrawn (`art_source/fixtures.py`); tier and inventory screens laid out afresh.
- Committed as the local 007E restoration point before `milestone/008` was created.

## Character switching
- **Tab** (controller: Back). Hold, point and release, or tap and choose with mouse, arrows or right stick, then Enter. Esc, Tab or right click closes.
- The wheel shows the current guest (gold ring), available guests, and locked guests (dark silhouette with a padlock).
- Free in peace. A switch made in combat starts a 6 s cooldown that only applies while fighting. The world runs at 30% speed while the wheel is open in combat.
- Combat means: hit or hurt recently, or a live foe within 220 px.
- Health is carried as a share of maximum, so cycling never mends. Cooldowns keep running. Ultimate charge, Toaster heat and souls stay with their owner. Summons and ground effects are dismissed.
- No switching mid-action, while stunned or burrowed, or where the new shape could not stand (mid-gap, in deep water, inside a veil).
- **Dungeon runs stay bound to one guest.** A run's checkpoint, mastery staging and claims belong to that guest, so the wheel refuses inside Rotten Roots. Changing this is a separate decision.
- Each guest has their own arrival effect and motion (`scripts/characters/transform.gd`), about half a second, non-blocking.

## Environmental capabilities
| Guest | Tags | Testing-ground demonstration |
|---|---|---|
| Nobody | handle | Lever opens a gate |
| Puddle | seep, wade | Wades a stream, slips under a door |
| Rat | squeeze | Crack into a pen |
| Clown | decoy | Decoy holds a plate across a ditch |
| Mole | dig | Unearths a cache, digs a tunnel |
| Magician | summon | Rabbit pulls a fenced lever |
| Toaster | power, ignite | Burns a bramble, powers a coil |
| Brick | break, push, weight | Breaks a wall, shoves a block onto a plate |
| Turtle | swim, wade, reflect | Crosses deep water, returns an ember |
| Zombie | limb | Reaches a fenced lever |
| Pigeon | fly | Crosses a gap |
| Moth | light, reveal | Reveals marks that lay a bridge; lights a moonflower |
| Mermaid | sing, swim, wade, dive | Wakes a conch, dives under a fence |
| Ghost | phase, possess | Passes a veil, walks a pot onto a plate |
| DJ | rhythm, shatter | Shatters glass, keeps a three-beat drum |
| Necromancer | commune | Two souls in order open a gate |
| Hyppoe | element | Fire and water basins; lightning and arcane receptors |

Borrowed abilities carry their tags (Demolition breaks walls, Pop Bomb ignites, Guiding Light reveals, and so on; see `resources/environment/traits.gd`). `handle, seep, wade, squeeze, push, weight, swim, fly, phase, dive` can never come from an ability.

## Architecture (`scripts/environment/`)
- `mechanism.gd`: switches, plates, breakables, receptors, electrical, light, rhythm, spectral, buried and summon targets. Inspector fields: `id`, `look`, `accepts`, `requires`, `follows`, `keep` (permanent / session / timed), `seconds`, `reward`, `solid`, `concealed`, `element`, `beats`.
- `passage.gd`: two-ended routes (squeeze, seep, tunnel, dive, drop).
- `movable.gd`: blocks and possessed objects on an authored track.
- `terrain.gd`: fence, shallow, deep, gap and veil, as collision layers that only some bodies pass; can be cleared or revealed by mechanisms.
- `spitter.gd`: reflectable projectile.
- `circuit.gd`: one per arena; matches capabilities, casts, presence, persistence, rewards, reset, diagnostics.

A new puzzle needs nodes in a scene and one `circuit.setup(room, area_id)`; no per-puzzle script.

**Softlock rules:** pockets reached by a body-only route always have a way out anyone can use; blocks move only on tracks; timed barriers wait while someone is in the doorway; reset returns a guest standing in terrain to the start.

## Testing ground
Developer only: press `` ` ``, then `/teleport proving`. All guests are unlocked in the sandbox, which never writes a save slot. Seventeen stations, three sequences (A: Mole, Puddle, Toaster; B: Moth, Hyppoe, Ghost; C: Brick, Magician, Pigeon), a reset post, **R** to reset, `/hitboxes` for mechanism ids and states. The layout is `scenes/world/proving_stations.tscn`, editable in Godot (`tests/008/build_proving.gd` rebuilds it from scratch).

## Persistence
Permanent mechanisms are stored in region memory flags (`env.<area>.<id>`); rewards use the progression claim ledger (`env/<area>/<id>`). No save schema change.

## Verification
Run on the working tree holding these changes, Godot 4.8:

| Check | Result |
|---|---|
| `tests/008/test.gd` (switching, 17 capabilities, sequences, boundaries, persistence) | P008 PASS |
| order, progression, keeps, mastery007b, roots, curios, explore, navigation, loops, route, walk, seeds (160 unique), runs | pass |
| kits007b, kits007c, kits007d, tree007d, build007e, play | pass |
| art check | ART PASS |
| fit | exit 0; it prints no pass line |
| `tests/008/dungeon_screens.gd` (tier and inventory screens) | SCREENS PASS |
| Committed 007E (`f46e840`) alone, in a clean worktree: order, route, walk, runs | pass |

Frame time on this laptop (`tests/008/perf.gd`, windowed, vsync off, 600 frames after arrival): testing ground 2.1–2.4 ms mean, 5.6 ms worst, 525 nodes; training grove 1.1 ms mean, 4.7 ms worst, 49 nodes. Loading the testing ground costs one 120–135 ms frame, behind the screen transition.

Brick's sheet, the redrawn curios and fixtures, the tier and inventory screens, the stations, the wheel and the arrivals were looked at in rendered captures.


Scripted checks (`tests/008/test.gd`) place the guest at each station and drive E, walking, the wheel and casts. They are not a substitute for playing it.
Captures: `tests/008/st-*.png`, `change-*.png`, `wheel*.png`, `tiers.png`, `inventory.png`.

## Known limitations
1. Environmental systems are only demonstrated in the testing ground. The older per-guest expedition keepsakes in the world are unchanged and do not use the new components; Nobody and Puddle have none.
2. Station art is drawn by code from hand-placed points; fences and pens read plainly as test fittings.
3. Ability use is gated off in peaceful places (as before), so borrowed abilities only work on mechanisms where combat is allowed.
4. Switching keeps the facing and position but not an active possession, summons or ground effects.
5. Audio stays muted. No video was recorded. Frame time was measured only standing still on arrival, not during a fight or a full walk-through, and only on this laptop.

## Manual verification wanted
- Wheel by mouse, keyboard and controller, in peace and mid-fight in the training grove.
- Each of the seventeen arrivals: distinct enough, quick enough.
- Walk every station and sequence without the script; try to get stuck.
- Brick in combat: jab, cross, keystone, scatter, specials, Cathedral Fall.
- Tier selection with the mouse; inventory hover.
