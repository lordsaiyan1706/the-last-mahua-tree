shader_type canvas_item;
// Rain over the finished picture: three sheets of slanting threads, and a chill in the light.
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float slant = 0.32;
uniform vec2 travel = vec2(0.0);            // camera, in screen heights, so the rain hangs in the world

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }

float sheet(vec2 uv, float size, float speed, float depth) {
	uv += travel * depth;
	uv.x += uv.y * slant;
	vec2 cell = vec2(uv.x * size, uv.y * size * 0.10 - TIME * speed);
	vec2 id = floor(cell);
	vec2 f = fract(cell);
	float drop = step(0.62, hash(id));
	float x = abs(f.x - 0.2 - 0.6 * hash(id + 7.0));
	return drop * smoothstep(0.055, 0.0, x) * smoothstep(0.0, 0.35, f.y) * smoothstep(1.0, 0.55, f.y);
}

void fragment() {
	vec2 uv = vec2(UV.x * 1.78, UV.y);
	float r = sheet(uv, 26.0, 2.6, 0.7) * 0.55 + sheet(uv + 3.0, 44.0, 2.1, 0.45) * 0.34 + sheet(uv + 9.0, 70.0, 1.7, 0.25) * 0.20;
	COLOR = vec4(0.72, 0.84, 0.92, r * power * 0.62);
}
