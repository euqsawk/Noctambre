shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D t_bruit : repeat_enable, filter_linear_mipmap; uniform sampler2D t_lumiere : filter_linear, repeat_disable; uniform float temps; uniform float epais = 1.0;
varying vec2 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 u = monde / 900.0; float a = texture(t_bruit, u + vec2(temps * 0.012, temps * 0.004)).r; float b = texture(t_bruit, u * 1.9 + vec2(-temps * 0.017, temps * 0.009) + a * 0.12).g; float f = smoothstep(0.42, 0.95, a * 0.62 + b * 0.55) * epais; vec3 l = texture(t_lumiere, SCREEN_UV).rgb;
	// Poussieres en suspension, visibles seulement dans la lumiere.
	float pl = 0.0; for (int i = 0; i < 2; i++) { float e = i == 0 ? 74.0 : 47.0; vec2 q = monde / e + vec2(temps * (0.12 + 0.1 * float(i)), -temps * 0.22) + float(i) * 31.7; vec2 c = floor(q); vec2 h = fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453); vec2 d = fract(q) - 0.2 - 0.6 * h - 0.12 * sin(temps * (0.6 + h) + h * 6.28); pl += smoothstep(1.7 / e, 0.0, length(d)) * step(0.45, h.x) * (0.4 + 0.6 * sin(temps * 1.7 + h.y * 40.0)); }
	COLOR = vec4(vec3(0.012, 0.017, 0.032) * f + l * f * 0.15 + l * max(pl, 0.0) * 0.9, f * 0.3);
}
