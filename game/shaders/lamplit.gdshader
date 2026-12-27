shader_type canvas_item;
// The grandmother's wall, and whoever stands before it. Paint can grow, go grey from one side, and be eaten; a lamp lights it all.
uniform float grown : hint_range(0.0, 1.0) = 1.0;
uniform float drain = 1e7;                  // world x: to the right of it the colour is gone
uniform float eaten : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
uniform vec4 lamp = vec4(0.0, 0.0, 700.0, 0.0);      // world x and y, reach, power
uniform float night : hint_range(0.0, 1.0) = 0.0;
uniform float soft = 0.0;                   // how much of its left side comes out of nothing
uniform float shine = 0.0;                  // its own light
varying vec2 world;
varying vec4 tone;                          // what the scene does to its modulate

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; tone = COLOR; }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float edge = UV.x + 0.03 * sin(UV.y * 31.0) + 0.02 * sin(UV.y * 83.0);
	float g = grown * 1.2 - 0.06;
	float tip = exp(-abs(edge - g) * 26.0) * step(0.001, grown) * (1.0 - step(0.999, grown));
	c.a *= grown >= 0.999 ? 1.0 : 1.0 - smoothstep(g - 0.02, g + 0.02, edge);
	c.a *= soft > 0.0 ? smoothstep(0.0, soft, UV.x + 0.02 * sin(UV.y * 60.0)) : 1.0;
	float gone = smoothstep(drain - 60.0, drain + 340.0, world.x + 40.0 * sin(world.y * 0.02));
	float grey = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	c.rgb = mix(c.rgb, vec3(grey) * vec3(0.72, 0.76, 0.82), gone * 0.94);
	float n = texture(cloud, world * 0.0021).r * 0.65 + texture(cloud, world * 0.0083).r * 0.35;
	float bite = eaten * 1.3 - 0.15;
	c.a *= eaten <= 0.0 ? 1.0 : smoothstep(bite - 0.02, bite + 0.03, n);
	c.rgb += vec3(0.9, 0.8, 0.6) * exp(-abs(n - bite) * 60.0) * step(0.001, eaten) * 0.35;
	float d = length((world - lamp.xy) * vec2(1.0, 1.15)) / lamp.z;
	vec3 light = mix(vec3(1.0), vec3(0.055, 0.080, 0.150), night) + vec3(1.02, 0.74, 0.46) * lamp.w * exp(-d * d * 2.4);
	c.rgb = c.rgb * light + vec3(1.6, 0.8, 0.2) * tip + c.rgb * shine;
	COLOR = c * tone;
}
