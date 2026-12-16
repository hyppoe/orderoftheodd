# Order of the Odd · art direction

## Current standard · Prompt 009A
Follow the approved direction: **Vampy's Big Day!** primarily, **Cult of the Lamb** and **Nobody Saves the World** secondarily. Crisp hand-drawn art, thin varied outlines, organic silhouettes, muted colours, restrained shading, directional shadows, smooth animation. No generic geometric placeholders, excessive outlines, artificial distortion or native pixelation. Pixelation remains an optional setting, **Off** by default. Audio stays muted.

**Typography:** one face everywhere, the original hand-lettered glyphs (`Ink.write` for headings, `Ink.body` for copy). Readability comes from size, spacing, line breaks and hierarchy. No system or engine font in player-facing text.

**Character sheets:** no pose may cross its frame. Sheets that need room are padded evenly (`art_source/pad.py`); check with `tests/009a/sheets.gd`. Deliberately separated parts (thrown hands, loose stones, blown-off hats) stay separate, inside their own frame.

Where the sections below conflict with this or with the 007E rules in `AGENTS.md` (for example nearest filtering or visible pixel edges), the newer rule wins.

## Permanent art hierarchy · Prompt 005A

1. **Vampy's Big Day!** is the primary authority. Study references/vampy/gameplay_005a.png first. It supersedes earlier conflicting art rules. Use references/vampy/dialogue_reference.webp for the bubble and lettering. Draw an expressive cartoon world with naturally uneven contours, simple shapes, muted earth colors, broad flat fills, minimal shading, long directional shadows and soft ambient lighting. Pixel edges should be barely noticeable during normal play. Apply this to characters, title and UI.
2. **Cult of the Lamb** guides combat feel, environmental composition, dungeon presentation and village atmosphere.
3. **Nobody Saves the World** guides dungeon architecture, character abilities, progression and exploration.

Draw the irregularities into the silhouettes and brushwork, including manufactured objects and buildings. Avoid ruler-straight construction, symmetric repeats, heavy pixelation, dithering, texture noise and distortion shaders. Keep collisions clean. Create original artwork and keep references out of production and exports.

[Outdoor benchmark](../references/vampy/gameplay_005a.png) · [Dialogue benchmark](../references/vampy/dialogue_reference.webp) · [005A review](PROMPT_005A_REPORT.md)

The outdoor image has a quiet central patch around a very readable character. Small irregular stones and grass marks separate open areas. The shadows run toward the lower left across several objects' widths. Use broad values for legibility. Keep wood, cloth, rock and foliage distinct through contour and color. For architecture, vary plank lengths and widths, bow shelves, lean books, skew panes and offset frames. Preserve the intended paths, footholds, doors and interaction points. Check character silhouettes against the environment in motion.

## Observed screenshot: references/vampy/dialogue_reference.webp
The supplied image shows a small vampire beside an open book. The terrain is patchy muted ochre, brown and olive, with slate gray rock and pale blue water. Shapes have visibly stepped, irregular edges; character outlines are thick and dark. The book dialogue is a compact dark gray-brown panel with clipped corners, thick cream inner border and dark outer edging. A cream outlined speaker/object label sits above the panel at left. Chunky irregular cream lettering is centered inside, with dark edging/shadow. A small outlined square containing a downward chevron overlaps the lower-right corner. Do not replace this with a modern speech balloon, rounded card, portrait panel or generic RPG HUD. Portraits are not required by this reference. Use original artwork and lettering with comparable visual characteristics.

## Rendering

Godot draws the 640 × 360 logical composition at the fitted window resolution with canvas_items. Keep nearest sampling for ink, linear interpolation for the soft light layer and unsnapped camera transforms. Start review at 1280 × 720 and repeat at fullscreen. At small window sizes, check letter counters, thin strokes and tension between adjacent character poses.

## Typography and dialogue
Custom original chunky irregular glyphs; cream fill, dark edge, consistent spacing and readable line breaks. Support punctuation, digits and required UI characters. Match reference proportions, clipped panel corners, label placement and advance indicator. Anchor bubbles near objects when appropriate, keep them on screen, avoid covering essential action. Subtle reveal and entrance/exit animation; procedural gibberish synchronized with reveal. Provide skip/reveal and reduced-motion options as systems mature. Do not add portraits or speech tails by default without approval.

## Title and transitions

Retain asymmetric negative space, original lettering, separate landscape, characters, foreground, small animated details and independently selectable controls. Preserve the illustrated wipe. Keep type out of background images.

## Acceptance
Inspect title, selection, environment and dialogue at native and scaled resolutions. Compare against supplied reference for outline weight, pixel density, lettering, palette and panel silhouette. No visible default UI or unrelated asset packs. Art quality requires human approval; technical completion alone is insufficient.
