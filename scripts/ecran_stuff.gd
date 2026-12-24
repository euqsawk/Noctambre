extends Control
# Equipement : le heros au centre, six emplacements autour, le sac en dessous.
var g; var hud; var fond: ColorRect; var m_fond: ShaderMaterial; var portrait: ColorRect; var m_portrait: ShaderMaterial; var avant: Control; var sel := {}; var ou := ""; var defil := 0.0; var _elan := 0.0; var doigts := {}; var _bouge := 0.0; var _confirme := 0.0; var _tri: Array = []; var _grille := Rect2(); var _saut := 0.0
const COL := 5
func preparer() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; fond = ColorRect.new(); m_fond = ShaderMaterial.new(); m_fond.shader = load("res://shaders/rayons.gdshader"); fond.material = m_fond; fond.mouse_filter = MOUSE_FILTER_IGNORE; add_child(fond)
	portrait = ColorRect.new(); m_portrait = ShaderMaterial.new(); m_portrait.shader = load("res://shaders/portrait.gdshader"); m_portrait.set_shader_parameter("t_heros", load("res://textures/heros_couleur.png")); portrait.material = m_portrait; portrait.mouse_filter = MOUSE_FILTER_IGNORE; add_child(portrait); avant = Control.new(); avant.mouse_filter = MOUSE_FILTER_IGNORE; avant.draw.connect(_dessiner); add_child(avant)
func ouvrir() -> void: visible = true; sel = {}; defil = 0.0; doigts.clear(); trier()
func fermer() -> void:
	visible = false
	for o in g.stuff.sac: o.neuf = false
func trier() -> void: _tri = g.stuff.sac.duplicate(); _tri.sort_custom(func(a, b): return a.r * 100.0 + Stuff.score(a) > b.r * 100.0 + Stuff.score(b))
func _process(dt: float) -> void:
	if not visible: return
	size = hud.size; avant.size = size; fond.size = size; _confirme -= dt; _saut = maxf(_saut - dt * 3.0, 0.0); var rar := 0
	for p in g.stuff.equipe: rar = maxi(rar, g.stuff.equipe[p].r)
	var k: Color = Stuff.COULEURS[rar] if not g.stuff.equipe.is_empty() else Color(0.5, 0.4, 1.0); m_fond.set_shader_parameter("taille", size); m_fond.set_shader_parameter("temps", fmod(g.horloge, 900.0)); m_fond.set_shader_parameter("couleur", Vector3(k.r, k.g, k.b)); m_fond.set_shader_parameter("eveil", 0.42); m_fond.set_shader_parameter("centre", (hud.haut + 300.0) / size.y); m_fond.set_shader_parameter("legende", 0.0)
	var t := 330.0; var re := 1.0 + 0.02 * sin(g.horloge * 3.0) + 0.1 * sin(_saut * PI); portrait.size = Vector2(t * (2.0 - re), t * re); portrait.position = Vector2(size.x * 0.5 - portrait.size.x * 0.5, hud.haut + 458.0 - portrait.size.y); hud.habiller(m_portrait)
	if doigts.is_empty(): defil += _elan * dt; _elan *= exp(-dt * 4.0)
	var rangees := ceili(_tri.size() / float(COL)); var pas := _grille.size.x / COL; defil = clampf(defil, 0.0, maxf(rangees * pas - _grille.size.y + 12.0, 0.0)); avant.queue_redraw()
func debut(i: int, p: Vector2) -> void: doigts[i] = p; _bouge = 0.0; _elan = 0.0
func glisse(i: int, p: Vector2) -> void:
	if doigts.has(i): var d: Vector2 = p - doigts[i]; doigts[i] = p; _bouge += d.length(); if sel.is_empty(): defil -= d.y; _elan = lerpf(_elan, -d.y * 60.0, 0.4)
func zoomer(_p: Vector2, f: float) -> void: defil += -90.0 if f > 1.0 else 90.0
func fin(i: int, p: Vector2) -> void:
	doigts.erase(i); if _bouge > 14.0: return
	if not sel.is_empty(): sel = {}; return
	if _grille.has_point(p):
		var pas := _grille.size.x / COL; var k := int((p.y - _grille.position.y + defil) / pas) * COL + int((p.x - _grille.position.x) / pas)
		if k >= 0 and k < _tri.size(): choisir(_tri[k], "sac")
