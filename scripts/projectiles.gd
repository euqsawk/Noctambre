class_name Projectiles
extends RefCounted
# Projectiles du joueur. Chaque comportement est une valeur, donc toutes les directions se cumulent librement.

const MAX := 240
var g
var n := 0
var x := PackedFloat32Array(); var y := PackedFloat32Array(); var vx := PackedFloat32Array(); var vy := PackedFloat32Array(); var t := PackedFloat32Array(); var deg := PackedFloat32Array(); var ray := PackedFloat32Array()
var guide := PackedFloat32Array(); var explose := PackedFloat32Array(); var bonus := PackedFloat32Array(); var feu := PackedFloat32Array(); var froid := PackedFloat32Array(); var retour := PackedFloat32Array(); var age := PackedFloat32Array()
var perce := PackedInt32Array(); var rebond := PackedInt32Array(); var eclats := PackedInt32Array(); var genre := PackedInt32Array(); var vu0 := PackedInt32Array(); var vu1 := PackedInt32Array(); var vu2 := PackedInt32Array()
var coul := PackedColorArray(); var source := PackedStringArray()
var _tous: Array
var _img := 0

func _init(jeu) -> void:
	g = jeu; _tous = [x, y, vx, vy, t, deg, ray, guide, explose, bonus, feu, froid, retour, age, perce, rebond, eclats, genre, vu0, vu1, vu2, coul, source]
	for a in _tous: a.resize(MAX)

func vider() -> void: n = 0

func tirer(k: int, src: String, px: float, py: float, dx: float, dy: float, v: float, d: float, r: float, duree: float, c: Color, o := {}) -> int:
	if n >= MAX: return -1
	var i := n; n += 1
	x[i] = px; y[i] = py; vx[i] = dx * v; vy[i] = dy * v; t[i] = duree; deg[i] = d; ray[i] = r; genre[i] = k; source[i] = src; coul[i] = c; age[i] = 0.0
	guide[i] = o.get("guide", 0.0); explose[i] = o.get("explose", 0.0); bonus[i] = o.get("bonus", 0.0); feu[i] = o.get("feu", 0.0); froid[i] = o.get("froid", 0.0); retour[i] = o.get("retour", 0.0)
	perce[i] = o.get("perce", 0); rebond[i] = o.get("rebond", 0); eclats[i] = o.get("eclats", 0); vu0[i] = o.get("sauf", -1); vu1[i] = -1; vu2[i] = -1
	return i

func _retirer(i: int) -> void:
	n -= 1
	if i == n: return
	x[i] = x[n]; y[i] = y[n]; vx[i] = vx[n]; vy[i] = vy[n]; t[i] = t[n]; deg[i] = deg[n]; ray[i] = ray[n]; guide[i] = guide[n]; explose[i] = explose[n]; bonus[i] = bonus[n]; feu[i] = feu[n]; froid[i] = froid[n]; retour[i] = retour[n]; age[i] = age[n]
	perce[i] = perce[n]; rebond[i] = rebond[n]; eclats[i] = eclats[n]; genre[i] = genre[n]; vu0[i] = vu0[n]; vu1[i] = vu1[n]; vu2[i] = vu2[n]; coul[i] = coul[n]; source[i] = source[n]

