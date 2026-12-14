# Beneath the Roots

Rotten Roots is playable in Godot 4.8. This supersedes the sealed outdoor entrance in the Prompt 003 archive. Go north from Crooked Crossroads, past the Stump, and press E at the [root arch](../tests/roots/mouth0.png). [The roots part](../tests/roots/descend0.png) before the ink wipe. Both guests can reach the sealed chamber.

## Navigation

The upper right sketch follows [Nobody in the clearing](../tests/roots/woods0.png), [Puddle](../tests/roots/woods1.png) and [both guests in Nowhere](../tests/roots/town1.png). A small triangle follows movement or idle facing. Indoors it shows fixtures and the exit. The training grove keeps its existing reset display. Dialogue, nearby overlapping prompts and dungeon fighters in the map corner hide the small sketch.

Press M to pause the scene and open the [region](../tests/roots/region0.png) or [dungeon](../tests/roots/dungeon0.png). Move with WASD, arrows or left drag. Zoom with the wheel, minus or equals. C centers the player. M or Escape closes. [Settings](../tests/roots/settings.png) controls visibility, three sizes, 70–100% opacity and reduced motion. Motion FX off also suppresses map transitions.

## Developer diagram

North is up. Each line is a two-way connection. Dots indicate a hidden link. The double line opens after the bells.

```
 The Mill -------- Neat Rows
    ||
 Brass Choir ----- Spore Beds ----- Biscuit Tin
    |                  |
 Grub Nursery ---- Night Light
    |                  :
 The Landing       Pickled Pea
    |
 Forest
```

| ID and room | Purpose and checks |
| --- | --- |
| hall · [The Landing](../tests/roots/hall0.png) | Location title and south [exit confirmation](../tests/roots/leave0.png). Enter leaves, Escape stays. |
| nest · [Grub Nursery](../tests/roots/nest0.png) | Three Grubs. [Open the first fork](../tests/roots/nest-clear0.png). |
| lamp · [Night Light](../tests/roots/lamp0.png) | Repeatable healing and a [conversation](../tests/roots/rest0.png). |
| spores · [Spore Beds](../tests/roots/spores0.png) | Two Sporelings and a Grub. [Clear](../tests/roots/spores-clear0.png) to finish the loop or reach the tin. |
| tin · [Biscuit Tin](../tests/roots/tin0.png) | Optional [marked reward](../tests/roots/reward-map0.png). E opens it for [full health](../tests/roots/biscuits0.png) once per visit. |
| chimes · [Brass Choir](../tests/roots/chimes0.png) | Follow the engraving from small to large. Ring left, right, middle with E. A mistake resets the sequence. [Solved](../tests/roots/solved0.png). |
| mill · [The Mill](../tests/roots/mill0.png) | Stump with melee and ranged support. [Cleared](../tests/roots/mill-clear0.png). |
| gate · [Neat Rows](../tests/roots/gate0.png) | Inspect the rake. The next passage stays sealed. |
| lost · [Pickled Pea](../tests/roots/lost0.png) | Approach the split in Night Light's south wall and press E. Inspect the jar. |

## How the atlas works

scripts/map/atlas.gd supplies controls, legend, current place and stable keys. Its clipped child sheet.gd transforms positions relative to the player and draws either a chart, an interior plan or visit edges. It uses the existing Bramble lettering. No second world camera runs.

art_source/roots.py reads the route lists in region.py and the generated forest tree coordinates. It draws a 684 × 520 chart at six world pixels per texel from origin (−900, −2400), samples the clearing paths and writes resources/region/roads.gd. The clearing curves, pond and interior bounds are authored approximations. If those shapes change, update the matching sketch too. Regenerate region.py first when moving outdoor paths or trees, then run roots.py and reimport. For a new building extend Places.DESTINATIONS and TITLES, add its pin artwork and register it in atlas.gd. Add a keyed condition to survey_sites for special objects. A new region needs its own chart origin, scale, pin provider and survey data.

[Initial fog](../tests/roots/fog0.png) is a dark RGBA mask in region/memory.gd. After ten pixels of travel, survey reduces opacity in a scalloped brush around the player and uploads the mask. A bright local patch separates nearby ground from older muted ink. Opening and panning do not move the brush. The bramble cut, lookout, nook and shallow crossing use separate conditional strokes. Buildings use live site positions and a 220-pixel survey radius. Indoor objects appear only in that interior. Stable discovery keys, building flags and the mask bytes could be serialized later. Nothing writes a save.

