shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D src : filter_linear, repeat_disable; uniform vec2 px; uniform bool tri = false;
vec3 lire(vec2 u) { vec3 c = min(texture(src, u).rgb, vec3(12.0)); if (tri) { float m = max(c.r, max(c.g, c.b)); c *= smoothstep(0.42, 1.25, m); c /= 1.0 + 0.12 * m; } return c; }
void fragment() { vec3 s = lire(UV) * 4.0 + (lire(UV + px * vec2(-1.0, -1.0)) + lire(UV + px * vec2(1.0, -1.0)) + lire(UV + px * vec2(-1.0, 1.0)) + lire(UV + px)) + (lire(UV + px * vec2(-2.0, 0.0)) + lire(UV + px * vec2(2.0, 0.0)) + lire(UV + px * vec2(0.0, -2.0)) + lire(UV + px * vec2(0.0, 2.0))) * 0.5; COLOR = vec4(s / 10.0, 1.0); }
