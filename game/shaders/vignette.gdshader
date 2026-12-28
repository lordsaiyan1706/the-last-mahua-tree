shader_type canvas_item;
// Darkens the corners like a lens, toward deep forest and never to black.
uniform float strength = 0.62;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 0.92);
	COLOR = vec4(0.030, 0.017, 0.011, smoothstep(0.30, 0.74, length(p)) * strength);
}
