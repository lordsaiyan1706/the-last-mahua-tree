shader_type canvas_item;
// Everything in the village. When the fading comes, a front moves over it from the forest side: paint goes grey and thin, cloth and clay go dull.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
global uniform vec2 sun_on_screen;
global uniform float village_wave;          // world x: to the right of it, the colour is gone
global uniform float village_night;         // 0 day, 1 night
uniform float haze = 0.0;
uniform float keep = 0.35;                  // how much colour is left afterwards
uniform float thin = 0.0;                   // how far paint wears off
uniform float sway = 0.0;                   // px at the top
varying vec2 world;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 at = UV + vec2(sin(TIME * 1.1 + world.x * 0.004) * sway * (1.0 - UV.y) * (1.0 - UV.y), 0.0) * TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, at);
	float gone = smoothstep(village_wave - 60.0, village_wave + 420.0, world.x + 40.0 * sin(world.y * 0.03));
	float tip = exp(-abs(world.x - village_wave - 60.0) * 0.012) * step(village_wave, 900000.0);
	float g = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	c.rgb = mix(c.rgb, mix(vec3(g) * vec3(0.80, 0.82, 0.86), c.rgb, keep), gone);
	c.a *= 1.0 - thin * gone;
	c.rgb += vec3(0.9, 0.6, 0.3) * tip * 0.10 * thin;
	c.rgb *= mix(vec3(1.0), vec3(0.16, 0.22, 0.36), village_night);
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float glow = exp(-length((SCREEN_UV - sun_on_screen) * vec2(aspect, 1.0)) * 1.9);
	c.rgb = mix(c.rgb, mix(haze_away.rgb, haze_near_sun.rgb, glow), clamp(haze + glow * 0.05, 0.0, 1.0));
	COLOR = c;
}
