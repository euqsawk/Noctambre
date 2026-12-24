class_name Sorts
extends RefCounted
# Lancement des sorts et construction du build. rang() vaut 0 a 3, et 4 quand la fusion est obtenue.

var g
var pris := {}      # id -> {"dir": {direction: rang}, "fusion": bool, "t": minuteur, "n": compteur}
var passifs := {}
var relances := 2
var pylones: Array = []; var chutes: Array = []; var feux: Array = []; var trous: Array = []; var anneaux: Array = []; var follets: Array = []; var attente: Array = []
var angle := 0.0; var touches := {}; var t_envol := 0.0; var t_bliz := 0.0; var t_garde := 0.0; var t_arc := 0.0; var garde_prete := false
var _prof := 0

func _init(jeu) -> void: g = jeu

func vider() -> void:
	pris.clear(); passifs.clear(); relances = 2; angle = 0.0; touches.clear(); garde_prete = false
	for a in [pylones, chutes, feux, trous, anneaux, follets, attente]: a.clear()

func rang(id: String, dir: String) -> int:
	if not pris.has(id): return 0
	var r: int = pris[id].dir.get(dir, 0)
	return 4 if r == Donnees.RANG_MAX and pris[id].fusion else r

func apprendre(id: String) -> void: pris[id] = {"dir": {}, "fusion": false, "t": 0.2, "n": 0}

func degats(id: String) -> float:
	var r := 0
	for d in pris[id].dir: r += pris[id].dir[d]
	return Donnees.SORTS[id].degats * (1.0 + 0.16 * r) * (1.7 if pris[id].fusion else 1.0)

func couleur(id: String) -> Color:
	var c: Color = Donnees.SORTS[id].couleur; return c.lerp(Color(1.0, 0.95, 0.85), 0.12) if pris.has(id) and pris[id].fusion else c

# --- Cartes ------------------------------------------------------------------
func cartes() -> Array:
	var choix: Array = []
	for id in pris:
		var s: Dictionary = pris[id]; var ouvertes: Array = s.dir.keys()
		if ouvertes.size() == 2 and not s.fusion and s.dir[ouvertes[0]] == 3 and s.dir[ouvertes[1]] == 3:
			choix.append({"type": "fusion", "sort": id, "poids": 60.0, "cle": Donnees.cle_fusion(ouvertes[0], ouvertes[1])}); continue
		for d in Donnees.SORTS[id].dir:
			var r: int = s.dir.get(d, 0)
			if r >= Donnees.RANG_MAX or (r == 0 and ouvertes.size() >= Donnees.DIRECTIONS_PAR_SORT): continue
			choix.append({"type": "direction", "sort": id, "dir": d, "rang": r + 1, "poids": 5.0 + 2.5 * r})
	if pris.size() < Donnees.MAX_SORTS:
		for id in Donnees.SORTS: if not pris.has(id): choix.append({"type": "sort", "sort": id, "poids": 4.0 if g.niveau > 3 else 7.0})
	for id in Donnees.PASSIFS:
		var l: int = passifs.get(id, 0)
		if l < Donnees.PASSIFS[id].max and (l > 0 or passifs.size() < Donnees.MAX_PASSIFS): choix.append({"type": "passif", "id": id, "rang": l + 1, "poids": 2.6 + l * 0.6})
	var res: Array = []
	while res.size() < 3 and not choix.is_empty():
		var tot := 0.0
		for c in choix: tot += c.poids
		var x := randf() * tot; var i := 0
		while i < choix.size() - 1 and x > choix[i].poids: x -= choix[i].poids; i += 1
		res.append(choix[i]); choix.remove_at(i)
	while res.size() < 3: res.append({"type": "soin"})
	return res

func appliquer(c: Dictionary) -> void:
	match c.type:
		"sort": apprendre(c.sort)
		"direction": pris[c.sort].dir[c.dir] = c.rang
		"fusion": pris[c.sort].fusion = true
		"passif":
			passifs[c.id] = c.rang; g.joueur.recalculer(passifs)
			if c.id == "vitalite": g.joueur.soigner(20.0)
		"soin": g.joueur.soigner(30.0)

