shader_type canvas_item;
// Low drifting mist, lit by the sun.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform sampler2D light_map : filter_linear, repeat_disable;
global uniform float light_on;
uniform float strength = 0.5;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float n = texture(cloud, world * vec2(0.00055, 0.0013) + vec2(TIME * 0.006, 0.0)).r * 0.6 + texture(cloud, world * vec2(0.0013, 0.0027) - vec2(TIME * 0.009, 0.0)).r * 0.4;
	float band = smoothstep(0.0, 0.45, UV.y) * (1.0 - smoothstep(0.62, 1.0, UV.y));
	float side = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	float g = exp(-length(SCREEN_UV - sun_on_screen) * 2.8);
	vec3 lit = texture(light_map, SCREEN_UV).rgb * light_on;             // mist is where light can be seen
	COLOR = vec4(mix(haze_away.rgb, haze_near_sun.rgb, 0.05 + 0.50 * g) + lit * 0.55, band * side * smoothstep(0.30, 0.78, n) * strength);
}
