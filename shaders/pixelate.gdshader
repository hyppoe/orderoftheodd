shader_type canvas_item;
// Optional retro look, applied to what has been drawn so far. Menus and maps sit
// on higher layers and stay sharp. `block` is the size of one chunk in screen pixels.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform float block = 2.0;

void fragment() {
	vec2 cell = floor(FRAGCOORD.xy / block) * block + vec2(block * .5);
	COLOR = vec4(texture(screen_tex, cell * SCREEN_PIXEL_SIZE).rgb, 1.0);
}
