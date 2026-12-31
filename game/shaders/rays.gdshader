shader_type canvas_item;
render_mode blend_add;
// Shafts of sun through the canopy. Each sheet hangs in one gap between layers, so trees pass in front and behind.
global uniform vec4 haze_near_sun : source_color;
uniform float strength = 0.5;
uniform float slant = 0.42;
uniform float count = 7.0;
uniform float seed = 0.0;

float bars(float x) {
	return sin(x * 1.0 + seed) * 0.5 + sin(x * 2.3 + seed * 2.1) * 0.3 + sin(x * 5.1 - seed) * 0.2;
}

void fragment() {
	float x = (UV.x + UV.y * slant) * count * 3.0;
	float s = bars(x + TIME * 0.035) * 0.65 + bars(x * 1.7 - TIME * 0.05 + 3.0) * 0.35;
	// they fall in one or two places and nowhere else: light that is everywhere is not seen
	float where = smoothstep(0.35, 0.95, sin((UV.x + UV.y * slant) * 9.4 + seed * 1.7));
	float beam = smoothstep(-0.10, 0.62, s) * where;
	float fall = smoothstep(0.0, 0.16, UV.y) * (1.0 - smoothstep(0.35, 1.0, UV.y));
	float side = smoothstep(0.0, 0.22, UV.x) * (1.0 - smoothstep(0.78, 1.0, UV.x));
	COLOR = vec4(haze_near_sun.rgb, beam * fall * side * strength * 0.95);
}
