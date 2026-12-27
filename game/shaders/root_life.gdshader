shader_type canvas_item;
// The Mahua's root in the dark: grey, until its pattern wakes from the tip upward.
uniform float grown : hint_range(0.0, 1.0) = 0.0;
uniform float dim = 0.55;                   // how dark the well is

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	float edge = 1.0 - UV.y + 0.03 * sin(UV.x * 40.0) + 0.02 * sin(UV.x * 91.0);
	float at = grown * 1.25 - 0.10;
	float lit = 1.0 - smoothstep(at - 0.08, at + 0.02, edge);
	float tip = exp(-abs(edge - at) * 17.0) * step(0.001, grown) * (1.0 - smoothstep(0.92, 1.0, grown));
	vec3 grey = mix(vec3(0.020, 0.022, 0.026), vec3(0.20, 0.21, 0.21), g) * dim * 1.5;
	c.rgb = mix(grey, c.rgb * (0.95 + 0.10 * sin(TIME * 2.0 - edge * 14.0)), lit) + vec3(1.8, 1.0, 0.35) * tip * c.a;
	COLOR = c;
}
