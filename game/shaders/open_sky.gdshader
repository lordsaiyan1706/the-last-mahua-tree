shader_type canvas_item;
// The painted sky over the ridge: late gold, and evening. The sun stands where the light comes from. Fills the screen.
global uniform vec4 haze_near_sun : source_color;
global uniform vec2 sun_on_screen;
uniform sampler2D day : filter_linear;
uniform sampler2D evening : filter_linear;
uniform float late : hint_range(0.0, 1.0) = 0.0;
uniform vec2 shift = vec2(0.5, 0.5);        // how far along the ridge, how high up: 0..1

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 span = vec2(0.80, 0.80 * 1.774 / aspect);
	vec2 at = SCREEN_UV * span + shift * (vec2(1.0) - span);
	at += 0.0016 * vec2(sin(at.y * 21.0 + TIME * 0.21), 0.0);
	vec3 c = mix(texture(day, at).rgb, texture(evening, at).rgb, late);
	float d = length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0));
	c *= mix(0.66, 1.0, exp(-d * 1.5));                                          // away from the sun it is already deeper
	c = mix(c, haze_near_sun.rgb, exp(-d * 3.2) * 0.70);
	c += haze_near_sun.rgb * (exp(-d * 7.0) * 0.55 + smoothstep(0.066, 0.056, d) * 0.9);
	COLOR = vec4(c, 1.0);
}
