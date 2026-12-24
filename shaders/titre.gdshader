shader_type canvas_item;
render_mode unshaded;
#include "sdf.gdshaderinc"
uniform float temps;
varying vec2 pp;
void vertex() { pp = VERTEX; }
void fragment() { float a = texture(TEXTURE, UV).a; float h = clamp((pp.y + 74.0) / 90.0, 0.0, 1.0); vec3 c = mix(vec3(1.0, 0.95, 0.82), vec3(0.98, 0.62, 0.24), h); float r = fbm(pp * 0.02 + vec2(0.0, temps * 0.25)); c = mix(c, vec3(0.85, 0.3, 0.1), smoothstep(0.55, 0.8, r) * h * 0.7); float e = pp.x / 640.0 - fract(temps * 0.12) * 2.6 + 0.8 + pp.y * 0.002; c += vec3(1.0, 0.9, 0.7) * exp(-e * e * 260.0) * 0.9; COLOR = vec4(c * COLOR.rgb, a * COLOR.a); }
