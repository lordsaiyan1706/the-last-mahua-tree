shader_type canvas_item;
// A current under water: pale threads running the way it pushes.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform float speed = -300.0;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float n = texture(cloud, vec2((world.x - speed * TIME * 1.4) * 0.0010, world.y * 0.0085 + 0.03 * sin(world.x * 0.008 + TIME))).r;
	float fade = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x)) * sin(UV.y * 3.1416);
	COLOR = vec4(0.72, 1.0, 0.92, smoothstep(0.54, 0.80, n) * 0.30 * fade);
}
