shader_type canvas_item;
// Light that goes up in the veins of the root, from its finest tips to where it leaves the hall. up: how far, 0..1 and a little more.
uniform float up = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float h = 1.0 - UV.y;
	float there = smoothstep(up, up - 0.16, h);
	float front = smoothstep(0.10, 0.0, abs(h - up + 0.08)) * step(0.001, up);
	COLOR = vec4(c.rgb * (1.0 + 0.9 * front) * (0.90 + 0.10 * sin(TIME * 1.4 + h * 22.0)), c.a * there) * COLOR;
}