# --- Outils ------------------------------------------------------------------
func explosion(x: float, y: float, r: float, d: float, src: String, c: Color, feu := 0.0, sauf := -1) -> void:
	var m: Monstres = g.monstres; r *= g.joueur.aire; g.effets.explosion(x, y, r, c, clampf(r / 70.0, 0.5, 2.0)); g.sons.jouer("explosion", clampf(90.0 / r, 0.6, 1.3))
	for j in m.dans_cercle(x, y, r):
		if m.uid[j] == sauf: continue
		var q := Vector2(m.px[j] - x, m.py[j] - y).normalized() * 160.0
		if feu > 0.0: m.enflammer(j, feu, 3.0)
		m.blesser(j, d, src, q.x, q.y)

func sur_mise_a_mort(i: int, src: String) -> void:
	var m: Monstres = g.monstres; var x := m.px[i]; var y := m.py[i]; var u := m.uid[i]
	if src == "fleche" and rang("fleche", "traque") >= 3 and randf() < 0.6:
		var a := randf() * TAU; g.projectiles.tirer(Effets.FLECHE, "fleche", x, y, cos(a), sin(a), 420.0, degats("fleche") * 0.5, 10.0, 1.0, couleur("fleche"), {"guide": 9.0, "sauf": u})
	elif src == "foudre" and rang("foudre", "surcharge") >= 3 and _prof < 3 and randf() < 0.55:
		var c := m.plus_proche(x, y, 260.0, u)
		if c >= 0: attente.append({"t": 0.09, "x": x, "y": y, "u": m.uid[c]})
	if m.gel[i] > 0.0 and rang("nova", "gel") >= 3 and _prof < 3:
		_prof += 1; g.sons.jouer("glace", 1.2); explosion(x, y, 62.0, m.vie_max[i] * 0.12 + degats("nova") * 0.6, "nova", couleur("nova"), 0.0, u); _prof -= 1
	if rang("comete", "brasier") >= 3:
		for f in feux: if Vector2(f.x - x, f.y - y).length() < f.r: f.t = minf(f.t + 0.25, 7.0); f.r = minf(f.r + 2.5, 190.0); break

func _trouver(u: int) -> int:
	var m: Monstres = g.monstres
	for i in m.n: if m.uid[i] == u: return i
	return -1

func foudroyer(i: int, x0: float, y0: float, sauts: int, d: float) -> void:
	var m: Monstres = g.monstres; var c := couleur("foudre"); var vus := {}; var file: Array = [[i, x0, y0, sauts]]; var nb := 0
	var sur := rang("foudre", "surcharge"); var div := rang("foudre", "chaine") >= 3; _prof += 1
	while not file.is_empty() and nb < 14:
		var f: Array = file.pop_front(); var j: int = f[0]
		if j >= m.n or vus.has(m.uid[j]): continue
		nb += 1; vus[m.uid[j]] = true; var x := m.px[j]; var y := m.py[j] - m.taille[j] * 0.2
		g.effets.eclair(f[1], f[2], x, y, c, 30.0 if f[3] == sauts else 20.0); g.effets.lancer(Effets.BOULE, x, y, 0, 0, 50, 50, c, 0.22, 90, 0, 0, 0, false, 190.0)
		if sur >= 2: m.geler(j, 0.6)
		var u := m.uid[j]; m.blesser(j, d, "foudre")
		if sur >= 1: explosion(x, y, 52.0 + 10.0 * sur, d * 0.5, "foudre", c, 0.0, u)
		if f[3] > 0:
			var voisins := 2 if div else 1
			for w in m.dans_cercle(x, y, 190.0):
				if vus.has(m.uid[w]): continue
				file.append([w, x, y, f[3] - 1]); voisins -= 1
				if voisins == 0: break
	_prof -= 1

