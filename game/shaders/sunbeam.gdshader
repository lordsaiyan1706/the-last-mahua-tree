shader_type canvas_item;
render_mode blend_add;
// One shaft of sun falling into a deep place: soft at the edges, dust drifting through it.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0, 0.82, 0.48, 1.0);
uniform float strength = 0.62;
uniform float open = 1.0;
uniform vec2 across = vec2(0.70, 0.235);     // its middle at the top and at the bottom, 0..1
uniform vec2 half_wide = vec2(0.075, 0.150);

void fragment() {
	// middle and half width, from the mouth of the well down to its floor
	float mid = mix(across.x, across.y, UV.y);
	float wide = mix(half_wide.x, half_wide.y, UV.y) * open;
	float u = (UV.x - mid) / wide;
	float core = exp(-u * u * 1.5);
	float halo = exp(-u * u * 0.28) * 0.30;
	float threads = 0.72 + 0.28 * sin(u * 7.0 + TIME * 0.21) * sin(u * 3.1 - TIME * 0.13 + 1.0);
	float dust = 0.70 + 0.60 * texture(cloud, vec2(UV.x * 0.9 + UV.y * 0.5, UV.y * 1.1 - TIME * 0.012)).r;
	float fall = smoothstep(0.0, 0.05, UV.y) * mix(1.0, 0.42, UV.y) * (1.0 - smoothstep(0.86, 1.0, UV.y));
	float side = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.86, 0.92, UV.x));
	COLOR = vec4(tint.rgb, (core * threads + halo) * dust * fall * side * strength * 0.55);
}
