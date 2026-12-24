class_name Boss
extends RefCounted
# Le Roi creux. Chaque attaque est annoncee au sol avant de frapper.
var g; var uid := -1; var actif := false; var allure := 1.0; var elan := Vector2.ZERO; var rage := 0.0; var charge := 0.0; var pos := Vector2.ZERO; var eclat := 0.0; var part := 1.0; var numero := 0
var _t := 0.0; var _att := ""; var _pas := 0; var _dir := Vector2.ZERO; var _ang := 0.0; var zones: Array = []; var _suite: Array = []; var fin := -1.0
func _init(jeu) -> void: g = jeu
func vider() -> void: actif = false; uid = -1; zones.clear(); numero = 0; fin = -1.0; allure = 1.0; elan = Vector2.ZERO; rage = 0.0; charge = 0.0
func appeler() -> void:
	numero += 1; var p: Vector2 = g.joueur.pos + Vector2(0, -430); var i: int = g.monstres.ajouter(Donnees.ROI, p.x, p.y, 36000.0 * pow(1.9, numero - 1), 2)
	if i < 0: g.monstres.n -= 1; i = g.monstres.ajouter(Donnees.ROI, p.x, p.y, 36000.0 * pow(1.9, numero - 1), 2)
	for k in g.monstres.n: if g.monstres.elite[k] == 0 and Vector2(g.monstres.px[k], g.monstres.py[k]).distance_to(g.joueur.pos) < 900.0: g.monstres.vie[k] = 0.0
	uid = g.monstres.uid[i]; actif = true; pos = p; _att = "pause"; _t = 2.2; allure = 0.0; elan = Vector2.ZERO; rage = 0.0; part = 1.0; fin = -1.0; _suite.clear()
	g.effets.explosion(p.x, p.y, 260.0, Color(1.0, 0.3, 0.1), 2.0); g.sons.jouer("boss"); g.annoncer("Le Roi creux" if numero == 1 else "Le Roi creux se relève", "Il réclame ta lumière", Color(1.0, 0.4, 0.2)); g.effets.secousse = 1.0
func _choisir() -> void:
	if _suite.is_empty():
		_suite = ["couronne", "charge", "pluie", "cohorte"]
		if rage > 0.5: _suite.append_array(["rayon", "charge"])
		_suite.shuffle()
	_att = _suite.pop_back(); _pas = 0; _t = 0.0