## Room authoring

1. Add a stable key in resources/dungeon/roots.gd. Give it a title, type and unique grid cell. Templates merge default dimensions, walkable rectangle, cardinal ports, art key, difficulty, encounter and prop arrays. Override these per room as needed. Produce a matching ground illustration in assets/roots. Keep encounters clear of walls, spawn lanes and interaction objects.
2. Add each pair once in LINKS. visit.gd checks opposite ports and duplicate directions and creates both edges. The south port of hall is reserved for outside. A hidden edge needs a discovery interaction and a matching known predicate. The choir gate reads the puzzle state. Future layouts can pass their own templates and pairs to the visit constructor. New objectives, merchants, strange encounters and bosses still need behavior.
3. room.gd reuses woods.tscn, combat_field, player, enemy, camera, dialogue and wipe. It instantiates only the active room. A fresh E press within reach changes rooms. Entry is 49 pixels inward from the opposite port. HP, immunity, cooldowns and speed boost carry over. A swing in progress ends at the wipe. Combat barriers lift when the last enemy finishes its death animation.
4. Each visit stores discovered links, entered states, active or cleared fights, bell sequence, solved gate, available or collected reward and secret discovery. A missing state means unentered. The atlas shows stubs for visible adjacent paths and room bodies only on entry. Extend collect for new reward kinds. Exiting by the Landing preserves current health and discards the visit. Defeat drops the visit and returns the guest outside with full health. Returning to the title also discards the visit. Overworld memory survives all three.

## Art and sound

The original low-resolution drawings include crooked timber, roots, glowing caps, puddles, cracked stones, broken pots, buried cups and jars, nursery shells, wheels, oversized tools, bells, a lamp and a biscuit tin. The entrance lifts, barriers entwine, hanging vines sway, eyes flicker, motes drift and drops hit the pool. The tin shakes before its lid lifts and sparks scatter. Motion FX reduces ambient movement and particles. Some floor details are painted scenery with no separate collision.

Run art_source/roots.py with Python and Pillow and art_source/soil.py with standard Python from the project root. The latter synthesizes creaks, soil, drops, distant tones, a combat pulse, scraping, door movement and separate note, discovery, completion and reward cues. Dungeon sound layers fade across room changes. Speech uses the existing voice system. The 52 PNG and WAV assets in assets/roots total about 1.7 MB before import.

## Verification and limits

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
foreach ($suite in 'play','battle','route','walk','explore','loops','roots','navigation') {
    & $engine --headless --fixed-fps 60 --script "tests/$suite.gd"
}
& $engine --fixed-fps 60 --script tests/roots.gd
```

All eight headless suites passed. The navigation check drives a mouse drag and wheel zoom, compares fog bytes before and after panning, walks to the outdoor entrance and crosses The Landing on foot to start the nursery encounter. The graphical roots run also passed, including F11 and the 640 × 360 viewport. [All 30 captures](../tests/roots/) use the logical resolution. The tests exercise selection, the inn marker change, basic tracking, unknown and surveyed fog samples, the cut, map settings, keyboard zoom and pan, recenter, pause, both battle kits, all nine rooms, the hidden link, wrong and correct bell orders, a second tin attempt, confirmation and cancellation, fresh enemies and defeat. The roots suite positions guests at route samples, doors and attack distances, then uses input and actual damage. It injects lethal damage for defeat. It does not establish unaided difficulty or navigation time. The outdoor walk and loops suites drive movement continuously.

The final headless forest loop sampled 2,638 process intervals with 1.13 ms median and 4.132 ms p95. These are fixed-step simulation timings, not GPU frame rates. The outdoor exploration check counted 5,079 nodes. Map textures are small and only the current dungeon scene processes. Loading spikes, long visits and lower-end GPUs remain unprofiled.

Review the synthesized mix by ear, close label spacing at unusual zoom levels, room repetition and dodge pressure with human players. Physical controllers and exported builds did not receive dedicated tests. No random layout algorithm, upgrade draft, boss, fast travel or permanent progression was added.
