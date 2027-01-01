shader_type canvas_item;
render_mode blend_add, unshaded;
// Light between the trunks (0.84): from every point one looks back towards the sun through the picture as it is. Where the way is open there is light in the air, where a tree
// stands in it there is the shadow of that tree. So the shafts belong to this forest and move with its rows of trees.
global uniform vec4 haze_near_sun : source_color;
global uniform vec2 sun_on_screen;
global uniform float wall_on;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float strength = 0.5;

void fragment() {
	vec2 way = (sun_on_screen + vec2(0.02, -0.34) - SCREEN_UV);          // it stands higher than its glow
	float far = length(way);
	vec2 step_ = way * min(1.0, 0.62 / max(far, 0.001)) / 30.0;
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	vec2 at = SCREEN_UV + step_ * jitter;
	float sum = 0.0;
	float weight = 1.0;
	float all = 0.0;
	for (int i = 0; i < 30; i++) {
		at += step_;
		vec3 c = textureLod(screen, clamp(at, vec2(0.002), vec2(0.998)), 0.0).rgb;
		sum += smoothstep(0.035, 0.24, dot(c, vec3(0.3, 0.55, 0.15))) * weight;
		all += weight;
		weight *= 0.955;
	}
	float open = pow(sum / all, 1.7);
	COLOR = vec4(haze_near_sun.rgb * open * strength * exp(-far * 1.1) * wall_on, 1.0);
}
