shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Sol cartoon repetable. passe 0 = herbe peinte (vert neutre, teinte en jeu), passe 1 = terre et cailloux.
uniform int passe = 0;
void fragment() {
	vec3 c; float px = 1.0 / 3072.0;
	if (passe == 0) {
		const float N = 14.0; vec2 u = UV * N; px = N / 3072.0; vec2 w = u + 0.5 * vec2(tnoise(u * 2.0, N * 2.0), tnoise(u * 2.0 + 9.0, N * 2.0)); float a = tfbm(w * 0.5, N * 0.5), b = tfbm(w + 40.0, N);
		c = vec3(0.4, 0.74, 0.47); c = mix(c, vec3(0.34, 0.67, 0.46), smoothstep(0.475, 0.485, a)); c = mix(c, vec3(0.29, 0.6, 0.45), smoothstep(0.575, 0.585, a)); c = mix(c, vec3(0.5, 0.81, 0.48), smoothstep(0.595, 0.605, b) * (1.0 - smoothstep(0.45, 0.47, a)));
		for (int pas = 0; pas < 3; pas++) { float M = pas == 0 ? 14.0 : pas == 1 ? 21.0 : 28.0; vec2 v = UV * M; float q = M / 3072.0 * 1.2; vec2 n = floor(v), f = fract(v); for (int j = -1; j <= 1; j++) { for (int i = -1; i <= 1; i++) { vec2 o = vec2(float(i), float(j)); vec2 id = mod(n + o, M) + float(pas) * 71.0; vec2 h = hash22(id); vec2 r = f - o - 0.2 - 0.6 * h; r.y = -r.y; float z = hash21(id + 5.5);
			if (pas < 2) { if (z < 0.5) { for (int l = 0; l < 3; l++) { float s = float(l) - 1.0; float d = sd_cap(r, vec2(s * 0.05, 0.0), vec2(s * 0.12, 0.2 - 0.045 * abs(s)), 0.028, 0.006); c = mix(c, z < 0.25 ? vec3(0.25, 0.54, 0.42) : vec3(0.58, 0.87, 0.5), smoothstep(q, -q, d) * 0.85); } } }
			else if (z < 0.045) { vec3 k = z < 0.02 ? vec3(1.0, 1.0, 0.98) : z < 0.034 ? vec3(1.0, 0.82, 0.36) : vec3(1.0, 0.62, 0.8); float an = atan(r.y, r.x); float d = length(r) - 0.115 - 0.05 * cos(an * 5.0 + z * 90.0); c = mix(c, vec3(0.22, 0.46, 0.38), smoothstep(q, -q, d - 0.045) * 0.8); c = mix(c, k, smoothstep(q, -q, d)); c = mix(c, z < 0.034 && z > 0.02 ? vec3(0.9, 0.5, 0.2) : vec3(1.0, 0.76, 0.25), smoothstep(q, -q, length(r) - 0.05)); }
			else if (z > 0.93) { c = mix(c, vec3(0.27, 0.57, 0.43), smoothstep(q, -q, length(r) - 0.06)); } } } }
	} else {
		const float N = 8.0; vec2 u = UV * N; px = N / 2048.0; vec2 w = u + 0.6 * vec2(tnoise(u * 2.0, N * 2.0), tnoise(u * 2.0 + 9.0, N * 2.0)); float a = tfbm(w * 0.5, N * 0.5); c = vec3(0.86, 0.68, 0.48); c = mix(c, vec3(0.8, 0.6, 0.42), smoothstep(0.5, 0.51, a)); c = mix(c, vec3(0.92, 0.76, 0.55), smoothstep(0.41, 0.4, a));
		for (int pas = 0; pas < 2; pas++) { float M = pas == 0 ? 9.0 : 16.0; vec2 v = UV * M; float q = M / 2048.0; vec2 n = floor(v), f = fract(v); for (int j = -1; j <= 1; j++) { for (int i = -1; i <= 1; i++) { vec2 o = vec2(float(i), float(j)); vec2 id = mod(n + o, M) + float(pas) * 31.0; vec2 h = hash22(id); vec2 r = f - o - 0.25 - 0.5 * h; r.y = -r.y; float z = hash21(id + 2.5); if (z < 0.42) { vec2 t = vec2(0.13 + 0.12 * h.y, 0.1 + 0.07 * h.x) * (pas == 0 ? 1.0 : 0.72); float d = sd_ell(rot(h.x * 3.0) * r, t); c = mix(c, vec3(0.44, 0.28, 0.3), smoothstep(q, -q, d - 0.03)); vec3 k = mix(vec3(0.72, 0.7, 0.78), vec3(0.86, 0.8, 0.78), h.y); float d2 = sd_ell(rot(h.x * 3.0) * (r + vec2(-0.035, 0.05)), t); c = mix(c, k * vec3(0.72, 0.66, 0.84), smoothstep(q, -q, d)); c = mix(c, k, smoothstep(q, -q, max(d, d2 - 0.01))); } else if (z > 0.8 && pas == 1) { c = mix(c, vec3(0.7, 0.5, 0.36), smoothstep(q, -q, sd_cap(r, vec2(-0.13, 0.0), vec2(0.13, 0.03), 0.014, 0.014))); } } } }
	}
	COLOR = vec4(c, 1.0);
}
