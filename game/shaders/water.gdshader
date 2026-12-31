shader_type canvas_item;
// Water in front of the picture: bends and tints what lies in it, mirrors what stands above it, lit from above.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
global uniform vec3 walker;
uniform float surface = 0.0;                // world y
uniform float px = 0.001;                   // one world px in screen heights
uniform float life : hint_range(0.0, 1.0) = 1.0;       // 0 grey and forgotten, 1 clear
uniform float flow = 0.0;                   // px per second to the right
uniform float mirror = 0.55;
uniform float murk = 0.0011;                // how fast the depth swallows light
uniform vec3 splash = vec3(0.0);            // world x, age in seconds, strength
uniform vec2 sunk = vec2(0.0);               // x, px: how much deeper it seems there
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float x = world.x - flow * TIME;
	float rough = 1.0 + abs(flow) * 0.0024;
	float wave = (sin(x * 0.021 + TIME * 1.3) * 3.0 + sin(x * 0.047 - TIME * 1.9) * 1.7 + sin(x * 0.009 + TIME * 0.6) * 3.0) * rough;
	float ring = abs(world.x - splash.x) - splash.y * 260.0;
	wave += splash.z * exp(-splash.y * 1.7) * 16.0 * cos(ring * 0.05) * exp(-abs(ring) * 0.016);
	float d = world.y - surface - wave;
	if (d < 0.0) discard;
	float D = d + sunk.y * exp(-max(0.0, sunk.x - world.x) / 520.0);
	float n = texture(cloud, vec2(x * 0.0016, world.y * 0.0030 + TIME * 0.03)).r;
	float m = texture(cloud, vec2(x * 0.0052 + TIME * 0.02, world.y * 0.0060 - TIME * 0.05)).r;
	vec2 bend = vec2(n - 0.5, m - 0.5) * vec2(0.020, 0.012) * smoothstep(0.0, 60.0, d);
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
	float streak = smoothstep(0.55, 0.78, texture(cloud, vec2(x * 0.0028, d * 0.022)).r) * smoothstep(120.0, 520.0, abs(flow)) * exp(-d * 0.030);
	c = mix(c, vec3(0.86, 0.94, 0.90) * mix(0.55, 1.0, life), clamp(streak * 0.9 + exp(-d * 0.45) * 0.75, 0.0, 1.0));
	COLOR = vec4(c, 1.0);
}
