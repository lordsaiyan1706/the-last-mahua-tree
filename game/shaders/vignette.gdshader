shader_type canvas_item;
// The last look at the picture, as a film is graded: quieter colour, cool shadows, warm lights, dark corners, a breath of grain.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
global uniform float fine;
uniform float strength = 0.72;
uniform float colour = 0.80;
uniform float grain = 0.018;

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, colour);
	c *= mix(vec3(0.86, 1.0, 1.06), vec3(1.05, 1.0, 0.91), smoothstep(0.01, 0.42, g));
	c = c * (1.0 + c * 0.25) / (1.0 + c * 0.42);                       // lights roll off softly instead of clipping
	vec2 p = (SCREEN_UV - 0.5) * vec2(1.0, 0.94);
	c *= 1.0 - smoothstep(0.26, 0.78, length(p)) * strength;
	if (fine > 0.5) c += (fract(sin(dot(floor(SCREEN_UV / SCREEN_PIXEL_SIZE * 0.5), vec2(12.99, 78.23)) + fract(TIME) * 43.0) * 43758.5) - 0.5) * grain * sqrt(g + 0.01);
	COLOR = vec4(c, 1.0);
}
