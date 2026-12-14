> Historical milestone. Prompt 002 supersedes the title, scaling, sprint hop, controls and combat scope. See [current notes](PROMPT_002_REPORT.md).

# Prompt 001 implementation and review

## Runtime

- Godot 4.8 stable, GDScript, GL Compatibility. See README for launch and controls. The starting scene is scenes/main.tscn. scripts/main.gd owns the active screen, roster and session preferences. scripts/transitions/wipe.gd covers the swap with an irregular ink edge and ignores duplicate requests.
- scenes/menus/menu.tscn shares the dusk illustration and live previews between screens. Change WORKING_TITLE in scripts/menus/menu.gd and config/name in project.godot together. For a longer name adjust the two line scales. Both profiles in resources/characters are available immediately for testing. The preview layout will need pagination before expanding to the eventual roster.
- The player scene owns the foot collider, bounded smoothing Camera2D and a separate actor scene. scripts/movement/player.gd applies acceleration, normalized eight-way motion and trails. scripts/characters/actor.gd drives the Sprite2D frame directly so the reversible liquid pose can change direction mid-animation. Tweens handle transitions and panel motion. There is no dependency on an animation editor or plugin.
- scenes/world/woods.tscn uses a 1120 × 720 ground, a Y-sorted group, and a CanvasLayer. A fixed seed places variations around designed paths. Trunks, logs, boundaries and prop bases block motion. Occluding trees fade. Player layer 1 checks layer 2. Area2D on each prop watches layer 1. The closest eligible prop wins, with scene order resolving ties.
- Content in resources/dialogue/woods.gd feeds scenes/ui/bubble.tscn. The bubble wraps at 320 logical pixels and paginates every three lines. It keeps the name above the clipped cream frame and bobs the overlapping chevron at completion. Text motion can be disabled. Voice.gd synthesizes three brief mono 22.05 kHz waveforms in memory. The selected profile shifts pitch. A single channel limits overlap. The sound design is provisional.

## Art production

The original side-by-side concept sheet and dusk background were generated for this project. The title background is a flattened raster sampled to the viewport. The actors, forest, props and lettering have editable drawing sources in art_source. Run the following from the root with Python 3.12 and Pillow 13 installed to regenerate the PNGs and advance widths. These tools are optional for development. Godot runs the checked-in assets alone.

```powershell
python art_source/actors.py
python art_source/letters.py
python art_source/woods.py
```

- Use lossless PNG, nearest filtering, no mipmaps, 640 × 360 viewport and integer scaling. Default window is 1280 × 720. Other aspect ratios may leave bars. World assets use one source pixel per logical pixel. Enlarged menu previews deliberately show the gameplay pixels.
- Actor sheets are eight 64 × 64 cells wide. The foot pivot is (32,56), with a 10 px collision radius on the ground independent of hops. Nobody is roughly 46 px tall, Puddle about 39 standing. Each block has five rows in front, side, rear, front diagonal and rear diagonal order. Mirror for left. Blocks are idle, walk, run, then Puddle compression and leap. Cadence is 4.2, 13 and 19 frames per second. Collapse takes about 0.21 s and reform 0.27 s. A 1.1 s swim cycle includes a 0.42 s leap. Sprint speeds are 174 and 209 px/s respectively. Studies include the eight key poses and separate Nobody poses.
- Trees use 160 × 184 cells, ground clusters 80 × 48 and interactive objects 80 × 80. Art extends a few pixels below its depth origin. Use irregular 2 px ink edges on primary shapes and 1 px for smaller details. Palette anchors include charcoal #281f22, kraft #e5ac66, water #69b7b0, moss #777843, ochre #bf995f and warm paper #fff2d1.
- Bramble is an original stroke-built bitmap atlas with 24 × 24 cells, separate advance widths and a dark edge. It supports ASCII letters, digits and common punctuation. Unsupported characters fall back to a question mark, including curly quotes, accented characters and ASCII # $ @ backslash ^ grave accent braces vertical bar and tilde. Expand letters.py before localization.
- Reference review included the supplied Vampy close-up and contact sheets of all 51 local JPGs. Its border, centered lettering and indicator informed dialogue. Cult of the Lamb informed framing and open movement space. Nobody Saves the World was reserved for later mechanical study. No Vampy title or Mousburg image was available. The linked unlock_tree image was absent. No external reference art is used in gameplay.
- .gdignore excludes references, private documentation, tests, art sources and concepts from Godot import. Use a resource-only export and keep non-resource include filters empty. No standalone distribution was built or audited.

## Validation

From the project directory run these commands. The graphical run refreshes tests/*.png. The four 2x previews use nearest enlargement of Godot's viewport captures, not OS screenshots.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
& $engine --headless --fixed-fps 60 --quit-after 1800 --script tests/play.gd
& $engine --fixed-fps 60 --quit-after 1800 --script tests/play.gd
```

Both final runs printed PASS. The graphical run used the NVIDIA RTX 5070 Laptop GPU. The harness sends key events through the running scene tree, checks repeat input during transition, settings, both selections, diagonal speed, walking, sprint, camera follow, stopping, leap and interrupted reform. It places each player near each prop, walks into the collider, verifies proximity, progressive reveal, audio stream assignment, skip, advance and closing, then returns to title. It also exercises mouse Play and Back via Escape. Fullscreen switching runs only with graphics. These fixed-step runs do not measure real-time FPS.

## Review before Prompt 002

Play both routes by hand. Prioritize the paper bag's follow-through, Puddle's arm separation, vertical swim silhouette and landing, then judge the printed dialogue against the Vampy close-up. The compact strokes and larger title letters can use individual redraws. Consider further variation in tree crowns and grass. Listen to the placeholder gibberish at different text speeds. Audio fidelity, subjective control feel, all mouse targets, Quit, exported builds and performance on other machines remain unverified. No later milestone systems have been started.

