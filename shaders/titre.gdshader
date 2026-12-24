shader_type canvas_item;
render_mode unshaded;
uniform float temps;
varying vec2 pp;
void vertex() { pp = VERTEX; }
void fragment() { float a = texture(TEXTURE, UV).a; float h = clamp((pp.y + 78.0) / 84.0, 0.0, 1.0); vec3 c = mix(vec3(1.0, 0.95, 0.45), vec3(1.0, 0.5, 0.16), smoothstep(0.42, 0.52, h) * 0.6 + 0.4 * h); float e = (pp.x + pp.y * 0.5) / 640.0 - fract(temps * 0.16) * 2.4 + 0.9; c = mix(c, vec3(1.0), smoothstep(0.035, 0.025, abs(e)) * 0.75); COLOR = vec4(c, a * COLOR.a); }
