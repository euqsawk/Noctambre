class_name TirsEnnemis
extends RefCounted
const MAX := 170
var g; var n := 0
var x := PackedFloat32Array(); var y := PackedFloat32Array(); var vx := PackedFloat32Array(); var vy := PackedFloat32Array(); var t := PackedFloat32Array(); var deg := PackedFloat32Array(); var type := PackedInt32Array()
func _init(jeu) -> void:
	g = jeu
	for a in [x, y, vx, vy, t, deg, type]: a.resize(MAX)
func vider() -> void: n = 0
func tirer(px: float, py: float, ux: float, uy: float, v: float, d: float, k: int) -> void:
	if n >= MAX: return
	x[n] = px; y[n] = py; vx[n] = ux * v; vy[n] = uy * v; t[n] = 5.0; deg[n] = d; type[n] = k; n += 1
func avancer(dt: float) -> void:
	var p: Vector2 = g.joueur.pos
	for i in range(n - 1, -1, -1):
		t[i] -= dt; x[i] += vx[i] * dt; y[i] += vy[i] * dt; var ex := x[i] - p.x; var ey := y[i] - (p.y - 14.0); var fin := t[i] <= 0.0
		if ex * ex + ey * ey < 460.0: g.joueur.toucher(deg[i], x[i], y[i]); g.effets.gerbe(x[i], y[i], 6, _c(type[i]), 170.0); fin = true
		if fin:
			n -= 1
			if i != n: x[i] = x[n]; y[i] = y[n]; vx[i] = vx[n]; vy[i] = vy[n]; t[i] = t[n]; deg[i] = deg[n]; type[i] = type[n]
func _c(k: int) -> Color: return Color(1.0, 0.16, 0.42) if k == 0 else Color(1.0, 0.3, 0.08)
func dessiner() -> void:
	for i in n:
		if not g.visible(x[i], y[i], 60.0): continue
		var s := 50.0 if type[i] == 0 else 58.0; g.effets.poser(Effets.TIR_ENNEMI, x[i], y[i], 0.0, s, s, _c(type[i]), 0.0, float(i)); g.effets.lumiere(x[i], y[i], 90.0, _c(type[i]), 0.6)