# --- Mise a jour -------------------------------------------------------------
func avancer(dt: float) -> void:
	for i in range(attente.size() - 1, -1, -1):
		attente[i].t -= dt
		if attente[i].t <= 0.0:
			var a: Dictionary = attente[i]; attente.remove_at(i); var j := _trouver(a.u)
			if j >= 0: foudroyer(j, a.x, a.y, 0, degats("foudre") * 0.6)
	for id in pris:
		var s: Dictionary = pris[id]; s.t -= dt * g.joueur.hate
		match id:
			"fleche": if s.t <= 0.0: s.t = Donnees.SORTS[id].delai; _fleche(s)
			"foudre": if s.t <= 0.0: s.t = Donnees.SORTS[id].delai * (0.8 if rang(id, "tempete") >= 3 else 1.0); _foudre()
			"comete": if s.t <= 0.0: s.t = Donnees.SORTS[id].delai * (0.8 if rang(id, "pluie") >= 3 else 1.0); _comete()
			"nova": if s.t <= 0.0: s.t = Donnees.SORTS[id].delai; _nova()
	if pris.has("lames"): _lames(dt)
	if pris.has("esprit"): _esprits(dt)
	_pylones(dt); _chutes(dt); _feux(dt); _trous(dt); _anneaux(dt); _blizzard(dt)

func _fleche(s: Dictionary) -> void:
	var p: Vector2 = g.joueur.pos + Vector2(0, -16); var m: Monstres = g.monstres; var j := m.plus_proche(p.x, p.y, 620.0); var d: Vector2 = g.joueur.regard
	if j >= 0: d = Vector2(m.px[j] - p.x, m.py[j] - m.taille[j] * 0.2 - p.y).normalized()
	var vo := rang("fleche", "volee"); var tr := rang("fleche", "traque"); var ce := rang("fleche", "celerite"); var ru := rang("fleche", "rupture"); s.n += 1
	var nb: int = 1 + [0, 1, 2, 4, 6][vo]; var dg := degats("fleche") * (1.25 if ce >= 2 else 1.0)
	var o := {"guide": [0.0, 3.2, 6.5, 6.5, 9.0][tr], "rebond": [0, 0, 1, 1, 3][tr], "perce": [0, 1, 3, 99, 99][ce], "bonus": [0.0, 0.0, 0.0, 0.12, 0.2][ce], "explose": [0.0, 44.0, 62.0, 62.0, 80.0][ru], "feu": 7.0 if ru >= 2 else 0.0, "eclats": [0, 0, 0, 4, 7][ru]}
	var v := 540.0 * (1.4 if ce >= 1 else 1.0) * (1.25 if ce >= 4 else 1.0); var c := couleur("fleche"); var cercle: bool = vo >= 3 and s.n % 4 == 0
	if cercle: nb = 14
	for i in nb:
		var a := d.angle() + (TAU * i / nb if cercle else (i - (nb - 1) * 0.5) * 0.15); g.projectiles.tirer(Effets.FLECHE, "fleche", p.x, p.y, cos(a), sin(a), v, dg, 13.0, 1.3, c, o)
	g.sons.jouer("fleche", randf_range(0.92, 1.1)); g.joueur.lancer_sort()

