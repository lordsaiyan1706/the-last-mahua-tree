shader_type canvas_item;
// Lens blur is not done here: far and near-lens pieces have small, pre-blurred pictures (name_far, _mid, _soft).
// One shader for every natural piece: distance haze, wind, and bending as she walks by.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform vec4 gust_a;                // the two last gusts (air_of.gd): where the front is, which way, how strong, how many seconds it lasts
global uniform vec4 gust_b;
global uniform vec3 wind_now;              // the breeze: how strong, which way, how far the air has gone by
global uniform vec4 draft;                 // a wind that stays where it is: x, y, half width, strength and way
global uniform sampler2D stir_map : filter_linear, repeat_enable;       // what she has pushed aside (stir.gd)
global uniform float stir_wide;
instance uniform vec4 own = vec4(0.0);     // what this plant is made of (flora.gd): swing, rest, bend, held
instance uniform vec4 more = vec4(0.0);    // late, tip, tremble, where in its swing
instance uniform vec4 form = vec4(0.0);    // unlike, twist, round, hangs
global uniform sampler2D life_map : filter_linear, repeat_disable;
global uniform sampler2D light_map : filter_linear, repeat_disable;      // what shines here, as the camera sees it (src/light.gd)
global uniform float light_on;
global uniform vec4 dusk : source_color;    // the colour that shadows have in this place, and how deep they are
global uniform sampler2D land_map : filter_linear, repeat_disable;       // how high the ground is at every x (world.gd)
global uniform vec2 land_span;             // where that begins, how wide it is
global uniform float wall_on;              // how far the forest is her grandmother's wall here (0 near Baghdev)
global uniform vec3 walker;                // world x, y, and how fast she is moving (0..1)
global uniform vec4 thump;                 // where she last landed: world x, y, seconds ago, how hard
instance uniform float mass = 0.0;         // 1 earth, 2 bark, 3 a log or a bough: what is dark inside and lit only at its edge (flora.gd)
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
varying vec4 pull;                         // how far it leans: where it is held, at its free end; how the air shakes it; its twist

// A weight on a spring that is pushed from one moment on: it goes too far, comes back, and rests where the wind holds it.
float push_on(float t, float w, float z) {
	if (t <= 0.0) return 0.0;
	float d = w * sqrt(1.0 - z * z);
	return 1.0 - exp(-z * w * t) * (cos(d * t) + z / sqrt(1.0 - z * z) * sin(d * t));
}

// And let go again: it swings back through the middle. Long and light things go on for a while.
float gusted(vec4 g, float x, float late, float w, float z) {
	float t = (g.x - x) * g.y / 1500.0 - late;
	return g.y * g.z * (push_on(t, w, z) - push_on(t - g.w, w, z));
}

// How far bark that is turned this way (1 right .. -1 left) looks to the sun. Passing the sun it changes sides slowly: what stands before it has a little of both (0.81; a switch here cut wide trunks in two)
float facing(float turned, float at) {
	float way = clamp((sun_on_screen.x - at) / 0.26, -1.0, 1.0); way *= 1.5 - 0.5 * way * way;
	return max(0.0, turned * way) + 0.45 * abs(turned) * (1.0 - abs(way));
}

float soft(float x) {                      // slow unevenness of the air, -1..1
	float i = floor(x); float f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(fract(sin(i * 127.1) * 43758.5453), fract(sin((i + 1.0) * 127.1) * 43758.5453), f) * 2.0 - 1.0;
}

