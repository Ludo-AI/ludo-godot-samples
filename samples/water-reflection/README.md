# Water Reflection (Ludo.ai sample, Godot 4)

A lighthouse keeper walks a pier at dusk, and the lake mirrors the whole level: one small `canvas_item` shader
(`water.gdshader`) on the rect that covers the water. Two art styles of the same scene: pixel art and Flat Design.

## Run it
Open the folder in Godot 4.7 (4.3 or newer should work) and press Play.
- Left / Right: walk (the keeper idles when you stop)
- 1: flip on/off, 2: tint and fade on/off, 3: ripple on/off
- S: switch between the pixel art and the Flat Design art

## How the reflection works
The water rect is drawn last, so when its shader runs the screen behind it already holds the sky, the pier, the lamp and
the keeper. For every water pixel the shader:
1. **Flips**: measures how far below the waterline it is (`depth`) and reads the screen the same distance ABOVE the line
   (`src.y = waterline - depth`). That is the mirror image.
2. **Tints and fades**: multiplies the mirrored colour by `water_color` (a blue) and mixes it into the plain water picture,
   strongest under the line (`strength`) and gone by `fade_depth`.
3. **Ripples**: shifts each mirrored row sideways by a small sine wave that moves with time and grows with depth.

Pixel art stays on its grid: with `snap_px = 4` (the art is drawn at a whole 4x) the shader works in whole art pixels, and
the ripple moves whole art pixels only. The plain water slides by whole texels (`drift`).
Uniforms to play with: `water_color`, `strength`, `fade_depth`, `ripple_px`, `drift`.

Notes: `hint_screen_texture` reads what was drawn before this node in the same canvas layer, so keep the water node last
(or on a higher `z_index`). The scene renders at 1080x1920 (portrait) and shows in a 540x960 window.

## Files
- `main.gd` builds the scene in code for either style and plays the steps; `main.tscn` just holds it.
- `water.gdshader` the reflection (about 30 lines).
- `art/pixel/`, `art/flat/` the pictures, made with Ludo.ai (prompts below), except the pixel `pier.png`, drawn by hand.

## How the art was made (Ludo.ai)
All with the `ludo` CLI, except the pixel pier (drawn by hand). The pixel art was scaled back to one art pixel per pixel (`ludo toolbox image scale --by 1/N`).
| picture | type and style | prompt |
|---|---|---|
| keeper (`walk.png`, `idle.png`) | sprite, "16-Bit Pixel" / "Flat Design", Side-Scroll | "a young lighthouse keeper in a yellow raincoat and a dark blue knit hat, carrying a small glowing oil lantern in one hand, full body, side view facing right, standing" |
| walk | sprite animation, model Ignis Pixel (pixel) / Ignis (flat), 2 s, 16 frames, True Size | "walking" |
| idle | same models | "idle breathing, holding the lantern" |
| `background.png` | side scrolling background, "32-Bit Pixel" / "Flat Design" | "a calm lake at dusk, warm orange and violet sky with a few soft clouds, the far shore along the bottom edge with dark pine tree silhouettes and a small lighthouse, no water in the lower part, side view" |
| `pier.png` (Flat Design) | horizontally tiling sprite | "a wooden pier deck seen from the side, weathered planks on top and thick wooden posts going down below it" |
| `pier.png` (pixel) | drawn by hand at one art pixel per pixel, in the lamp post's browns and the lake's purples: a 144 px seamless tile, deck boards along the pier with a dusk rim light, a bolted fascia, a cap beam, diagonal braces and a post every 36 px (one under the lamp) | |
| `lamp.png` | sprite | "a tall old wooden lamp post with a warm glowing lantern hanging at the top, full height, side view" |
| `water.png` | texture | "calm lake water at dusk, deep blue with faint violet reflections of the sky, gentle small ripples, seamless" |

## License
Code (`*.gd`, `*.gdshader`, `project.godot`, `main.tscn`): MIT. Art: CC BY 4.0, Ludo.ai (https://ludo.ai).
