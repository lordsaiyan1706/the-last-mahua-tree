shader_type canvas_item;
// Lens blur is not done here: far and near-lens pieces have small, pre-blurred pictures (name_far, _mid, _soft).
// One shader for every natural piece: distance haze, wind, and bending as she walks by.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform vec3 walker;                 // world x, y, and how fast she is moving (0..1)
global uniform vec4 thump;                 // where she last landed: world x, y, seconds ago, how hard
uniform float haze : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float wind = 0.0;                   // px at the free end
uniform float anchor = 1.0;                 // UV.y that stays still (0 for hanging things)
uniform float bend = 0.0;                   // px of give when she passes
uniform float sink = 0.0;                   // fade the foot into mist
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float reach = abs(UV.y - anchor);
	reach *= reach;
	float sway = sin(TIME * 0.9 + world.x * 0.004) + 0.4 * sin(TIME * 2.3 + world.x * 0.013 + world.y * 0.01);
	vec2 push = world - walker.xy;
	float near = exp(-dot(push * vec2(0.022, 0.012), push * vec2(0.022, 0.012)));
	float give = near * (0.4 + walker.z) * sign(push.x + 0.01);
	// a landing runs outward through the grass as a ring
	float far = length((world - thump.xy) * vec2(1.0, 1.6));
	float ring = exp(-pow((far - 20.0 - thump.z * 620.0) / 75.0, 2.0)) * exp(-thump.z * 3.4) * thump.w;
	give += ring * 1.5 * sign(push.x + 0.01);
	vec2 d = vec2((sway * wind - give * bend * 1.0) * reach, sway * wind * 0.2 * reach);
	vec2 at = UV - d * vec2(-1.0, 1.0) * TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, at);
	c.rgb *= tint.rgb;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float glow = exp(-length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0)) * 1.9);
	vec3 air = mix(haze_away.rgb, haze_near_sun.rgb, glow);
	// light wraps round dark shapes standing before the sun
	float thickness = clamp(haze + glow * 0.30 * smoothstep(0.02, 0.4, haze), 0.0, 1.0);
	c.rgb = mix(c.rgb, air, thickness);
	c.a *= opacity * tint.a * (1.0 - sink * smoothstep(0.80, 1.0, UV.y));
	COLOR = c;
}
