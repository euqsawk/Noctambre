shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Monstres et decor. custom = (case, eclat ou transparence, dissolution, 1 si decor) ; couleur = lueur + (sens, givre).
uniform sampler2D m_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D m_relief : filter_linear_mipmap, repeat_disable; uniform sampler2D d_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D d_relief : filter_linear_mipmap, repeat_disable;
uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform vec2 pas_lumiere; uniform float temps;
varying flat vec4 inst; varying flat vec4 lueur; varying vec2 loc;
void vertex() { inst = INSTANCE_CUSTOM; lueur = COLOR; loc = UV; if (inst.w > 0.5) { float k = inst.x; if (k == 2.0 || k == 3.0 || k == 4.0 || k == 10.0 || k == 12.0 || k == 14.0) VERTEX.x += (0.5 - VERTEX.y) * sin(temps * 1.4 + MODEL_MATRIX[3][0] * 0.02) * (k > 9.0 ? 0.045 : 0.016); } }
void fragment() {
	bool decor = inst.w > 0.5; float cote = decor ? 4.0 : 8.0; float c = floor(inst.x + 0.5); vec2 uv = (vec2(mod(c, cote), floor(c / cote)) + clamp(loc, 0.006, 0.994)) / cote; vec4 col = decor ? texture(d_couleur, uv) : texture(m_couleur, uv); vec4 r = decor ? texture(d_relief, uv) : texture(m_relief, uv); if (col.a < 0.02) discard; col.rgb *= col.rgb;
	vec3 l = texture(t_lumiere, SCREEN_UV).rgb; vec2 g = vec2(dot(texture(t_lumiere, SCREEN_UV + vec2(pas_lumiere.x, 0.0)).rgb - texture(t_lumiere, SCREEN_UV - vec2(pas_lumiere.x, 0.0)).rgb, vec3(0.4)), dot(texture(t_lumiere, SCREEN_UV + vec2(0.0, pas_lumiere.y)).rgb - texture(t_lumiere, SCREEN_UV - vec2(0.0, pas_lumiere.y)).rgb, vec3(0.4))); float gl = min(length(g) * 3.0, 1.0); vec2 gd = g / (length(g) + 0.02);
	vec2 n = r.xy * 2.0 - 1.0; if (!decor && lueur.a < 0.5) n.x = -n.x; n.y = -n.y; float bord = dot(n, gd) * gl; float givre = clamp(fract(lueur.a * 2.0) * 1.02, 0.0, 1.0);
	vec3 base = mix(col.rgb, vec3(0.3, 0.72, 1.0) * (0.35 + 1.1 * dot(col.rgb, vec3(0.33))), givre * 0.85); float relief = 1.0 + 0.4 * bord; vec3 o = base * (l * relief + (decor ? 0.0 : 0.16)); o += l * smoothstep(0.55, 0.75, bord) * 0.22 * smoothstep(0.01, 0.06, dot(col.rgb, vec3(0.33)));
	o += col.rgb * r.z * 1.9; if (!decor) o = mix(o, vec3(1.0, 0.97, 0.92) * 1.15, inst.y * 0.8);
	if (inst.z > 0.0) { float f = vnoise(loc * 11.0 + c) * 0.7 + 0.3 * loc.y; if (f < inst.z) discard; o = mix(o, lueur.rgb * 1.6 + 0.4, smoothstep(inst.z + 0.14, inst.z + 0.08, f)); }
	COLOR = vec4(o, col.a * (decor ? 1.0 - inst.y : 1.0));
}
