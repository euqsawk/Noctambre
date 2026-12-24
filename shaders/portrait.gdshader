shader_type canvas_item;
render_mode unshaded;
#include "tissu.gdshaderinc"
// Le heros en grand, aux couleurs de son stuff.
uniform sampler2D t_heros : filter_linear_mipmap, repeat_disable; uniform float image = 0.0; uniform vec3 chapeau = vec3(0.2, 0.42, 0.95); uniform vec3 robe = vec3(0.2, 0.42, 0.95);
void fragment() { vec4 c = texture(t_heros, (vec2(floor(image), 0.0) + clamp(UV, 0.004, 0.996)) / vec2(8.0, 2.0)); COLOR = vec4(teindre(c.rgb, UV, chapeau, robe), c.a); }
