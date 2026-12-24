shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Lumiere du ciel : de grandes flaques de soleil glissent entre les nuages.
uniform sampler2D t_bruit : repeat_enable, filter_linear_mipmap; uniform vec3 ombre = vec3(0.6, 0.56, 0.86); uniform vec3 soleil = vec3(1.25, 1.02, 0.74); uniform float temps;
varying vec2 monde;
void vertex() { monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() { vec2 u = monde / 2600.0; float a = texture(t_bruit, u + vec2(temps * 0.0045, temps * 0.0022)).r * 0.65 + texture(t_bruit, u * 2.3 - vec2(temps * 0.003, -temps * 0.0045)).g * 0.35; COLOR = vec4(mix(ombre, soleil, smoothstep(0.38, 0.56, a)), 1.0); }
