shader_type canvas_item;
// The far sky and the glow of the sun behind the trees. Fills the screen.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float d = length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0));
	vec3 c = mix(haze_away.rgb, haze_near_sun.rgb, exp(-d * 2.9) * 0.62);
	c += haze_near_sun.rgb * exp(-d * 5.5) * 0.34;
	COLOR = vec4(c, 1.0);
}
