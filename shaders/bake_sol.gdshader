shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Sol repetable. passe 0 = couleur + hauteur, passe 1 = relief (xy), humidite (z), runes (w).
uniform int passe = 0;
const float N = 12.0;
float haut(vec2 u, out float dalle, out float mousse, out float id) {
	vec2 w = u + 0.35 * vec2(tfbm(u * 2.0, N * 2.0) - 0.5, tfbm(u * 2.0 + 64.0, N * 2.0) - 0.5); vec2 v = tvoro(w, N); id = v.y;
	float use = smoothstep(0.42, 0.62, tfbm(u * 0.5 + 32.0, N * 0.5)); dalle = smoothstep(0.03, 0.11, v.x) * (1.0 - use * 0.85); mousse = smoothstep(0.45, 0.7, tfbm(u + 16.0, N) + 0.25 * (1.0 - dalle));
	float h = dalle * (0.55 + 0.25 * v.y); h += 0.22 * tfbm(u * 4.0, N * 4.0) + 0.12 * tfbm(u * 12.0, N * 12.0); h += mousse * 0.12 * tnoise(u * 32.0, N * 32.0);
	vec2 fi = tvoro(u * 2.0 + 0.3 * tfbm(u * 4.0, N * 4.0), N * 2.0); h -= 0.18 * smoothstep(0.035, 0.0, fi.x) * step(0.6, fi.y) * dalle; return h;
}
void fragment() {
	vec2 u = UV * N; float da, mo, id; float h = haut(u, da, mo, id); float a, b, c; float e = N / 1536.0;
	float hx = haut(u + vec2(e, 0.0), a, b, c) - haut(u - vec2(e, 0.0), a, b, c); float hy = haut(u + vec2(0.0, e), a, b, c) - haut(u - vec2(0.0, e), a, b, c); vec3 n = normalize(vec3(-hx, -hy, 2.0 * e * 5.5));
	if (passe == 0) { float g = tfbm(u * 6.0, N * 6.0); vec3 terre = mix(vec3(0.085, 0.075, 0.08), vec3(0.16, 0.135, 0.125), g); vec3 pierre = mix(vec3(0.17, 0.18, 0.215), vec3(0.29, 0.29, 0.32), 0.5 * g + 0.5 * id); vec3 vert = mix(vec3(0.06, 0.11, 0.085), vec3(0.13, 0.2, 0.12), g);
		vec3 col = mix(terre, pierre, da); col = mix(col, vert, mo * 0.75); col *= 0.55 + 0.75 * h; COLOR = vec4(sqrt(max(col, 0.0)), 1.0); }
	else { float flaque = smoothstep(0.34, 0.2, h) * (1.0 - mo); COLOR = vec4(n.xy * 0.5 + 0.5, flaque, 1.0); }
}
