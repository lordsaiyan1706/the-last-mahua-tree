shader_type canvas_item;
// A painting of something round, turned a few degrees further than it was painted: what is near its middle moves most, its outline not at all.
// So one painting of her passes into the next without a step (puppet.gd, docs/characters/TURNING.md).
instance uniform vec4 part = vec4(0.0);          // its place in the picture: from, to, in pixels of it
instance uniform vec3 form = vec3(0.0, 1.0, 0.0);// where its middle is, half its width, how far that middle stands before her axis
instance uniform float turn = 0.0;               // radians
varying vec4 tone;

void vertex() { tone = COLOR; }

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float x = p.x - part.x - form.x;
	float out_ = sqrt(max(0.0, form.y * form.y - x * x));
	float near = out_ + form.z * smoothstep(0.0, form.y * 0.5, out_);
	vec4 own = texture(TEXTURE, UV);
	p.x = clamp(p.x + near * turn, part.x + 0.5, part.z - 0.5);
	vec4 moved = texture(TEXTURE, p * TEXTURE_PIXEL_SIZE);
	COLOR = vec4(mix(own.rgb, moved.rgb, moved.a), own.a) * tone;          // her outline is painted: it stays
}