void vertex() {
	tone = COLOR;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	pull = vec4(0.0);
	float w = own.x > 0.0 ? own.x : 3.0;
	if (own.x > 0.0 || wind > 0.0) {
		float z = own.x > 0.0 ? own.y : 0.2;
		float x = world.x;
		// the breeze: patches of moving air go by. A heavy thing notices only the large ones, and late
		float heavy = 420.0 + 900.0 / w;
		float gone = x - wind_now.z + more.x * 400.0 * wind_now.y;
		float air = 0.55 + 0.45 * soft(gone / heavy);
		float swing = sin(TIME * w * 0.62 + more.w + x * 0.0012) * (0.5 + 0.5 * soft(gone / (heavy * 0.7) + 31.0));
		float lean = wind_now.x * (wind_now.y * air * 0.46 + swing * 0.42);
		float tip = wind_now.x * (wind_now.y * air * 0.46 + sin(TIME * w * 0.62 + more.w + x * 0.0012 - more.y * w) * (0.5 + 0.5 * soft(gone / (heavy * 0.7) + 31.0)) * 0.48);
		// the gusts
		lean += gusted(gust_a, x, more.x, w, z) + gusted(gust_b, x, more.x, w, z);
		tip += gusted(gust_a, x, more.x + more.y, w, z) + gusted(gust_b, x, more.x + more.y, w, z);
		// the wind that stays in its place
		float in_it = draft.w * exp(-pow((x - draft.x) / max(1.0, draft.z * 1.15), 4.0)) * exp(-pow((world.y - draft.y) / 900.0, 2.0));
		lean += in_it * (0.75 + 0.25 * sin(TIME * w * 0.9 + more.w));
		tip += in_it * (0.75 + 0.25 * sin(TIME * w * 0.9 + more.w - more.y * w));
		float ta = (gust_a.x - x) * gust_a.y / 1500.0 - more.x * 0.6;
		float tb = (gust_b.x - x) * gust_b.y / 1500.0 - more.x * 0.6;
		float shake = wind_now.x * 0.34 * air + abs(in_it) * 0.9
			+ gust_a.z * smoothstep(-0.1, 0.25, ta) * (1.0 - smoothstep(gust_a.w, gust_a.w + 1.6, ta))
			+ gust_b.z * smoothstep(-0.1, 0.25, tb) * (1.0 - smoothstep(gust_b.w, gust_b.w + 1.6, tb));
		pull = vec4(lean, tip, shake, form.y * sin(TIME * w * 0.47 + more.w * 1.7) * (0.25 + shake));
	}
}

float wave(float turns) {                  // goes to and fro as a sine does, without asking for one: this runs for every pixel
	float x = abs(fract(turns) * 2.0 - 1.0);
	return x * x * (6.0 - 4.0 * x) - 1.0;
}

float hash1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// One row of the wall: dots, or short strokes, put down one after the other by a hand. off: px from the row. along: px along it
float row_of(float off, float along, float n, float px) {
	float kind = mod(n, 4.0);
	float gap = kind == 1.0 ? 15.0 : (kind == 3.0 ? 30.0 : 21.0);
	float i = floor(along / gap);
	float h = hash1(vec2(i, n * 7.0 + 3.0));
	vec2 p = vec2((fract(along / gap) - 0.5) * gap + (h - 0.5) * 3.0, off + (hash1(vec2(i, n + 41.0)) - 0.5) * 2.6);
	float size = (kind == 1.0 ? 2.5 : (kind == 3.0 ? 5.6 : 3.9)) * (0.82 + 0.36 * h);
	if (kind == 2.0) p.x = max(abs(p.x) - 5.0, 0.0);                  // a stroke
	float d = length(p) - size * (kind == 2.0 ? 0.62 : 1.0);
	return 1.0 - smoothstep(-px, px, d);
}

vec3 wall_colour(float n) {                // cream, ochre, red earth, leaf: what the walls are painted with. Never turquoise: that is the resting places'
	float k = mod(n, 5.0);
	return k == 1.0 ? vec3(0.86, 0.44, 0.10) : (k == 3.0 ? vec3(0.66, 0.15, 0.07) : (k == 4.0 ? vec3(0.34, 0.46, 0.12) : vec3(0.92, 0.80, 0.58)));
}

