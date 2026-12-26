shader_type canvas_item;
render_mode blend_add;
// Slanted light falling through the canopy.
uniform vec4 tint : source_color = vec4(1.0, 0.86, 0.55, 1.0);

void fragment() {
	float x = UV.x * 9.0 + UV.y * 1.9;
	float s = sin(x * 1.7 + TIME * 0.07) * 0.5 + sin(x * 3.9 - TIME * 0.11) * 0.3 + sin(x * 7.3 + TIME * 0.05) * 0.2;
	float beam = smoothstep(0.15, 0.95, s);
	float fall = smoothstep(0.0, 0.18, UV.y) * (1.0 - smoothstep(0.45, 1.0, UV.y));
	float side = smoothstep(0.0, 0.25, UV.x) * (1.0 - smoothstep(0.75, 1.0, UV.x));
	COLOR = vec4(tint.rgb, beam * fall * side * 0.20);
}
