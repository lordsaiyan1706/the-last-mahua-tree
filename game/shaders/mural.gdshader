shader_type canvas_item;
// A painting that wakes: its colour runs out over the wall from where her hand is.
uniform vec2 hand = vec2(0.0);               // world
uniform float reach = 0.0;                   // px
varying vec2 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float ragged = 46.0 * sin(world.x * 0.021 + 1.7 * sin(world.y * 0.017)) + 22.0 * sin(world.y * 0.063 + world.x * 0.031);
	float d = distance(world, hand) + ragged;
	float here = 1.0 - smoothstep(reach - 90.0, reach, d);
	float edge = exp(-abs(d - reach + 40.0) * 0.030) * step(1.0, reach) * (1.0 - smoothstep(900.0, 1500.0, reach));
	c.rgb += vec3(1.0, 0.72, 0.34) * edge * 0.55;
	COLOR = vec4(c.rgb, c.a * here);
}