func _lames(dt: float) -> void:
	var mu := rang("lames", "multitude"); var ma := rang("lames", "maree"); var en := rang("lames", "envol"); var gi := rang("lames", "givre"); var m: Monstres = g.monstres; var e: Effets = g.effets
	angle += dt * 2.7 * g.joueur.hate; var c := couleur("lames").lerp(Color(0.5, 0.9, 1.0), 0.5 if gi > 0 else 0.0); var p: Vector2 = g.joueur.pos; var r0: float = 94.0 * g.joueur.aire * (1.35 if ma >= 2 else 1.0); var o := 0.5 + 0.5 * sin(angle * 0.55)
	if ma >= 1: r0 *= 0.8 + (0.75 if ma < 4 else 1.15) * o
	var nb: int = 2 + [0, 1, 2, 2, 4][mu]; var ext: int = [0, 0, 0, 2, 5][mu]; var dg := degats("lames") * (2.0 if ma >= 3 and o > 0.8 else 1.0)
	for i in nb + ext:
		var a := angle + TAU * i / nb if i < nb else -angle * 0.8 + TAU * (i - nb) / ext; var r := r0 if i < nb else r0 * 1.62; var x := p.x + cos(a) * r; var y := p.y + sin(a) * r * 0.86 - 10.0
		e.poser(Effets.LAME, x, y, a * 1.0 + angle * 4.0, 82.0, 82.0, c, 0.0, float(i)); e.poser(Effets.ETINCELLE, x - cos(a + PI * 0.5) * 16.0, y - sin(a + PI * 0.5) * 14.0, a + PI * 0.5, 74.0, 20.0, c * Color(0.45, 0.45, 0.45, 1), 0.3); e.lumiere(x, y, 105.0, c, 0.55)
		for j in m.dans_cercle(x, y, 22.0):
			var u := m.uid[j]
			if touches.get(u, -9.0) > g.temps - 0.32: continue
			touches[u] = g.temps
			if gi > 0:
				var deja := m.froid[j] > 0.0; m.refroidir(j, 0.3 if gi == 1 else 0.5, 1.6); m.coups_froid[j] += 1.0
				if gi >= 3 and deja and m.coups_froid[j] >= (4.0 if gi == 3 else 2.0): m.geler(j, 1.2); m.coups_froid[j] = 0.0
			m.blesser(j, dg, "lames", cos(a) * 110.0, sin(a) * 110.0); e.gerbe(m.px[j], m.py[j] - 14.0, 2, c, 130.0, 6.0, 0.25)
	if touches.size() > 500: touches.clear()
	if en >= 1:
		t_envol -= dt * g.joueur.hate
		if t_envol <= 0.0:
			t_envol = 4.0 if en == 1 else 2.5
			for i in nb: var a := angle + TAU * i / nb; g.projectiles.tirer(Effets.LAME, "lames", p.x + cos(a) * r0, p.y + sin(a) * r0, cos(a), sin(a), 520.0, dg * 1.5, 24.0, 2.2, c, {"perce": 99 if en >= 2 else 2, "retour": 0.55, "guide": 2.5, "explose": [0.0, 0.0, 0.0, 74.0, 110.0][en], "froid": 0.4 if gi > 0 else 0.0})
			g.sons.jouer("lame", 1.0)

func _foudre() -> void:
	var m: Monstres = g.monstres; var p: Vector2 = g.joueur.pos; var c := m.dans_cercle(p.x, p.y, 400.0); if c.is_empty(): return
	var nb: int = 1 + [0, 1, 2, 4, 7][rang("foudre", "tempete")]; var py := rang("foudre", "pylone"); var us: Array = []
	for i in nb: us.append(m.uid[c[randi() % c.size()]])
	for u in us:
		var j := _trouver(u)
		if j < 0: continue
		var x := m.px[j]; var y := m.py[j]; g.effets.onde(x, y, 90.0, 0.25); foudroyer(j, x + randf_range(-70, 70), y - 460.0, [0, 2, 4, 4, 7][rang("foudre", "chaine")], degats("foudre"))
		if py >= 1 and pylones.size() < (3 if py < 4 else 6): pylones.append({"x": x, "y": y, "t": 4.0, "c": 0.4})
	g.sons.jouer("foudre", randf_range(0.9, 1.1)); g.effets.secousse = minf(g.effets.secousse + 0.12, 1.0)

