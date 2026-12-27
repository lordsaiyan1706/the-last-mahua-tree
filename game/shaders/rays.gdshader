shader_type canvas_item;
render_mode blend_add;
// A few broad, soft shafts of sun. Each sheet hangs in one gap between layers, so trees pass in front and behind.
global uniform vec4 haze_near_sun : source_color;
uniform float strength = 0.5;
uniform float slant = 0.42;
uniform float count = 7.0;
uniform float seed = 0.0;

void fragment() {
	float x = (UV.x + UV.y * slant) * count * 1.15 + seed;
	float s = sin(x + TIME * 0.02) * 0.6 + sin(x * 2.37 - TIME * 0.03 + seed * 2.1) * 0.4;
	float beam = smoothstep(0.18, 0.95, s);
	float fall = smoothstep(0.0, 0.22, UV.y) * (1.0 - smoothstep(0.30, 1.0, UV.y));
	float side = smoothstep(0.0, 0.25, UV.x) * (1.0 - smoothstep(0.75, 1.0, UV.x));
	COLOR = vec4(haze_near_sun.rgb, beam * fall * side * strength * 0.42);
}
