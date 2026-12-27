shader_type canvas_item;
// The Mahua's wood. life: colour of the pattern (memory). Air: a little depth, so she reads in front of it.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
uniform float life : hint_range(0.0, 1.0) = 1.0;
uniform float air = 0.10;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	vec3 dry = mix(vec3(0.050, 0.036, 0.026), vec3(0.52, 0.42, 0.28), g);
	c.rgb = mix(dry, c.rgb, life);
	float glow = exp(-length((SCREEN_UV - sun_on_screen) * vec2(1.78, 1.0)) * 1.9);
	c.rgb = mix(c.rgb, mix(haze_away.rgb, haze_near_sun.rgb, glow), air + glow * 0.14);
	COLOR = c;
}
