shader_type canvas_item;
// The last step: the finished picture onto the glass (src/screen.gd). Enlarged smoothly, a little crisper than plain smoothing, and as bright as wanted.
uniform float bright = 1.0;                 // 1: as painted. The darks move most, white stays white
uniform float crisp = 0.0;                  // 0..1, for a picture with fewer pixels than the screen
uniform bool linear = false;                // the picture was mixed in linear light (hdr_2d): it has to be turned back for the screen

void fragment() {
	vec2 p = TEXTURE_PIXEL_SIZE;
	vec3 c = textureLod(TEXTURE, UV, 0.0).rgb;
	if (crisp > 0.0) {
		vec3 n = textureLod(TEXTURE, UV + vec2(0.0, -p.y), 0.0).rgb, s = textureLod(TEXTURE, UV + vec2(0.0, p.y), 0.0).rgb;
		vec3 w = textureLod(TEXTURE, UV + vec2(-p.x, 0.0), 0.0).rgb, e = textureLod(TEXTURE, UV + vec2(p.x, 0.0), 0.0).rgb;
		vec3 low = min(c, min(min(n, s), min(w, e))), high = max(c, max(max(n, s), max(w, e)));
		c = clamp(c + (c - (n + s + w + e) * 0.25) * crisp, low, high);          // never brighter or darker than what is there: no halos
	}
	c = clamp(c, vec3(0.0), vec3(1.0));
	if (linear) c = mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, lessThan(c, vec3(0.0031308)));
	COLOR = vec4(pow(max(c, vec3(0.0)), vec3(1.0 / bright)), 1.0);
}
