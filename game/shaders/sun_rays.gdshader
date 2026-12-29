shader_type canvas_item;
render_mode blend_add;
// Over open land the light comes from the sun itself and fans out over everything. Fills the screen.
global uniform vec4 haze_near_sun : source_color;
global uniform vec2 sun_on_screen;
uniform float strength = 0.17;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 v = (SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0);
	float d = length(v);
	float a = atan(v.y, v.x);
	float beam = 0.5 + 0.28 * sin(a * 9.0 + TIME * 0.05) + 0.22 * sin(a * 23.0 - TIME * 0.08 + 1.7) + 0.14 * sin(a * 41.0 + TIME * 0.06);
	float reach = smoothstep(0.03, 0.22, d) * exp(-d * 1.9);
	COLOR = vec4(haze_near_sun.rgb, (smoothstep(0.42, 0.95, beam) * reach + 0.30 * exp(-d * 3.4)) * strength);
}
