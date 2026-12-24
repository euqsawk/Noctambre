shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "sdf.gdshaderinc"
// Ciel de la Constellation : six nebuleuses, une par sort.
uniform vec2 cam; uniform float zoom = 1.0; uniform vec2 taille = vec2(720.0, 1480.0); uniform float temps; uniform vec3 teintes[6]; uniform sampler2D t_bruit : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 e = (UV - 0.5) * taille; vec2 p = e / zoom + cam; float r = length(p); float a = atan(p.x, -p.y) / 1.0471976; a = mod(a + 6.0, 6.0); float n = texture(t_bruit, p / 1900.0 + vec2(temps * 0.002, 0.0)).r; float n2 = texture(t_bruit, p / 760.0 - vec2(0.0, temps * 0.004)).g; float b = a + (n - 0.5) * 0.7; int i0 = int(floor(mod(b, 6.0))); int i1 = (i0 + 1) % 6; float f = smoothstep(0.3, 0.7, fract(b)); vec3 c = mix(teintes[i0], teintes[i1], f);
	vec3 o = mix(vec3(0.115, 0.06, 0.25), vec3(0.065, 0.035, 0.17), smoothstep(200.0, 1500.0, r)); float neb = smoothstep(0.36, 0.72, n * 0.6 + n2 * 0.5); o += c * neb * 0.26 * smoothstep(120.0, 480.0, r) * smoothstep(1800.0, 1100.0, r); o += c * 0.07 * smoothstep(200.0, 700.0, r) * smoothstep(1900.0, 1300.0, r); o += vec3(1.0, 0.8, 0.45) * exp(-r / 130.0) * 0.35;
	for (int i = 0; i < 3; i++) { float k = float(i); float q = 150.0 - 38.0 * k; vec2 s = (e + cam * zoom * (0.35 + 0.2 * k)) / q + k * 17.3; vec2 ce = floor(s); vec2 h = hash22(ce); vec2 d = (fract(s) - 0.2 - 0.6 * h) * q; float t = 0.55 + 0.45 * sin(temps * (0.8 + h.x * 2.0) + h.y * 40.0); float l = length(d); float croix = max(1.0 - min(abs(d.x), abs(d.y)) * 1.3, 0.0) * max(1.0 - l / (5.0 + 5.0 * h.x), 0.0); o += mix(vec3(0.75, 0.8, 1.0), vec3(1.0, 0.9, 0.7), h.x) * step(0.45, h.y) * t * (smoothstep(1.9, 0.5, l) + croix * step(0.8, h.y)) * 0.75; }
	COLOR = vec4(o, 1.0);
}
