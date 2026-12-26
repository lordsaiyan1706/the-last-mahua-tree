shader_type canvas_item;
// The forest's memory. life = 1: full colour. life = 0: patterns fade toward dry bark.
uniform float life : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	vec3 dry = mix(vec3(0.085, 0.060, 0.042), vec3(0.62, 0.50, 0.34), g) * 0.85;
	COLOR = vec4(mix(dry, c.rgb, life), c.a);
}