func _pylones(dt: float) -> void:
	var py := rang("foudre", "pylone"); var m: Monstres = g.monstres; var c := couleur("foudre") if pris.has("foudre") else Color.WHITE; t_arc -= dt; var arc := t_arc <= 0.0
	if arc: t_arc = 0.22
	for i in range(pylones.size() - 1, -1, -1):
		var q: Dictionary = pylones[i]; q.t -= dt; q.c -= dt * g.joueur.hate
		if q.t <= 0.0: pylones.remove_at(i); continue
		g.effets.poser(Effets.PYLONE, q.x, q.y - 26.0, 0.0, 74.0, 96.0, c, 1.0 - q.t / 4.0, q.x); g.effets.lumiere(q.x, q.y - 20.0, 150.0, c, 0.9)
		if q.c <= 0.0: q.c = 0.7 if py < 2 else 0.35; var j := m.plus_proche(q.x, q.y, 190.0); if j >= 0: foudroyer(j, q.x, q.y - 60.0, [0, 0, 1, 1, 3][rang("foudre", "chaine")], degats("foudre") * 0.45)
		if py >= 3 and arc and pylones.size() > 1:
			var w: Dictionary = pylones[(i + 1) % pylones.size()]; g.effets.eclair(q.x, q.y - 50.0, w.x, w.y - 50.0, c, 18.0, 0.24)
			for k in 7: var f := (k + 0.5) / 7.0; for j in m.dans_cercle(lerpf(q.x, w.x, f), lerpf(q.y, w.y, f), 24.0): m.blesser(j, degats("foudre") * 0.22, "foudre")

func _comete() -> void:
	var m: Monstres = g.monstres; var p: Vector2 = g.joueur.pos; var c := m.dans_cercle(p.x, p.y, 420.0); if c.is_empty(): return
	var ti := rang("comete", "titan"); var nb: int = 1 + [0, 1, 3, 6, 10][rang("comete", "pluie")]; var ech: float = [1.0, 1.35, 1.7, 1.8, 2.3][ti]
	for i in nb:
		var x := 0.0; var y := 0.0; var mieux := -1
		for e in 4:
			var j := c[randi() % c.size()]; var q := m.dans_cercle(m.px[j], m.py[j], 80.0).size()
			if q > mieux: mieux = q; x = m.px[j]; y = m.py[j]
		var f := 1.0 if i == 0 else 0.58; chutes.append({"x": x + (randf_range(-60, 60) if i > 0 else 0.0), "y": y + (randf_range(-60, 60) if i > 0 else 0.0), "t": 0.0, "d": 0.85 + i * 0.12, "r": 88.0 * ech * f, "deg": degats("comete") * f * (1.0 + 0.3 * mini(ti, 3)), "chef": i == 0})

func _chutes(dt: float) -> void:
	var m: Monstres = g.monstres; var go := rang("comete", "gouffre"); var br := rang("comete", "brasier"); var ti := rang("comete", "titan"); var c := couleur("comete") if pris.has("comete") else Color.WHITE
	for i in range(chutes.size() - 1, -1, -1):
		var q: Dictionary = chutes[i]; q.t += dt; var v: float = q.t / q.d; var r: float = q.r * g.joueur.aire
		if go >= 1: _aspirer(q.x, q.y, r * (1.7 if go == 1 else 2.5), (150.0 if go == 1 else 280.0) * dt)
		if v < 1.0:
			g.effets.poser(Effets.CIBLE, q.x, q.y, 0.0, r * 2.2, r * 2.2 * 0.8, c, v, q.x, 1.0 if go > 0 else 0.0, true); var h := (1.0 - v) * 760.0; var tx: float = q.x + h * 0.42; var ty: float = q.y - h
			g.effets.poser(Effets.COMETE, tx, ty, atan2(1.0, -0.42), r * 3.4, r * 1.7, c, v, q.x); g.effets.lumiere(tx, ty, r * 3.6, c, 1.3 * v + 0.2); continue
		chutes.remove_at(i); g.effets.explosion(q.x, q.y, r, c, 1.8); g.effets.secousse = minf(g.effets.secousse + 0.32, 1.0); g.sons.jouer("comete", clampf(100.0 / r, 0.6, 1.4))
		for j in m.dans_cercle(q.x, q.y, r): var w := Vector2(m.px[j] - q.x, m.py[j] - q.y).normalized() * (170.0 if ti < 2 else 420.0); m.blesser(j, q.deg, "comete", w.x, w.y)
		if br >= 1: feux.append({"x": q.x, "y": q.y, "r": r * (0.8 if br == 1 else 1.05), "t": 3.0 if br == 1 else 5.0, "c": 0.0})
		if go >= 3: trous.append({"x": q.x, "y": q.y, "r": r * 1.7, "t": 2.0 if go == 3 else 3.5})
		if ti >= 3 and q.chef: anneaux.append({"x": q.x, "y": q.y, "r": 20.0, "max": 720.0, "v": 900.0, "deg": q.deg * 0.18, "src": "comete", "vus": {}, "gel": 0.0, "c": c})
		if feux.size() > 9: feux.pop_front()

