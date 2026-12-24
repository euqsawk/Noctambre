shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Verre sombre, lisere anime, brume coloree. taille en pixels.
uniform vec2 taille = vec2(640.0, 220.0); uniform vec3 couleur = vec3(1.0, 0.6, 0.2); uniform float temps; uniform float presse = 0.0; uniform float age = 1.0; uniform float fusion = 0.0; uniform float graine = 0.0; uniform float rayon = 20.0;
void fragment() {
	vec2 m = vec2(22.0); vec2 p = UV * taille - taille * 0.5; vec2 b = taille * 0.5 - m; float d = sd_box(p, b - rayon) - rayon; vec2 q = abs(p) - b; float coupe = (q.x + q.y + 26.0) * 0.7071; d = max(d, coupe);
	float dedans = smoothstep(0.8, -0.8, d); vec2 u = p / 210.0; float br = fbm(u * 1.6 + vec2(temps * 0.06 + graine, -temps * 0.04)); float br2 = fbm(u * 3.4 - vec2(temps * 0.05, graine) + br);
	vec3 fond = mix(vec3(0.028, 0.032, 0.055), vec3(0.05, 0.055, 0.09), UV.y); float cote = smoothstep(0.72, 0.0, UV.x); fond += couleur * (br * br2 * 0.34 * cote + 0.05 * cote) * (1.0 + 0.8 * fusion);
	float lis = smoothstep(1.7, 0.5, abs(d + 1.6)); float an = atan(p.y * 2.2, p.x); float tour = pow(0.5 + 0.5 * sin(an * 1.0 - temps * 1.3 + graine), 3.0); float lis2 = smoothstep(1.1, 0.3, abs(d + 8.0)) * 0.22; vec3 o = fond; o = mix(o, couleur * (0.6 + 1.0 * tour) + vec3(0.35) * tour * tour, lis * (0.75 + 0.25 * tour)); o += couleur * lis2; o += couleur * exp(d * 0.09) * 0.16 * (0.5 + tour);
	if (fusion > 0.5) { float ra = pow(0.5 + 0.5 * sin(an * 14.0 + temps * 0.8 + br * 4.0), 6.0); o += couleur * ra * 0.16 * smoothstep(0.0, 140.0, length(p)); }
	float ec = (UV.x + UV.y * 0.35) - mix(-0.4, 2.0, clamp(age * 1.1, 0.0, 1.0)); o += mix(couleur, vec3(1.0), 0.5) * exp(-ec * ec * 90.0) * 0.5; o += couleur * presse * 0.22; o += (hash21(floor(UV * taille)) - 0.5) * 0.012;
	float halo = exp(-max(d, 0.0) * (0.13 - 0.03 * fusion)) * (0.22 + 0.2 * tour + 0.35 * presse + 0.25 * fusion); float a = smoothstep(0.0, 0.25, age); COLOR = vec4(mix(couleur * 0.9, o, dedans), max(dedans * 0.965, halo * smoothstep(20.0, 6.0, d)) * a);
}
