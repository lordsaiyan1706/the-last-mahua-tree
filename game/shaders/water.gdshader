shader_type canvas_item;
// Water in front of the picture: bends and tints what lies in it, mirrors what stands above it, lit from above.
// Its surface is a row of columns worked out in src/water.gd (columns: how high each stands, and its foam), on a long slow swell.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
global uniform vec3 walker;
uniform float surface = 0.0;                // world y
uniform float px = 0.001;                   // one world px in screen heights
uniform float life : hint_range(0.0, 1.0) = 1.0;       // 0 grey and forgotten, 1 clear
uniform float flow = 0.0;                   // px per second to the right
uniform float mirror = 0.55;
uniform float murk = 0.0011;                // how fast the depth swallows light
uniform sampler2D columns : repeat_disable, filter_nearest;
uniform float from = 0.0;                   // the first of them, counted from x = 0
uniform float now = 0.0;                    // seconds, the same as in water.gd
uniform float rest = 0.0;                   // 0: they are at rest
const float CELL = 20.0;
const int MANY = 192;
uniform vec2 sunk = vec2(0.0);               // x, px: how much deeper it seems there
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

vec2 column(float at) {
	float u = at / CELL - from;
	int i = int(floor(u));
	if (i < 1 || i > MANY - 3) return vec2(0.0);
	float f = u - float(i);
	vec2 a = texelFetch(columns, ivec2(i, 0), 0).rg, b = texelFetch(columns, ivec2(i + 1, 0), 0).rg;
	vec2 o = texelFetch(columns, ivec2(i - 1, 0), 0).rg, e = texelFetch(columns, ivec2(i + 2, 0), 0).rg;
	return a + 0.5 * f * (b - o + f * (2.0 * o - 5.0 * a + 4.0 * b - e + f * (3.0 * (a - b) + e - o)));       // round, not from corner to corner
}

