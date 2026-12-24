shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Fond de l'ouverture de coffre. eveil : 0 = nuit, 1 = lumiere au maximum.
uniform vec2 taille = vec2(720.0, 1480.0); uniform float temps; uniform vec3 couleur = vec3(1.0, 0.5, 0.15); uniform float eveil = 0.0; uniform float eclair = 0.0; uniform float legende = 0.0; uniform float centre = 0.42;
vec3 arc(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	vec2 p = (UV - vec2(0.5, centre)) * taille; float r = length(p); float a = atan(p.y, p.x); vec3 k = mix(couleur, mix(couleur, arc(fract(a / TAU + temps * 0.06)), 0.45), legende); vec3 o = mix(vec3(0.09, 0.05, 0.2), vec3(0.05, 0.025, 0.12), smoothstep(100.0, 900.0, r));
	float ra = smoothstep(-0.12, 0.12, sin(a * 9.0 + temps * 0.55)); float rb = smoothstep(-0.1, 0.1, sin(a * 14.0 - temps * 0.8)); float por = smoothstep(1250.0 * eveil, 0.0, r); o = mix(o, k * 0.75, (0.32 + 0.4 * ra) * por * eveil); o += k * rb * 0.16 * por * eveil; o += mix(k, vec3(1.0), 0.55) * exp(-r / (70.0 + 120.0 * eveil)) * (0.35 + 0.85 * eveil);
	for (int i = 0; i < 3; i++) { float f = float(i); vec2 q = vec2(a * (5.0 + 2.0 * f), log(max(r, 1.0)) * 3.2 - temps * (0.9 + 0.3 * f)); vec2 ce = floor(q); vec2 h = hash22(ce + f * 9.0); vec2 d = fract(q) - 0.2 - 0.6 * h; float et = 1.0 - (abs(d.x) + abs(d.y)) * (9.0 - 3.0 * h.x) - 3.0 * min(abs(d.x), abs(d.y)); o += mix(k, vec3(1.0, 0.95, 0.75), 0.6) * smoothstep(0.0, 0.25, et) * step(0.5, h.x) * eveil * smoothstep(60.0, 170.0, r); }
	o = mix(o, vec3(1.0, 0.98, 0.92), eclair); COLOR = vec4(o, 1.0);
}
