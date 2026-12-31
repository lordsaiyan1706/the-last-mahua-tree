shader_type canvas_item;
// Swings the hem without redrawing it. sway: hem slides sideways. lift: the back edge rises. Texture pixels. turn: as in round.gdshader.
uniform float sway = 0.0;
uniform float lift = 0.0;
uniform float turn = 0.0;
varying vec4 tone;                          // the light she stands in

void vertex() { tone = COLOR; }

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 p = UV * size;
	float down = clamp((p.y - 40.0) / (size.y - 80.0), 0.0, 1.0);
	float back = clamp(1.0 - (p.x - 40.0) / (size.x - 80.0), 0.0, 1.0);
	vec2 q = p - vec2(sway * down * down * (0.45 + 0.55 * back), -lift * pow(back, 1.3) * down);
	float wide = mix(23.0, 49.0, down);
	float x = q.x - size.x * 0.5;
	q.x += sqrt(max(0.0, wide * wide - x * x)) * turn;
	COLOR = texture(TEXTURE, q / size) * tone;
}
