shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Rayons de lumiere en biais et lucioles.
uniform sampler2D t_bruit : repeat_enable, filter_linear_mipmap; uniform float temps; uniform vec3 rayon = vec3(1.0, 0.8, 0.45); uniform float force = 0.2; uniform vec3 luciole = vec3(1.0, 0.85, 0.35);
varying vec2 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	float tr = dot(monde, vec2(0.86, -0.5)); float lo = dot(monde, vec2(0.5, 0.86)); float r = texture(t_bruit, vec2(tr / 1500.0 + temps * 0.004, lo / 9000.0 + temps * 0.002)).r; float f = texture(t_bruit, vec2(tr / 420.0 - temps * 0.006, lo / 6000.0)).g; float b = smoothstep(0.5, 0.72, r) * (0.55 + 0.75 * f) * (1.0 - 0.75 * SCREEN_UV.y); vec3 o = rayon * b * force;
	for (int i = 0; i < 2; i++) { float e = i == 0 ? 190.0 : 128.0; vec2 q = monde / e + vec2(sin(temps * 0.23 + float(i)) * 0.4, -temps * 0.07) + float(i) * 31.7; vec2 c = floor(q); vec2 h = fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453); vec2 d = fract(q) - 0.25 - 0.5 * h - 0.13 * vec2(sin(temps * (0.7 + h.x) + h.y * 6.28), cos(temps * (0.6 + h.y) + h.x * 6.28)); float l = length(d) * e; float p = max(0.35 + 0.65 * sin(temps * (1.2 + h.x) + h.y * 40.0), 0.0) * step(0.4, h.x); o += luciole * p * (smoothstep(3.2, 1.2, l) * 1.5 + exp(-l * 0.16) * 0.28); }
	COLOR = vec4(o, 0.0);
}
