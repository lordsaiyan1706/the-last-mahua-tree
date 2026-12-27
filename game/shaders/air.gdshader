shader_type canvas_item;
// What lies behind everything: pale sky low down and at the sun, darker overhead, with slow banks of cloud in it.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float d = length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0));
	float n = texture(cloud, SCREEN_UV * vec2(0.55, 1.3) + vec2(TIME * 0.0016, 0.0)).r * 0.65 + texture(cloud, SCREEN_UV * vec2(1.7, 3.1) - vec2(TIME * 0.0026, 0.0)).r * 0.35;
	vec3 c = mix(haze_away.rgb, haze_near_sun.rgb, exp(-d * 1.75) * 0.95);
	c *= 0.80 + 0.28 * smoothstep(0.0, 0.75, SCREEN_UV.y);
	c = mix(c, haze_near_sun.rgb * 0.92, smoothstep(0.42, 0.80, n) * 0.20 * exp(-d * 0.9));
	c += haze_near_sun.rgb * exp(-d * 7.0) * 0.38;
	COLOR = vec4(c, 1.0);
}
