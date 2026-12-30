shader_type canvas_item;
// The Fade: a front of forgetting that rolls over the finished picture. Behind it colour and light are gone; at its edge, ash and reaching smoke.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float edge = -1.0;                  // where the front stands, in screen widths
uniform float flood = 9.0;                   // and how high it stands from below, in screen heights from the top
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float scroll = 0.0;                 // camera travel, so the smoke belongs to the world

void fragment() {
	vec2 at = vec2(UV.x * 1.78 + scroll, UV.y);
	float a = texture(cloud, at * vec2(0.55, 0.75) + vec2(-TIME * 0.16, TIME * 0.05)).r;
	float b = texture(cloud, at * vec2(1.5, 2.1) + vec2(-TIME * 0.34, -TIME * 0.09)).r;
	float reach = (a - 0.5) * 0.52 + (b - 0.5) * 0.20;
	float d = edge + reach - UV.x;                                   // above 0: already taken
	d = max(d, (UV.y - flood) * 0.9 + reach * 0.7);
	vec2 pull = vec2((b - 0.5) * 0.03, (a - 0.5) * 0.03) * smoothstep(-0.10, 0.05, d) * power;
	vec3 c = textureLod(screen, SCREEN_UV + pull, 0.0).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	vec3 lost = vec3(g) * vec3(0.52, 0.55, 0.62) + 0.012;
	float drained = smoothstep(-0.20, 0.04, d);
	float dark = smoothstep(-0.05, 0.30, d);
	vec3 smoke = mix(vec3(0.10, 0.105, 0.12), vec3(0.008, 0.009, 0.014), smoothstep(0.35, 0.65, b));
	c = mix(c, lost, drained * power);
	c = mix(c, smoke, dark * (0.72 + 0.28 * a) * power);
	// the front itself: drifting flakes of pale ash, no hard line
	float flakes = smoothstep(0.42, 0.80, texture(cloud, at.yx * vec2(1.3, 1.1) + vec2(TIME * 0.10, -TIME * 0.42)).r);
	c += vec3(0.42, 0.39, 0.36) * exp(-abs(d) * 13.0) * (0.10 + flakes * 0.55 * b) * power;
	COLOR = vec4(c, 1.0);
}