func _aspirer(x: float, y: float, r: float, f: float) -> void:
	var m: Monstres = g.monstres
	for j in m.dans_cercle(x, y, r):
		if m.elite[j] == 2: continue
		var d := Vector2(x - m.px[j], y - m.py[j]); var l := d.length() + 0.1; var k := minf(f, l) * (1.0 if m.elite[j] == 0 else 0.35); m.px[j] += d.x / l * k; m.py[j] += d.y / l * k

func _feux(dt: float) -> void:
	var m: Monstres = g.monstres
	for i in range(feux.size() - 1, -1, -1):
		var f: Dictionary = feux[i]; f.t -= dt; f.c -= dt
		if f.t <= 0.0: feux.remove_at(i); continue
		var a := clampf(f.t, 0.0, 1.0); g.effets.poser(Effets.FEU_SOL, f.x, f.y, 0.0, f.r * 2.3, f.r * 1.9, Color(1.0, 0.36, 0.1, a), 0.0, f.x, 0.0, true); g.effets.lumiere(f.x, f.y, f.r * 2.3, Color(1.0, 0.4, 0.12), 0.95 * a * randf_range(0.88, 1.08))
		if f.c <= 0.0: f.c = 0.3; for j in m.dans_cercle(f.x, f.y, f.r): m.enflammer(j, 6.0, 1.5); m.blesser(j, degats("comete") * 0.09, "comete")

func _trous(dt: float) -> void:
	for i in range(trous.size() - 1, -1, -1):
		var q: Dictionary = trous[i]; q.t -= dt
		if q.t <= 0.0: explosion(q.x, q.y, q.r * 0.5, degats("comete") * 0.8, "comete", Color(0.75, 0.35, 1.0)); trous.remove_at(i); continue
		_aspirer(q.x, q.y, q.r, 330.0 * dt); g.effets.poser(Effets.TROU, q.x, q.y, 0.0, q.r * 1.5, q.r * 1.5, Color(0.7, 0.35, 1.0), clampf(q.t, 0.0, 1.0), q.x); g.effets.lumiere(q.x, q.y, q.r * 1.7, Color(0.6, 0.3, 1.0), 1.0)
		if randf() < dt * 3.0: g.effets.onde(q.x, q.y, q.r * 1.2, -0.25)

func _nova() -> void:
	var ec := rang("nova", "echo"); var ep := rang("nova", "epines"); var p: Vector2 = g.joueur.pos; var c := couleur("nova")
	for i in 1 + [0, 1, 2, 2, 4][ec]:
		var f: float = 1.0 + (0.25 * i if ec >= 3 else 0.0); anneaux.append({"x": p.x, "y": p.y, "r": -150.0 * i, "max": 215.0 * g.joueur.aire * f, "v": 430.0, "deg": degats("nova") * f, "src": "nova", "vus": {}, "gel": [0.0, 0.8, 1.4, 1.4, 2.2][rang("nova", "gel")], "c": c, "suit": true})
	if ep >= 1:
		var nb: int = [0, 6, 10, 10, 18][ep]; var a0 := randf() * TAU
		for i in nb: var a := a0 + TAU * i / nb; g.projectiles.tirer(Effets.GLACE, "nova", p.x, p.y - 10.0, cos(a), sin(a), 470.0, degats("nova") * 0.6, 11.0, 1.0, c, {"froid": 0.35, "rebond": 3 if ep >= 3 else 0, "perce": 1})
	g.sons.jouer("glace", randf_range(0.92, 1.05)); g.effets.onde(p.x, p.y, 240.0, 0.35)

