shader_type canvas_item;
// Every natural piece: a calm dark shape with one sun behind it. Detail is pulled together so that masses read before texture,
// light catches only the edges that face the sun, and distance turns to mist. Also wind, bending as she passes, and the fading.
// Lens blur is not done here: far and near-lens pieces have small, pre-blurred pictures (name_far, _mid, _soft).
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform vec3 walker;                 // world x, y, and how fast she is moving (0..1)
global uniform vec4 thump;                 // where she last landed: world x, y, seconds ago, how hard
global uniform sampler2D life_map : filter_linear, repeat_disable;
global uniform vec3 life_span;             // where the map begins, how wide it is, how far it counts (see bloom.gd)
global uniform float fine;                 // 1: every touch of light; 0: fewer looks at the picture, for phones
uniform float haze : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float wind = 0.0;                   // px at the free end
uniform float anchor = 1.0;                 // UV.y that stays still (0 for hanging things)
uniform float bend = 0.0;                   // px of give when she passes
uniform float sink = 0.0;                   // fade the foot into mist
uniform float crest = 0.0;                  // fade the top away
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float edge = 1.0;                   // how much sun its rim catches
uniform float mass = 0.0;                   // 1: earth and rock. Lit along its top, and dark within
uniform float depthless = 0.0;              // 1: a drawn thing that must keep its own colours (the Mahua, signs)
varying vec2 world;
varying vec4 tone;                          // what the scene does to its modulate
varying flat vec2 side;                     // which way the picture's own x and y run on the screen
varying flat vec2 down;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tone = COLOR;
	vec2 a = (MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xy;
	vec2 b = (MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xy;
	side = a / max(dot(a, a), 0.0001);
	down = b / max(dot(b, b), 0.0001);
}

void fragment() {
	float reach = abs(UV.y - anchor);
	reach *= reach;
	vec2 at = UV;
	if (wind > 0.0) {
		float sway = sin(TIME * 0.7 + world.x * 0.004) + 0.4 * sin(TIME * 1.7 + world.x * 0.013 + world.y * 0.01);
		vec2 d = vec2(sway * wind, sway * wind * 0.2) * reach;
		if (bend > 0.0) {
			vec2 push = world - walker.xy;
			float give = exp(-dot(push * vec2(0.022, 0.012), push * vec2(0.022, 0.012))) * (0.4 + walker.z);
			float far = length((world - thump.xy) * vec2(1.0, 1.6));             // a landing runs outward through the grass as a ring
			give += 1.5 * exp(-pow((far - 20.0 - thump.z * 620.0) / 75.0, 2.0)) * exp(-thump.z * 3.4) * thump.w;
			d.x -= give * sign(push.x + 0.01) * bend * reach;
		}
		at -= d * vec2(-1.0, 1.0) * TEXTURE_PIXEL_SIZE;
	}
	vec4 c = texture(TEXTURE, at);
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 to_sun = (sun_on_screen - SCREEN_UV) * vec2(aspect, 1.0);
	float glow = exp(-length(to_sun) * 1.9);
	float grey = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	// pigment: earthy, and quieter the further away
	vec3 body = mix(vec3(grey), c.rgb, mix(0.62 - 0.30 * haze, 1.0, depthless)) * tint.rgb;
	body = mix(body, body * 0.40 / (0.30 + grey * 1.6) + vec3(0.004, 0.006, 0.005), (1.0 - depthless) * 0.85);
	float alive = 1.0;
	if (life_span.z > 0.0) {
		// faded until she comes; colour enters with a ragged edge
		float x = world.x + 46.0 * sin(world.y * 0.011 + world.x * 0.004) + 20.0 * sin(world.y * 0.037 + world.x * 0.021);
		alive = smoothstep(0.15, 0.85, mix(1.0, texture(life_map, vec2((x - life_span.x) / life_span.y, 0.5)).r, life_span.z));
		float g2 = dot(body, vec3(0.3, 0.55, 0.15));
		body = mix(mix(vec3(g2) * vec3(0.86, 0.95, 1.02), body, 0.22) * 0.92, body * 1.12, alive);
	}
	// the sun behind it: where this pixel is solid and the next one toward the light is not
	vec2 way = normalize(to_sun + vec2(0.0, -0.55));
	vec2 step_ = vec2(dot(way, side), dot(way, down)) * TEXTURE_PIXEL_SIZE;
	float open = haze < 0.6 || fine > 0.5 ? 1.0 - texture(TEXTURE, at + step_ * 5.0).a : 0.0;
	if (fine > 0.5) open = open * 0.65 + 0.35 * (1.0 - texture(TEXTURE, at + step_ * 13.0).a);
	if (mass > 0.0) {
		float top = 1.0 - texture(TEXTURE, at - down * TEXTURE_PIXEL_SIZE * 40.0).a;
		float under = 1.0 - texture(TEXTURE, at - down * TEXTURE_PIXEL_SIZE * 130.0).a;
		float flank = 0.0;
		if (fine > 0.5) flank = 1.0 - texture(TEXTURE, at + side * sign(to_sun.x) * TEXTURE_PIXEL_SIZE * 34.0).a;
		float g3 = dot(body, vec3(0.3, 0.55, 0.15));
		body = mix(vec3(0.0085, 0.0118, 0.0102) + body * 0.10, mix(vec3(g3), body, 0.8), clamp(0.30 * under + 0.62 * top + 0.40 * flank, 0.0, 1.0));
		grey *= 0.25 + 0.75 * max(top, flank * 0.7);
	}
	vec3 rim = haze_near_sun.rgb * open * edge * (0.34 + 0.85 * glow) * (1.0 - haze * 0.75) * mix(0.62, 1.0, alive);
	body += rim * (0.35 + grey * 1.2);
	vec3 air = mix(haze_away.rgb, haze_near_sun.rgb, glow);
	float thickness = clamp(haze + glow * 0.34 * smoothstep(0.02, 0.4, haze), 0.0, 1.0);
	c.rgb = mix(body, air, thickness);
	c.a *= opacity * tint.a * (1.0 - sink * smoothstep(0.72, 1.0, UV.y)) * (1.0 - crest * (1.0 - smoothstep(0.02, 0.30, UV.y + 0.04 * sin(UV.x * 23.0))));
	COLOR = c * tone;
}
