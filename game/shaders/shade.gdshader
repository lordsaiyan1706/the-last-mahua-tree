shader_type canvas_item;
// A piece of the dark that has come loose: smoke with no face.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.56)) * vec2(2.3, 2.1);
	float a = texture(cloud, UV * 0.8 + vec2(TIME * 0.05, TIME * 0.16)).r;
	float b = texture(cloud, UV * 1.7 - vec2(TIME * 0.09, -TIME * 0.24)).r;
	float tail = smoothstep(-0.2, 1.0, p.y);
	float d = length(p * vec2(1.0 + tail * 0.6, 0.86)) + (a - 0.5) * 0.95 + (b - 0.5) * 0.45;
	float body = 1.0 - smoothstep(0.45, 0.86, d);
	float rim = smoothstep(0.42, 0.66, d) * body;
	COLOR = vec4(mix(vec3(0.004, 0.006, 0.014), vec3(0.16, 0.22, 0.42), rim * 0.8), body * strength * 0.96);
}
