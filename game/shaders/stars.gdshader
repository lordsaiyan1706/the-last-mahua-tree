shader_type canvas_item;
render_mode blend_add;
// A night sky: small stars that breathe, and one pale river of them.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float power : hint_range(0.0, 1.0) = 0.5;
uniform vec2 travel = vec2(0.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float field(vec2 uv, float cells, float share) {
	vec2 g = uv * cells;
	vec2 id = floor(g);
	float h = hash(id);
	vec2 at = vec2(hash(id + 3.1), hash(id + 7.7)) * 0.7 + 0.15;
	float d = length(fract(g) - at);
	return step(1.0 - share, h) * smoothstep(0.075, 0.0, d) * (0.55 + 0.45 * sin(TIME * (0.6 + 2.0 * h) + h * 40.0));
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 uv = SCREEN_UV * vec2(aspect, 1.0) + travel;
	float way = SCREEN_UV.y - 0.55 + SCREEN_UV.x * 0.42 - 0.2;
	float n = texture(cloud, uv * 0.6).r;
	float river = exp(-way * way * 26.0) * (0.35 + 0.9 * n);
	float s = field(uv, 17.0, 0.30) * 1.2 + field(uv + 0.37, 34.0, 0.24 + 0.4 * river) * 0.8 + field(uv + 0.71, 61.0, 0.16 + 0.6 * river) * 0.6;
	vec3 c = mix(vec3(0.80, 0.90, 1.15), vec3(1.2, 1.0, 0.72), hash(floor(uv * 17.0)));
	COLOR = vec4(c * s * 1.6 + vec3(0.16, 0.24, 0.42) * river * 0.55, 1.0) * vec4(vec3(power), 1.0);
}
