shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Planche 8 x 8 d'icones : r = trait, g = profondeur interieure, b = halo.
float arc(vec2 p, float r, float e) { return abs(length(p) - r) - e; }
float etoile(vec2 p, float n, float r0, float r1) { float a = atan(p.x, p.y); float s = TAU / n; a = abs(mod(a + s * 0.5, s) - s * 0.5); float l = length(p); vec2 q = vec2(sin(a), cos(a)) * l; vec2 b = vec2(sin(s * 0.5), cos(s * 0.5)) * r1; vec2 c = vec2(0.0, r0); vec2 e = b - c; vec2 w = q - c; float t = clamp(dot(w, e) / dot(e, e), 0.0, 1.0); return length(w - e * t) * sign(e.x * w.y - e.y * w.x) * 1.0; }
float fleche(vec2 p) { float d = sd_cap(p, vec2(0.0, -0.62), vec2(0.0, 0.3), 0.035, 0.05); d = min(d, sd_tri(p, vec2(-0.2, 0.24), vec2(0.2, 0.24), vec2(0.0, 0.72))); d = min(d, sd_cap(p, vec2(0.0, -0.42), vec2(-0.14, -0.62), 0.03, 0.02)); return min(d, sd_cap(p, vec2(0.0, -0.42), vec2(0.14, -0.62), 0.03, 0.02)); }
float lame(vec2 p) { return max(length(p) - 0.6, -(length(p - vec2(0.27, 0.1)) - 0.52)); }
float eclair(vec2 p) { return min(sd_tri(p, vec2(0.16, 0.75), vec2(-0.34, -0.06), vec2(0.12, -0.02)), sd_tri(p, vec2(-0.14, -0.78), vec2(0.36, 0.1), vec2(-0.12, 0.04))); }
float goutte(vec2 p, float r) { float d = length(p) - r; return smin(d, sd_tri(p, vec2(-r * 0.86, r * 0.45), vec2(r * 0.86, r * 0.45), vec2(0.0, r * 2.4)), 0.04); }
float flocon(vec2 p, float r) { float d = 9.0; for (int i = 0; i < 3; i++) { p = rot(TAU / 6.0) * p; vec2 q = abs(p); d = min(d, sd_cap(q, vec2(0.0), vec2(0.0, r), 0.035, 0.025)); d = min(d, sd_cap(q, vec2(0.0, r * 0.55), vec2(r * 0.25, r * 0.8), 0.028, 0.02)); } return d; }
float coeur(vec2 p, float r) { p /= r; p.y += 0.12; p.x = abs(p.x); float d = length(p - vec2(0.42, 0.36)) - 0.46; d = smin(d, sd_tri(p, vec2(-0.1, 0.4), vec2(0.86, 0.22), vec2(0.0, -0.78)), 0.05); return d * r; }
float esprit(vec2 p, float r) { p /= r; float d = length(p + vec2(0.0, 0.2)) - 0.42; d = smin(d, sd_tri(p, vec2(-0.38, 0.0), vec2(0.38, 0.0), vec2(0.1 + 0.1 * sin(p.y * 5.0), 0.85)), 0.12); d = max(d, -(length(vec2(abs(p.x) - 0.15, p.y + 0.18) * vec2(1.3, 1.0)) - 0.09)); return d * r; }
float ic(vec2 p, int k) {
	float d = 9.0;
	if (k == 0) d = fleche(rot(-0.78) * p);
	else if (k == 1) { for (int i = 0; i < 3; i++) { vec2 q = rot(TAU / 3.0 * float(i)) * p; d = min(d, lame((q - vec2(0.0, 0.42)) * 1.9) / 1.9); } d = min(d, length(p) - 0.09); }
	else if (k == 2) d = eclair(p);
	else if (k == 3) { vec2 q = p - vec2(-0.22, -0.26); d = length(q) - 0.34; for (int i = 0; i < 3; i++) { float f = float(i) - 1.0; vec2 o = vec2(-f, f) * 0.2; d = min(d, sd_cap(q, o + vec2(0.2), o + vec2(0.78 - 0.2 * abs(f)), 0.1, 0.01)); } }
	else if (k == 4) d = flocon(p, 0.72);
	else if (k == 5) d = esprit(p, 0.9);
	else if (k == 6) { d = sd_cap(p, vec2(0.0, -0.3), vec2(0.0, 0.74), 0.11, 0.02); d = min(d, sd_cap(p, vec2(-0.32, -0.3), vec2(0.32, -0.3), 0.05, 0.05)); d = min(d, sd_cap(p, vec2(0.0, -0.3), vec2(0.0, -0.66), 0.05, 0.05)); d = min(d, length(p - vec2(0.0, -0.72)) - 0.09); }
	else if (k == 7) { d = min(sd_tri(p, vec2(-0.42, 0.6), vec2(0.42, 0.6), vec2(0.0, 0.0)), sd_tri(p, vec2(-0.42, -0.6), vec2(0.42, -0.6), vec2(0.0, 0.0))); d = min(d, sd_box(p - vec2(0.0, 0.66), vec2(0.5, 0.05))); d = min(d, sd_box(p - vec2(0.0, -0.66), vec2(0.5, 0.05))); }
	else if (k == 8) { d = min(arc(p, 0.3, 0.045), arc(p, 0.62, 0.05)); d = min(d, length(p) - 0.1); }
	else if (k == 9) d = coeur(p, 0.78);
	else if (k == 10) { for (int i = 0; i < 3; i++) { vec2 q = p - vec2(-0.34 + float(i) * 0.36, 0.0); d = min(d, min(sd_cap(q, vec2(-0.16, 0.42), vec2(0.14, 0.0), 0.06, 0.08), sd_cap(q, vec2(-0.16, -0.42), vec2(0.14, 0.0), 0.06, 0.08))); } }
	else if (k == 11) { float a = max(abs(length(p - vec2(0.0, 0.0)) - 0.42) - 0.14, p.y); a = min(a, sd_box(vec2(abs(p.x) - 0.42, p.y - 0.18), vec2(0.14, 0.18))); a = min(a, sd_box(vec2(abs(p.x) - 0.42, p.y - 0.56), vec2(0.14, 0.09))); d = a; }
	else if (k == 12) { float o = max(length(p - vec2(0.0, -0.36)) - 0.76, length(p - vec2(0.0, 0.36)) - 0.76); d = max(o, -(length(p) - 0.3)); d = min(d, sd_ell(p, vec2(0.07, 0.24))); }
	else if (k == 13) { vec2 q = rot(-0.6) * p; d = max(length(q - vec2(-0.38, 0.0)) - 0.66, length(q - vec2(0.38, 0.0)) - 0.66); d = max(d, -(abs(q.x) - 0.028)); d = min(d, sd_cap(q, vec2(0.0, -0.4), vec2(0.0, -0.78), 0.03, 0.03)); }
	else if (k == 14) { for (int i = 0; i < 3; i++) { float f = float(i) - 1.0; d = min(d, fleche(rot(f * 0.5) * (p - vec2(0.0, -0.45)) * 1.12 - vec2(0.0, 0.42)) / 1.12); } }
	else if (k == 15) { d = min(arc(p, 0.5, 0.045), length(p) - 0.12); for (int i = 0; i < 4; i++) { vec2 q = rot(TAU / 4.0 * float(i)) * p; d = min(d, sd_cap(q, vec2(0.0, 0.4), vec2(0.0, 0.76), 0.045, 0.045)); } }
	else if (k == 16) { d = fleche(rot(-1.57) * p - vec2(0.0, 0.1)); for (int i = 0; i < 2; i++) { float s = float(i) * 2.0 - 1.0; d = min(d, sd_cap(p, vec2(-0.72, 0.3 * s), vec2(0.0, 0.3 * s), 0.01, 0.04)); } }
	else if (k == 17) { d = etoile(p, 8.0, 0.78, 0.32); d = max(d, -(length(p) - 0.17)); }
	else if (k == 18) { for (int i = 0; i < 5; i++) { vec2 q = rot(TAU / 5.0 * float(i)) * p; d = min(d, lame((q - vec2(0.0, 0.52)) * 2.7) / 2.7); } }
	else if (k == 19) { for (int i = 0; i < 3; i++) { float f = float(i); float y = 0.4 - f * 0.4; d = min(d, abs(p.y - y - 0.12 * sin(p.x * 6.0 + f)) * 0.8 - 0.06); } d = max(d, abs(p.x) - 0.68); }
	else if (k == 20) { vec2 q = rot(0.6) * p; d = lame((q - vec2(0.1, 0.1)) * 1.4) / 1.4; for (int i = 0; i < 3; i++) d = min(d, sd_cap(p, vec2(-0.75, -0.5 + 0.22 * float(i)), vec2(-0.3, -0.4 + 0.2 * float(i)), 0.01, 0.035)); }
	else if (k == 21) { d = lame(p * 1.15) / 1.15; d = min(d, flocon(p - vec2(0.3, 0.05), 0.36)); }
	else if (k == 22) { vec2 a = vec2(-0.55, 0.45), b = vec2(0.1, 0.2), c = vec2(-0.15, -0.4), e = vec2(0.55, -0.5); d = min(min(sd_cap(p, a, b, 0.035, 0.035), sd_cap(p, b, c, 0.035, 0.035)), sd_cap(p, c, e, 0.035, 0.035)); d = min(d, min(min(length(p - a), length(p - b)), min(length(p - c), length(p - e))) - 0.14); }
	else if (k == 23) { for (int i = 0; i < 3; i++) { float f = float(i) - 1.0; d = min(d, eclair((p - vec2(f * 0.46, 0.14 * abs(f))) * 1.6) / 1.6); } }
	else if (k == 24) { d = max(etoile(p, 10.0, 0.8, 0.5), -(length(p) - 0.42)); d = min(d, eclair(p * 2.2) / 2.2); }
	else if (k == 25) { d = max(abs(p.x) * 2.3 + abs(p.y) * 0.9 - 0.62, -0.0 - p.y - 0.7); d = min(d, max(arc(p - vec2(0.0, 0.1), 0.56, 0.035), 0.32 - abs(p.x))); d = min(d, sd_box(p - vec2(0.0, -0.72), vec2(0.3, 0.05))); }
	else if (k == 26) { d = goutte(p - vec2(0.0, -0.28), 0.42); d = max(d, -goutte(p - vec2(0.02, -0.42), 0.18)); }
	else if (k == 27) { for (int i = 0; i < 3; i++) { vec2 o = vec2(-0.42 + 0.42 * float(i), i == 1 ? -0.42 : 0.02); vec2 q = p - o; d = min(d, length(q) - 0.16); d = min(d, sd_cap(q, vec2(0.05), vec2(0.36, 0.52), 0.11, 0.01)); } }
	else if (k == 28) { d = length(p - vec2(0.0, 0.16)) - 0.46; d = max(d, -(length(p - vec2(0.14, 0.26)) - 0.13)); for (int i = 0; i < 5; i++) { float f = float(i) - 2.0; d = min(d, sd_cap(p, vec2(f * 0.22, -0.5), vec2(f * 0.32, -0.74), 0.045, 0.02)); } }
	else if (k == 29) { float a = atan(p.y, p.x), l = length(p); float s = abs(fract((a / TAU + l * 1.5) * 2.0) - 0.5); d = max((0.25 - s) * -1.0 * l * 0.8 + 0.06 * l - 0.06, l - 0.74); d = min(d, length(p) - 0.17); }
	else if (k == 30) { vec2 q = abs(rot(0.0) * p); d = max(q.x * 0.866 + q.y * 0.5, q.y) - 0.6; d = max(d, -(max(q.x * 0.866 + q.y * 0.5, q.y) - 0.5)); d = min(d, flocon(p, 0.4)); }
	else if (k == 31) { d = min(length(p) - 0.13, arc(p, 0.33, 0.045)); d = min(d, arc(p, 0.54, 0.035)); d = min(d, arc(p, 0.74, 0.024)); }
	else if (k == 32) { for (int i = 0; i < 6; i++) { vec2 q = rot(TAU / 6.0 * float(i)) * p - vec2(0.0, 0.48); d = min(d, max(abs(q.x) * 2.6 + abs(q.y) - 0.3, -9.0) * 0.4); } d = min(d, length(p) - 0.1); }
	else if (k == 33) { for (int i = 0; i < 3; i++) { vec2 q = rot(TAU / 3.0 * float(i)) * p; d = min(d, max(arc(q - vec2(0.0, 0.22), 0.42, 0.055), -q.x)); } }
	else if (k == 34) { d = esprit(p - vec2(0.0, 0.3), 0.5); d = min(d, esprit(p - vec2(-0.4, -0.3), 0.5)); d = min(d, esprit(p - vec2(0.4, -0.3), 0.5)); }
	else if (k == 35) { vec2 q = vec2(abs(p.x), p.y); d = max(max(q.x - 0.52, q.y - 0.62), length(q - vec2(-0.3, 0.2)) - 0.92); d = max(d, -(max(max(q.x - 0.4, q.y - 0.5), length(q - vec2(-0.3, 0.2)) - 0.79))); d = min(d, esprit(p - vec2(0.0, 0.04), 0.46)); }
	else if (k == 36) { d = length(p - vec2(-0.42, 0.0)) - 0.25; d = min(d, sd_box(p - vec2(0.25, 0.0), vec2(0.5, 0.055))); d = min(d, sd_box(p - vec2(0.2, 0.0), vec2(0.035, 0.24))); d = min(d, sd_box(p - vec2(0.44, 0.0), vec2(0.035, 0.16))); }
	else if (k == 37) { d = etoile(p, 9.0, 0.82, 0.5); d = max(d, -(length(p) - 0.42)); d = min(d, esprit(p, 0.52)); }
	else if (k == 38) { d = coeur(p, 0.8); d = max(d, -min(sd_box(p, vec2(0.07, 0.24)), sd_box(p, vec2(0.24, 0.07)))); }
	else if (k == 39) { d = min(sd_box(p - vec2(-0.24, 0.0), vec2(0.1, 0.45)), sd_box(p - vec2(0.24, 0.0), vec2(0.1, 0.45))) - 0.04; }
	else if (k == 40) { d = length(p - vec2(0.0, 0.14)) - 0.46; d = smin(d, sd_box(p - vec2(0.0, -0.38), vec2(0.24, 0.16)) - 0.04, 0.05); d = max(d, -(length(vec2(abs(p.x) - 0.19, p.y - 0.08)) - 0.14)); d = max(d, -sd_tri(p, vec2(-0.07, -0.2), vec2(0.07, -0.2), vec2(0.0, -0.06))); d = max(d, -(sd_box(vec2(abs(p.x) - 0.09, p.y + 0.5), vec2(0.018, 0.1)))); }
	else if (k == 41 || k == 42) { d = min(sd_box(p - vec2(-0.5, 0.0), vec2(0.13, 0.17)), sd_tri(p, vec2(-0.55, 0.0), vec2(-0.08, 0.5), vec2(-0.08, -0.5))); if (k == 41) { d = min(d, max(arc(p - vec2(-0.1, 0.0), 0.36, 0.045), 0.16 - p.x)); d = min(d, max(arc(p - vec2(-0.1, 0.0), 0.62, 0.045), 0.24 - p.x)); } else { d = min(d, sd_cap(p, vec2(0.16, 0.22), vec2(0.6, -0.22), 0.045, 0.045)); d = min(d, sd_cap(p, vec2(0.16, -0.22), vec2(0.6, 0.22), 0.045, 0.045)); } }
	else if (k == 43) { float a = atan(p.y, p.x); d = max(arc(p, 0.5, 0.07), -max(-(abs(a - 0.5) - 0.42), -9.0)); d = min(d, sd_tri(p, vec2(0.22, 0.42), vec2(0.66, 0.5), vec2(0.5, 0.06))); }
	else if (k == 44) d = sd_tri(p, vec2(-0.36, 0.56), vec2(-0.36, -0.56), vec2(0.62, 0.0)) - 0.03;
	else if (k == 45) d = etoile(p, 4.0, 0.85, 0.24);
	else if (k == 46) { vec2 q = vec2(abs(p.x), p.y); d = max(max(q.x - 0.54, q.y - 0.62), length(q - vec2(-0.3, 0.2)) - 0.95); d = max(d, -(sd_box(p - vec2(0.0, 0.03), vec2(0.045, 0.45)))); d = max(d, -(sd_box(p - vec2(0.0, 0.18), vec2(0.36, 0.045)))); }
	else if (k == 47) { vec2 q = vec2(abs(p.x), p.y); d = max(abs(q.x - 0.37) - 0.33, abs(p.y + 0.02 - 0.09 * sin(q.x * 3.2)) - 0.46); d = max(d, -(max(abs(q.x - 0.38) - 0.19, abs(abs(p.y - 0.06 - 0.09 * sin(q.x * 3.2)) - 0.13) - 0.03))); }
	else if (k == 48) { d = sd_box(p - vec2(0.0, -0.22), vec2(0.58, 0.28)) - 0.04; d = min(d, max(sd_ell(p - vec2(0.0, 0.14), vec2(0.62, 0.42)), 0.17 - p.y)); d = max(d, -(sd_box(p - vec2(0.0, -0.02), vec2(0.09, 0.1)) - 0.02)); }
	else if (k == 49) { for (int i = 0; i < 2; i++) { vec2 q = vec2(p.x * (i == 0 ? 1.0 : -1.0), p.y); for (int j = 0; j < 3; j++) { float f = float(j); d = min(d, sd_cap(q, vec2(0.1, -0.28 + f * 0.12), vec2(0.72 - f * 0.1, 0.18 + f * 0.24), 0.11, 0.03)); } } }
	else if (k == 50) { d = max(abs(length(p - vec2(0.0, 0.28)) - 0.3) - 0.1, min(-p.x - 0.02, 0.2 - p.y) * -1.0 - 0.35); d = max(abs(length(p - vec2(0.0, 0.28)) - 0.3) - 0.1, -(p.y - 0.26) - max(p.x, 0.0) * 3.0); d = min(d, sd_cap(p, vec2(0.05, 0.03), vec2(0.0, -0.2), 0.1, 0.095)); d = min(d, length(p - vec2(0.0, -0.52)) - 0.135); }
	else if (k == 51) { d = smin(sd_ell(p - vec2(0.0, -0.2), vec2(0.54, 0.46)), sd_box(p - vec2(0.0, 0.26), vec2(0.18, 0.1)) - 0.05, 0.14); d = max(d, -(sd_box(p - vec2(0.0, 0.2), vec2(0.34, 0.028)))); d = min(d, sd_tri(p, vec2(-0.3, 0.66), vec2(0.3, 0.66), vec2(0.0, 0.26)) - 0.03); d = max(d, -(etoile(p - vec2(0.0, -0.22), 4.0, 0.27, 0.1))); }
	else if (k == 52) { vec2 a = vec2(-0.5, -0.42), b = vec2(-0.32, 0.32), c = vec2(0.14, 0.02), e = vec2(0.52, 0.5), f = vec2(0.4, -0.5); d = min(min(sd_cap(p, a, b, 0.03, 0.03), sd_cap(p, b, c, 0.03, 0.03)), min(sd_cap(p, c, e, 0.03, 0.03), sd_cap(p, c, f, 0.03, 0.03))); d = min(d, min(min(length(p - a) - 0.13, length(p - b) - 0.15), min(etoile(p - c, 4.0, 0.34, 0.13), min(length(p - e) - 0.15, length(p - f) - 0.12)))); }
	else if (k == 53) { d = sd_box(p - vec2(0.0, -0.36), vec2(0.5, 0.1)) - 0.02; for (int i = 0; i < 3; i++) { float x = (float(i) - 1.0) * 0.36; d = min(d, sd_tri(p, vec2(x - 0.21, -0.3), vec2(x + 0.21, -0.3), vec2(x * 1.25, i == 1 ? 0.5 : 0.32))); d = min(d, length(p - vec2(x * 1.27, i == 1 ? 0.55 : 0.37)) - 0.085); } }
	else if (k == 54) { d = max(abs(p.x) * 0.9 + abs(p.y) * 0.62 - 0.5, -9.0); d = max(d, -(abs(p.x + 0.16 * sin(p.y * 9.0)) - 0.035)); d = max(d, -(sd_cap(p, vec2(0.05, 0.1), vec2(0.5, 0.26), 0.028, 0.02))); d = max(d, -(sd_cap(p, vec2(-0.06, -0.12), vec2(-0.5, -0.24), 0.028, 0.02))); }
	else if (k == 55) { d = etoile(p - vec2(-0.12, -0.08), 4.0, 0.62, 0.2); d = min(d, etoile(p - vec2(0.44, 0.42), 4.0, 0.3, 0.1)); d = min(d, etoile(p - vec2(0.42, -0.5), 4.0, 0.22, 0.08)); }
	else if (k == 56) { d = min(sd_cap(p, vec2(0.34, 0.5), vec2(-0.26, 0.0), 0.09, 0.09), sd_cap(p, vec2(-0.26, 0.0), vec2(0.34, -0.5), 0.09, 0.09)); }
	else if (k == 57) { d = min(sd_cap(p, vec2(0.0, -0.52), vec2(0.0, 0.46), 0.09, 0.09), min(sd_cap(p, vec2(0.0, 0.52), vec2(-0.38, 0.12), 0.09, 0.09), sd_cap(p, vec2(0.0, 0.52), vec2(0.38, 0.12), 0.09, 0.09))); }
	return d;
}
void fragment() {
	vec2 g = UV * 8.0; vec2 c = floor(g); vec2 p = fract(g) * 2.0 - 1.0; p.y = -p.y; p *= 1.12; int k = int(c.y * 8.0 + c.x); float d = ic(p, k) - 0.028; float bord = smoothstep(1.16, 0.95, max(abs(p.x), abs(p.y)));
	COLOR = vec4(smoothstep(0.014, -0.014, d), clamp(-d * 5.0, 0.0, 1.0), exp(-max(d, 0.0) * 6.0) * bord, 1.0);
}
