shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
uniform sampler2D t_couleur : repeat_enable, filter_linear_mipmap;
uniform sampler2D t_relief : repeat_enable, filter_linear_mipmap;
uniform sampler2D t_lumiere : filter_linear, repeat_disable;
uniform vec2 pas_lumiere; uniform float temps;
varying vec2 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 u = monde / 1000.0; vec4 c = texture(t_couleur, u); vec4 r = texture(t_relief, u); c.rgb *= c.rgb;
	// Grandes variations de terrain : marais bleu, forets de cendre, ruines violettes.
	float z = vnoise(monde / 1900.0 + 7.0), z2 = vnoise(monde / 1500.0 + 91.0);
	vec3 region = mix(mix(vec3(0.72, 0.95, 1.12), vec3(1.2, 0.86, 0.74), smoothstep(0.35, 0.65, z)), vec3(0.98, 0.8, 1.22), smoothstep(0.55, 0.8, z2)); c.rgb *= region * (0.82 + 0.36 * vnoise(monde / 240.0));
	vec3 l = texture(t_lumiere, SCREEN_UV).rgb;
	float lx = dot(texture(t_lumiere, SCREEN_UV + vec2(pas_lumiere.x, 0.0)).rgb - texture(t_lumiere, SCREEN_UV - vec2(pas_lumiere.x, 0.0)).rgb, vec3(0.4)); float ly = dot(texture(t_lumiere, SCREEN_UV + vec2(0.0, pas_lumiere.y)).rgb - texture(t_lumiere, SCREEN_UV - vec2(0.0, pas_lumiere.y)).rgb, vec3(0.4));
	vec2 g = vec2(lx, ly); float gl = length(g); vec3 dir = normalize(vec3(g / (gl + 0.02), 0.75)); vec3 n = vec3(r.xy * 2.0 - 1.0, 0.0); n.z = sqrt(max(1.0 - dot(n.xy, n.xy), 0.05));
	float dif = max(dot(n, dir), 0.0) * 1.25; float spec = pow(max(dot(reflect(-dir, n), vec3(0.0, 0.0, 1.0)), 0.0), mix(12.0, 60.0, r.z));
	vec3 amb = vec3(0.02, 0.026, 0.05); vec3 col = c.rgb * (amb + l * dif); col += l * spec * mix(0.05, 0.75, r.z);
	col = mix(col, col * 0.6 + l * 0.05 + vec3(0.004, 0.008, 0.016), r.z * 0.6);
	// Cercles runiques rares, qui s'eveillent quand la lumiere approche.
	vec2 q = monde / 560.0; vec2 ce = floor(q); float h = hash21(ce + 3.0); if (h > 0.72) { vec2 p = (fract(q) - 0.5 - 0.22 * (hash22(ce) - 0.5)) * 560.0; float d = length(p); if (d < 104.0) { float an = atan(p.y, p.x) + temps * 0.08 * (h > 0.86 ? 1.0 : -1.0); float s = fract(an * 1.27324); float t = smoothstep(2.6, 0.6, abs(d - 88.0)) + smoothstep(2.2, 0.5, abs(d - 66.0)) + smoothstep(9.0, 7.0, abs(d - 77.0)) * smoothstep(0.12, 0.08, abs(s - 0.5)) * 0.9 + smoothstep(2.0, 0.5, abs(d - 40.0)) * step(0.3, fract(an * 0.95493)); vec2 z = rot(floor(an / 1.0472 + 0.5) * 1.0472) * p; t += smoothstep(2.0, 0.5, abs(z.x - 33.0)) * step(d, 66.0) * 0.5; t *= smoothstep(0.25, 0.6, vnoise(monde / 17.0) + 0.12); float ec = 0.5 + 0.5 * sin(temps * 1.1 + h * 50.0); col += t * mix(vec3(0.12, 0.4, 0.85), vec3(0.65, 0.2, 0.85), smoothstep(0.4, 0.7, z2)) * (0.05 + 0.12 * ec + 1.5 * dot(l, vec3(0.25))); } }
	COLOR = vec4(col, 1.0);
}
