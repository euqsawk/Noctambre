shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "heros.gdshaderinc"
// Icone de l'application : le Veilleur devant une grosse lune.
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0); float an = atan(p.y - 0.1, p.x); vec3 c = mix(vec3(0.42, 0.3, 0.92), vec3(0.24, 0.13, 0.62), clamp(length(p - vec2(0.0, 0.1)) * 0.8, 0.0, 1.0)); c = mix(c, vec3(0.52, 0.4, 1.0), 0.45 * smoothstep(-0.03, 0.03, sin(an * 12.0))); Toile t = toile(p); t.sg = vec2(sign(dFdx(UV.x)), -sign(dFdy(UV.y))); t.px = abs(dFdx(UV.x)) * 2.0;
	part(t, length(p - vec2(-0.02, 0.1)) - 0.72, vec3(1.0, 0.86, 0.36), 0.5, 0.035); tache(t, length(p - vec2(-0.45, 0.42)) - 0.1, vec3(0.98, 0.74, 0.26)); tache(t, length(p - vec2(0.4, 0.5)) - 0.08, vec3(0.98, 0.74, 0.26)); tache(t, length(p - vec2(-0.52, 0.02)) - 0.06, vec3(0.98, 0.74, 0.26));
	part(t, -(p.y + 0.66 + 0.05 * cos(p.x * 2.5)) * -1.0, vec3(0.36, 0.78, 0.46), 0.2, 0.03); vec2 q = (p - vec2(-0.03, -0.02)) * 1.24; heros(t, q, 0.8, 1.0); COLOR = vec4(mix(c, t.c, t.a), 1.0);
}
