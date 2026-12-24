class_name Butin
extends RefCounted
# Eclats d'ame (experience) et objets ramasses : coeur, coffre, aimant.
const MAX := 230
var g; var n := 0
var x := PackedFloat32Array(); var y := PackedFloat32Array(); var v := PackedInt32Array(); var att := PackedFloat32Array(); var objets: Array = []
func _init(jeu) -> void:
	g = jeu
	for a in [x, y, v, att]: a.resize(MAX)
func vider() -> void: n = 0; objets.clear()
func poser(px: float, py: float, val: int) -> void:
	if n >= MAX:
		var i := randi() % n; v[i] += val; return
	x[n] = px; y[n] = py; v[n] = val; att[n] = 0.0; n += 1
func objet(genre: String, px: float, py: float, mini_rar := 0) -> void: objets.append({"g": genre, "x": px, "y": py, "t": 0.0, "m": mini_rar})
func tout_attirer() -> void: for i in n: att[i] = maxf(att[i], 0.01)
func avancer(dt: float) -> void:
	var p: Vector2 = g.joueur.pos; var r: float = g.joueur.aimant; r *= r
	for i in range(n - 1, -1, -1):
		var ex := p.x - x[i]; var ey := p.y - 10.0 - y[i]; var q := ex * ex + ey * ey
		if att[i] > 0.0:
			att[i] += dt; var l := sqrt(q) + 0.01; var w := (-140.0 + att[i] * 1500.0) * dt; x[i] += ex / l * w; y[i] += ey / l * w
			if l < 22.0 or (l < w + 10.0 and w > 0.0): g.gagner_xp(v[i], x[i], y[i]); n -= 1; x[i] = x[n]; y[i] = y[n]; v[i] = v[n]; att[i] = att[n]
		elif q < r: att[i] = 0.01
		elif q > 3.2e6: n -= 1; if i != n: x[i] = x[n]; y[i] = y[n]; v[i] = v[n]; att[i] = att[n]
	for i in range(objets.size() - 1, -1, -1):
		var o: Dictionary = objets[i]; o.t += dt
		if Vector2(o.x - p.x, o.y - p.y).length() < 46.0: objets.remove_at(i); g.ramasser(o)
static func teinte(val: int) -> Color: return Color(0.25, 0.6, 1.0) if val < 4 else Color(0.3, 1.0, 0.55) if val < 12 else Color(1.0, 0.35, 0.75)
func dessiner() -> void:
	var e: Effets = g.effets
	for i in n:
		if not g.visible(x[i], y[i], 30.0): continue
		var s := 26.0 if v[i] < 4 else 34.0 if v[i] < 12 else 44.0; e.poser(Effets.GEMME, x[i], y[i] + sin(g.horloge * 3.0 + i) * 2.0, 0.0, s, s * 1.15, teinte(v[i]), 0.0, float(i) * 0.7, 0.0, att[i] == 0.0)
	for o in objets:
		if not g.visible(o.x, o.y, 80.0): continue
		var c := Color(1.0, 0.7, 0.2) if o.g == "coffre" else Color(1.0, 0.2, 0.3) if o.g == "coeur" else Color(0.35, 0.6, 1.0); var k := Effets.COFFRE if o.g == "coffre" else Effets.SOIN if o.g == "coeur" else Effets.CIBLE; var s := 92.0 if o.g == "coffre" else 56.0; var yy: float = o.y - 10.0 + sin(g.horloge * 2.6) * 4.0
		e.poser(k, o.x, yy, 0.0, s, s, c, 0.5, o.x); e.lumiere(o.x, yy, 190.0, c, 0.9)
		if o.g == "coffre" and randf() < 0.12: e.etincelle(o.x + randf_range(-30, 30), o.y, 0, -60, c, 7.0, 0.8)