void fragment() {
	vec2 at = UV;
	bool lives = own.x > 0.0;
	if (wind + bend > 0.0 || lives && own.z != 0.0) {                    // bark, earth and stone do not move: they need not be asked
		float reach = lives ? (form.w > 0.5 ? UV.y : 1.0 - UV.y) : abs(UV.y - anchor);
		reach = clamp((reach - own.w) / (1.0 - own.w), 0.0, 1.0);
		float curve = form.w > 0.5 ? mix(reach, reach * reach, 0.45) : reach * (0.25 + 0.75 * reach);        // what stands bends most at the top, what hangs swings from above
		float full = lives ? own.z : wind * 1.6;
		// no blade is like the next: one gives more, one less, and not at the same time
		float unlike = form.x == 0.0 ? 0.0 : form.x * (0.6 * wave(world.x * 0.0072 + more.w) + 0.4 * wave(world.x * 0.0165 + world.y * 0.0018 + more.w));
		float lean = mix(pull.x, pull.y, reach) * (1.0 + unlike) * full;
		// leaves tremble in groups; the group next to it is somewhere else in its trembling
		vec2 trembles = vec2(0.0);
		if (pull.z * more.z > 0.15) {
			float group = world.x * 0.0067 + 0.6 * wave(world.y * 0.0027 + world.x * 0.001) + more.w;
			trembles = vec2(wave(TIME * (0.33 + 0.057 * own.x) + group), 0.7 * wave(TIME * 0.43 + group * 1.55)) * more.z * pull.z * min(1.0, reach * 2.2);
		}
		float give = 0.0;
		if (form.w > 1.5) {                     // what hangs: she brushes it aside, and it swings after her
			vec3 stirred = texture(stir_map, vec2(world.x / stir_wide, 0.5)).rgb;
			float level_ = (world.y - stirred.b + 110.0) / 170.0;
			give = stirred.g * exp(-level_ * level_) * abs(own.z) * 1.5 * sign(own.z);
		} else if (bend > 0.0) {                       // only what she can touch gives way to her
			vec3 stirred = texture(stir_map, vec2(world.x / stir_wide, 0.5)).rgb;
			float level_ = (world.y - stirred.b + 40.0) / 150.0;
			give = mix(stirred.r, stirred.g, step(own.x, 4.0) * step(0.1, own.x)) * exp(-level_ * level_) * bend * (1.0 + 0.5 * unlike) * (own.z < 0.0 ? -1.0 : 1.0);
		}
		vec2 d = vec2((lean + give) * curve, 0.0) + trembles;
		d.y += (form.w > 0.5 ? -1.0 : 1.0) * abs(lean + give) * curve * 0.22;         // what bends gets shorter
		at = UV - d * TEXTURE_PIXEL_SIZE;
		if (form.y > 0.0) at.x = 0.5 + (at.x - 0.5) / max(0.6, 1.0 - abs(pull.w) * reach);          // it turns a little on its own stem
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
	float back = max(quiet, smoothstep(0.16, 0.42, haze));
	float under = 0.0;                          // px below the surface
	float turn_ = 0.0;                          // 1 where bark faces the sun, -1 where it turns away
	if (mass > 0.5) {
		// 0.76: dark is the ground, light is the event. The body of earth and bark lies in the dark; only what faces the light has it. And the fire in the brown is hers alone
		float hot = max(0.0, c.r - 1.22 * c.g);
		c.r -= hot * (mass > 4.5 ? 0.45 : 0.66) * wall_on;
		float lit_edge = 1.0;
		if (mass < 1.5) {
			under = world.y - texture(land_map, vec2((world.x - land_span.x) / land_span.y, 0.5)).r;
			lit_edge = exp(-max(under - 2.0, 0.0) / 30.0) + 0.16 * exp(-max(under, 0.0) / 170.0);
		} else if (mass > 4.5) lit_edge = 0.10 + 0.9 * smoothstep(0.16, 0.50, dot(c.rgb, vec3(0.3, 0.55, 0.15)));       // crowns: the leaves that have the sun, and the dark between them
		else if (mass > 3.5) lit_edge = smoothstep(0.10, 0.36, dot(c.rgb, vec3(0.3, 0.55, 0.15))) * 0.8;       // old roots, stumps: what is light in the painting stays so
		else if (mass > 2.5) lit_edge = 0.80 * smoothstep(0.58, 0.08, UV.y);
		else {
			float soft_ = log2(0.085 / TEXTURE_PIXEL_SIZE.x);          // a very soft copy of its own outline: so light turns into shadow as it does on something round
			turn_ = clamp((textureLod(TEXTURE, at - vec2(0.075, 0.0), soft_).a - textureLod(TEXTURE, at + vec2(0.075, 0.0), soft_).a) * 1.25, -1.0, 1.0) * sign(form.z + 0.001);
			lit_edge = pow(facing(turn_, SCREEN_UV.x), 1.4) * 1.25;
		}
		c.rgb *= mix(1.0, mix(mix(0.24, 1.12, clamp(lit_edge, 0.0, 1.0)), 1.0, back), wall_on);
	}
	// what shines near it: lamps, the sun on the ground, the eye of the Watcher
	vec3 lit = texture(light_map, SCREEN_UV).rgb * light_on;
	c.rgb += c.rgb * lit * 2.4 * (1.0 - haze);
	// 0.70: what she walks on takes the light, what stands behind is a shape. Light has the colour of the sun of this place
	vec3 sun = haze_near_sun.rgb / max(0.05, max(haze_near_sun.r, max(haze_near_sun.g, haze_near_sun.b)));
	float now = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	c.rgb *= mix(mix(0.62, 1.10, smoothstep(0.02, 0.26, now)), 1.0, back);
	c.rgb *= mix(vec3(1.0), sun * 1.16, 0.55 * smoothstep(0.10, 0.42, now) * (1.0 - back));
	vec3 shape = haze_away.rgb * 0.36 + mix(vec3(now), c.rgb, 0.30) * mix(vec3(1.0), haze_away.rgb / max(0.02, max(haze_away.r, max(haze_away.g, haze_away.b))), 0.75) * 0.165;
	c.rgb = mix(c.rgb, shape, back * 0.94);
	if (own.x > 2.5 && form.w < 0.5) c.rgb *= 1.0 - 0.42 * smoothstep(0.66, 1.0, UV.y) * (1.0 - back);          // what grows out of the ground is dark at its foot
	if (mass > 1.5 && mass < 2.5) {
		float side = facing(turn_, SCREEN_UV.x);
		c.rgb += haze_near_sun.rgb * back * 0.13 * max(0.0, side) * c.a;          // far back too: the air lies on the side it comes from
		c.rgb *= 1.0 - 0.40 * smoothstep(0.80, 0.985, UV.y) * (1.0 - 0.5 * haze);
	}
	// The wall. In the dark of the earth and of the trees lie the rows of dots that her grandmother painted: light brings them out, hers, a lamp's, and the ring of a landing
	if (mass > 0.5 && mass < 2.5 && wall_on > 0.0) {
		float away_ = length((world - walker.xy + vec2(0.0, 70.0)) * vec2(1.0, 1.15));
		float ragged = 34.0 * sin(world.x * 0.019 + world.y * 0.027) + 22.0 * sin(world.y * 0.061 - world.x * 0.043);
		float shown = 1.0 - smoothstep(150.0, 400.0 + 130.0 * walker.z, away_ + ragged);
		float ring = length(world - thump.xy) - 60.0 - thump.z * 760.0;
		shown = max(shown, exp(-ring * ring / 9000.0) * exp(-thump.z * 2.1) * thump.w * 1.5);
		shown = max(shown * (1.0 - back), min(1.0, dot(lit, vec3(0.5)) * 1.5) * (1.0 - back));
		shown = max(shown, mix(0.05, 0.16, back)) * wall_on;
		float px = max(fwidth(world.x), 0.6);
		float off; float along; float n; float wide = 1.0;
		if (mass < 1.5) {                       // rows that follow the ground
			float deep = under + 7.0 * sin(world.x * 0.0061) + 3.0 * sin(world.x * 0.021) - 42.0;
			n = floor(deep / 33.0); off = (fract(deep / 33.0) - 0.5) * 33.0; along = world.x;
			wide = step(0.0, deep) * (1.0 - smoothstep(7.0, 12.0, n)) * step(0.5, mod(n + 1.0, 5.0));          // four rows, then a breath
			n += 1.0;
		} else {                                // rows that run up the tree and bend with it
			float s_ = turn_ * 3.5;
			float per = max(length(vec2(dFdx(s_), dFdy(s_))), 0.0004);
			n = floor(s_ + 0.5); off = (s_ - n) / per * px; along = world.y;
			wide = step(abs(turn_), 0.95) * smoothstep(0.9, 0.97, c.a) * smoothstep(0.016, 0.026, per / px);          // where the trunk is flat to the eye there is no row
			n += 4.0;
		}
		float ink_ = row_of(off, along, n, px) * wide;
		vec3 paint = mix(wall_colour(n), haze_near_sun.rgb * 0.8, back);
		c.rgb = mix(c.rgb, paint * mix(0.92, 0.5, back) * (0.55 + 0.45 * shown) + paint * lit * 0.5, ink_ * shown);
	}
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
