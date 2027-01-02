shader_type canvas_item;
// The sky over The Hornbill Tree: night, and the same sky at sunrise (late: how far it is). Fills the screen; shift: how far along and how high up, 0..1.
uniform sampler2D night : filter_linear;
uniform sampler2D dawn : filter_linear;
uniform float late : hint_range(0.0, 1.0) = 0.0;
uniform vec2 shift = vec2(0.5, 0.5);

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 span = vec2(0.82, 0.82 * 1.774 / aspect);
	vec2 at = SCREEN_UV * span + shift * (vec2(1.0) - span);
	vec3 a = texture(night, at).rgb, b = texture(dawn, at).rgb;
	// it does not change everywhere at once: light comes up from the edge of the land
	float here = smoothstep(0.0, 1.0, clamp(late * 1.9 - (0.78 - at.y) * 1.1, 0.0, 1.0));
	COLOR = vec4(mix(a, b, here) * mix(0.86, 1.0, here), 1.0);
}
