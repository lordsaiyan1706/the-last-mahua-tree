shader_type canvas_item;
render_mode blend_mul;
// Night over the whole picture, with holes of light in it.
uniform vec4 lights[16];                    // screen x and y (0..1), reach in screen heights, strength
uniform int count = 0;
uniform float power : hint_range(0.0, 1.0) = 1.0;
uniform vec3 night = vec3(0.22, 0.30, 0.52);

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float l = 0.0;
	for (int i = 0; i < count; i++) {
		float d = length((SCREEN_UV - lights[i].xy) * vec2(aspect, 1.0));
		l += lights[i].w * (1.0 - smoothstep(lights[i].z * 0.22, lights[i].z, d));
	}
	COLOR = vec4(mix(vec3(1.0), mix(night, vec3(1.10, 1.03, 0.90), clamp(l, 0.0, 1.0)), power), 1.0);
}