func choisir(o: Dictionary, lieu: String) -> void: sel = o; ou = lieu; o.neuf = false; _confirme = 0.0; g.sons.jouer("gemme", 0.8)
func action(nom: String) -> void:
	if nom.begins_with("place_"):
		var p := nom.substr(6); if g.stuff.equipe.has(p): choisir(g.stuff.equipe[p], "equipe")
		return
	match nom:
		"equiper": g.stuff.equiper(sel); ou = "equipe"; _saut = 1.0; g.sons.jouer("carte"); sel = {}
		"retirer": g.stuff.retirer(sel.p); g.sons.jouer("carte", 0.8); sel = {}
		"ameliorer": if g.stuff.ameliorer(sel): g.sons.jouer("niveau", 1.2); _saut = 1.0
		"recycler":
			if sel.r >= 3 and _confirme <= 0.0: _confirme = 3.0; return
			g.stuff.recycler(sel); g.sons.jouer("glace"); sel = {}
		"tri_bas":
			if _confirme <= 0.0: _confirme = 3.0; return
			for o in g.stuff.sac.duplicate(): if o.r <= 1 and o.plus == 0: g.stuff.poussiere += Stuff.gain(o); g.stuff.sac.erase(o)
			_confirme = 0.0; g.sauver(); g.sons.jouer("glace")
	trier()
