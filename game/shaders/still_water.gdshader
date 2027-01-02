shader_type canvas_item;
// Water that nothing moves but her: what is above it stands in it upside down. Drawn after her, so that she is in it too.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float line = 0.8;                   // where its surface is on the screen, 0..1 from above
uniform vec4 rings[4];                      // where she stepped: screen x, age, strength, -
uniform vec3 deep : source_color = vec3(0.016, 0.030, 0.055);

void fragment() {
	float d = SCREEN_UV.y - line;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float push = (sin(d * 420.0 / (0.35 + d * 3.0) + TIME * 1.3) * 0.0016 + sin(SCREEN_UV.x * 60.0 + TIME * 0.7 + d * 90.0) * 0.0011) * (0.3 + d * 5.0);
	float shine = 0.0;
	for (int i = 0; i < 4; i++) {
		float r = length(vec2((SCREEN_UV.x - rings[i].x) * aspect, d * 4.5));
		float w = exp(-pow((r - rings[i].y * 0.22) * 34.0, 2.0)) * rings[i].z * exp(-rings[i].y * 1.1);
		push += w * 0.016; shine += w;
	}
	vec2 at = vec2(SCREEN_UV.x + push, line - d * 0.94 + push * 0.6);
	vec3 up = textureLod(screen, clamp(at, 0.001, 0.999), 0.0).rgb;
	float fade = smoothstep(-0.02, 0.08, at.y);
	COLOR = vec4(mix(deep, up * vec3(0.66, 0.74, 0.86), 0.80 * fade) + vec3(0.05, 0.06, 0.07) * smoothstep(0.0022, 0.0, d) + vec3(0.7, 0.55, 0.3) * shine * 0.16, 1.0);
}
