#include "toon.gdshaderinc"
const float EP = 0.05;
const vec3 BLEU = vec3(0.2, 0.42, 0.95); const vec3 ORO = vec3(1.0, 0.78, 0.26); const vec3 PEAU = vec3(1.0, 0.82, 0.68); const vec3 ORANGE = vec3(1.0, 0.5, 0.2);
void heros(inout Toile t, vec2 p, float a, float g) {
	float s = sin(a), c = cos(a), b = 0.055 * abs(c); float ba = 0.05 * sin(a * 2.0);
	// echarpe au vent, derriere
	vec2 e0 = vec2(-0.14, -0.1 + b), e1 = vec2(-0.5, -0.06 + b + 0.06 * s), e2 = vec2(-0.82, 0.04 + b - 0.1 * s); part(t, smin(sd_cap(p, e0, e1, 0.09, 0.1), sd_cap(p, e1, e2, 0.1, 0.05), 0.05), ORANGE * vec3(0.92, 0.85, 0.8), 0.07, EP);
	part(t, sd_ell(p - vec2(-0.12 - 0.2 * s, -0.77 + 0.13 * max(c, 0.0)), vec2(0.15, 0.1)), vec3(0.55, 0.32, 0.2), 0.08, EP); part(t, sd_ell(p - vec2(0.14 + 0.2 * s, -0.77 + 0.13 * max(-c, 0.0)), vec2(0.15, 0.1)), vec3(0.65, 0.38, 0.22), 0.08, EP); p.y -= b;
	// cape puis robe
	vec2 q = p; q.x += 0.1 * smoothstep(-0.1, -0.7, p.y) * (0.6 + 0.5 * s); part(t, smax(abs(q.x + 0.06) - mix(0.2, 0.46, smoothstep(0.0, -0.66, q.y)), abs(q.y + 0.34) - 0.34 - 0.025 * sin(q.x * 16.0 + a), 0.08), BLEU * vec3(0.6, 0.62, 0.8), 0.2, EP);
	part(t, smax(abs(p.x - 0.04) - mix(0.19, 0.33, smoothstep(0.0, -0.66, p.y)), abs(p.y + 0.34) - 0.32, 0.09), BLEU, 0.22, EP * 0.8); tache(t, max(abs(p.y + 0.6) - 0.035, abs(p.x - 0.04) - 0.36), ORO); tache(t, max(abs(p.x - 0.09) - 0.025, max(-p.y - 0.56, p.y + 0.12)), ORO);
	part(t, sd_box(p - vec2(0.05, -0.38), vec2(0.27, 0.035)) - 0.015, vec3(0.6, 0.36, 0.2), 0.04, 0.03); part(t, sd_box(p - vec2(0.1, -0.38), vec2(0.045, 0.045)) - 0.012, ORO, 0.04, 0.025);
	// tete
	vec2 h = p - vec2(0.02, 0.24 + ba * 0.4); vec2 bo = vec2(-0.66, 0.5 + ba * 1.6); float cap = sd_ell(h, vec2(0.5, 0.47)); cap = smin(cap, sd_cap(h, vec2(-0.12, 0.3), vec2(-0.44, 0.58 + ba), 0.24, 0.11), 0.12); cap = smin(cap, sd_cap(h, vec2(-0.44, 0.58 + ba), bo, 0.11, 0.04), 0.06); part(t, cap, BLEU, 0.34, EP); part(t, max(etoile5(rot(0.3 * s) * (h - bo - vec2(-0.03, -0.06)), 0.15), -1.0), ORO, 0.09, EP * 0.8);
	tache(t, max(etoile5(h - vec2(-0.3, 0.14), 0.09), cap), ORO); tache(t, max(length(h - vec2(-0.14, 0.36)) - 0.032, cap), ORO); tache(t, max(length(h - vec2(-0.36, -0.12)) - 0.028, cap), ORO);
	float fa = sd_ell(h - vec2(0.13, -0.05), vec2(0.365, 0.325)); part(t, fa - 0.055, ORO, 0.05, 0.03); plat(t, fa, PEAU, 0.0); t.n = vec3(0.0, 0.3, 0.95); plat(t, max(fa, 0.33 - length((h - vec2(0.06, 0.03)) * vec2(0.95, 1.05))), PEAU * vec3(0.86, 0.72, 0.84), 0.0); vec2 f = h - vec2(0.13, -0.05);
	part(t, max(smin(smin(sd_ell(f - vec2(-0.16, 0.25), vec2(0.2, 0.11)), sd_ell(f - vec2(0.12, 0.25), vec2(0.22, 0.12)), 0.03), sd_tri(f, vec2(-0.08, 0.26), vec2(0.12, 0.26), vec2(0.0, 0.08)), 0.03), fa), vec3(0.98, 0.96, 1.0), 0.08, 0.022);
	for (int i = 0; i < 2; i++) { vec2 o = f - vec2(i == 0 ? -0.09 : 0.19, -0.02); plat(t, sd_ell(o, vec2(0.075, 0.115)), vec3(0.13, 0.08, 0.24), 0.0); plat(t, max(sd_ell(o - vec2(0.0, -0.045), vec2(0.055, 0.055)), sd_ell(o, vec2(0.066, 0.105))), vec3(0.95, 0.5, 0.16), 0.0); plat(t, sd_ell(o - vec2(-0.02, 0.045), vec2(0.032, 0.04)), vec3(1.0), 0.0); plat(t, length(o - vec2(0.028, -0.055)) - 0.013, vec3(1.0), 0.0); }
	plat(t, sd_ell(f - vec2(-0.2, -0.14), vec2(0.055, 0.032)), vec3(1.0, 0.6, 0.55), 0.0); plat(t, sd_ell(f - vec2(0.29, -0.14), vec2(0.045, 0.032)), vec3(1.0, 0.6, 0.55), 0.0); vec2 m = f - vec2(0.055, -0.135); if (g < 0.5) plat(t, max(abs(length(m - vec2(0.0, 0.03)) - 0.05) - 0.012, m.y - 0.005), vec3(0.45, 0.16, 0.2), 0.0); else { float bc = max(sd_ell(m, vec2(0.065, 0.065)), m.y - 0.02); plat(t, bc, vec3(0.45, 0.1, 0.18), 0.0); plat(t, max(bc, sd_ell(m - vec2(0.0, -0.05), vec2(0.04, 0.03))), vec3(1.0, 0.5, 0.5), 0.0); }
	part(t, sd_box(p - vec2(0.04, -0.15), vec2(0.21, 0.03)) - 0.05, ORANGE, 0.08, EP * 0.8);
	// baton et lanterne
	vec2 ma = mix(vec2(0.66, -0.24 + 0.03 * s), vec2(0.68, 0.02), g); vec2 u = mix(vec2(0.1, 0.99), vec2(0.34, 0.94), g); vec2 bas = ma - u * 0.46, ht = ma + u * mix(0.68, 0.6, g); part(t, sd_cap(p, bas, ht, 0.03, 0.038), vec3(0.66, 0.42, 0.24), 0.035, EP * 0.8); vec2 cr = ht + vec2(0.07, 0.0); float cd = max(abs(length(p - cr) - 0.085) - 0.028, -(p.y - cr.y) - 0.02); part(t, cd, vec3(0.66, 0.42, 0.24), 0.03, EP * 0.8);
	vec2 l = rot(0.14 * s) * (p - cr - vec2(0.085, -0.03)) - vec2(0.0, -0.15); part(t, sd_box(l, vec2(0.075, 0.085)) - 0.03, vec3(1.0, 0.9, 0.45), 0.06, EP * 0.8); t.lum = max(t.lum, smoothstep(0.02, -0.03, sd_box(l, vec2(0.075, 0.085)))); part(t, sd_box(l - vec2(0.0, 0.115), vec2(0.075, 0.018)) - 0.016, vec3(0.75, 0.42, 0.18), 0.03, 0.03); part(t, sd_box(l - vec2(0.0, -0.115), vec2(0.075, 0.012)) - 0.016, vec3(0.75, 0.42, 0.18), 0.03, 0.03);
	part(t, sd_cap(p, vec2(0.2, -0.2), ma, 0.105, 0.09), BLEU * 1.05, 0.09, EP); part(t, length(p - ma) - 0.085, PEAU, 0.08, 0.035);
}
