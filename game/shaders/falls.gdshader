shader_type canvas_item;
// Falling water (0.89: with weight). Thick sheets that come down slowly and tear, quick threads over them, now and then more of it; below it boils white.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float life : hint_range(0.0, 1.0) = 1.0;
uniform float power : hint_range(0.0, 1.0) = 1.0;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float fall = UV.y * UV.y * 0.22;                                    // the further it has come, the faster and the longer drawn
	float sheet = texture(cloud, vec2(world.x * 0.0042 + 0.02 * sin(TIME * 0.7), world.y * 0.00042 - fall * 0.3 - TIME * 0.40)).r;
	float a = texture(cloud, vec2(world.x * 0.0095, world.y * 0.00058 - TIME * 0.66)).r;
	float b = texture(cloud, vec2(world.x * 0.024, world.y * 0.0012 - TIME * 1.15)).r;
	float more = texture(cloud, vec2(0.37, world.y * 0.00016 - TIME * 0.17)).r;              // a swell in the river above comes down as a thicker place
	float body = smoothstep(0.30, 0.74, sheet * 0.55 + a * 0.30 + b * 0.15 + (more - 0.5) * 0.30);
	float edge = 0.23 * a + 0.06 * (1.0 - more);
	float side = smoothstep(edge * 0.4, edge + 0.10, UV.x) * (1.0 - smoothstep(0.90 - edge, 1.0 - edge * 0.4, UV.x));
	vec3 dark = mix(vec3(0.15, 0.16, 0.18), vec3(0.05, 0.27, 0.30), life), pale = mix(vec3(0.60), vec3(0.84, 0.95, 0.91), life);
	vec3 c = mix(dark, pale, body * (0.55 + 0.45 * b));
	c += pale * 0.16 * smoothstep(0.60, 0.80, b) * body;
	float boil = smoothstep(0.80, 0.97, UV.y + 0.07 * (a - 0.5));
	c = mix(c, pale, boil * (0.45 + 0.5 * b));
	COLOR = vec4(c, clamp((0.66 + 0.34 * body) * side + boil * 0.25 * side, 0.0, 1.0) * power * (1.0 - smoothstep(0.965, 1.0, UV.y)) * smoothstep(0.0, 0.02, UV.y - 0.16 * UV.x * UV.x));
}
