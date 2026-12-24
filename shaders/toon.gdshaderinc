// Pinceau cartoon : chaque morceau est pose par-dessus les precedents, avec contour, ombre nette et reflet.
#include "sdf.gdshaderinc"
const vec3 SOLEIL = vec3(-0.52, 0.68, 0.52);
struct Toile { vec3 c; float a; vec3 n; float lum; float px; vec2 sg; };
Toile toile(vec2 p) { Toile t; t.c = vec3(0.1, 0.05, 0.16); t.a = 0.0; t.n = vec3(0.0, 0.0, 1.0); t.lum = 0.0; t.px = max(abs(dFdx(p.x)), abs(dFdy(p.y))); t.sg = vec2(sign(dFdx(p.x)), sign(dFdy(p.y))); return t; }
vec3 encre(vec3 k) { return k * k * 0.2 + vec3(0.075, 0.03, 0.13); }
// d = distance, k = couleur, r = arrondi du volume, e = epaisseur du contour
void part(inout Toile t, float d, vec3 k, float r, float e) {
	vec2 g = vec2(dFdx(d), dFdy(d)) * t.sg; g /= max(length(g), 0.00001); float h = clamp(-d / r, 0.0, 1.0); vec3 n = normalize(vec3(g * (1.0 - h * h), 0.22 + 0.95 * h)); float l = dot(n, SOLEIL);
	vec3 c = mix(k * vec3(0.63, 0.54, 0.82) + vec3(0.0, 0.0, 0.03), k, smoothstep(0.16, 0.3, l)); c = mix(c, mix(k, vec3(1.0, 0.97, 0.84), 0.42), smoothstep(0.86, 0.93, l) * step(0.05, r));
	float o = smoothstep(t.px, -t.px, d - e); t.c = mix(t.c, encre(k), o); t.a = max(t.a, o); t.lum *= 1.0 - o; float f = smoothstep(t.px, -t.px, d); t.c = mix(t.c, c, f); t.n = normalize(mix(t.n, n, f));
}
// Motif peint sur le volume deja pose : garde l'ombre du dessous.
void tache(inout Toile t, float d, vec3 k) { float f = smoothstep(t.px, -t.px, d) * t.a; float l = dot(t.n, SOLEIL); t.c = mix(t.c, mix(k * vec3(0.68, 0.6, 0.86), k, smoothstep(0.16, 0.3, l)), f); }
void plat(inout Toile t, float d, vec3 k, float lum) { float f = smoothstep(t.px, -t.px, d); t.c = mix(t.c, k, f); t.a = max(t.a, f); t.lum = mix(t.lum, lum, f); }
// Oeil : r = taille, vue = regard, col = colere (inclinaison de la paupiere), cote = 1 ou -1
void oeil(inout Toile t, vec2 p, vec2 r, vec2 vue, float col, float cote, vec3 iris) {
	float d = sd_ell(p, r); float cou = p.y - r.y * (0.62 - 0.35 * col) - p.x * 0.75 * col * -cote; d = max(d, cou); part(t, d, vec3(1.0, 0.99, 0.95), 0.02, 0.04); float ir = max(length((p - vue) * vec2(1.0, r.x / r.y * 1.05)) - r.x * 0.62, d); plat(t, ir, iris, 0.0); plat(t, max(length((p - vue) * vec2(1.0, r.x / r.y * 1.05)) - r.x * 0.38, d), vec3(0.06, 0.03, 0.1), 0.0); plat(t, max(length(p - vue - vec2(-r.x * 0.22, r.y * 0.2)) - r.x * 0.2, d), vec3(1.0), 0.0);
}
float etoile5(vec2 p, float r) { float a = atan(p.x, p.y); float s = TAU / 5.0; a = abs(mod(a + s * 0.5, s) - s * 0.5); vec2 q = vec2(sin(a), cos(a)) * length(p); vec2 b = vec2(sin(s * 0.5), cos(s * 0.5)) * r * 0.5; vec2 c = vec2(0.0, r); vec2 e = b - c; vec2 w = q - c; float u = clamp(dot(w, e) / dot(e, e), 0.0, 1.0); return length(w - e * u) * (e.x * w.y - e.y * w.x > 0.0 ? 1.0 : -1.0); }
