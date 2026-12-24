shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "heros.gdshaderinc"
// Le Veilleur : 8 images de marche x 2 lignes (baton au repos, baton brandi).
uniform int passe = 0;
void fragment() { vec2 g = UV * vec2(8.0, 2.0); vec2 cel = floor(g); vec2 f = fract(g); vec2 p = vec2(f.x * 2.0 - 1.0, 1.0 - f.y * 2.0) * 1.2; p.x += 0.08; p.y += 0.03; Toile t = toile(p); t.sg = vec2(sign(dFdx(UV.x)), -sign(dFdy(UV.y))); t.px = abs(dFdx(UV.x)) * 8.0 * 2.4; heros(t, p, cel.x / 8.0 * TAU, cel.y); if (passe == 0) COLOR = vec4(clamp(t.c, 0.0, 1.0), t.a); else COLOR = vec4(t.n.xy * 0.5 + 0.5, clamp(t.lum, 0.0, 1.0), t.a); }
