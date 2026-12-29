shader_type canvas_item;
// Wind that can be seen: thin pale threads running along, or upward.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float speed = 900.0;
uniform bool upward = false;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 w = upward ? vec2(-world.y, world.x) : world;
	vec2 q = upward ? vec2(1.0 - UV.y, UV.x) : UV;
	float n = texture(cloud, vec2((w.x - speed * TIME) * 0.00075, w.y * 0.0100 + 0.05 * sin(w.x * 0.005 + TIME * 1.3))).r;
	float m = texture(cloud, vec2((w.x - speed * 0.6 * TIME) * 0.0004, w.y * 0.0016)).r;
	float fade = smoothstep(0.0, 0.08, q.x) * (1.0 - smoothstep(0.70, 1.0, q.x)) * pow(sin(q.y * 3.1416), 0.7);
	COLOR = vec4(1.0, 0.97, 0.86, smoothstep(0.55, 0.78, n) * smoothstep(0.30, 0.62, m) * 0.50 * fade * COLOR.a);
}