func _anneaux(dt: float) -> void:
	var m: Monstres = g.monstres
	for i in range(anneaux.size() - 1, -1, -1):
		var q: Dictionary = anneaux[i]; q.r += q.v * dt
		if q.r < 0.0: continue
		if q.get("suit", false) and q.r < 40.0: q.x = g.joueur.pos.x; q.y = g.joueur.pos.y
		var v: float = q.r / q.max
		if v >= 1.0: anneaux.remove_at(i); continue
		g.effets.poser(Effets.ANNEAU, q.x, q.y, 0.0, q.r * 2.25, q.r * 2.25, q.c, v * 0.85, 1.0, 1.0, true); g.effets.lumiere(q.x, q.y, q.r * 1.7, q.c, 0.9 * (1.0 - v))
		for j in m.dans_cercle(q.x, q.y, q.r):
			var u := m.uid[j]
			if q.vus.has(u): continue
			q.vus[u] = true; var d := Vector2(m.px[j] - q.x, m.py[j] - q.y).normalized() * (120.0 if q.src == "nova" else 480.0)
			if q.src == "nova": m.refroidir(j, 0.4, 2.0)
			if q.gel > 0.0: m.geler(j, q.gel)
			m.blesser(j, q.deg, q.src, d.x, d.y)

func _blizzard(dt: float) -> void:
	var b := rang("nova", "blizzard"); if b == 0: return
	var p: Vector2 = g.joueur.pos; var r: float = 128.0 * g.joueur.aire * [0.0, 1.0, 1.4, 1.4, 1.9][b]; g.effets.poser(Effets.RUNE, p.x, p.y, g.temps * 0.25, r * 2.1, r * 2.1, couleur("nova") * Color(0.55, 0.55, 0.55, 1), 0.0, 0.0, 1.0, true); g.effets.lumiere(p.x, p.y, r * 1.5, couleur("nova"), 0.35)
	if randf() < dt * 26.0: var a := randf() * TAU; var q := randf_range(0.4, 1.0) * r; g.effets.lancer(Effets.ETINCELLE, p.x + cos(a) * q, p.y + sin(a) * q, -sin(a) * 120.0, cos(a) * 120.0, 7, 7, Color(0.7, 0.95, 1.0), 0.8, -4.0, 0.5)
	var m: Monstres = g.monstres
	if b >= 3:
		for j in m.dans_cercle(p.x, p.y, r): if m.elite[j] < 2: var d := Vector2(m.px[j] - p.x, m.py[j] - p.y); var l := d.length() + 1.0; m.px[j] += -d.y / l * 95.0 * dt; m.py[j] += d.x / l * 95.0 * dt
	t_bliz -= dt
	if t_bliz <= 0.0: t_bliz = 0.4; for j in m.dans_cercle(p.x, p.y, r): m.refroidir(j, 0.35, 0.7); m.blesser(j, degats("nova") * 0.2, "nova")

