// Remplace le bleu du heros par la couleur de son chapeau (en haut) et de sa robe (en bas).
vec3 teindre(vec3 c, vec2 uv, vec3 chapeau, vec3 robe) { float m = smoothstep(0.1, 0.24, c.b - max(c.r * 1.05, c.g * 0.95)) ; vec3 k = uv.y < 0.565 ? chapeau : robe; float l = c.b / 0.95; vec3 n = k * l + max(c.r - 0.2 * l, 0.0) * 0.8; return mix(c, clamp(n, 0.0, 1.0), m); }
