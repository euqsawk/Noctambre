class_name Decor
extends RefCounted
# La carte est infinie : chaque parcelle est tiree au sort a partir de sa position, donc toujours identique quand on y revient.
const PARCELLE := 460.0
# case, taille, frequence, lumiere (rayon), couleur
const OBJETS := [[0, 118.0, 7.0, 0.0, Color.BLACK], [1, 132.0, 4.0, 0.0, Color.BLACK], [2, 330.0, 3.2, 0.0, Color.BLACK], [3, 300.0, 3.0, 0.0, Color.BLACK], [4, 230.0, 2.4, 0.0, Color.BLACK], [5, 150.0, 2.2, 250.0, Color(0.25, 0.55, 1.0)], [6, 118.0, 1.5, 300.0, Color(1.0, 0.45, 0.12)], [7, 96.0, 3.0, 170.0, Color(0.2, 0.95, 0.6)], [8, 84.0, 3.0, 0.0, Color.BLACK], [9, 130.0, 5.0, 0.0, Color.BLACK], [10, 100.0, 9.0, 0.0, Color.BLACK], [11, 215.0, 1.3, 120.0, Color(1.0, 0.25, 0.15)], [12, 330.0, 0.8, 0.0, Color.BLACK], [13, 230.0, 2.0, 0.0, Color.BLACK], [14, 170.0, 3.0, 0.0, Color.BLACK], [15, 92.0, 2.0, 200.0, Color(1.0, 0.62, 0.22)]]
var g; var parcelles := {}; var graine := 1
func _init(jeu) -> void: g = jeu
func vider() -> void: parcelles.clear(); graine = randi() % 100000
func _creer(c: Vector2i) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = hash(Vector3i(c.x, c.y, graine)); var res: Array = []; var tot := 0.0
	for o in OBJETS: tot += o[2]
	for i in r.randi_range(2, 5):
		var w := r.randf() * tot; var o: Array = OBJETS[0]
		for q in OBJETS:
			w -= q[2]
			if w <= 0.0: o = q; break
		var p := Vector2((c.x + r.randf()) * PARCELLE, (c.y + r.randf()) * PARCELLE); var ok := p.length() > 190.0
		for a in res: if Vector2(a.x - p.x, a.y - p.y).length() < (a.t + o[1]) * 0.3: ok = false
		if ok: res.append({"x": p.x, "y": p.y, "k": o[0], "t": o[1] * r.randf_range(0.85, 1.18), "s": 1.0 if r.randf() < 0.5 else -1.0, "l": o[3], "c": o[4], "f": 0.0})
	return res
func actifs() -> Array:
	var d: Vector2 = g.rendu.demi + Vector2(180, 340); var c: Vector2 = g.rendu.camera; var res: Array = []; var a := Vector2i(((c - d) / PARCELLE).floor()); var b := Vector2i(((c + d) / PARCELLE).floor())
	for cy in range(a.y, b.y + 1):
		for cx in range(a.x, b.x + 1):
			var k := Vector2i(cx, cy)
			if not parcelles.has(k): parcelles[k] = _creer(k)
			res.append_array(parcelles[k])
	if parcelles.size() > 160: parcelles.clear()
	return res