func avancer(dt: float) -> void:
	_img += 1; var m: Monstres = g.monstres
	for i in range(n - 1, -1, -1):
		t[i] -= dt; age[i] += dt
		if t[i] <= 0.0: _retirer(i); continue
		if guide[i] > 0.0 and (i + _img) % 4 == 0:
			var c := m.plus_proche(x[i] + vx[i] * 0.12, y[i] + vy[i] * 0.12, 230.0, vu0[i])
			if c >= 0:
				var v := sqrt(vx[i] * vx[i] + vy[i] * vy[i]); var a := atan2(vy[i], vx[i]); var b := atan2(m.py[c] - m.taille[c] * 0.2 - y[i], m.px[c] - x[i])
				a += clampf(wrapf(b - a, -PI, PI), -guide[i] * dt * 4.0, guide[i] * dt * 4.0); vx[i] = cos(a) * v; vy[i] = sin(a) * v
		if retour[i] > 0.0 and age[i] > retour[i]:
			var ex: float = g.joueur.pos.x - x[i]; var ey: float = g.joueur.pos.y - y[i]; var l := sqrt(ex * ex + ey * ey) + 0.01; vx[i] = lerpf(vx[i], ex / l * 640.0, dt * 7.0); vy[i] = lerpf(vy[i], ey / l * 640.0, dt * 7.0)
			if l < 26.0:
				if explose[i] > 0.0: g.sorts.explosion(x[i], y[i], explose[i], deg[i], source[i], coul[i], feu[i])
				_retirer(i); continue
		x[i] += vx[i] * dt; y[i] += vy[i] * dt
		if absf(x[i] - g.joueur.pos.x) > 900.0 or absf(y[i] - g.joueur.pos.y) > 1100.0: _retirer(i); continue
		var fini := false
		for j in m.dans_cercle(x[i], y[i], ray[i]):
			var u := m.uid[j]
			if u == vu0[i] or u == vu1[i] or u == vu2[i]: continue
			var v := sqrt(vx[i] * vx[i] + vy[i] * vy[i]) + 0.01; var nx := vx[i] / v; var ny := vy[i] / v
			vu2[i] = vu1[i]; vu1[i] = vu0[i]; vu0[i] = u
			if froid[i] > 0.0: m.refroidir(j, froid[i], 1.6)
			if feu[i] > 0.0: m.enflammer(j, feu[i], 3.0)
			m.blesser(j, deg[i], source[i], nx * 90.0, ny * 90.0); deg[i] *= 1.0 + bonus[i]
			if explose[i] > 0.0 and retour[i] <= 0.0: g.sorts.explosion(x[i], y[i], explose[i], deg[i] * 0.6, source[i], coul[i], feu[i], u)
			elif g.effets.n_part_libre() > 90: g.effets.gerbe(x[i], y[i], 3, coul[i], 150.0, 7.0, 0.3)
			if eclats[i] > 0:
				var a0 := randf() * TAU
				for e in eclats[i]: var a := a0 + TAU * e / eclats[i]; tirer(Effets.GLACE if genre[i] == Effets.GLACE else Effets.FLECHE, source[i], x[i], y[i], cos(a), sin(a), 430.0, deg[i] * 0.4, 9.0, 0.5, coul[i], {"sauf": u, "guide": guide[i]})
				eclats[i] = 0
			if perce[i] > 0: perce[i] -= 1
			elif rebond[i] > 0:
				rebond[i] -= 1; var c := m.plus_proche(x[i], y[i], 300.0, u)
				if c >= 0: var q := Vector2(m.px[c] - x[i], m.py[c] - y[i]).normalized() * v; vx[i] = q.x; vy[i] = q.y; t[i] = maxf(t[i], 0.7)
				else: fini = true
			else: fini = true
			if fini: break
		if fini: _retirer(i)

func dessiner() -> void:
	var e: Effets = g.effets
	for i in n:
		var a := atan2(vy[i], vx[i]); var k := genre[i]; var v := sqrt(vx[i] * vx[i] + vy[i] * vy[i])
		match k:
			Effets.FLECHE: e.poser(k, x[i], y[i], a, clampf(v * 0.17, 60.0, 150.0), 34.0, coul[i], 0.0, float(i) * 0.31)
			Effets.LAME: e.poser(k, x[i], y[i], age[i] * 16.0, 78.0, 78.0, coul[i], 0.0, float(i) * 0.31)
			Effets.GLACE: e.poser(k, x[i], y[i], a, 58.0, 24.0, coul[i], 0.0, float(i) * 0.31)
			_: e.poser(k, x[i], y[i], a, ray[i] * 5.0, ray[i] * 5.0, coul[i], 0.0, float(i) * 0.31)
		if i % 2 == 0 or n < 40: e.lumiere(x[i], y[i], 110.0, coul[i], 0.7)
