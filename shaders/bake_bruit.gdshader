shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
void fragment() { COLOR = vec4(tfbm(UV * 4.0, 4.0) * 1.05, tfbm(UV * 6.0 + 37.0, 6.0) * 1.05, smoothstep(0.25, 0.0, tvoro(UV * 14.0, 14.0).x) * tnoise(UV * 28.0, 28.0) + 0.35 * tnoise(UV * 60.0, 60.0), 1.0); }
