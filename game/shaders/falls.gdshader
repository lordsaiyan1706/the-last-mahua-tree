shader_type canvas_item;
// Falling water: long bright threads, dissolving into mist at the bottom.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float life : hint_range(0.0, 1.0) = 1.0;
uniform float power : hint_range(0.0, 1.0) = 1.0;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float a = texture(cloud, vec2(world.x * 0.0085, world.y * 0.00060 - TIME * 0.85)).r;
	float b = texture(cloud, vec2(world.x * 0.021, world.y * 0.0013 - TIME * 1.35)).r;
	float body = smoothstep(0.30, 0.72, a * 0.65 + b * 0.35);
	float side = smoothstep(0.0, 0.16 + 0.10 * a, UV.x) * (1.0 - smoothstep(0.80 - 0.10 * b, 1.0, UV.x));
	vec3 c = mix(mix(vec3(0.16, 0.17, 0.19), vec3(0.08, 0.36, 0.38), life), mix(vec3(0.62), vec3(0.90, 0.98, 0.94), life), body);
	COLOR = vec4(c, (0.55 + 0.45 * body) * side * power * (1.0 - smoothstep(0.90, 1.0, UV.y)) * smoothstep(0.0, 0.02, UV.y - 0.16 * UV.x * UV.x));
}
