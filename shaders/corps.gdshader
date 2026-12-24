shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Monstres et decor dresses. custom = (case, eclat, dissolution, genre de planche), couleur = lueur + gel.
uniform sampler2D m_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D m_relief : filter_linear_mipmap, repeat_disable;
uniform sampler2D d_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D d_relief : filter_linear_mipmap, repeat_disable;
uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform vec2 pas_lumiere;
varying flat vec4 inst; varying flat vec4 lueur; varying flat float miroir; varying vec2 loc;
void vertex() { inst = INSTANCE_CUSTOM; lueur = COLOR; miroir = sign(MODEL_MATRIX[0][0] + 0.0001); loc = UV; }
void fragment() {
	bool decor = inst.w > 0.5; float cote = decor ? 4.0 : 8.0; float c = floor(inst.x + 0.5); vec2 cel = vec2(mod(c, cote), floor(c / cote)); vec2 b = clamp(loc, 0.006, 0.994); vec2 uv = (cel + b) / cote;
	vec4 col = decor ? texture(d_couleur, uv) : texture(m_couleur, uv); vec4 r = decor ? texture(d_relief, uv) : texture(m_relief, uv); if (col.a < 0.02) discard; col.rgb *= col.rgb;
	vec3 l = texture(t_lumiere, SCREEN_UV).rgb; float lx = dot(texture(t_lumiere, SCREEN_UV + vec2(pas_lumiere.x, 0.0)).rgb - texture(t_lumiere, SCREEN_UV - vec2(pas_lumiere.x, 0.0)).rgb, vec3(0.4)); float ly = dot(texture(t_lumiere, SCREEN_UV + vec2(0.0, pas_lumiere.y)).rgb - texture(t_lumiere, SCREEN_UV - vec2(0.0, pas_lumiere.y)).rgb, vec3(0.4));
	vec2 g = vec2(lx, ly); vec2 gd = g / (length(g) + 0.015); vec3 n = vec3(r.xy * 2.0 - 1.0, 0.0); n.x *= decor ? 1.0 : lueur.a < 0.5 ? -1.0 : 1.0; n.y = -n.y; n.z = sqrt(max(1.0 - dot(n.xy, n.xy), 0.0));
	float dif = max(dot(n, normalize(vec3(gd, 0.55))), 0.0); float cont = pow(1.0 - n.z, 2.2) * max(dot(normalize(n.xy + 0.0001), gd), 0.0);
	float givre = fract(lueur.a * 2.0) ; givre = clamp(givre * 1.02, 0.0, 1.0);
	vec3 base = mix(col.rgb, vec3(0.42, 0.72, 0.95) * (0.45 + dot(col.rgb, vec3(0.9))), givre * 0.75); vec3 o = base * (vec3(0.1, 0.12, 0.2) + l * (0.3 + 1.5 * dif)); o += (l * 1.25 + vec3(0.02, 0.026, 0.05)) * cont * (decor ? 0.8 : 1.15 + 1.2 * givre); if (!decor) o += lueur.rgb * 0.045 * pow(1.0 - n.z, 1.5);
	o += lueur.rgb * r.z * (decor ? 2.2 : 3.4); if (!decor) o = mix(o, vec3(1.05, 0.98, 0.9), inst.y * 0.6);
	if (inst.z > 0.0) { float f = vnoise(loc * 14.0 + c) * 0.7 + 0.3 * (1.0 - loc.y); if (f < inst.z) discard; o += lueur.rgb * smoothstep(inst.z + 0.16, inst.z, f) * 4.0; }
	COLOR = vec4(o, col.a * (decor ? 1.0 - inst.y : 1.0));
}
