shader_type canvas_item;
render_mode blend_add;
// Night that comes in through a hole in the wood: a soft shaft that widens and loses itself, with dust in it. UV.x: away from the hole.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform vec3 colour : source_color = vec3(0.50, 0.66, 1.0);
uniform float strength = 0.34;
uniform float way = 1.0;

void fragment() {
	float u = way > 0.0 ? UV.x : 1.0 - UV.x;
	float middle = 0.20 + 0.42 * u, half_ = 0.11 + 0.26 * u;
	float across = (UV.y - middle) / half_;
	float body = exp(-across * across * 2.2);
	float dust = texture(cloud, vec2(UV.x * 1.4 - TIME * 0.008, UV.y * 0.9 + TIME * 0.011)).r;
	float strips = 0.80 + 0.35 * (texture(cloud, vec2(across * 0.22 + 0.3, 0.17)).r - 0.5);
	COLOR = vec4(colour * body * strips * (0.72 + 0.56 * dust) * pow(1.0 - u, 1.35) * smoothstep(0.0, 0.03, u) * strength, 1.0);
}