func _esprits(dt: float) -> void:
	var es := rang("esprit", "essaim"); var ga := rang("esprit", "garde"); var ca := rang("esprit", "canon"); var sa := rang("esprit", "sacrifice"); var nb: int = 1 + [0, 1, 2, 4, 7][es]; var c := couleur("esprit"); var m: Monstres = g.monstres; var p: Vector2 = g.joueur.pos
	while follets.size() < nb: follets.append({"x": p.x, "y": p.y, "c": randf(), "etat": 0, "t": 0.0, "u": -1})
	while follets.size() > nb: follets.pop_back()
	if ga >= 2 and not garde_prete:
		t_garde -= dt
		if t_garde <= 0.0: garde_prete = true; t_garde = 12.0 if ga == 2 else 6.0
	for i in nb:
		var f: Dictionary = follets[i]; f.t -= dt
		if f.etat == 2:
			if f.t <= 0.0: f.etat = 0; f.x = p.x; f.y = p.y; f.c = 0.6
			continue
		if f.etat == 1:
			var j := _trouver(f.u); if j < 0: j = m.plus_proche(f.x, f.y, 420.0)
			if j < 0: f.etat = 0
			else:
				f.u = m.uid[j]; var d := Vector2(m.px[j] - f.x, m.py[j] - 14.0 - f.y); var l := d.length() + 0.1; f.x += d.x / l * 620.0 * dt; f.y += d.y / l * 620.0 * dt
				if l < 22.0 + m.ray[j]:
					var avant: int = g.victimes; explosion(f.x, f.y, 74.0 * (1.5 if sa >= 2 else 1.0) * (1.4 if sa >= 4 else 1.0), degats("esprit") * 3.2, "esprit", c); f.etat = 2; f.t = 0.15 if sa >= 3 and g.victimes > avant else 2.4; continue
		else:
			var a: float = g.temps * 1.3 + TAU * i / nb; var r := 62.0 + 14.0 * sin(g.temps * 2.0 + i); var w := minf(dt * 7.0, 1.0); f.x = lerpf(f.x, p.x + cos(a) * r, w); f.y = lerpf(f.y, p.y - 26.0 + sin(a) * r * 0.7, w); f.c -= dt * g.joueur.hate * (1.35 if es >= 3 else 1.0)
			if f.c <= 0.0:
				var j := m.plus_proche(f.x, f.y, 390.0)
				if j >= 0:
					f.c = Donnees.SORTS["esprit"].delai * randf_range(0.85, 1.15)
					if sa >= 1: f.etat = 1; f.u = m.uid[j]; f.c = 1.4
					elif ca >= 3: _rayon(f.x, f.y, Vector2(m.px[j] - f.x, m.py[j] - 12.0 - f.y).normalized(), degats("esprit") * (2.0 if ca == 3 else 3.2), c)
					else: var d := Vector2(m.px[j] - f.x, m.py[j] - 12.0 - f.y).normalized(); g.projectiles.tirer(Effets.FOLLET, "esprit", f.x, f.y, d.x, d.y, 460.0, degats("esprit") * (2.0 if ca >= 1 else 1.0), 11.0 if ca == 0 else 15.0, 1.0, c, {"perce": 2 if ca >= 2 else 0})
					g.sons.jouer("esprit", randf_range(0.9, 1.2))
		if ga >= 1: for j in m.dans_cercle(f.x, f.y, 30.0): var d := Vector2(m.px[j] - p.x, m.py[j] - p.y).normalized() * 26.0; m.kx[j] += d.x; m.ky[j] += d.y
		g.effets.poser(Effets.FOLLET, f.x, f.y, -PI * 0.5, 66.0, 66.0, c, 0.0, float(i) * 1.7); g.effets.lumiere(f.x, f.y, 125.0, c, 0.75)
	if garde_prete: g.effets.poser(Effets.RUNE, p.x, p.y - 6.0, -g.temps, 112.0, 96.0, c * Color(0.9, 0.9, 0.9, 1), 0.0, 1.0, 0.0, true)

func _rayon(x: float, y: float, d: Vector2, dg: float, c: Color) -> void:
	var m: Monstres = g.monstres; var l := 460.0; g.effets.lancer(Effets.RAYON, x + d.x * l * 0.5, y + d.y * l * 0.5, 0, 0, l, 46.0, c, 0.26, 0, 0, 0, d.angle())
	for j in m.dans_cercle(x + d.x * l * 0.5, y + d.y * l * 0.5, l * 0.5):
		var q := Vector2(m.px[j] - x, m.py[j] - m.taille[j] * 0.15 - y); var s := q.dot(d)
		if s > 0.0 and s < l and absf(q.cross(d)) < 16.0 + m.ray[j]: m.blesser(j, dg, "esprit", d.x * 60.0, d.y * 60.0)

func bloquer(x: float, y: float) -> bool:
	if not garde_prete: return false
	garde_prete = false; var p: Vector2 = g.joueur.pos; g.effets.anneau(p.x, p.y, 120.0, 0.4, couleur("esprit"), 1.6)
	if rang("esprit", "garde") >= 3: explosion(x, y, 90.0, degats("esprit") * 5.0, "esprit", couleur("esprit"))
	return true
