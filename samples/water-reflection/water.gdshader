// Ludo.ai sample: a 2D water reflection in one small shader.
// Put it on a rect that covers the water and draw that rect LAST, so the screen behind it already holds the level.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest; // what is drawn so far (the level above the water)
uniform sampler2D water_tex : repeat_enable;     // the plain water picture
uniform vec2 water_tiles = vec2(2.0, 2.0);       // how often the water picture repeats across the rect
uniform float waterline = 0.5;                   // screen height (0 top, 1 bottom) of the line we mirror about
uniform float flip : hint_range(0.0, 1.0) = 1.0;   // step 1: mirror what stands above the line (0 off, 1 full)
uniform float tint : hint_range(0.0, 1.0) = 1.0;   // step 2: colour it like the water and fade it with depth
uniform float ripple : hint_range(0.0, 1.0) = 1.0; // step 3: sway the mirrored rows sideways
uniform vec4 water_color : source_color = vec4(0.62, 0.72, 1.0, 1.0);
uniform float strength = 0.85;      // how much reflection shows right under the line
uniform float fade_depth = 0.45;    // screen heights below the line where it has faded away
uniform float ripple_px = 8.0;     // sway width in screen pixels
uniform float snap_px = 1.0;       // pixel art: work in whole art pixels (4 when the art is drawn at 4x)
uniform float drift = 3.0;         // the plain water slides sideways, in whole texels a second

void fragment() {
	vec2 px = SCREEN_UV / SCREEN_PIXEL_SIZE;                       // this pixel, in screen pixels
	px = (floor(px / snap_px) + 0.5) * snap_px;                     // pixel art: one sample per art pixel
	float depth = px.y * SCREEN_PIXEL_SIZE.y - waterline;           // 0 at the line, grows downwards
	float sway = sin(depth * 140.0 - TIME * 2.5) * ripple_px * ripple * (0.4 + 2.0 * depth);
	sway = floor(sway / snap_px + 0.5) * snap_px;                   // whole art pixels only
	vec2 src = vec2(px.x + sway, 0.0) * SCREEN_PIXEL_SIZE;
	src.y = waterline - depth / max(flip, 0.001);                   // the mirrored point above the line
	vec4 mirrored = texture(screen_tex, src);
	vec3 water = texture(water_tex, UV * water_tiles + vec2(floor(TIME * drift) / float(textureSize(water_tex, 0).x), 0.0)).rgb;
	float a = flip * step(0.0, src.y) * mix(1.0, strength * clamp(1.0 - depth / fade_depth, 0.0, 1.0), tint);
	vec3 refl = mix(mirrored.rgb, mirrored.rgb * water_color.rgb, tint);
	COLOR = vec4(mix(water, refl, a), 1.0);
}
