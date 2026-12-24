shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
// Le Veilleur : cape sombre, capuche, lanterne d'ambre au bout d'un baton.
uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform vec2 pas_lumiere; uniform float temps; uniform float marche; uniform float allure; uniform float eclat; uniform float geste; uniform vec3 ambre = vec3(1.0, 0.58, 0.18); uniform float miroir = 1.0;
float forme(vec2 p, out float lum, out float mat) {
	float s = sin(marche) * allure; p.y -= 0.028 * abs(cos(marche)) * allure + 0.01 * sin(temps * 2.0); lum = 0.0; mat = 0.0; vec2 q = p; float bas = smoothstep(0.3, -0.75, q.y); q.x += (0.1 * allure + 0.02 * sin(temps * 1.7)) * bas * bas + 0.035 * sin(q.y * 7.0 + marche) * bas * allure;
	float larg = mix(0.13, 0.35, smoothstep(0.34, -0.66, q.y)); float d = smax(abs(q.x + 0.02) - larg, abs(q.y + 0.16) - 0.5, 0.07); d = smax(d, -(q.y + 0.66 - 0.05 * abs(sin(q.x * 14.0 + marche * 0.5))), 0.02);
	d = min(d, sd_cap(p, vec2(-0.09, -0.6), vec2(-0.09 + 0.13 * s, -0.76), 0.055, 0.05)); d = min(d, sd_cap(p, vec2(0.09, -0.6), vec2(0.09 - 0.13 * s, -0.76), 0.055, 0.05)); d = smin(d, sd_ell(p - vec2(0.0, 0.28), vec2(0.25, 0.13)), 0.08);
	float cap = sd_ell(p - vec2(0.02, 0.48), vec2(0.2, 0.22)); cap = smin(cap, sd_tri(p, vec2(-0.17, 0.52), vec2(0.06, 0.66), vec2(-0.2, 0.76)), 0.07); d = smin(d, cap, 0.05); float v = sd_ell(p - vec2(0.085, 0.45), vec2(0.115, 0.145)); if (v < 0.0) mat = 1.0;
	lum += smoothstep(0.03, 0.01, length((p - vec2(0.13, 0.47)) * vec2(1.0, 1.5))) + smoothstep(0.028, 0.01, length((p - vec2(0.045, 0.47)) * vec2(1.0, 1.5)));
	vec2 h = vec2(0.46 + 0.06 * geste, 0.0 + 0.16 * geste); d = smin(d, sd_cap(p, vec2(0.13, 0.17), h, 0.085, 0.045), 0.05); vec2 b0 = h + vec2(-0.05, -0.7), b1 = h + vec2(0.05, 0.62); float ba = sd_cap(p, b0, b1, 0.02, 0.026); vec2 cr = b1 + vec2(0.06, 0.02); ba = min(ba, abs(length(p - cr) - 0.09) - 0.017 + step(0.0, p.x - cr.x) * step(p.y, cr.y) * 0.2); if (ba < d) mat = 2.0; d = min(d, ba);
	vec2 la = p - cr - vec2(0.07, -0.17 + 0.02 * sin(temps * 3.0)); float lan = sd_box(la, vec2(0.05, 0.07)) - 0.022; if (lan < d) mat = 3.0; d = min(d, lan); d = min(d, sd_cap(p, cr + vec2(0.07, -0.02), cr + vec2(0.07, -0.1), 0.008, 0.008)); lum += smoothstep(0.075, 0.02, length(la * vec2(1.2, 0.95))) * 2.0 * (0.85 + 0.15 * sin(temps * 17.0) * sin(temps * 7.3)); return d;
}
float bosse(float d) { float h = clamp(-d / 0.17, 0.0, 1.0); return sqrt(1.0 - (1.0 - h) * (1.0 - h)) * 0.17; }
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0) * 1.02; float lum, mat, a0, b0; float d = forme(p, lum, mat); float al = smoothstep(0.012, -0.012, d); float e = 0.014; float dx = bosse(forme(p + vec2(e, 0.0), a0, b0)) - bosse(forme(p - vec2(e, 0.0), a0, b0)), dy = bosse(forme(p + vec2(0.0, e), a0, b0)) - bosse(forme(p - vec2(0.0, e), a0, b0)); vec3 n = normalize(vec3(-dx, -dy, 2.0 * e * 0.8)); n.x *= miroir; n.y = -n.y;
	vec3 l = texture(t_lumiere, SCREEN_UV).rgb; vec2 g = vec2(dot(texture(t_lumiere, SCREEN_UV + vec2(pas_lumiere.x, 0.0)).rgb - texture(t_lumiere, SCREEN_UV - vec2(pas_lumiere.x, 0.0)).rgb, vec3(0.4)), dot(texture(t_lumiere, SCREEN_UV + vec2(0.0, pas_lumiere.y)).rgb - texture(t_lumiere, SCREEN_UV - vec2(0.0, pas_lumiere.y)).rgb, vec3(0.4))); vec2 gd = g / (length(g) + 0.015);
	vec3 t = mat < 0.5 ? mix(vec3(0.03, 0.042, 0.085), vec3(0.06, 0.08, 0.15), fbm(p * 5.0)) : mat < 1.5 ? vec3(0.008) : mat < 2.5 ? vec3(0.16, 0.1, 0.06) : vec3(0.12, 0.08, 0.05); if (mat < 0.5) t += vec3(0.32, 0.18, 0.06) * smoothstep(0.03, 0.0, abs(d + 0.028)) * smoothstep(0.15, -0.6, p.y) * 0.8;
	vec2 la = normalize(vec2((0.62 - p.x) * miroir, -(0.42 - p.y))); float pr = exp(-length(p - vec2(0.62, 0.42)) * 1.5); vec3 o = t * (vec3(0.1, 0.12, 0.2) + l * (0.35 + 0.9 * max(dot(n, normalize(vec3(gd, 0.6))), 0.0)) + ambre * pr * 3.2 * max(dot(n, normalize(vec3(la, 0.45))), 0.0)); o += (l * 0.6 * max(dot(n.xy, gd), 0.0) + ambre * pr * 1.5 * max(dot(n.xy, la), 0.0)) * pow(1.0 - n.z, 2.0);
	o += ambre * lum * (2.6 + 1.6 * geste); o = mix(o, vec3(2.2, 0.5, 0.4), eclat * 0.7); float halo = exp(-max(d, 0.0) * 26.0) * 0.18; COLOR = vec4(mix(ambre * 0.6, o, al), max(al, halo * (1.0 - al)));
}