func _dessiner() -> void:
	var c := avant; var s: Stuff = g.stuff; var cx := size.x * 0.5; var h0: float = hud.haut; var l: float = minf(size.x, 760.0); var x0 := cx - l * 0.5
	hud.bouton(c, "stuff_fermer", Rect2(x0 + 22, h0 + 20, 76, 66), "", hud.VIOLET, 30, 56); hud.ecrire(c, hud.titre, Vector2(cx, h0 + 70), "Équipement", 50, hud.OR, HORIZONTAL_ALIGNMENT_CENTER); hud.rond(c, Rect2(x0 + l - 158, h0 + 24, 138, 58), Color(0.13, 0.05, 0.2, 0.8), 22.0); hud.objet(c, 2, 5, Vector2(x0 + l - 130, h0 + 53), 50); hud.ecrire(c, hud.titre, Vector2(x0 + l - 100, h0 + 63), str(s.poussiere), 28, Color.WHITE)
	for i in 6:
		var p: String = Stuff.PLACES[i]; var r := Rect2(x0 + 26.0 if i < 3 else x0 + l - 26.0 - 122.0, h0 + 112 + (i % 3) * 142, 122, 122); hud.zone("place_" + p, r); hud.case_objet(c, s.equipe.get(p, {}), r, not sel.is_empty() and sel == s.equipe.get(p, {}), i)
		if not s.equipe.has(p): hud.ecrire(c, hud.gras, Vector2(r.position.x, r.end.y - 12), Stuff.NOM_PLACE[p], 22, Color(0.8, 0.72, 0.95), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	# Bonus cumules
	var b := s.bonus(); var li := []
	for k in b: if k != "cles": li.append(Arbre.texte(k, b[k]))
	var yb := h0 + 548.0; hud.rond(c, Rect2(x0 + 22, yb, l - 44, 104), Color(0.13, 0.05, 0.2, 0.72), 22.0)
	if li.is_empty(): hud.ecrire(c, hud.gras, Vector2(cx, yb + 60), "Équipe un objet pour voir tes bonus ici", 26, Color(0.8, 0.72, 0.95), HORIZONTAL_ALIGNMENT_CENTER)
	for i in mini(li.size(), 6): var ts := 21; while hud.gras.get_string_size(li[i], HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x > l * 0.46 and ts > 14: ts -= 1
	for i in mini(li.size(), 6): hud.ecrire(c, hud.gras, Vector2(x0 + 40 + (i % 2) * (l * 0.5 - 24), yb + 32 + (i / 2) * 30), li[i] if i < 5 or li.size() <= 6 else "et %d autres bonus" % (li.size() - 5), 20, Color.WHITE)
	# Sac
	var ys := yb + 124.0; hud.ecrire(c, hud.titre, Vector2(x0 + 30, ys + 32), "Sac  %d / %d" % [s.sac.size(), Stuff.SAC_MAX], 32, Color.WHITE); var bas := 0
	for o in s.sac: if o.r <= 1 and o.plus == 0: bas += 1
	if bas > 0: hud.bouton(c, "tri_bas", Rect2(x0 + l - 330, ys - 6, 306, 54), "Sûr ? Touche encore" if _confirme > 0.0 and sel.is_empty() else "Recycler le banal (%d)" % bas, hud.ROUGE if _confirme > 0.0 and sel.is_empty() else Color(0.42, 0.36, 0.58), 23)
	_grille = Rect2(x0 + 18, ys + 66, l - 36, size.y - hud.bas - ys - 84); var pas := _grille.size.x / COL; hud.rond(c, _grille.grow(6.0), Color(0.1, 0.04, 0.17, 0.6), 24.0)
	if _tri.is_empty(): hud.ecrire(c, hud.gras, _grille.get_center() + Vector2(0, -10), "Ton sac est vide.", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); hud.ecrire(c, hud.gras, _grille.get_center() + Vector2(0, 28), "Les élites portent des coffres !", 27, Color(1.0, 0.9, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	for i in _tri.size():
		var r := Rect2(_grille.position.x + (i % COL) * pas + 6, _grille.position.y + (i / COL) * pas - defil + 6, pas - 12, pas - 12)
		if r.position.y < _grille.position.y - 4.0 or r.end.y > _grille.end.y + 4.0: continue
		hud.case_objet(c, _tri[i], r, false, -1)
	if not sel.is_empty(): _fiche(c, x0, l)
func _fiche(c: Control, x0: float, l: float) -> void:
	var o := sel; var s: Stuff = g.stuff; var k: Color = Stuff.COULEURS[o.r]; var eq: Dictionary = s.equipe.get(o.p, {}) if ou == "sac" else {}; var n: int = o.a.size() + (2 if o.u != "" else 0); var h := 300.0 + n * 36.0 + (46.0 if not eq.is_empty() else 0.0); var y: float = size.y - hud.bas - h - 12.0; c.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.03, 0.16, 0.6)); hud.zone("fiche", Rect2(x0, y, l, h)); hud.rond(c, Rect2(x0 + 10, y - 6, l - 20, h + 12), hud.ENCRE, 34.0); hud.rond(c, Rect2(x0 + 16, y, l - 32, h), Color(k.r * 0.24 + 0.14, k.g * 0.2 + 0.06, k.b * 0.24 + 0.25), 28.0); hud.case_objet(c, o, Rect2(x0 + 34, y + 20, 128, 128), false, -1); var tx := x0 + 180.0; var st := 38
	while hud.titre.get_string_size(o.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, st).x > l - 216.0 and st > 22: st -= 2
	hud.ecrire(c, hud.titre, Vector2(tx, y + 62), o.nom, st, k.lerp(Color.WHITE, 0.25)); hud.ecrire(c, hud.gras, Vector2(tx, y + 98), "%s · %s · niveau %d" % [Stuff.RARETES[o.r], Stuff.NOM_PLACE[o.p], o.n], 24, Color(1, 1, 1, 0.9)); hud.ecrire(c, hud.gras, Vector2(tx, y + 130), "Amélioré +%d" % o.plus if o.plus > 0 else "Pas encore amélioré", 23, Color(1.0, 0.9, 0.55)); var yy := y + 184.0
	for i in o.a.size():
		var v := Stuff.valeur(o, i); hud.ecrire(c, hud.gras, Vector2(x0 + 42, yy), Arbre.texte(o.a[i][0], v), 26, Color.WHITE); yy += 36.0
	if o.u != "":
		for t in hud.lignes(hud.gras, Stuff.LEGENDES[o.u][2], 26, l - 90.0): hud.ecrire(c, hud.gras, Vector2(x0 + 42, yy), t, 26, Color(1.0, 0.72, 0.3)); yy += 36.0
	if not eq.is_empty():
		var e: float = Stuff.score(o) - Stuff.score(eq); hud.ecrire(c, hud.gras, Vector2(x0 + 42, y + h - 128.0), "%s que %s" % ["Plus fort" if e > 0.3 else "Moins fort" if e < -0.3 else "Aussi fort", eq.nom], 24, Color(0.6, 1.0, 0.5) if e > 0.3 else Color(1.0, 0.65, 0.6) if e < -0.3 else Color.WHITE)
	var by := y + h - 104.0; var w := (l - 88.0) / 3.0; hud.bouton(c, "equiper" if ou == "sac" else "retirer", Rect2(x0 + 34, by, w, 80), "Équiper" if ou == "sac" else "Retirer", hud.VERT if ou == "sac" else hud.VIOLET, 31); var peut: bool = o.plus < 10 and s.poussiere >= Stuff.cout(o); hud.bouton(c, "ameliorer", Rect2(x0 + 44 + w, by, w, 80), "Améliorer" if o.plus < 10 else "Au max", hud.BLEU if peut else Color(0.4, 0.36, 0.52), 26)
	if o.plus < 10: hud.objet(c, 2, 5, Vector2(x0 + 44 + w * 1.5 - 26, by - 4), 38); hud.ecrire(c, hud.titre, Vector2(x0 + 44 + w * 1.5 - 4, by + 6), str(Stuff.cout(o)), 24, Color.WHITE if peut else Color(1.0, 0.6, 0.55))
	if ou == "sac": hud.bouton(c, "recycler", Rect2(x0 + 54 + w * 2.0, by, w, 80), "Sûr ?" if _confirme > 0.0 else "Recycler", hud.ROUGE, 27); hud.objet(c, 2, 5, Vector2(x0 + 54 + w * 2.5 - 26, by - 4), 38); hud.ecrire(c, hud.titre, Vector2(x0 + 54 + w * 2.5 - 4, by + 6), "+%d" % Stuff.gain(o), 24, Color.WHITE)