void fragment() {
	float x = world.x - flow * now;
	float rough = 1.0 + abs(flow) * 0.0024;
	vec2 here = vec2(0.0);
	float lean = 0.0;                            // how steep it is, above 0: it rises to the right
	if (rest > 0.0) { here = column(world.x) * vec2(1.0, rest); lean = (column(world.x + 12.0).x - column(world.x - 12.0).x) / 24.0; }
	vec3 k = vec3(0.0062, 0.0148, 0.034), a = vec3(x) * k + now * vec3(0.80, -1.15, 1.7), size = vec3(4.6, 2.1, 0.8) * rough;
	float wave = dot(sin(a), size) - here.x;
	lean -= dot(cos(a) * k, size);
	float d = world.y - surface - wave;
	if (d < 0.0) discard;
	float D = d + sunk.y * exp(-max(0.0, sunk.x - world.x) / 520.0);
	float n = texture(cloud, vec2(x * 0.0016, world.y * 0.0030 + TIME * 0.03)).r;
	float m = texture(cloud, vec2(x * 0.0052 + TIME * 0.02, world.y * 0.0060 - TIME * 0.05)).r;
	vec2 bend = vec2(n - 0.5, m - 0.5) * vec2(0.020, 0.012) * smoothstep(0.0, 60.0, d);
	bend += vec2(-0.060, 0.022) * clamp(lean, -0.9, 0.9) * exp(-d * 0.011);          // under a wave everything is pushed aside
	vec3 c = textureLod(screen, SCREEN_UV + bend, 0.0).rgb;
	// she and what is close to her stay clear, however deep
	vec2 to_her = (world - walker.xy + vec2(0.0, 95.0)) * vec2(1.0, 1.15);
	float close = exp(-dot(to_her, to_her) / 62000.0);
	float grey = dot(c, vec3(0.3, 0.55, 0.15));
	vec3 tint = mix(vec3(0.62, 0.64, 0.66), vec3(0.50, 0.93, 0.90), life);
	vec3 deep = mix(vec3(0.030, 0.034, 0.040), vec3(0.006, 0.075, 0.085), life);
	c = mix(vec3(grey), c, min(1.0, 0.25 + 0.75 * life + 0.6 * close)) * mix(tint, vec3(0.92, 0.98, 0.94), 0.6 * close);
	c = mix(deep, c, exp(-D * mix(murk * 1.7, murk, life) * (1.0 - 0.72 * close)));
	c *= 1.0 + 0.30 * close;
	// light falling through the surface
	float shaft = texture(cloud, vec2((world.x + d * 0.42) * 0.0021 + TIME * 0.012, 0.31 + TIME * 0.01)).r;
	c += vec3(0.42, 0.80, 0.62) * smoothstep(0.52, 0.80, shaft) * exp(-D * 0.0022) * 0.16 * life;
	float web = smoothstep(0.10, 0.0, abs(m - 0.5)) * smoothstep(0.16, 0.0, abs(n - 0.5));
	c += vec3(0.55, 0.85, 0.65) * web * 0.10 * life * exp(-D * 0.0018);
	// the world above, upside down
	vec2 up = vec2(SCREEN_UV.x + (m - 0.5) * 0.02 + bend.x, SCREEN_UV.y - 2.0 * d * px);
	vec3 above = textureLod(screen, up, 0.0).rgb * mix(vec3(0.7), vec3(0.85, 1.0, 0.95), life);
	c = mix(c, above, mirror * exp(-D * 0.012) * step(0.0, up.y));
	// foam and the bright lip
	// the top of it, seen a little from above: a broad dark lid with the sky on it. That is its thickness
	float lid = 7.0 + 5.0 * clamp(abs(lean) * 2.0, 0.0, 1.0) + 2.5 * sin(x * 0.011 + now * 0.5);
	float on_top = 1.0 - smoothstep(lid - 1.5, lid + 1.5, d);
	vec3 sky = textureLod(screen, vec2(SCREEN_UV.x + lean * 0.10, max(0.0, SCREEN_UV.y - (d * 9.0 + 40.0) * px)), 0.0).rgb;
	c = mix(c, sky * mix(vec3(0.75), vec3(0.80, 1.02, 0.98), life) + vec3(0.10, 0.15, 0.14) * (0.5 + life) * clamp(0.5 - lean * 1.6, 0.0, 1.2), on_top * 0.72);
	c *= 1.0 - 0.34 * exp(-max(0.0, d - lid) * 0.085) * (1.0 - on_top);            // and the shadow just under it
	// foam: it lies where the water was torn, hangs a little way down, and goes
	float torn = here.y;
	if (torn > 0.01) {
		float lace = texture(cloud, vec2(world.x * 0.0075 - flow * now * 0.0075, d * 0.013 - now * 0.05)).r * 0.62 + texture(cloud, vec2(world.x * 0.021, d * 0.030 + now * 0.07)).r * 0.38;
		float foam = smoothstep(0.66 - 0.44 * torn, 0.80 - 0.34 * torn, lace + 0.16 * exp(-d * 0.12)) * exp(-d / (6.0 + 21.0 * torn * (0.55 + 0.9 * texture(cloud, vec2(world.x * 0.0031, now * 0.03)).r)));          // here it reaches deeper, there less
		c = mix(c, mix(vec3(0.62, 0.64, 0.66), vec3(0.84, 0.95, 0.91), life) * (0.80 + 0.30 * lace), clamp(foam * 1.05, 0.0, 0.80) * smoothstep(0.0, 0.18, torn));
	}
	float streak = smoothstep(0.55, 0.78, texture(cloud, vec2(x * 0.0028, d * 0.022)).r) * smoothstep(120.0, 520.0, abs(flow)) * exp(-d * 0.030);
	c = mix(c, vec3(0.86, 0.94, 0.90) * mix(0.55, 1.0, life), clamp(streak * 0.9 + exp(-d * 0.55) * (0.52 + 0.5 * clamp(abs(lean) * 1.5, 0.0, 0.8)), 0.0, 1.0));
	COLOR = vec4(c, 1.0);
}
