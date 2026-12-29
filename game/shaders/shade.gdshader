shader_type canvas_item;
// A piece of the dark that has come loose: smoke with no face.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform vec2 drift = vec2(0.0);              // how fast it goes: its edges stay behind

void fragment() {
	vec2 at = (UV - vec2(0.5, 0.57)) * vec2(2.0, 1.6) + vec2(0.5, 0.56);           // the picture is larger than the body
	vec2 p = (at - vec2(0.5, 0.56)) * vec2(2.3, 2.1);
	float inside = smoothstep(0.0, 0.16, UV.x) * smoothstep(1.0, 0.84, UV.x) * smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.88, UV.y);
	p += drift * vec2(0.55, 0.42) * smoothstep(0.05, 1.0, length(p - drift * 0.25));
	float a = texture(cloud, at * 0.8 + vec2(TIME * 0.05, TIME * 0.16)).r;
	float b = texture(cloud, at * 1.7 - vec2(TIME * 0.09, -TIME * 0.24)).r;
	float tail = smoothstep(-0.2, 1.0, p.y);
	float d = length(p * vec2(1.0 + tail * 0.6, 0.86)) + (a - 0.5) * 0.95 + (b - 0.5) * 0.45;
	float body = 1.0 - smoothstep(0.45, 0.86, d);
	float rim = smoothstep(0.42, 0.66, d) * body;
	// threads that come off it and go out
	float thread = smoothstep(0.60, 0.74, texture(cloud, vec2(at.x * 2.6 + drift.x * 0.3, at.y * 0.7 + TIME * 0.21)).r) * (1.0 - smoothstep(0.62, 1.12, d)) * smoothstep(0.42, 0.8, d);
	body = max(body, thread * 0.55);
	COLOR = vec4(mix(vec3(0.004, 0.006, 0.014), vec3(0.16, 0.22, 0.42), rim * 0.8), body * inside * strength * 0.96);
}
