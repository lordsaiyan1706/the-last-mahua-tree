shader_type canvas_item;
// Something that grows into view from left to right, warm at the growing tip.
uniform float grown : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float edge = UV.x + 0.03 * sin(UV.y * 31.0) + 0.02 * sin(UV.y * 83.0);
	float g = grown * 1.2 - 0.06;
	float tip = exp(-abs(edge - g) * 26.0) * step(0.001, grown) * (1.0 - step(0.999, grown));
	c.rgb += vec3(1.6, 0.8, 0.2) * tip;
	c.a *= 1.0 - smoothstep(g - 0.02, g + 0.02, edge);
	COLOR = c;
}
