shader_type canvas_item;
// The stroke of paint behind the chosen word. It is laid from left to right, and a warm light goes slowly over it, as over gold paint on a wall by a lamp.
uniform vec2 size = vec2(400.0, 74.0);      // px
uniform float laid : hint_range(0.0, 1.0) = 1.0;        // how far the brush has come
uniform float clock = 0.0;                  // seconds
uniform float warm = 0.0;                   // 0..1, a moment of light when it is taken
varying vec2 at;

void vertex() { at = VERTEX / size; }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float grain = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	// one soft band that leans, crosses in three seconds and rests for two; the bristles of the stroke break it
	float x = at.x - 0.30 * (at.y - 0.5) * size.y / size.x * 2.0;
	float band = exp(-pow((x - (fract(clock / 5.6) * 1.9 - 0.35)) * 5.2, 2.0));
	float bristle = 0.86 + 0.14 * sin(at.y * 41.0 + 4.0 * sin(at.x * 5.0)) * sin(at.y * 17.0 + at.x * 6.0);
	float breath = 0.5 + 0.5 * sin(clock * 0.8);
	c.rgb += vec3(1.0, 0.64, 0.13) * grain * (0.44 * band * bristle + 0.05 * breath + 0.30 * warm);
	// its wet end is ragged
	float edge = laid * 1.12 - 0.035 * sin(at.y * 23.0) - 0.022 * sin(at.y * 57.0 + 1.7);
	c.a *= laid >= 1.0 ? 1.0 : 1.0 - smoothstep(edge - 0.07, edge, at.x);
	COLOR = vec4(c.rgb, c.a * COLOR.a);
}
