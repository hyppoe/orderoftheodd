# 005A · Artistic review

[Open the comparison viewer](005A_REVIEW.html) locally. Choose a scene and drag the divider. The [outdoor reference](../references/vampy/gameplay_005a.png) and [dialogue reference](../references/vampy/dialogue_reference.webp) are study material only. The single new attachment was copied unchanged and verified by SHA-256. The library baseline comes from the running project.

| Scene | Original render | New render |
| --- | --- | --- |
| The clearing | [Before](../tests/005a/before/forest.png) | [After](../tests/005a/after/forest.png) |
| Northern trail | [Before](../tests/005a/before/props.png) | [After](../tests/005a/after/props.png) |
| Title | [Before](../tests/005a/before/title.png) | [After](../tests/005a/after/title.png) |
| Character selection | [Before](../tests/005a/before/pair.png) | [After](../tests/005a/after/pair.png) |
| The Puddle | [Before](../tests/005a/before/puddle.png) | [After](../tests/005a/after/puddle.png) |
| Book dialogue | [Before](../tests/005a/before/dialogue.png) | [After](../tests/005a/after/dialogue.png) |
| Nowhere | [Before](../tests/005a/before/village.png) | [After](../tests/005a/after/village.png) |
| Library | [Before](../tests/005a/before/library.png) | [After](../tests/005a/after/library.png) |
| Grub Nursery | [Before](../tests/005a/before/roots.png) | [After](../tests/005a/after/roots.png) |

## Visual findings

The clearing came first. The reference leaves open space for the character, with ochre ground, sparse vegetation, restrained shading and long shadows falling left. The redraw simplifies crowns, grass, rocks, mushrooms, logs and trails. Trees remain more densely grouped than the reference because the layout and collision footprints are unchanged. Nowhere uses bowed roofs and doors. The library has staggered planks, leaning books, uneven shelves and a skewed window. All nine dungeon floors have fewer scattered marks.

The title separates sky, hills, bough, swaying key, live characters, leaves, foreground, individual logo letters and three menu controls in scenes/menus/menu.tscn and scripts/menus. The character sheets preserve the frame grid, directional movement and combat transforms. Puddle's sustained sprint uses the original animated water contour. The new pen alphabet keeps existing text advances. Dialogue retains its raised speaker label, cream border and chevron. Its lettering is wider than the reference. The [settings](../tests/005a/after/settings.png), hearts, cooldown marks and [atlas](../tests/005a/after/map.png) share the new ink treatment.

## Rendering and tests

Godot 4.8 GL Compatibility now draws canvas items at the fitted display resolution. The logical view remains 640 × 360. Previously the entire scene was rasterized at that size. Sprites and type use denser original drawings with nearest sampling. The soft edge light uses linear sampling. Camera transforms are unsnapped. No pixelation or distortion shader was added.

| Fitted image | Nearest | Linear |
| --- | --- | --- |
| 960 × 540 | [Capture](../tests/005a/after/nearest960.png) | [Capture](../tests/005a/after/linear960.png) |
| 1280 × 720 | [Capture](../tests/005a/after/nearest1280.png) | [Capture](../tests/005a/after/linear1280.png) |

At 960, thin edges vary more in thickness. At 1280, nearest keeps the fine steps of the pen lines legible. The default window is 1280 × 720. A 1130 × 790 window measured about 1.766 × 1.764 logical scale. [Fullscreen](../tests/005a/after/fullscreen.png) produced 1920 × 1080 on the 1920 × 1200 display with 60 pixels above and below. The fullscreen test reads the rendered image directly because the viewport texture size accessor reported a second scale factor.

All eight headless suites passed. The standalone fullscreen check and the complete graphical Rotten Roots run passed after correcting the measurement. Both characters cleared the three combat rooms. The graphical dungeon run refreshed tests/roots. The 005A before captures remain unchanged. The graphical art run exercised Play, Settings, selection, animated key, resize, F11, an 80-tick camera follow check, dialogue, map, library entry, a dungeon encounter and Quit. The captures position the player at repeatable landmarks. The comparison viewer's paths and slider logic were checked with Node. Its layout has not been browser-tested.

To regenerate original art, run art_source/roots.py and then art_source/illustrate.py from the project root with Python and Pillow. Keep the archived baseline intact. Refresh the current review as follows.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
& $engine --fixed-fps 60 --script tests/art.gd -- after
& $engine --fixed-fps 60 --script tests/fit.gd
foreach ($suite in 'play','battle','route','walk','explore','loops','roots','navigation') {
    & $engine --headless --fixed-fps 60 --script "tests/$suite.gd"
}
```

## Approval checkpoint

This pass prioritizes the representative scenes. Earlier enemy and resident sprites, some secondary props, map symbols and training art retain coarser edges or straighter geometry. Review the repeated canopy shapes, title proportions, small glyphs and dialogue weight before extending the redraw. Physical controllers, exports, low-end GPUs and long play sessions were not tested. Prompt 005B awaits manual approval. No procedural generation, upgrades or Gardener encounter was introduced.
