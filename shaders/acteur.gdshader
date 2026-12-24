shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
#include "tissu.gdshaderinc"
// Le heros et le roi : meme lumiere que les monstres, une planche chacun.
uniform sampler2D t_couleur : filter_linear_mipmap, repeat_disable; uniform sampler2D t_relief : filter_linear_mipmap, repeat_disable; uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform vec2 pas_lumiere;
uniform vec3 chapeau = vec3(0.2, 0.42, 0.95); uniform vec3 robe = vec3(0.2, 0.42, 0.95); uniform float habille = 0.0; uniform float image = 0.0; uniform float ligne = 0.0; uniform float sens = 1.0; uniform float eclat = 0.0; uniform float mort = 0.0; uniform vec3 teinte = vec3(1.0, 0.3, 0.2); uniform float rage = 0.0; uniform float lueur = 1.0;
void fragment() {
	vec2 uv = (vec2(floor(image), floor(ligne)) + clamp(UV, 0.004, 0.996)) / vec2(8.0, 2.0); vec4 col = texture(t_couleur, uv); vec4 r = texture(t_relief, uv); if (col.a < 0.02) discard; if (habille > 0.5) col.rgb = teindre(col.rgb, UV, chapeau, robe); col.rgb *= col.rgb; vec3 l = texture(t_lumiere, SCREEN_UV).rgb;
	vec2 g = vec2(dot(texture(t_lumiere, SCREEN_UV + vec2(pas_lumiere.x, 0.0)).rgb - texture(t_lumiere, SCREEN_UV - vec2(pas_lumiere.x, 0.0)).rgb, vec3(0.4)), dot(texture(t_lumiere, SCREEN_UV + vec2(0.0, pas_lumiere.y)).rgb - texture(t_lumiere, SCREEN_UV - vec2(0.0, pas_lumiere.y)).rgb, vec3(0.4))); vec2 n = r.xy * 2.0 - 1.0; n.x *= sens; n.y = -n.y; float bord = dot(n, g / (length(g) + 0.02)) * min(length(g) * 3.0, 1.0);
	vec3 o = col.rgb * (min(l, vec3(1.5)) * (1.0 + 0.35 * bord) + 0.16); o += col.rgb * r.z * (1.9 + 1.6 * rage) * lueur; o = mix(o, teinte, eclat); if (rage > 0.0) o = mix(o, o * vec3(1.35, 0.72, 0.72), rage * 0.55 * (1.0 - r.z)); if (mort > 0.0) { float f = vnoise(UV * 13.0) * 0.7 + 0.3 * UV.y; if (f < mort) discard; o = mix(o, vec3(1.9, 1.2, 0.4), smoothstep(mort + 0.12, mort + 0.05, f)); }
	COLOR = vec4(o, col.a);
}
