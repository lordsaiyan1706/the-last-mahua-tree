shader_type canvas_item;
// A wall in lamplight, and on it a picture that is being painted (src/wall_picture.gd).
uniform sampler2D wall : filter_linear, repeat_enable;
uniform sampler2D picture : filter_linear, repeat_disable;
uniform sampler2D order : filter_nearest, repeat_disable;        // when each stroke was made: black first, white last
uniform vec2 view = vec2(1920.0, 1080.0);
uniform float shown = 0.0;                                       // how much is painted
uniform float light = 1.0;                                       // the lamp: 0 dark, 1 lit
uniform float flicker = 1.0;
uniform bool linear = false;                                     // the game mixes in linear light (hdr_2d); here it is done as a painter sees it, and turned at the end

void fragment() {
	vec2 at = UV * view;
	float s = max(view.x / 2400.0, 1.0);
	vec2 p = (at - view * 0.5) / s + vec2(1200.0, 540.0);           // in the picture's own pixels, from its middle
	vec3 c = texture(wall, p / vec2(2400.0, 1080.0)).rgb * vec3(0.42, 0.36, 0.32);
	vec2 q = p / vec2(2400.0, 1080.0);
	if (all(greaterThanEqual(q, vec2(0.0))) && all(lessThan(q, vec2(1.0)))) {
		vec4 paint = texture(picture, q);
		float since = shown * 1.04 - texture(order, q).r;
		float there = smoothstep(0.0, 0.012, since);
		float wet = exp(-max(since, 0.0) * 26.0) * (1.0 - smoothstep(0.96, 1.0, shown));
		c = mix(c, paint.rgb * (1.0 + 0.9 * wet) + vec3(0.10, 0.05, 0.01) * wet, paint.a * there);
	}
	vec2 d = (at - vec2(view.x * 0.5, view.y * 0.60)) / vec2(view.y * 0.98, view.y * 0.66);
	float lamp = exp(-dot(d, d) * 0.85) * flicker;
	c *= mix(vec3(0.16, 0.16, 0.22), vec3(1.16, 1.02, 0.84), lamp);
	c = clamp(c * light, vec3(0.0), vec3(1.0));
	if (linear) c = mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
	COLOR = vec4(c, COLOR.a);
}
