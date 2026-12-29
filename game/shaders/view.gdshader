shader_type canvas_item;
// The land seen from the crown. Right of the wave it has its colours, left of it it is still grey; blossom is only there where the wave has been.
global uniform vec4 haze_near_sun : source_color;
global uniform vec4 haze_away : source_color;
uniform float wave = 1e7;                    // world x
uniform bool dying = false;                  // the other way round (Chapter 1): the colours are still left of it, and gone right of it
uniform bool blossom = false;                // this picture is what the wave brings
uniform float haze : hint_range(0.0, 1.0) = 0.2;
uniform float lit : hint_range(0.0, 1.0) = 0.0;      // she is looking at it
varying vec2 world;
varying vec4 tone;

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; tone = COLOR; }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float at = world.x + 70.0 * sin(world.y * 0.013) + 40.0 * sin(world.y * 0.041 + world.x * 0.008);
	float here = smoothstep(wave - 60.0, wave + 260.0, at);
	if (dying) here = 1.0 - smoothstep(wave - 700.0, wave + 700.0, at);
	float tip = dying ? 0.0 : exp(-abs(at - wave - 90.0) * 0.011);
	if (blossom) c.a *= here;
	else c.rgb = mix(vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))) * vec3(0.80, 0.86, 0.96), c.rgb, here);
	c.rgb = mix(c.rgb, mix(haze_away.rgb, haze_near_sun.rgb, 0.62), haze * (1.0 - 0.75 * lit));
	c.rgb += c.rgb * lit * 0.55 + haze_near_sun.rgb * tip * 0.55;
	COLOR = c * tone;
}
