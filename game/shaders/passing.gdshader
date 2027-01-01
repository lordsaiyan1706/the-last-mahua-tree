shader_type canvas_item;
// What passes close before the eye, out of focus: only its dark shape.
uniform vec4 ink : source_color = vec4(0.012, 0.018, 0.016, 1.0);
uniform float soft = 3.0;
void fragment() { COLOR = vec4(ink.rgb, smoothstep(0.10, 0.80, textureLod(TEXTURE, UV, soft).a)); }
