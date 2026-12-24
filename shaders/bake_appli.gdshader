shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Icone de l'application : le Veilleur devant la lune.
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0); vec3 c = mix(vec3(0.004, 0.006, 0.02), vec3(0.03, 0.045, 0.14), exp(-dot(p, p) * 1.1)); c += vec3(0.05, 0.03, 0.12) * fbm(p * 2.2 + 4.0) * 0.5;
	vec2 m = p - vec2(0.0, 0.12); float lu = max(length(m) - 0.74, -(length(m - vec2(0.24, 0.13)) - 0.63)); vec3 am = vec3(1.0, 0.55, 0.14); float dedans = smoothstep(0.008, -0.008, lu); c += am * exp(-max(lu, 0.0) * 5.5) * 0.42; c = mix(c, mix(am, vec3(1.0, 0.86, 0.6), smoothstep(-0.05, -0.16, lu)) * (0.8 + 0.45 * fbm(p * 5.0)), dedans);
	vec2 q = p - vec2(0.02, -0.12); float d = sd_ell(q - vec2(0.0, 0.08), vec2(0.36, 0.43)); d = smin(d, sd_tri(q, vec2(-0.3, 0.22), vec2(0.16, 0.44), vec2(-0.3, 0.68)), 0.16); float ep = smax(abs(q.x) - mix(0.36, 1.02, smoothstep(-0.12, -0.95, q.y)), q.y + 0.18, 0.14); d = smin(d, ep, 0.13);
	float al = smoothstep(0.008, -0.008, d); float v = sd_ell(q - vec2(0.05, 0.03), vec2(0.225, 0.3)); vec3 cape = mix(vec3(0.02, 0.028, 0.075), vec3(0.075, 0.1, 0.23), smoothstep(-0.9, 0.7, q.y + 0.35 * q.x) * (0.6 + 0.6 * fbm(q * 6.0 + vec2(q.y * 2.0, 0.0)))); cape += am * 0.9 * smoothstep(0.05, 0.0, abs(d + 0.012)) * smoothstep(0.35, -0.6, q.x) * smoothstep(-0.7, 0.3, q.y); cape += am * 0.3 * smoothstep(0.045, 0.0, abs(v)) ; cape = mix(cape, vec3(0.002, 0.002, 0.006), smoothstep(0.01, -0.03, v)); c = mix(c, cape, al);
	for (int i = 0; i < 2; i++) { vec2 o = q - vec2(i == 0 ? -0.045 : 0.145, 0.055); float e = length(o * vec2(1.0, 1.7) + vec2(0.0, (i == 0 ? -1.0 : 1.0) * o.x * 0.35)); c += am * exp(-e * 11.0) * 0.8 + vec3(1.0, 0.85, 0.5) * smoothstep(0.066, 0.045, e) * 1.6; }
	c = c / (1.0 + c * 0.35); COLOR = vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 1.45)), 1.0);
}
