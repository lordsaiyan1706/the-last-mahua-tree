shader_type canvas_item;
// What comes out of the Watcher's eye: a shaft of light with dust in it, soft at its edges. In a memory it is darkness that falls out of it.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform vec2 eye;                           // world
uniform vec2 ends;                          // where it falls
uniform float wide = 235.0;                 // half of what it can see there. Its edge is where the danger ends: it must be plain
uniform vec4 tint = vec4(0.92, 0.88, 0.66, 0.3);
uniform float night = 0.0;                  // 1: it takes light away, in a memory
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float t = clamp((world.y - eye.y) / max(1.0, ends.y - eye.y), 0.0, 1.0);
	float u = (world.x - mix(eye.x, ends.x, t)) / mix(7.0, wide, t);
	float body = 1.0 - smoothstep(0.72, 1.04, abs(u));
	float core = exp(-u * u * 2.6);
	float threads = 0.86 + 0.14 * sin(u * 9.0 + TIME * 0.35) * sin(u * 4.1 - TIME * 0.22 + 1.0);
	float dust = texture(cloud, world * vec2(0.0021, 0.0015) + vec2(TIME * 0.013, -TIME * 0.021)).r * 0.6 + texture(cloud, world * vec2(0.0052, 0.0044) - vec2(TIME * 0.017, TIME * 0.012)).r * 0.4;
	float fall = mix(1.25, 0.52, smoothstep(0.0, 0.8, t)) + 0.35 * smoothstep(0.86, 1.0, t);
	float a = body * (0.42 + 0.58 * core) * threads * (0.45 + 1.1 * dust) * fall * tint.a;
	COLOR = vec4(mix(tint.rgb * 1.25, tint.rgb, night), clamp(a, 0.0, 0.94));
}
