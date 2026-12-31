shader_type canvas_item;
// Darkens the corners like a lens, and the earth below the way she walks: the eye stays where she is. Toward the shadow of the place, never to black.
uniform float strength = 0.74;
uniform float floor_at = 2.0;               // how high the ground under her is on the screen, 0 top .. 1 bottom. Beyond 1: not seen
uniform float deep = 0.0;                   // how dark the earth becomes
uniform vec3 shade : source_color = vec3(0.075, 0.095, 0.085);

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 0.92);
	float corner = smoothstep(0.30, 0.74, length(p)) * strength;
	float below = smoothstep(0.05, 0.42, UV.y - floor_at) * deep;
	COLOR = vec4(shade * 0.62, 1.0 - (1.0 - corner) * (1.0 - below));
}
