shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Planche 8 x 8 : une ligne par monstre, 8 images de marche.
// passe 0 = couleur + opacite, passe 1 = relief (xy), lumiere propre (z), opacite.
uniform int passe = 0;

float corps(vec2 p, int k, float a, out float lum, out vec3 teinte) {
	lum = 0.0; teinte = vec3(0.16, 0.14, 0.2); float d = 9.0; float s = sin(a), c = cos(a);
	if (k == 0) { // Rampant : goule voutee, tete basse, longs bras griffus
		p.y -= 0.035 * abs(s); teinte = vec3(0.21, 0.17, 0.23);
		d = sd_cap(p, vec2(-0.24, -0.16), vec2(0.06, 0.17), 0.17, 0.25); d = smin(d, sd_ell(p - vec2(-0.05, 0.25), vec2(0.25, 0.19)), 0.08);
		for (int i = 0; i < 5; i++) { float f = float(i); float an = 2.55 - f * 0.33; vec2 o = vec2(-0.04, 0.17) + vec2(cos(an), sin(an)) * 0.2; vec2 u = vec2(cos(an + 0.35), sin(an + 0.35)); d = smin(d, sd_cap(p, o, o + u * (0.24 - 0.03 * abs(f - 2.0)), 0.055, 0.004), 0.03); }
		vec2 te = p - vec2(0.35, 0.13 + 0.015 * c); d = smin(d, sd_ell(te, vec2(0.2, 0.165)), 0.05); float gue = sd_tri(te, vec2(0.0, -0.05), vec2(0.27, 0.0), vec2(0.25, -0.17)); d = smin(d, sd_cap(te, vec2(-0.05, -0.12), vec2(0.18, -0.2 - 0.02 * s), 0.06, 0.03), 0.03); d = smax(d, -gue, 0.015);
		d = smin(d, sd_cap(te, vec2(-0.02, 0.12), vec2(-0.17, 0.3), 0.045, 0.005), 0.03); d = smin(d, sd_cap(te, vec2(0.07, 0.12), vec2(0.02, 0.33), 0.04, 0.005), 0.03);
		for (int i = 0; i < 2; i++) { float m = i == 0 ? s : -s; float l = i == 0 ? max(c, 0.0) : max(-c, 0.0); float o = i == 0 ? 0.0 : -0.1; vec2 co = vec2(0.3 + o + 0.13 * m, -0.24), ma = vec2(0.36 + o + 0.22 * m, -0.6 + 0.12 * l); d = smin(d, sd_cap(p, vec2(0.12 + o, 0.08), co, 0.115, 0.065), 0.04); d = smin(d, sd_cap(p, co, ma, 0.065, 0.055), 0.02);
			for (int j = 0; j < 3; j++) { float f = float(j) - 1.0; d = smin(d, sd_cap(p, ma, ma + vec2(0.07 + 0.045 * f, -0.13 - 0.02 * f), 0.03, 0.004), 0.015); }
			vec2 ge = vec2(-0.12 + o - 0.13 * m, -0.44), pi = vec2(-0.26 + o - 0.2 * m, -0.7 + 0.1 * (0.6 - l)); d = smin(d, sd_cap(p, vec2(-0.22 + o * 0.5, -0.16), ge, 0.14, 0.075), 0.04); d = smin(d, sd_cap(p, ge, pi, 0.07, 0.045), 0.02); d = smin(d, sd_cap(p, pi, pi + vec2(0.12, -0.02), 0.045, 0.02), 0.02); }
		lum = smoothstep(0.042, 0.015, length((te - vec2(0.11, 0.045)) * vec2(1.0, 1.6))) + 0.8 * smoothstep(0.034, 0.012, length((te - vec2(-0.005, 0.05)) * vec2(1.0, 1.6))) + 0.45 * smoothstep(0.03, 0.0, abs(sd_tri(te, vec2(0.0, -0.05), vec2(0.27, 0.0), vec2(0.25, -0.17)))) * step(0.02, te.x);
	} else if (k == 1) { // Spectre : capuche et linceul dechire
		teinte = vec3(0.13, 0.19, 0.27); p.y -= 0.05 * s;
		float ond = 0.05 * sin(p.y * 9.0 + a) * smoothstep(0.1, -0.7, p.y); vec2 q = p - vec2(ond, 0.0);
		float larg = mix(0.2, 0.4, smoothstep(0.45, -0.55, q.y));
		d = smax(abs(q.x) - larg, abs(q.y + 0.1) - 0.52, 0.1);
		d = smin(d, sd_ell(q - vec2(0.02, 0.42), vec2(0.25, 0.27)), 0.1);
		d = smin(d, sd_tri(q, vec2(-0.2, 0.5), vec2(0.12, 0.62), vec2(-0.2, 0.84)), 0.06);
		float dech = 0.13 * abs(sin(q.x * 13.0 + a)) + 0.09 * vnoise(vec2(q.x * 9.0, 3.0)); d = smax(d, -(q.y + 0.62 - dech), 0.03);
		d = smin(d, sd_cap(q, vec2(0.2, 0.05), vec2(0.52, 0.02 + 0.05 * s), 0.08, 0.03), 0.06);
		float vide = sd_ell(q - vec2(0.08, 0.4), vec2(0.15, 0.18)); teinte *= smoothstep(-0.02, 0.05, vide);
		lum = smoothstep(0.04, 0.012, length((q - vec2(0.13, 0.43)) * vec2(1.0, 1.35))) + smoothstep(0.036, 0.01, length((q - vec2(0.03, 0.43)) * vec2(1.0, 1.35)));
	} else if (k == 2) { // Brute : epaules enormes, cornes, coeur de braise
		teinte = vec3(0.23, 0.16, 0.16); p.y -= 0.025 * abs(s);
		d = sd_ell(p - vec2(-0.02, 0.12), vec2(0.5, 0.36)); d = smin(d, sd_ell(p - vec2(0.0, -0.18), vec2(0.33, 0.27)), 0.12);
		d = smin(d, sd_ell(p - vec2(0.24, 0.4), vec2(0.16, 0.15)), 0.06);
		d = smin(d, sd_cap(p, vec2(-0.38, 0.12), vec2(-0.5 - 0.08 * s, -0.5), 0.15, 0.12), 0.07); d = smin(d, sd_cap(p, vec2(0.36, 0.1), vec2(0.52 + 0.08 * s, -0.48), 0.15, 0.13), 0.07);
		d = smin(d, sd_cap(p, vec2(-0.17, -0.32), vec2(-0.19 + 0.09 * s, -0.76), 0.14, 0.11), 0.05); d = smin(d, sd_cap(p, vec2(0.17, -0.32), vec2(0.17 - 0.09 * s, -0.76), 0.14, 0.11), 0.05);
		d = smin(d, sd_cap(p, vec2(0.3, 0.5), vec2(0.46, 0.72), 0.05, 0.008), 0.03); d = smin(d, sd_cap(p, vec2(0.17, 0.51), vec2(0.06, 0.76), 0.05, 0.008), 0.03);
		float br = tvoro(p * 4.2 + 20.0, 64.0).x; lum = smoothstep(0.075, 0.0, br) * smoothstep(0.36, 0.05, length(p - vec2(0.05, 0.02))) * 0.9;
		lum += smoothstep(0.034, 0.01, length((p - vec2(0.31, 0.42)) * vec2(1.0, 1.7))) + smoothstep(0.03, 0.01, length((p - vec2(0.21, 0.42)) * vec2(1.0, 1.7)));
	} else if (k == 3) { // Nuee : chauve-souris
		teinte = vec3(0.2, 0.12, 0.2); p.y += 0.07 * s; float bat = 0.42 * s;
		d = sd_ell(p, vec2(0.15, 0.2)); d = smin(d, sd_ell(p - vec2(0.05, 0.18), vec2(0.13, 0.12)), 0.05);
		d = smin(d, sd_tri(p, vec2(-0.05, 0.22), vec2(0.03, 0.26), vec2(-0.05, 0.42)), 0.02); d = smin(d, sd_tri(p, vec2(0.08, 0.26), vec2(0.15, 0.22), vec2(0.17, 0.42)), 0.02);
		for (int i = 0; i < 2; i++) { float m = i == 0 ? 1.0 : -1.0; vec2 q = vec2(p.x * m, p.y); vec2 e = vec2(0.42, 0.2 + bat), t = vec2(0.86, 0.02 + bat * 1.25);
			float w = min(sd_tri(q, vec2(0.06, 0.12), e, vec2(0.1, -0.12)), sd_tri(q, e, t, vec2(0.36, -0.1 + bat * 0.5))); w = min(w, sd_tri(q, e, vec2(0.36, -0.1 + bat * 0.5), vec2(0.1, -0.12)));
			w = smax(w, -(length(q - vec2(0.24, -0.23 + bat * 0.25)) - 0.13), 0.02); w = smax(w, -(length(q - vec2(0.58, -0.2 + bat * 0.8)) - 0.16), 0.02); d = smin(d, w, 0.025); }
		lum = smoothstep(0.034, 0.01, length(p - vec2(0.1, 0.2))) + smoothstep(0.034, 0.01, length(p - vec2(0.01, 0.2)));
	} else if (k == 4) { // Oeil : iris flottant et tentacules
		teinte = vec3(0.15, 0.21, 0.17); p.y -= 0.04 * s; d = length(p - vec2(0.0, 0.18)) - 0.37;
		for (int i = 0; i < 5; i++) { float f = float(i) - 2.0; float ph = a + f * 1.3; vec2 a0 = vec2(f * 0.13, -0.1), b0 = vec2(f * 0.17 + 0.06 * sin(ph), -0.42), c0 = vec2(f * 0.2 + 0.12 * sin(ph + 1.0), -0.76 + 0.05 * abs(f)); d = smin(d, sd_cap(p, a0, b0, 0.085, 0.05), 0.06); d = smin(d, sd_cap(p, b0, c0, 0.05, 0.012), 0.03); }
		vec2 q = p - vec2(0.09, 0.19); float r = length(q); float iris = smoothstep(0.225, 0.2, r);
		lum = iris * (0.45 + 0.55 * vnoise(vec2(atan(q.y, q.x) * 7.0, r * 9.0))) * smoothstep(0.02, 0.05, sd_ell(q, vec2(0.045, 0.16))); teinte = mix(teinte, vec3(0.02), iris);
	} else if (k == 5) { // Rodeur : loup d'ombre
		teinte = vec3(0.15, 0.15, 0.2); p.y -= 0.045 * s;
		d = sd_cap(p, vec2(-0.34, 0.03), vec2(0.18, 0.12), 0.19, 0.26); d = smin(d, sd_cap(p, vec2(0.24, 0.2), vec2(0.46, 0.32), 0.2, 0.15), 0.08); for (int i = 0; i < 6; i++) { float f = float(i); vec2 o = vec2(-0.3 + f * 0.13, 0.17 + f * 0.035); d = smin(d, sd_cap(p, o, o + vec2(-0.13, 0.15), 0.06, 0.004), 0.03); }
		d = smin(d, sd_cap(p, vec2(0.48, 0.28), vec2(0.72, 0.2), 0.09, 0.045), 0.05); d = smin(d, sd_tri(p, vec2(0.36, 0.38), vec2(0.46, 0.4), vec2(0.33, 0.6)), 0.02); d = smin(d, sd_tri(p, vec2(0.44, 0.4), vec2(0.53, 0.36), vec2(0.47, 0.58)), 0.02);
		d = smin(d, sd_cap(p, vec2(-0.42, 0.08), vec2(-0.82, 0.24 + 0.1 * c), 0.09, 0.015), 0.07);
		for (int i = 0; i < 4; i++) { float ar = i < 2 ? -0.34 : 0.2; float ph = a + float(i) * 2.2 + (i < 2 ? 0.0 : 1.2); vec2 g = vec2(ar + 0.2 * sin(ph) * 0.5, -0.32), f0 = vec2(ar + 0.34 * sin(ph), -0.7 + 0.2 * max(cos(ph), 0.0)); d = smin(d, sd_cap(p, vec2(ar, -0.04), g, 0.13, 0.07), 0.05); d = smin(d, sd_cap(p, g, f0, 0.065, 0.042), 0.03); d = smin(d, sd_cap(p, f0, f0 + vec2(0.09, -0.01), 0.045, 0.02), 0.02); }
		d += 0.022 * (vnoise(p * 17.0) - 0.5); lum = smoothstep(0.034, 0.01, length((p - vec2(0.5, 0.33)) * vec2(1.0, 1.7)));
	} else if (k == 6) { // Pretre : robe, mitre, sceptre rune
		teinte = vec3(0.23, 0.13, 0.25); p.y -= 0.02 * s; float larg = mix(0.15, 0.36, smoothstep(0.35, -0.75, p.y));
		d = smax(abs(p.x + 0.04) - larg, abs(p.y + 0.18) - 0.56, 0.05); d = smin(d, sd_ell(p - vec2(-0.02, 0.45), vec2(0.15, 0.16)), 0.06);
		d = min(d, smax(sd_tri(p, vec2(-0.2, 0.5), vec2(0.16, 0.5), vec2(-0.03, 0.93)), -(length(p - vec2(-0.02, 0.95)) - 0.09), 0.02));
		d = smin(d, sd_cap(p, vec2(0.08, 0.18), vec2(0.4, 0.08 + 0.03 * s), 0.09, 0.05), 0.05); float b = sd_cap(p, vec2(0.43, -0.7), vec2(0.43, 0.52 + 0.03 * s), 0.024, 0.024); vec2 o = p - vec2(0.43, 0.64 + 0.03 * s);
		b = min(b, abs(length(o) - 0.12) - 0.025); d = min(d, b); d = min(d, length(o) - 0.055); lum = smoothstep(0.062, 0.03, length(o)) + smoothstep(0.03, 0.01, length((p - vec2(0.05, 0.45)) * vec2(1.0, 1.6))) + smoothstep(0.03, 0.01, length((p - vec2(-0.04, 0.45)) * vec2(1.0, 1.6)));
		lum += 0.6 * smoothstep(0.016, 0.0, abs(p.x + 0.04)) * step(p.y, 0.2) * step(0.5, fract(p.y * 5.0));
	} else { // Golem : blocs de pierre et runes
		teinte = vec3(0.24, 0.25, 0.28); p.y -= 0.02 * abs(s); d = sd_box(rot(0.06) * (p - vec2(0.0, 0.1)), vec2(0.32, 0.27)) - 0.06; d = min(d, sd_box(rot(-0.1) * (p - vec2(0.12, 0.54)), vec2(0.13, 0.1)) - 0.04);
		d = min(d, sd_box(rot(0.15 * s) * (p - vec2(-0.55, 0.0 + 0.05 * s)), vec2(0.1, 0.3)) - 0.05); d = min(d, sd_box(rot(-0.15 * s) * (p - vec2(0.55, 0.0 - 0.05 * s)), vec2(0.1, 0.3)) - 0.05);
		d = min(d, sd_box(p - vec2(-0.18 + 0.06 * s, -0.55), vec2(0.1, 0.2)) - 0.04); d = min(d, sd_box(p - vec2(0.18 - 0.06 * s, -0.55), vec2(0.1, 0.2)) - 0.04); d += 0.03 * (vnoise(p * 9.0) - 0.4);
		vec2 q = p - vec2(0.0, 0.1); float lo = abs(q.x) * 1.7 + abs(q.y); lum = smoothstep(0.022, 0.0, abs(length(q) - 0.19)) + smoothstep(0.03, 0.0, abs(lo - 0.14)) + smoothstep(0.06, 0.02, length(q)); lum += smoothstep(0.018, 0.0, abs(q.y)) * step(0.19, abs(q.x)) * step(abs(q.x), 0.3) * 0.8; lum += smoothstep(0.03, 0.012, length((p - vec2(0.18, 0.55)) * vec2(0.7, 1.6)));
	}
	lum = clamp(lum, 0.0, 1.0); return d;
}
float bosse(float d) { float h = clamp(-d / 0.2, 0.0, 1.0); return sqrt(1.0 - (1.0 - h) * (1.0 - h)) * 0.2; }
void fragment() {
	vec2 g = UV * 8.0; vec2 cel = floor(g); vec2 f = fract(g); vec2 p = vec2(f.x * 2.0 - 1.0, 1.0 - f.y * 2.0) * 1.04;
	int k = int(cel.y); float a = cel.x / 8.0 * TAU; float lum; vec3 t; float d = corps(p, k, a, lum, t);
	float l0; vec3 t0; float e = 0.012; float dx = bosse(corps(p + vec2(e, 0.0), k, a, l0, t0)) - bosse(corps(p - vec2(e, 0.0), k, a, l0, t0)); float dy = bosse(corps(p + vec2(0.0, e), k, a, l0, t0)) - bosse(corps(p - vec2(0.0, e), k, a, l0, t0));
	float grain = fbm(p * 7.0 + float(k) * 9.0); vec3 n = normalize(vec3(-dx, -dy, 2.0 * e * 0.85) + vec3((grain - 0.5) * 0.012, (fbm(p * 7.0 + 50.0) - 0.5) * 0.012, 0.0));
	float px = 2.0 / 128.0; float al = smoothstep(px * 0.7, -px * 0.7, d);
	if (passe == 0) { vec3 col = t * (0.55 + 0.9 * grain) * mix(0.6, 1.15, smoothstep(-0.8, 0.6, p.y)); col *= mix(0.55, 1.0, smoothstep(0.0, -0.05, d)); COLOR = vec4(sqrt(max(col, 0.0)), al); }
	else COLOR = vec4(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, lum, al);
}
