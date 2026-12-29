shader_type canvas_item;
// Wind that can be seen: thin warm lines that run along (or upward), rise and fall a little, and are gone.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float speed = 900.0;
uniform bool upward = false;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float lines(vec2 w, float room, float seed) {
	float row = floor(w.y / room);
	float r = hash(vec2(row, seed));
	float run = (w.x - speed * (0.75 + 0.5 * r) * TIME) / 1500.0 + r * 17.0;     // one line every 1500 px
	float n = floor(run);
	float r2 = hash(vec2(row + 31.0, n + seed));
	float u = fract(run);                                                         // 0 at its tail, 1 at its head
	float long_ = 0.30 + 0.45 * r2;
	float body = smoothstep(0.0, long_ * 0.8, u) * (1.0 - smoothstep(long_ * 0.94, long_, u));
	float y = (fract(w.y / room) - 0.5) * room - (r2 - 0.5) * room * 0.4 - sin(w.x * 0.0062 + r * 40.0 + TIME * 0.7) * room * 0.24;
	float thick = 1.1 + 1.5 * body;
	return body * (1.0 - smoothstep(thick * 0.4, thick + 1.2, abs(y))) * step(0.34, r2);
}

void fragment() {
	vec2 w = upward ? vec2(-world.y, world.x) : world;
	vec2 q = upward ? vec2(1.0 - UV.y, UV.x) : UV;
	float a = lines(w, 74.0, 1.0) + 0.7 * lines(w + vec2(400.0, 37.0), 118.0, 7.0);
	float fade = smoothstep(0.0, 0.06, q.x) * (1.0 - smoothstep(0.80, 1.0, q.x)) * smoothstep(0.0, 0.12, q.y) * (1.0 - smoothstep(0.88, 1.0, q.y));
	COLOR = vec4(1.0, 0.95, 0.80, min(1.0, a) * 0.80 * fade * COLOR.a);
}
