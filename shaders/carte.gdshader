shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Carte cartoon : couleur franche, rayures, contour epais et tranche sombre en bas. taille en pixels.
uniform vec2 taille = vec2(640.0, 220.0); uniform vec3 couleur = vec3(1.0, 0.6, 0.2); uniform float temps; uniform float presse = 0.0; uniform float age = 1.0; uniform float fusion = 0.0; uniform float graine = 0.0;
void pose(inout vec4 o, float d, vec3 k, float op) { float f = smoothstep(0.9, -0.9, d) * op; o.rgb = mix(o.rgb, k, f / max(f + o.a * (1.0 - f), 0.0001)); o.a = f + o.a * (1.0 - f); }
void fragment() {
	vec2 p = UV * taille - taille * 0.5; vec2 b = taille * 0.5 - vec2(20.0, 22.0); float r = 30.0; float en = 7.0 * presse; vec3 encre = vec3(0.13, 0.05, 0.2); vec4 o = vec4(encre, 0.0); float base = sd_box(p - vec2(0.0, 3.0), b - r) - r;
	if (fusion > 0.5) { float an = atan(p.y * 1.7, p.x); o = vec4(mix(couleur, vec3(1.0, 0.95, 0.6), 0.5), exp(-max(base, 0.0) * 0.13) * (0.55 + 0.45 * sin(an * 9.0 + temps * 2.5))); }
	pose(o, sd_box(p - vec2(0.0, 12.0), b - r) - r - 7.0, vec3(0.05, 0.01, 0.1), 0.35); pose(o, base - 7.0, encre, 1.0); pose(o, base, couleur * vec3(0.5, 0.42, 0.55), 1.0);
	vec2 q = p - vec2(0.0, -4.0 + en); float f = sd_box(q, b - vec2(0.0, 7.0) - r) - r; vec3 k = mix(couleur * vec3(0.92, 0.88, 0.95), couleur * vec3(0.66, 0.56, 0.74), UV.y); float ra = smoothstep(-0.06, 0.06, sin((p.x + p.y) * 0.085 - temps * 0.7)); k *= 1.0 - 0.055 * ra; k = mix(k, vec3(1.0), 0.14 * smoothstep(1.0, 0.0, length((p - vec2(-taille.x * 0.33, 0.0)) / vec2(170.0, 130.0))));
	if (fusion > 0.5) { float an = atan(p.y, p.x + taille.x * 0.33); k = mix(k, vec3(1.0, 0.95, 0.7), 0.24 * step(0.0, sin(an * 10.0 + temps * 0.9))); }
	pose(o, f, k, 1.0); float hl = max(abs(f + 7.0) - 1.8, q.y + b.y * 0.45); pose(o, hl, vec3(1.0), 0.55); float ec = (UV.x + UV.y * 0.3) - mix(-0.4, 2.0, clamp(age * 1.1, 0.0, 1.0)); pose(o, max(f, abs(ec) - 0.07), vec3(1.0), 0.4); if (presse > 0.0) pose(o, f, vec3(1.0), 0.16);
	COLOR = vec4(o.rgb, o.a * smoothstep(0.0, 0.2, age));
}
