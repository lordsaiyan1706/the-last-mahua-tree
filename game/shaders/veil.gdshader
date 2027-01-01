shader_type canvas_item;
// Mist that lies in the forest as a thing of its own (0.84): it rests on the ground, thins out with height, goes with the wind and is driven by a gust,
// shines where the sun or a lamp is in it, and parts where she runs. Several of these stand one behind the other, between the rows of trees (src/veil.gd).
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform sampler2D light_map : filter_linear, repeat_disable;
global uniform float light_on;
global uniform sampler2D land_map : filter_linear, repeat_disable;
global uniform vec2 land_span;
global uniform float wall_on;              // 0 near Baghdev: there the air is as it always was
global uniform vec3 walker;
global uniform vec3 wind_now;
global uniform vec4 gust_a;
global uniform vec4 gust_b;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform vec2 eye;                          // where the camera is: a row further back goes by more slowly
uniform float depth = 0.0;                 // as in the rows of trees: 0 where she is, 0.8 far away
uniform float density = 0.5;
uniform float high = 260.0;                // px in which it thins out to a third
uniform float lift = 0.0;                  // px it begins above the ground
uniform float below = 340.0;               // px it reaches into the ground: nothing for the row in front, or the earth would be pale
uniform float parts = 0.0;                 // does it part before her?
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

float driven(vec4 g, float x) { float t = (g.x - x) * g.y / 1500.0; return g.z * smoothstep(-0.2, 0.5, t) * (1.0 - smoothstep(g.w, g.w + 2.6, t)); }

void fragment() {
	vec2 w = vec2(world.x - eye.x * depth, world.y - (eye.y - 1080.0) * depth * 0.55);
	float gust = driven(gust_a, world.x) * gust_a.y + driven(gust_b, world.x) * gust_b.y;
	vec2 to = world - walker.xy + vec2(0.0, 62.0);
	float near = parts * exp(-dot(to * vec2(1.0, 1.35), to * vec2(1.0, 1.35)) / 42000.0);
	vec2 p = w * vec2(0.00060, 0.00118) + vec2(-wind_now.z * 0.00034 - gust * 0.10, TIME * 0.004);
	p += near * (0.10 + 0.25 * walker.z) * vec2(-to.y, to.x) * 0.0016;           // it curls round her
	vec2 warp = vec2(texture(cloud, p * 0.7 + vec2(TIME * 0.0030, 0.0)).r, texture(cloud, p * 0.7 + vec2(0.37, 0.61 - TIME * 0.0022)).r) - 0.5;
	float n = texture(cloud, p + warp * 0.34).r * 0.58 + texture(cloud, p * 2.3 - warp * 0.5 + vec2(-TIME * 0.006, 0.21)).r * 0.28 + texture(cloud, p * 5.1 + warp).r * 0.14;
	float ground = texture(land_map, vec2((world.x - land_span.x) / max(1.0, land_span.y), 0.5)).r;
	float over = ground - lift - world.y + 90.0 * (n - 0.5);                      // its upper side is uneven, as that of a cloud
	float body = exp(-max(over, 0.0) / high) * smoothstep(-below, -below * 0.12, over);
	float edge = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.92, 1.0, UV.x));
	float thick = smoothstep(0.34, 0.70, n + 0.10 * body) * body * density * (1.0 - 0.80 * near * (0.35 + 0.65 * walker.z));
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float glow = exp(-length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0)) * 2.3);
	float rim = clamp((texture(cloud, p + warp * 0.34 + vec2(0.012, -0.020)).r - texture(cloud, p + warp * 0.34).r) * 2.6, -0.4, 1.0);          // the side of a swell that looks to the sun is lighter: that is what gives it a body
	vec3 lit = texture(light_map, SCREEN_UV).rgb * light_on;
	COLOR = vec4(mix(haze_away.rgb * 1.5, haze_near_sun.rgb, clamp(0.10 + 0.62 * glow + 0.30 * rim, 0.0, 1.0)) + lit * 0.75, clamp(thick * edge, 0.0, 0.92) * wall_on);
}
