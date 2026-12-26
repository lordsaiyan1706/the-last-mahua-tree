shader_type canvas_item;
// Wind for a painted layer. Displaces the picture, more toward the top, so roots stay put.
uniform float amount = 5.0;      // pixels
uniform float speed = 0.9;
uniform float scale = 0.006;     // how quickly the wind changes across the layer
uniform float anchor = 1.0;      // UV.y that does not move
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float reach = clamp((anchor - UV.y) * 1.6, 0.0, 1.0);
	float gust = 0.6 + 0.4 * sin(TIME * 0.23 + p.x * 0.0007);
	float a = sin(TIME * speed + p.x * scale + p.y * scale * 0.6);
	float b = sin(TIME * speed * 2.3 + p.x * scale * 3.1 - p.y * scale * 2.0);
	vec2 d = vec2(a + b * 0.35, b * 0.4) * amount * gust * reach;
	COLOR = texture(TEXTURE, UV + d * TEXTURE_PIXEL_SIZE) * vec4(1.0, 1.0, 1.0, opacity);
}
