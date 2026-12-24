shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D t_monde : filter_linear, repeat_disable; uniform sampler2D b1 : filter_linear, repeat_disable; uniform sampler2D b2 : filter_linear, repeat_disable; uniform sampler2D b3 : filter_linear, repeat_disable; uniform sampler2D b4 : filter_linear, repeat_disable;
uniform vec2 p2; uniform vec2 p3; uniform vec2 p4; uniform float ratio = 1.78; uniform vec4 o0; uniform vec4 o1; uniform vec4 o2; uniform vec4 o3; // onde : x, y, rayon, force (unites = largeur d'ecran)
uniform float temps; uniform float danger = 0.0; uniform float fondu = 0.0; uniform float flou = 0.0; uniform float aberration = 1.0;
vec2 pousser(vec2 u, vec4 o) { if (abs(o.w) < 0.0001) return vec2(0.0); vec2 d = (u - o.xy) * vec2(1.0, ratio); float l = length(d) + 0.0001; float w = exp(-pow((l - o.z) / 0.07, 2.0)); return d / l * w * o.w * vec2(1.0, 1.0 / ratio); }
vec3 doux(sampler2D t, vec2 u, vec2 p) { return (texture(t, u + p * vec2(-0.5, -0.5)).rgb + texture(t, u + p * vec2(0.5, -0.5)).rgb + texture(t, u + p * vec2(-0.5, 0.5)).rgb + texture(t, u + p * vec2(0.5, 0.5)).rgb) * 0.25; }
vec3 aces(vec3 x) { return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0); }
void fragment() {
	vec2 u = UV; u -= pousser(u, o0) + pousser(u, o1) + pousser(u, o2) + pousser(u, o3); vec2 c = u - 0.5; float r2 = dot(c * vec2(1.0, ratio * 0.62), c * vec2(1.0, ratio * 0.62)); vec2 ab = c * (0.0012 + 0.0055 * r2 + 0.006 * danger) * aberration;
	vec3 m = vec3(texture(t_monde, u + ab).r, texture(t_monde, u).g, texture(t_monde, u - ab).b); if (flou > 0.0) m = mix(m, doux(b2, u, p2) * 1.0 + texture(b1, u).rgb * 0.2 + m * 0.25, flou);
	vec3 h = texture(b1, u).rgb * 0.5 + doux(b2, u, p2) * 0.55 + doux(b3, u, p3) * 0.62 + doux(b4, u, p4) * 0.7; m += h * 0.5;
	float v = smoothstep(1.15, 0.25, length(c * vec2(1.18, ratio * 0.74)) * 1.45); m *= mix(0.26, 1.0, v); m = mix(m, vec3(0.5, 0.01, 0.02), danger * (1.0 - v) * (0.45 + 0.2 * sin(temps * 6.0)));
	m *= 1.18; float lu = dot(m, vec3(0.25, 0.6, 0.15)); m = mix(m, m * vec3(0.84, 0.98, 1.24), smoothstep(0.3, 0.0, lu)); m = mix(vec3(lu), m, 1.14); m = aces(max(m, 0.0)); m = pow(m, vec3(1.0 / 2.2));
	float g = fract(sin(dot(FRAGCOORD.xy + fract(temps) * 61.0, vec2(12.9898, 78.233))) * 43758.5453); m += (g - 0.5) * 0.028; COLOR = vec4(m * (1.0 - fondu), 1.0);
}
