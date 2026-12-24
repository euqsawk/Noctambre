shader_type canvas_item;
render_mode unshaded;
void fragment() { float d = length(UV * 2.0 - 1.0); COLOR = vec4(0.0, 0.0, 0.005, smoothstep(1.0, 0.15, d) * 0.62); }