func avancer(dt: float) -> void:
	_zones(dt)
	if fin >= 0.0:
		fin += dt
		if randf() < dt * 14.0: g.effets.explosion(pos.x + randf_range(-110, 110), pos.y - 120.0 + randf_range(-130, 120), randf_range(40, 90), Color(1.0, 0.45, 0.15), 0.6)
		if fin > 2.4: fin = -1.0; actif = false; g.boss_vaincu(pos)
		return
	if not actif: return
	var m: Monstres = g.monstres; var i := -1
	for j in m.n: if m.uid[j] == uid: i = j; break
	if i < 0: return
	pos = Vector2(m.px[i], m.py[i]); eclat = m.eclat[i] * 0.3; part = m.vie[i] / m.vie_max[i]; rage = move_toward(rage, 1.0 if part < 0.5 else 0.0, dt * 0.6); _t -= dt; var vif := 1.0 + 0.45 * rage; var p: Vector2 = g.joueur.pos; var d: float = m.deg[i]; var haut := pos + Vector2(0, -110)
	if _att != "charge" and pos.distance_to(p) > 900.0: var q: Vector2 = g.point_hors_ecran(); m.px[i] = q.x; m.py[i] = q.y
	charge = move_toward(charge, 1.0 if _att in ["couronne", "pluie", "cohorte"] and _pas > 0 else 0.0, dt * 4.0); g.effets.lumiere(haut.x, haut.y, 420.0, Color(1.0, 0.32, 0.12), 0.8 + 0.5 * rage)
	match _att:
		"pause":
			allure = 1.0 if g.temps > 1.0 else 0.0; elan = Vector2.ZERO
			if _t <= 0.0: _choisir()
		"couronne":
			allure = 0.25
			if _t <= 0.0:
				if _pas > 0:
					var nb := 14 + int(6 * rage)
					for k in nb: var a := TAU * k / nb + _pas * 0.21; g.tirs_ennemis.tirer(haut.x, haut.y, cos(a), sin(a), 175.0 + 25.0 * rage, d * 0.45, 1)
					g.sons.jouer("comete", 1.4); g.effets.anneau(haut.x, haut.y, 150.0, 0.4, Color(1.0, 0.35, 0.12), 1.5)
				_pas += 1; _t = 0.62 / vif
				if _pas > 4: _repos(1.5)
		"charge":
			if _pas == 0: _pas = 1; _t = 0.95 / vif; allure = 0.0; _dir = (p - pos).normalized(); g.sons.jouer("boss", 1.5)
			elif _pas == 1:
				if _t > 0.3: _dir = _dir.slerp((p - pos).normalized(), minf(dt * 6.0, 1.0))
				var l := 620.0; g.effets.poser(Effets.RAYON, pos.x + _dir.x * l * 0.5, pos.y + _dir.y * l * 0.5, _dir.angle(), l, 150.0, Color(1.0, 0.16, 0.06) * 0.5, 0.55, 0.0, 0.0, true)
				if _t <= 0.0: _pas = 2; _t = 0.62; elan = _dir; allure = 15.5
			elif _pas == 2:
				if randf() < 0.7: g.effets.gerbe(pos.x + randf_range(-60, 60), pos.y, 2, Color(1.0, 0.4, 0.12), 160.0, 10.0, 0.6)
				g.effets.secousse = maxf(g.effets.secousse, 0.35)
				if _t <= 0.0: elan = Vector2.ZERO; g.effets.onde(pos.x, pos.y, 260.0, 0.5); _pas += 1; allure = 0.0; _t = 0.35 if rage > 0.5 else 0.0
			elif _t <= 0.0: _repos(1.4)
		"pluie":
			allure = 0.3
			if _t <= 0.0:
				if _pas > 0: for k in 2 + int(2 * rage): var a := randf() * TAU; var r := randf_range(0.0, 210.0) if k > 0 else 0.0; zones.append({"x": p.x + cos(a) * r + g.joueur.vit.x * 0.35, "y": p.y + sin(a) * r + g.joueur.vit.y * 0.35, "r": 82.0, "t": 0.0, "d": 1.15, "deg": d * 0.8})
				_pas += 1; _t = 0.42 / vif
				if _pas > 6: _repos(1.6)
		"cohorte":
			allure = 0.2
			if _t <= 0.0:
				if _pas == 1: g.encercler(12 + int(8 * rage), 330.0); g.sons.jouer("boss", 1.25); g.effets.onde(pos.x, pos.y, 400.0, 0.4)
				_pas += 1; _t = 0.6
				if _pas > 2: _repos(1.4)
		"rayon":
			allure = 0.0
			if _pas == 0: _pas = 1; _t = 0.9; _ang = (p - haut).angle() - 0.9
			elif _pas == 1:
				g.effets.poser(Effets.RAYON, haut.x + cos(_ang) * 500.0, haut.y + sin(_ang) * 500.0, _ang, 1000.0, 26.0, Color(1.0, 0.2, 0.08) * 0.6, 0.45)
				if _t <= 0.0: _pas = 2; _t = 3.2; g.sons.jouer("foudre", 0.6)
			else:
				var c := wrapf((p - haut).angle() - _ang, -PI, PI); _ang += signf(c) * dt * 0.52; g.effets.secousse = maxf(g.effets.secousse, 0.2); g.effets.poser(Effets.RAYON, haut.x + cos(_ang) * 500.0, haut.y + sin(_ang) * 500.0, _ang, 1000.0, 108.0, Color(1.0, 0.34, 0.12), 0.0, g.temps)
				for k in 5: g.effets.lumiere(haut.x + cos(_ang) * k * 190.0, haut.y + sin(_ang) * k * 190.0, 230.0, Color(1.0, 0.35, 0.12), 0.9)
				var q := p + Vector2(0, -10) - haut; var u := Vector2.from_angle(_ang)
				if q.dot(u) > 0.0 and absf(q.cross(u)) < 27.0: g.joueur.toucher(d * 0.8, haut.x, haut.y)
				if _t <= 0.0: _repos(1.6)
func _repos(t: float) -> void: _att = "pause"; _t = t / (1.0 + 0.5 * rage); allure = 1.0; elan = Vector2.ZERO
func _zones(dt: float) -> void:
	for k in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[k]; z.t += dt; var v: float = z.t / z.d
		if v < 1.0: g.effets.poser(Effets.CIBLE, z.x, z.y, 0.0, z.r * 2.25, z.r * 1.9, Color(1.0, 0.2, 0.08), v, z.x, 0.0, true); continue
		zones.remove_at(k); g.effets.explosion(z.x, z.y, z.r, Color(1.0, 0.35, 0.1), 1.0); g.sons.jouer("explosion", 0.8); var q := Vector2(g.joueur.pos.x - z.x, (g.joueur.pos.y - z.y) * 1.15)
		if q.length() < z.r: g.joueur.toucher(z.deg, z.x, z.y)
func tomber() -> void: fin = 0.0; allure = 0.0; elan = Vector2.ZERO; zones.clear(); g.tirs_ennemis.vider()
