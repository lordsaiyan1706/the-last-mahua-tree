shader_type canvas_item;
// Her pale outline, lit: gold where it faces the sun, sinking into the air on the far side. Keeps the edge without the sticker.
instance uniform vec4 sun_edge : source_color = vec4(0.914, 0.851, 0.722, 1.0);
instance uniform vec4 shade_edge : source_color = vec4(0.914, 0.851, 0.722, 1.0);
instance uniform vec2 sun_way = vec2(0.6, -0.8);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float inside = texture(TEXTURE, UV - sun_way * 3.0 * TEXTURE_PIXEL_SIZE).a;
	float beyond = texture(TEXTURE, UV + sun_way * 3.0 * TEXTURE_PIXEL_SIZE).a;
	float facing = clamp(inside - beyond + 0.5, 0.0, 1.0);
	vec4 e = mix(shade_edge, sun_edge, smoothstep(0.35, 0.9, facing));
	COLOR = vec4(e.rgb, c.a * e.a);
}
