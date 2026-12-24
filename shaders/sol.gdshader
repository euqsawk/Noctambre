shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Prairie infinie : trois regions aux bords francs, chemins de terre, le tout baigne par la lumiere.
uniform sampler2D t_herbe : repeat_enable, filter_linear_mipmap; uniform sampler2D t_terre : repeat_enable, filter_linear_mipmap; uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform float temps;
varying vec2 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec3 h = texture(t_herbe, monde / 1000.0).rgb; h *= h; float gr = vnoise(monde / 130.0) * 0.6 + 0.4 * vnoise(monde / 48.0);
	float z1 = vnoise(monde / 1500.0 + 7.3) + (gr - 0.5) * 0.06, z2 = vnoise(monde / 1300.0 + 91.7) + (gr - 0.5) * 0.06; float a1 = max(fwidth(z1), 0.0004) * 1.2, a2 = max(fwidth(z2), 0.0004) * 1.2;
	float lu = dot(h, vec3(0.25, 0.6, 0.15)); vec3 lav = mix(h * vec3(2.0, 0.75, 2.1), vec3(1.3, 0.92, 1.35) * lu, 0.5) + vec3(0.03, 0.01, 0.035); vec3 aut = mix(h * vec3(4.2, 1.12, 0.62), vec3(1.75, 1.08, 0.45) * lu, 0.45); h = mix(h, vec3(0.75, 1.15, 0.85) * lu, 0.18); vec3 c = h * 1.04; float m1 = smoothstep(0.6 - a1, 0.6 + a1, z1); float m2 = smoothstep(0.62 - a2, 0.62 + a2, z2) * (1.0 - m1); c = mix(c, lav, m1); c = mix(c, aut, m2); c *= 1.0 - 0.16 * smoothstep(0.007, 0.0, abs(z1 - 0.597)) - 0.16 * smoothstep(0.007, 0.0, abs(z2 - 0.617)) * (1.0 - m1);
	float w = abs(vnoise(monde / 820.0 + 31.4) - 0.5) + (gr - 0.5) * 0.028; float aw = max(fwidth(w), 0.0004) * 1.2; float ch = 0.034; vec3 te = texture(t_terre, monde / 640.0).rgb; te *= te; te *= 1.0 - 0.42 * smoothstep(ch - 0.013, ch - 0.004, w); c = mix(c, c * vec3(0.42, 0.44, 0.58), smoothstep(ch + 0.0085 + aw, ch + 0.0085 - aw, w)); c = mix(c, te, smoothstep(ch + aw, ch - aw, w));
	COLOR = vec4(c * texture(t_lumiere, SCREEN_UV).rgb, 1.0);
}
