shader_type canvas_item;
// What the Fade has touched: its colour is gone, and dark cracks run over it. grey: how far. It leaves from one side to the other, not everywhere at once.
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
instance uniform float grey = 1.0;
instance uniform vec2 from = vec2(0.0);       // where this piece lies on him: so that the cracks go on over all of him
varying vec2 at;

void vertex() { at = VERTEX + from; }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float n = texture(cloud, at * 0.0016).r;
	float here = smoothstep(0.0, 0.22, grey * 1.25 - n * 0.9 + 0.06 * (grey - 0.5));
	float l = dot(c.rgb, vec3(0.3, 0.56, 0.14));
	vec3 ash = mix(vec3(0.20, 0.20, 0.235), vec3(0.62, 0.61, 0.60), smoothstep(0.02, 0.85, l)) * c.a;
	float crack = smoothstep(0.030, 0.0, abs(texture(cloud, at * 0.0042).r - 0.5)) * here;
	ash *= 1.0 - 0.55 * crack;
	float line = smoothstep(0.10, 0.0, abs(here - 0.5)) * step(0.01, grey) * step(grey, 0.99);          // the edge along which his colour comes back glows
	COLOR = vec4(mix(c.rgb, ash, here) + vec3(1.0, 0.66, 0.26) * line * 0.7 * c.a, c.a);
}
