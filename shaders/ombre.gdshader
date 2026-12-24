shader_type canvas_item;
render_mode unshaded;
// Ombres portees : la silhouette du personnage couchee au sol. custom.x = case, custom.w = 0 monstre, 1 decor, 2 ovale, 3 heros, 4 roi.
uniform sampler2D m_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D d_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D h_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D r_couleur : filter_linear_mipmap, repeat_disable; uniform vec3 teinte = vec3(0.05, 0.03, 0.17); uniform float force = 0.42;
varying flat vec4 inst; varying flat float op;
void vertex() { inst = INSTANCE_CUSTOM; op = COLOR.a; }
void fragment() { float a; float k = inst.w; vec2 u = clamp(UV, 0.006, 0.994); float c = inst.x; if (k < 0.5) a = texture(m_couleur, (vec2(mod(c, 8.0), floor(c / 8.0)) + u) / 8.0).a; else if (k < 1.5) a = texture(d_couleur, (vec2(mod(c, 4.0), floor(c / 4.0)) + u) / 4.0).a; else if (k < 2.5) a = smoothstep(1.0, 0.8, length(UV * 2.0 - 1.0)); else if (k < 3.5) a = texture(h_couleur, (vec2(mod(c, 8.0), floor(c / 8.0)) + u) / vec2(8.0, 2.0)).a; else a = texture(r_couleur, (vec2(mod(c, 8.0), floor(c / 8.0)) + u) / vec2(8.0, 2.0)).a; COLOR = vec4(teinte, a * force * op); }
