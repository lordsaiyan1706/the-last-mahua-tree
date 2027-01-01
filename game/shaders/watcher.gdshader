shader_type canvas_item;
// The Watcher's skin. The game hands over, for every point of a bent ribbon, which way its side looks (COLOR.rg) and how much of the ribbon is painted there (COLOR.b):
// so the body is round, the light of the glade falls on whatever is uppermost, however it winds, and its own belly lies in shadow.
uniform vec2 sun = vec2(-0.45, -0.89);          // where the light comes from
uniform vec3 warm : source_color = vec3(1.0, 0.86, 0.60);
uniform vec3 cool : source_color = vec3(0.30, 0.42, 0.50);
uniform vec3 mist : source_color = vec3(0.35, 0.50, 0.50);
uniform float haze = 0.0;                        // far away: it goes into the colour of the distance
uniform float still = 0.0;                       // asleep in the dark: hardly any shape, hardly any pattern
uniform float awake = 1.0;                       // 0 an old faded painting .. 1 alive
uniform float along = 0.0;                       // where on the body this part begins, 0 head .. 1 tip of the tail
uniform float share = 1.0;                       // and how much of it it is
uniform float glow = 0.0;                        // it has noticed something: the gold in it lights up
uniform float dark = 0.0;                        // in a memory: a shadow, with only a little gold left in its veins
uniform float beat = 0.0;                        // its slow pulse, 0..1, from the head to the tail
uniform float shape = 0.0;                       // only its outline, far off: no pattern, no gold, no light
uniform float flat_part = 0.0;                   // a hand or the head: not a ribbon, no roundness from the points
varying vec3 way;

void vertex() { way = COLOR.rgb; COLOR = vec4(1.0); }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float at = along + share * UV.x;
	float across = clamp((UV.y * 2.0 - 1.0) / max(way.b, 0.05), -1.0, 1.0);
	vec2 side = way.rg * 2.0 - 1.0;
	vec3 n = vec3(side * across, sqrt(max(0.0, 1.0 - across * across)));
	float l = mix(dot(n, normalize(vec3(sun, 0.55))), 0.62, flat_part);
	float lit = smoothstep(-0.35, 0.95, l);
	float gold = smoothstep(0.52, 0.80, c.r) * smoothstep(0.38, 0.62, c.g);        // veins, dots and the light strokes
	vec3 skin = c.rgb * mix(vec3(0.30, 0.33, 0.44), warm * 1.06, lit);
	skin *= 1.0 + 0.22 * smoothstep(0.70, 1.0, l) * (1.0 - flat_part);              // the light lies on its back
	skin += cool * 0.10 * smoothstep(0.72, 1.0, abs(across)) * (1.0 - lit) * (1.0 - flat_part);      // and a little of the wood comes back from below
	// awake: colour runs through it from the head to the tail; before that it is what is left of a picture on a wall
	float here = smoothstep(at - 0.12, at + 0.12, awake * 1.26 - 0.12);
	float grey = dot(c.rgb, vec3(0.35, 0.50, 0.15));
	vec3 faded = mix(vec3(grey * 0.8 + 0.06), c.rgb, 0.42) * mix(vec3(0.40, 0.42, 0.44), vec3(0.78, 0.74, 0.66), lit);
	skin = mix(faded, skin, here);
	float front = exp(-pow((at - (awake * 1.26 - 0.12)) * 11.0, 2.0)) * step(0.001, awake) * step(awake, 0.999);
	float pulse = exp(-pow((fract(at - beat + 0.5) - 0.5) * 7.0, 2.0));
	skin += vec3(1.0, 0.62, 0.22) * gold * (front * 1.5 + here * (0.10 * pulse + glow * (0.35 + 0.55 * pulse)));
	vec3 shadow = vec3(0.012, 0.010, 0.032) * (0.7 + 1.5 * lit) + vec3(0.20, 0.105, 0.03) * gold * (0.35 + 0.65 * lit) + vec3(1.0, 0.30, 0.10) * gold * glow * (0.3 + 0.5 * pulse);
	skin = mix(skin, shadow, dark * 0.94);
	c.rgb = mix(skin, mist * (0.75 + 0.35 * lit * (1.0 - 0.75 * still)) + gold * mix(0.05, 0.006, still), haze);
	c.rgb = mix(c.rgb, mist, shape);
	COLOR = c;
}
