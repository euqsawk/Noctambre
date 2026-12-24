shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "toon.gdshaderinc"
// Cadres des points de l'arbre, en gris clair pour etre teintes en jeu. 4 x 2 cases.
uniform int passe = 0;
void fragment() {
	vec2 g = UV * vec2(4.0, 2.0); vec2 c = floor(g); vec2 p = fract(g) * 2.0 - 1.0; p.y = -p.y; p *= 1.12; Toile t = toile(p); t.sg = vec2(sign(dFdx(UV.x)), -sign(dFdy(UV.y))); t.px = abs(dFdx(UV.x)) * 4.0 * 2.24; int k = int(c.y * 4.0 + c.x); vec3 bl = vec3(0.98); vec3 gr = vec3(0.7); float al = 1.0;
	if (k == 0) { part(t, length(p) - 0.74, bl, 0.5, 0.16); }
	else if (k == 1) { part(t, length(p) - 0.86, gr, 0.2, 0.12); part(t, length(p) - 0.66, bl, 0.4, 0.05); for (int i = 0; i < 4; i++) { vec2 q = rot(TAU / 4.0 * float(i) + 0.785) * p; part(t, length(q - vec2(0.0, 0.86)) - 0.12, bl, 0.1, 0.06); } }
	else if (k == 2) { for (int i = 0; i < 8; i++) { vec2 q = rot(TAU / 8.0 * float(i)) * p; part(t, sd_tri(q, vec2(-0.2, 0.7), vec2(0.2, 0.7), vec2(0.0, 1.02)) - 0.01, gr, 0.1, 0.07); } part(t, length(p) - 0.8, gr, 0.15, 0.07); part(t, length(p) - 0.66, bl, 0.5, 0.04); }
	else if (k == 3) { float d = max(abs(p.x) + abs(p.y) - 1.0, max(abs(p.x), abs(p.y)) - 0.74); part(t, d + 0.02, gr, 0.15, 0.1); part(t, d + 0.18, bl, 0.4, 0.04); }
	else if (k == 4) { vec2 q = abs(p); float d = max(max(q.x, q.y), (q.x + q.y) * 0.7071) - 0.8; part(t, d, gr, 0.15, 0.12); part(t, d + 0.17, bl, 0.4, 0.04); for (int i = 0; i < 4; i++) { vec2 z = rot(TAU / 4.0 * float(i)) * p; part(t, sd_tri(z, vec2(-0.16, 0.8), vec2(0.16, 0.8), vec2(0.0, 1.03)), bl, 0.08, 0.06); } }
	else if (k == 5) { t.c = vec3(1.0); float l = length(p) / 1.1; t.a = pow(max(1.0 - l, 0.0), 1.6); }
	else if (k == 6) { part(t, length(p) - 0.7, vec3(0.6), 0.6, 0.14); }
	else { float an = atan(p.y, p.x); t.c = vec3(1.0); float d = max(abs(length(p) - 0.94) - 0.06, 0.25 - abs(sin(an * 4.0))); t.a = smoothstep(t.px, -t.px, d); }
	COLOR = vec4(clamp(t.c, 0.0, 1.0), t.a * al);
}
