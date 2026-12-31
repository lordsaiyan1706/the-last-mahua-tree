shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
// Gold round the edge of a picture, and a slow light going along it (src/gold.gd). The picture itself is not drawn: it lies underneath.
instance uniform float on = 0.0;                                  // 0..1
instance uniform vec4 part = vec4(0.0, 0.0, 1.0, 1.0);            // which part of the texture this frame is: from, to
instance uniform float px = 1.0;                                  // so many of its pixels are one in the world
uniform vec4 gold : source_color = vec4(1.0, 0.66, 0.22, 1.0);
const float GROW = 24.0;
varying vec2 world;

void vertex() {
	vec2 side = sign(UV - (part.xy + part.zw) * 0.5);
	VERTEX += side * GROW * px;
	UV += side * GROW * px * TEXTURE_PIXEL_SIZE;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float inside(vec2 at, vec4 r) { vec2 q = step(r.xy, at) * step(at, r.zw); return q.x * q.y; }
#define THERE(at) (texture(TEXTURE, at).a * inside(at, part))

void fragment() {
	float own = THERE(UV);
	float close = 0.0;
	float far = 0.0;
	for (int i = 0; i < 10; i++) {
		float a = float(i) * 0.62832;
		vec2 d = vec2(cos(a), sin(a)) * px * TEXTURE_PIXEL_SIZE;
		vec2 e = vec2(cos(a + 0.314), sin(a + 0.314)) * px * TEXTURE_PIXEL_SIZE;
		close += THERE(UV + d * 5.0);
		far += THERE(UV + e * 13.0) * 0.6 + THERE(UV + d * 20.0) * 0.4;
	}
	close *= 0.1;
	far *= 0.1;
	float line = smoothstep(0.02, 0.45, close) * (1.0 - smoothstep(0.55, 0.98, close));
	float air = far * (1.0 - own) * 0.55 + (1.0 - far) * own * 0.30;
	float glint = pow(0.5 + 0.5 * sin((world.x * 0.7 + world.y) * 0.014 - TIME * 1.9), 6.0);
	// the line is paint, so that it can be seen in bright light too; the air round it is light
	float solid = line * 0.92 * on;
	COLOR = vec4(gold.rgb * (solid * (1.0 + 1.1 * glint) + air * on * (0.80 + 0.35 * glint)), solid);
}
