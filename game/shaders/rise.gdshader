shader_type canvas_item;
// The grey coming up from below: ash and smoke with a torn upper edge.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float power : hint_range(0.0, 1.0) = 1.0;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float a = texture(cloud, world * vec2(0.00042, 0.00036) + vec2(TIME * 0.015, TIME * 0.12)).r;
	float b = texture(cloud, world * vec2(0.0013, 0.0011) + vec2(-TIME * 0.03, TIME * 0.30)).r;
	float d = UV.y - 0.16 + (a - 0.5) * 0.22 + (b - 0.5) * 0.08;
	vec3 smoke = mix(vec3(0.060, 0.062, 0.070), vec3(0.006, 0.007, 0.010), smoothstep(0.0, 0.22, d) * (0.6 + 0.6 * b));
	smoke += vec3(0.34, 0.30, 0.27) * exp(-abs(d) * 34.0) * (0.10 + 0.5 * smoothstep(0.45, 0.8, b));
	COLOR = vec4(smoke, smoothstep(-0.03, 0.10, d) * power * 0.97);
}
