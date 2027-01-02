shader_type canvas_item;
render_mode blend_add;
// Glow-worms on the roof and the walls of the hall: as many as there are stars. They wake from the middle outwards: wake 0 none, 1 all. Three depths, each worm with its own breath.
uniform float wake = 0.0;
uniform vec2 middle = vec2(0.5, 0.62);
uniform vec2 size = vec2(7000.0, 3600.0);
uniform vec3 near_ : source_color = vec3(1.0, 0.74, 0.34);
uniform vec3 far_ : source_color = vec3(0.34, 0.80, 0.86);

vec2 hash(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5453); }

float soft(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i).x, hash(i + vec2(1, 0)).x, f.x), mix(hash(i + vec2(0, 1)).x, hash(i + vec2(1, 1)).x, f.x), f.y); }

float worms(vec2 at, float cell, float r, float few, out vec2 who) {
	vec2 id = floor(at / cell), f = at / cell - id;
	who = hash(id + cell);
	vec2 c = 0.2 + 0.6 * hash(id * 1.7 + 3.0);
	float d = length((f - c) * cell);
	return step(few, who.x) * (smoothstep(r, 0.0, d) + 0.35 * smoothstep(r * 5.0, 0.0, d)) * (0.55 + 0.45 * sin(TIME * (0.6 + 1.4 * who.y) + who.x * 40.0));
}

void fragment() {
	vec2 at = UV * size;
	float away = length((UV - middle) * vec2(1.0, size.y / size.x));
	float ring = wake * 0.86;
	float on = smoothstep(ring, ring - 0.10, away) * step(0.001, wake);
	float edge = smoothstep(0.07, 0.0, abs(away - ring + 0.03)) * step(0.001, wake) * step(wake, 0.999);
	float drift = soft(at / 900.0 + vec2(0.0, at.x / 2600.0)) * 0.65 + soft(at / 310.0) * 0.35;          // they sit where it is damp: in drifts, as stars do
	float many = smoothstep(0.30, 0.68, drift);
	vec2 a, b, c;
	float one = worms(at, 74.0, 3.6, 0.52, a), two = worms(at + 31.0, 41.0, 2.3, 0.58, b), three = worms(at + 17.0, 23.0, 1.5, 0.62, c);
	vec3 col = mix(near_, far_, step(0.42, a.y)) * one * (0.5 + 1.2 * many) + mix(near_, far_, step(0.28, b.y)) * two * (0.12 + 1.1 * many) + far_ * three * 0.9 * many;
	col += near_ * edge * 0.035 + far_ * on * (0.008 + 0.040 * many * many);
	COLOR = vec4(col * 1.3 * (on + edge * 1.6) * smoothstep(0.0, 0.05, UV.y), 1.0);
}
