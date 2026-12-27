shader_type canvas_item;
// Rising warm air: soft bright threads, strongest in the middle, fading at the top.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float n = texture(cloud, vec2(world.x * 0.0062 + 0.06 * sin(world.y * 0.006 + TIME), world.y * 0.00075 + TIME * 0.42)).r;
	float thread = smoothstep(0.54, 0.80, n);
	float side = sin(UV.x * 3.1416);
	float ends = smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.86, 1.0, UV.y));
	COLOR = vec4(vec3(1.0, 0.86, 0.56), (thread * 0.42 + 0.045) * side * side * ends);
}
