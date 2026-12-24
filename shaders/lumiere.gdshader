shader_type canvas_item;
render_mode unshaded, blend_add;
varying flat vec3 c;
void vertex() { c = COLOR.rgb; }
void fragment() { float d = length(UV * 2.0 - 1.0); float f = max(1.0 - d * d, 0.0); f = f * f / (1.0 + d * d * 5.0); COLOR = vec4(c * f * 0.75, 1.0); }
