shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "toon.gdshaderinc"
// Le Roi creux : citrouille couronnee, vide a l'interieur. Ligne 0 = il avance, ligne 1 = il attaque.
uniform int passe = 0;
const float EP = 0.032;
void gant(inout Toile t, vec2 p, float m, float g) {
	p.x *= m; vec3 k = vec3(1.0, 0.98, 0.94); if (g < 0.5) { part(t, sd_cap(p, vec2(-0.09, 0.02), vec2(-0.16, 0.1), 0.055, 0.05), k, 0.05, EP); part(t, sd_ell(p, vec2(0.15, 0.13)), k, 0.1, EP); for (int i = 0; i < 3; i++) { float x = -0.075 + float(i) * 0.075; part(t, sd_cap(p, vec2(x, -0.06), vec2(x + 0.01, -0.15 - 0.015 * float(i % 2)), 0.05, 0.042), k, 0.045, EP * 0.8); } }
	else { for (int i = 0; i < 4; i++) { float an = 0.55 + float(i) * 0.5; vec2 u = vec2(cos(an), sin(an)); part(t, sd_cap(p, u * 0.08, u * 0.24, 0.055, 0.042), k, 0.045, EP); } part(t, length(p) - 0.135, k, 0.1, EP * 0.8); }
	part(t, sd_box(p - vec2(0.0, g < 0.5 ? 0.13 : -0.13), vec2(0.1, 0.02)) - 0.025, vec3(1.0, 0.76, 0.25), 0.04, EP * 0.8);
}
void fragment() {
	vec2 g = UV * vec2(8.0, 2.0); vec2 cel = floor(g); vec2 f = fract(g); vec2 p = vec2(f.x * 2.0 - 1.0, 1.0 - f.y * 2.0) * 1.16; p.y += 0.09; Toile t = toile(p); t.sg = vec2(sign(dFdx(UV.x)), -sign(dFdy(UV.y))); t.px = abs(dFdx(UV.x)) * 8.0 * 2.32; float a = cel.x / 8.0 * TAU, s = sin(a), at = cel.y; vec3 viol = vec3(0.4, 0.22, 0.72), oro = vec3(1.0, 0.76, 0.24), citr = vec3(1.0, 0.52, 0.12);
	// cape
	float bas = smoothstep(0.2, -0.8, p.y); vec2 q = p; q.x += 0.05 * sin(p.y * 6.0 + a) * bas; float cape = smax(abs(q.x) - mix(0.26, 0.74, bas), max(q.y - 0.12, -q.y - 0.72 - 0.07 * cos(q.x * 15.0 + 0.6 * s)), 0.06); part(t, cape, viol, 0.3, EP * 1.25); tache(t, max(max(abs(q.x) - mix(0.1, 0.42, bas), cape + 0.05), q.y - 0.2), vec3(0.95, 0.3, 0.3)); float ourlet = max(cape, -cape - 0.055); tache(t, max(ourlet, q.y + 0.45), oro);
	// corps maigre raye, col de feuilles
	part(t, smax(abs(p.x) - 0.17, abs(p.y + 0.3) - 0.3, 0.09), vec3(0.24, 0.2, 0.42), 0.16, EP); tache(t, max(abs(fract(p.x * 9.0) - 0.5) - 0.16, max(abs(p.x) - 0.17, abs(p.y + 0.3) - 0.3)), vec3(0.42, 0.36, 0.68)); part(t, sd_ell(p - vec2(-0.13, -0.72 + 0.05 * max(s, 0.0)), vec2(0.13, 0.07)), vec3(0.3, 0.16, 0.28), 0.06, EP); part(t, sd_ell(p - vec2(0.13, -0.72 + 0.05 * max(-s, 0.0)), vec2(0.13, 0.07)), vec3(0.3, 0.16, 0.28), 0.06, EP);
	part(t, length(p - vec2(0.0, -0.22)) - 0.075, oro, 0.06, EP * 0.8); for (int i = 0; i < 7; i++) { float x = (float(i) - 3.0) * 0.1; part(t, sd_tri(p, vec2(x - 0.08, -0.02), vec2(x + 0.08, -0.02), vec2(x * 1.35, -0.2 + 0.03 * abs(float(i) - 3.0))) - 0.012, vec3(0.42, 0.78, 0.32), 0.05, EP * 0.8); }
	// citrouille
	vec2 h = p - vec2(0.0, 0.3 + 0.02 * s + 0.04 * at); h = rot(0.05 * sin(a) * (1.0 - at)) * h; h /= 1.0 + 0.03 * at; part(t, sd_ell(h - vec2(-0.38, -0.01), vec2(0.24, 0.31)), citr * vec3(0.9, 0.8, 0.8), 0.2, EP * 1.25); part(t, sd_ell(h - vec2(0.38, -0.01), vec2(0.24, 0.31)), citr * vec3(0.9, 0.8, 0.8), 0.2, EP * 1.25); part(t, sd_ell(h - vec2(-0.21, 0.0), vec2(0.27, 0.36)), citr * vec3(0.96, 0.9, 0.9), 0.24, 0.018); part(t, sd_ell(h - vec2(0.21, 0.0), vec2(0.27, 0.36)), citr * vec3(0.96, 0.9, 0.9), 0.24, 0.018); float ce = sd_ell(h, vec2(0.25, 0.39)); part(t, ce, citr, 0.24, 0.018);
	// visage creuse : bord sombre, puis lumiere
	float vis = 9.0; for (int i = 0; i < 2; i++) { float m = i == 0 ? -1.0 : 1.0; vec2 o = vec2(h.x * m, h.y); vis = min(vis, sd_tri(o, vec2(0.08, 0.02), vec2(0.36, 0.05), vec2(0.33, 0.21 + 0.03 * at)) - 0.018); } vis = min(vis, sd_tri(h, vec2(-0.045, -0.055), vec2(0.045, -0.055), vec2(0.0, 0.025)) - 0.008);
	vec2 b = h - vec2(0.0, -0.13 - 0.02 * at); float ouv = 0.085 + 0.05 * at + 0.01 * s; float bo = max(sd_ell(b - vec2(0.0, 0.02), vec2(0.4, ouv * 1.7)), b.y - 0.035 - 0.35 * b.x * b.x); float dents = 9.0; for (int i = 0; i < 5; i++) { float x = -0.26 + 0.13 * float(i); dents = min(dents, i % 2 == 0 ? sd_box(b - vec2(x, 0.045 + 0.35 * x * x), vec2(0.036, 0.05)) : sd_box(b - vec2(x, -ouv * 1.45 + 0.55 * x * x), vec2(0.036, 0.055))); } bo = max(bo, -dents + 0.006); vis = min(vis, bo);
	part(t, vis - 0.022, vec3(0.42, 0.13, 0.05), 0.02, 0.012); plat(t, vis, mix(vec3(1.0, 0.95, 0.5), vec3(1.0, 0.72, 0.2), smoothstep(-0.02, -0.0, vis)), 1.0);
	// tige et couronne
	part(t, sd_cap(h, vec2(0.0, 0.36), vec2(0.06, 0.46), 0.06, 0.045), vec3(0.45, 0.65, 0.25), 0.05, EP); vec2 c = rot(-0.12) * (h - vec2(0.03, 0.41)); float cou = sd_box(c, vec2(0.25, 0.055)) - 0.015; for (int i = 0; i < 5; i++) { float x = (float(i) - 2.0) * 0.118; float ha = i == 2 ? 0.3 : i % 2 == 0 ? 0.24 : 0.2; if (i == 3) ha = 0.11; cou = min(cou, sd_tri(c, vec2(x - 0.075, 0.03), vec2(x + 0.075, 0.03), vec2(x * 1.15, ha))); } part(t, cou, oro, 0.07, EP * 1.1); for (int i = 0; i < 5; i++) { if (i == 3) continue; float x = (float(i) - 2.0) * 0.118; float ha = i == 2 ? 0.3 : i % 2 == 0 ? 0.24 : 0.2; part(t, length(c - vec2(x * 1.15, ha + 0.02)) - 0.032, i == 2 ? vec3(1.0, 0.3, 0.4) : vec3(1.0, 0.92, 0.6), 0.03, EP * 0.7); } part(t, length(c - vec2(0.0, 0.0)) - 0.042, vec3(1.0, 0.28, 0.4), 0.035, 0.018); part(t, length(c - vec2(-0.14, 0.0)) - 0.03, vec3(0.3, 0.85, 1.0), 0.03, 0.016); part(t, length(c - vec2(0.14, 0.0)) - 0.03, vec3(0.3, 0.85, 1.0), 0.03, 0.016);
	// mains gantees flottantes
	gant(t, p - mix(vec2(-0.68, -0.22 + 0.05 * s), vec2(-0.78, 0.32 + 0.04 * s), at), 1.0 - 2.0 * at, at); gant(t, p - mix(vec2(0.68, -0.22 - 0.05 * s), vec2(0.78, 0.32 - 0.04 * s), at), -1.0 + 2.0 * at, at);
	if (passe == 0) COLOR = vec4(clamp(t.c, 0.0, 1.0), t.a); else COLOR = vec4(t.n.xy * 0.5 + 0.5, clamp(t.lum, 0.0, 1.0), t.a);
}
