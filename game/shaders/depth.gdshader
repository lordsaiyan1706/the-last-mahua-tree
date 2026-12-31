shader_type canvas_item;
// Lens blur is not done here: far and near-lens pieces have small, pre-blurred pictures (name_far, _mid, _soft).
// One shader for every natural piece: distance haze, wind, and bending as she walks by.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform vec3 walker;                 // world x, y, and how fast she is moving (0..1)
global uniform vec4 thump;                 // where she last landed: world x, y, seconds ago, how hard
global uniform vec2 gust;                  // the wind that is passing (place.gd): where its front is, world x, and how strong
global uniform sampler2D life_map : filter_linear, repeat_disable;
global uniform sampler2D light_map : filter_linear, repeat_disable;      // what shines here, as the camera sees it (src/light.gd)
global uniform float light_on;
global uniform vec4 dusk : source_color;    // the colour that shadows have in this place, and how deep they are
global uniform vec3 life_span;             // where the map begins, how wide it is, how far it counts (see bloom.gd)
uniform float haze : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float wind = 0.0;                   // px at the free end
uniform float anchor = 1.0;                 // UV.y that stays still (0 for hanging things)
uniform float bend = 0.0;                   // px of give when she passes
uniform float quiet : hint_range(0.0, 1.0) = 0.0;       // how far it steps back into a shape in the mist: far planes do by themselves
uniform float sink = 0.0;                   // fade the foot into mist
uniform float crest = 0.0;                  // lose the top in the crowns: 1 over almost a third of it, 0.35 only its cut end
uniform float flank = 0.0;                  // and both sides, raggedly: where a painting would end in a straight line
uniform float figures = 0.0;               // how far the painted figures step back while the forest is faded: they brighten with it
uniform float toned = 0.0;                  // 1: heed the colour the node is given
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
varying vec2 world;
varying vec4 tone;
varying float blow;                        // the gust, worked out at the corners: it is wider than any piece

void vertex() {
	tone = COLOR;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	float d_gust = (world.x - gust.x) / 1100.0;
	blow = gust.y * exp(-d_gust * d_gust);
}

void fragment() {
	vec2 at = UV;
	if (wind + bend > 0.0) {                    // bark, earth and stone do not move: they need not be asked
		float reach = abs(UV.y - anchor);
		reach *= reach;
		float sway = sin(TIME * 0.9 + world.x * 0.004) + 0.4 * sin(TIME * 2.3 + world.x * 0.013 + world.y * 0.01);
		// a gust: everything leans before it, shivers in it, and swings back behind it
		sway += blow * (1.7 + 0.5 * sin(TIME * 6.1 + world.x * 0.02 + world.y * 0.013));
		float give = 0.0;
		if (bend > 0.0) {                       // only what she can touch gives way to her
			vec2 push = world - walker.xy;
			float near = exp(-dot(push * vec2(0.022, 0.012), push * vec2(0.022, 0.012)));
			give = near * (0.4 + walker.z) * sign(push.x + 0.01);
			// a landing runs outward through the grass as a ring
			float far = length((world - thump.xy) * vec2(1.0, 1.6));
			float ring = exp(-pow((far - 20.0 - thump.z * 620.0) / 75.0, 2.0)) * exp(-thump.z * 3.4) * thump.w;
			give += ring * 1.5 * sign(push.x + 0.01);
		}
		vec2 d = vec2((sway * wind - give * bend * 1.0) * reach, sway * wind * 0.2 * reach);
		at = UV - d * vec2(-1.0, 1.0) * TEXTURE_PIXEL_SIZE;
	}
	vec4 c = texture(TEXTURE, at);
	if (c.a < 0.004) discard;                   // half of every picture is empty
	c.rgb *= tint.rgb;
	if (life_span.z > 0.0) {
		// faded until she comes; colour enters with a ragged golden edge
		float x = world.x + 46.0 * sin(world.y * 0.011 + world.x * 0.004) + 20.0 * sin(world.y * 0.037 + world.x * 0.021);
		float alive = mix(1.0, texture(life_map, vec2((x - life_span.x) / life_span.y, 0.5)).r, life_span.z);
		float grey = dot(c.rgb, vec3(0.3, 0.55, 0.15));
		c.rgb *= 1.0 - figures * smoothstep(0.34, 0.75, grey) * (1.0 - alive);
		vec3 faded = mix(vec3(grey) * vec3(0.92, 0.96, 0.80), c.rgb, 0.80) * 0.80;          // dusk over the paint, not the absence of it
		c.rgb = mix(faded, c.rgb * 1.06, smoothstep(0.15, 0.85, alive)) + vec3(1.0, 0.62, 0.20) * pow(max(0.0, 4.0 * alive * (1.0 - alive)), 3.0) * 0.26 * (0.35 + grey) * smoothstep(0.012, 0.09, grey);          // black rock stays black
	}
	// shadows sink into the colour of the place, light stays: that is where the depth of a painting comes from
	float value = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	c.rgb *= mix(vec3(1.0), dusk.rgb, dusk.a * exp(-value * 11.0));
	c.rgb *= 1.0 + 0.45 * dusk.a * smoothstep(0.05, 0.42, value);
	// what shines near it: lamps, the sun on the ground, the eye of the Watcher
	vec3 lit = texture(light_map, SCREEN_UV).rgb * light_on;
	c.rgb += c.rgb * lit * 2.4 * (1.0 - haze);
	// 0.70: what she walks on takes the light, what stands behind is a shape. Light has the colour of the sun of this place
	vec3 sun = haze_near_sun.rgb / max(0.05, max(haze_near_sun.r, max(haze_near_sun.g, haze_near_sun.b)));
	float now = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	float back = max(quiet, smoothstep(0.16, 0.42, haze));
	c.rgb *= mix(mix(0.62, 1.10, smoothstep(0.02, 0.26, now)), 1.0, back);
	c.rgb *= mix(vec3(1.0), sun * 1.16, 0.55 * smoothstep(0.10, 0.42, now) * (1.0 - back));
	vec3 shape = haze_away.rgb * 0.36 + mix(vec3(now), c.rgb, 0.30) * mix(vec3(1.0), haze_away.rgb / max(0.02, max(haze_away.r, max(haze_away.g, haze_away.b))), 0.75) * 0.165;
	c.rgb = mix(c.rgb, shape, back * 0.94);
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float glow = exp(-length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0)) * 2.9) * 0.72;
	vec3 air = mix(haze_away.rgb, haze_near_sun.rgb, glow);
	// light wraps round dark shapes standing before the sun
	float thickness = clamp(haze + glow * 0.22 * smoothstep(0.02, 0.4, haze), 0.0, 1.0);
	c.rgb = mix(c.rgb, air + lit * 0.22, thickness);                    // and the air between carries a little of it
	c.a *= opacity * tint.a * (1.0 - sink * smoothstep(0.80, 1.0, UV.y)) * (crest > 0.0 ? smoothstep(0.02, 0.02 + 0.28 * crest, UV.y + 0.04 * crest * sin(UV.x * 23.0)) : 1.0);
	c.a *= flank > 0.0 ? smoothstep(0.0, 0.022, min(UV.x, 1.0 - UV.x) - 0.055 + 0.030 * sin(UV.y * 5.3 + world.x * 0.01) * sin(UV.y * 11.7) + 0.012 * sin(UV.y * 37.0) * sin(UV.y * 8.1)) : 1.0;
	c *= mix(vec4(1.0), tone, toned);
	COLOR = c;
}
