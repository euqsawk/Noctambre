extends Control
# L'ecran de la Constellation : on glisse pour se deplacer, on pince pour zoomer, on touche un point pour le lire.
var g; var hud; var cam := Vector2.ZERO; var z := 1.0; var cam_but := Vector2.ZERO; var z_but := 1.0; var sel := -1; var doigts := {}; var _bouge := 0.0; var _ecart := 0.0; var _libre := true
var fond: ColorRect; var liens: Control; var pulse: Control; var noeuds: Control; var avant: Control; var m_fond: ShaderMaterial; var t_noeuds: Texture2D; var eclats: Array = []; var _fermer := -1.0; var _vus := {}
const HAUT_PANNEAU := 318.0

func preparer() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; t_noeuds = load("res://textures/noeuds.png"); fond = ColorRect.new(); m_fond = ShaderMaterial.new(); m_fond.shader = load("res://shaders/fond_arbre.gdshader"); m_fond.set_shader_parameter("t_bruit", load("res://textures/bruit.png")); fond.material = m_fond; fond.mouse_filter = MOUSE_FILTER_IGNORE; add_child(fond)
	var t := PackedVector3Array(); for c in Arbre.COTES: var k: Color = Donnees.SORTS[c].couleur; t.append(Vector3(k.r, k.g, k.b))
	m_fond.set_shader_parameter("teintes", t); liens = Control.new(); pulse = Control.new(); noeuds = Control.new(); avant = Control.new()
	for c in [liens, pulse, noeuds, avant]: c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c)
	liens.draw.connect(_dessiner_liens); pulse.draw.connect(_dessiner_pulse); noeuds.draw.connect(_dessiner_noeuds); avant.draw.connect(_dessiner_avant)

func ouvrir() -> void:
	visible = true; doigts.clear(); eclats.clear(); _fermer = -1.0; _vus.clear(); refaire(); var a: Arbre = g.arbre
	if a.depart: sel = -1; cam = Vector2(0, -10); z = 0.5; cam_but = Vector2.ZERO; z_but = clampf(size.x / 880.0, 0.5, 1.2)
	else: sel = _suivant(); cam_but = Arbre.N[sel if sel >= 0 else a.dernier].p.lerp(Arbre.N[a.dernier].p, 0.5); z_but = 0.95; cam = cam_but; z = 0.8
func fermer() -> void: visible = false
func refaire() -> void: liens.queue_redraw(); noeuds.queue_redraw()
# Propose la suite logique : le point le plus interessant a cote du dernier pris.
func _suivant() -> int:
	var a: Arbre = g.arbre; var best := -1; var bp := -1e9; var o: Vector2 = Arbre.N[a.dernier].p
	for i in a.disponibles():
		var n: Dictionary = Arbre.N[i]; var p: float = -n.p.distance_to(o) / 90.0 + (1.2 if n.t != Arbre.PETIT else 0.0) + n.p.length() / 900.0 + (2.0 if i in Arbre.N[a.dernier].v else 0.0)
		if p > bp: bp = p; best = i
	return best
static func teinte(n: Dictionary) -> Color:
	if n.so != "": return Donnees.SORTS[n.so].couleur
	return Color(1.0, 0.8, 0.35) if n.t == Arbre.CLE or n.t == Arbre.COEUR else Color(0.78, 0.74, 1.0)

func _process(dt: float) -> void:
	if not visible: return
	size = hud.size
	if doigts.is_empty() and not _libre: var w := 1.0 - exp(-dt * 9.0); cam = cam.lerp(cam_but, w); z = lerpf(z, z_but, w)
	elif doigts.is_empty(): cam_but = cam; z_but = z
	if _fermer > 0.0:
		_fermer -= dt
		if _fermer <= 0.0: g.fermer_arbre(); return
	for i in range(eclats.size() - 1, -1, -1):
		eclats[i].t += dt
		if eclats[i].t > 0.7: eclats.remove_at(i)
	fond.size = size; m_fond.set_shader_parameter("cam", cam); m_fond.set_shader_parameter("zoom", z); m_fond.set_shader_parameter("taille", size); m_fond.set_shader_parameter("temps", fmod(g.horloge, 900.0))
	for c in [liens, pulse, noeuds]: c.position = _centre() - cam * z; c.scale = Vector2(z, z)
	avant.size = size; pulse.queue_redraw(); avant.queue_redraw()
func _centre() -> Vector2: return Vector2(size.x * 0.5, (size.y - HAUT_PANNEAU) * 0.5 + 30.0)
func _vers_arbre(p: Vector2) -> Vector2: return (p - _centre()) / z + cam

# --- Doigts
func debut(i: int, p: Vector2) -> void: doigts[i] = p; _bouge = 0.0 if doigts.size() == 1 else 99.0; _libre = true; if doigts.size() == 2: _ecart = doigts.values()[0].distance_to(doigts.values()[1])
func glisse(i: int, p: Vector2) -> void:
	if not doigts.has(i): return
	var d: Vector2 = p - doigts[i]; doigts[i] = p; _bouge += d.length()
	if doigts.size() == 1:
		if _bouge > 8.0: cam -= d / z
	elif doigts.size() == 2:
		var v: Array = doigts.values(); var e: float = v[0].distance_to(v[1]); var m: Vector2 = (v[0] + v[1]) * 0.5; cam -= d * 0.5 / z
		if _ecart > 10.0: zoomer(m, e / _ecart)
		_ecart = e
	cam = cam.limit_length(1450.0)
func zoomer(p: Vector2, f: float) -> void: var av := _vers_arbre(p); z = clampf(z * f, 0.2, 1.7); cam += av - _vers_arbre(p); _libre = true; cam = cam.limit_length(1450.0)
func fin(i: int, p: Vector2) -> void:
	if not doigts.has(i): return
	doigts.erase(i)
	if _bouge > 14.0: return
	var q := _vers_arbre(p); var best := -1; var bd := 62.0 / z
	for k in Arbre.N.size(): var d: float = q.distance_to(Arbre.N[k].p) - Arbre.RAYONS[Arbre.N[k].t]; if d < bd: bd = d; best = k
	if best < 0: sel = -1; return
	if best == sel and g.arbre.prenable(best): prendre(); return
	sel = best; g.sons.jouer("gemme", 0.8)
func prendre() -> void:
	if sel < 0 or _fermer > 0.0: return
	var n: Dictionary = Arbre.N[sel]; var k := teinte(n); if not g.arbre.prendre(sel): return
	eclats.append({"p": n.p, "t": 0.0, "k": k, "r": Arbre.RAYONS[n.t]}); g.sons.jouer("fusion" if n.t in [Arbre.FUSION, Arbre.CLE] else "niveau" if n.t == Arbre.SORT else "carte", 1.0 if n.t != Arbre.PETIT else 1.25); g.vibrer(20); refaire()
	if n.fus != "": g.annoncer(n.nom, "Fusion éveillée", k)
	elif n.t == Arbre.CLE: g.annoncer(n.nom, "Point clé débloqué", k)
	if g.arbre.points <= 0: _fermer = 0.55
	else: sel = _suivant(); if sel >= 0: cam_but = cam.lerp(Arbre.N[sel].p, 0.6); z_but = maxf(z, 0.8); _libre = false

# --- Dessin
func _dessiner_liens() -> void:
	var a: Arbre = g.arbre; var p1 := PackedVector2Array(); var c1 := PackedColorArray(); var p2 := PackedVector2Array(); var c2 := PackedColorArray()
	for i in 6: hud.icone(liens, Donnees.SORTS[Arbre.COTES[i]].icone, Vector2.from_angle(deg_to_rad(-90.0 + 60.0 * i)) * 820.0, 700.0, Color(Donnees.SORTS[Arbre.COTES[i]].couleur, 0.09))
	for l in Arbre.LIENS:
		var na: Dictionary = Arbre.N[l[0]]; var nb: Dictionary = Arbre.N[l[1]]; var pa: bool = a.pris.has(l[0]); var pb: bool = a.pris.has(l[1]); var k := teinte(na if na.so != "" else nb); var c: Color
		if pa and pb: c = k.lerp(Color.WHITE, 0.35)
		elif pa or pb: c = k.lerp(Color(0.5, 0.42, 0.75), 0.35)
		elif a.visible(l[0]) and a.visible(l[1]): c = k.lerp(Color(0.32, 0.24, 0.52), 0.68)
		else: c = Color(0.27, 0.2, 0.46)
		var pts := PackedVector2Array([na.p, nb.p])
		if l[2] > 0.0:
			pts.clear(); var a0: float = na.p.angle(); var d := wrapf(nb.p.angle() - a0, -PI, PI); var nbp := maxi(int(absf(d) * l[2] / 34.0), 2)
			for q in nbp + 1: pts.append(Vector2.from_angle(a0 + d * q / nbp) * lerpf(na.p.length(), nb.p.length(), float(q) / nbp))
		var vif := pa and pb
		for q in pts.size() - 1: (p2 if vif else p1).append(pts[q]); (p2 if vif else p1).append(pts[q + 1]); (c2 if vif else c1).append(c)
	var tout := p1 + p2; liens.draw_multiline(tout, Color(0.07, 0.03, 0.14), 17.0)
	if not p1.is_empty(): liens.draw_multiline_colors(p1, c1, 7.0)
	if not p2.is_empty(): liens.draw_multiline_colors(p2, c2, 11.0)
func _cadre(c: Control, k: int, p: Vector2, r: float, col: Color) -> void: c.draw_texture_rect_region(t_noeuds, Rect2(p - Vector2(r, r) * 1.32, Vector2(r, r) * 2.64), Rect2((k % 4) * 256, (k / 4) * 256, 256, 256), col)
func _dessiner_noeuds() -> void:
	var a: Arbre = g.arbre; var ic := []
	for i in Arbre.N.size():
		var n: Dictionary = Arbre.N[i]; var r: float = Arbre.RAYONS[n.t]; var k := teinte(n); var f: int = [0, 1, 2, 3, 4, 2][n.t]; var pris: bool = a.pris.has(i); var vu := a.visible(i)
		if pris: _cadre(noeuds, f, n.p, r, k.lerp(Color.WHITE, 0.12)); ic.append([n.ic, n.p, r * 1.18, Color.WHITE, true])
		elif vu: var acces: bool = a.raison(i) == ""; _cadre(noeuds, f, n.p, r, k.lerp(Color(0.45, 0.4, 0.62), 0.28 if acces else 0.66).darkened(0.05 if acces else 0.3)); ic.append([n.ic, n.p, r * 1.12, Color(1, 1, 1, 0.95 if acces else 0.6), acces])
		else: _cadre(noeuds, f if n.t != Arbre.PETIT else 6, n.p, r * (0.8 if n.t == Arbre.PETIT else 0.92), Color(0.42, 0.34, 0.64).lerp(k, 0.16)); ic.append([50, n.p, r * 0.8, Color(0.75, 0.68, 0.95, 0.4), false])
	for q in ic: if q[4]: hud.icone(noeuds, q[0], q[1] + Vector2(0, q[2] * 0.06), q[2], Color(0.1, 0.04, 0.18, 0.7))
	for q in ic: hud.icone(noeuds, q[0], q[1], q[2], q[3])
	for i in 6:
		var n: Dictionary = Arbre.N[Arbre.PAR_ID["sort_" + Arbre.COTES[i]]]; hud.ecrire(noeuds, hud.titre, n.p + Vector2(0, 104), n.nom, 34, teinte(n).lerp(Color.WHITE, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
func _dessiner_pulse() -> void:
	var a: Arbre = g.arbre; var o: float = 0.5 + 0.5 * sin(g.horloge * 4.5)
	if a.points > 0: for i in a.disponibles(): var n: Dictionary = Arbre.N[i]; var r: float = Arbre.RAYONS[n.t]; _cadre(pulse, 5, n.p, r * (1.55 + 0.3 * o), Color(teinte(n).lerp(Color.WHITE, 0.3), 0.6 + 0.4 * o))
	for i in a.pris: var n: Dictionary = Arbre.N[i]; if n.t != Arbre.PETIT: _cadre(pulse, 5, n.p, Arbre.RAYONS[n.t] * 1.7, Color(teinte(n), 0.5))
	if sel >= 0: var n: Dictionary = Arbre.N[sel]; pulse.draw_set_transform(n.p, g.horloge * 0.9, Vector2.ONE); _cadre(pulse, 7, Vector2.ZERO, Arbre.RAYONS[n.t] * 1.24 + 5.0 + 2.0 * o, Color(1.0, 0.95, 0.7)); pulse.draw_set_transform(Vector2.ZERO)
	for e in eclats:
		var v: float = e.t / 0.7; pulse.draw_arc(e.p, e.r + 190.0 * sqrt(v), 0, TAU, 40, Color(e.k.lerp(Color.WHITE, 0.4), 1.0 - v), 12.0 * (1.0 - v) + 1.0, true)
		for q in 12: var u := Vector2.from_angle(q * TAU / 12.0 + 0.3); pulse.draw_line(e.p + u * (e.r + 130.0 * v), e.p + u * (e.r + 40.0 + 190.0 * v), Color(1.0, 0.95, 0.75, 1.0 - v), 7.0 * (1.0 - v) + 1.0, true)
func _dessiner_avant() -> void:
	var c := avant; var a: Arbre = g.arbre; var cx := size.x * 0.5; var y0: float = hud.haut + 14.0; var l: float = minf(size.x, 760.0) - 24.0
	# Bandeau
	hud.rond(c, Rect2(cx - l * 0.5, y0, l, 84), Color(0.13, 0.05, 0.2, 0.82), 26.0); c.draw_circle(Vector2(cx - l * 0.5 + 46, y0 + 42), 33.0, hud.ENCRE, true, -1.0, true); c.draw_circle(Vector2(cx - l * 0.5 + 46, y0 + 41), 28.0, hud.OR if a.points > 0 else Color(0.5, 0.45, 0.62), true, -1.0, true); hud.ecrire(c, hud.titre, Vector2(cx - l * 0.5 + 16, y0 + 54), str(a.points), 36, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60.0)
	hud.ecrire(c, hud.titre, Vector2(cx - l * 0.5 + 92, y0 + 40), "Choisis ton premier sort" if a.depart else ("point à placer" if a.points == 1 else "points à placer"), 28, Color.WHITE); hud.ecrire(c, hud.gras, Vector2(cx - l * 0.5 + 92, y0 + 68), "Découvert : %d sur %d" % [a.connus.size(), Arbre.N.size()], 22, Color(0.85, 0.78, 1.0))
	if not a.depart: hud.bouton(c, "arbre_auto", Rect2(cx + l * 0.5 - 178, y0 + 12, 164, 54), "Auto : oui" if g.arbre_auto else "Auto : non", hud.VIOLET if g.arbre_auto else Color(0.42, 0.36, 0.52), 23)
	# Panneau du bas
	var h: float = HAUT_PANNEAU + hud.bas; var y: float = size.y - h; hud.rond(c, Rect2(cx - l * 0.5 - 6, y - 6, l + 12, h + 60), hud.ENCRE, 34.0); var k := Color(0.4, 0.3, 0.62) if sel < 0 else teinte(Arbre.N[sel]); hud.rond(c, Rect2(cx - l * 0.5, y, l, h + 60), Color(k.r * 0.26 + 0.12, k.g * 0.2 + 0.05, k.b * 0.24 + 0.24), 28.0); hud.zone("panneau", Rect2(0, y, size.x, h)); var bx := cx - l * 0.5 + 18.0; var by := y + HAUT_PANNEAU - 104.0
	if sel < 0:
		hud.ecrire(c, hud.titre, Vector2(cx, y + 58), "La Constellation", 38, hud.OR, HORIZONTAL_ALIGNMENT_CENTER); var i := 0
		for t in hud.lignes(hud.texte, "Six côtés, un par sort. Touche un sort pour commencer." if a.depart else "Touche un point pour le lire. Un point se dévoile quand tu débloques son voisin.", 28, l - 60.0): hud.ecrire(c, hud.texte, Vector2(cx, y + 100 + i * 32), t, 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, -1.0, 0.2); i += 1
	else:
		var n: Dictionary = Arbre.N[sel]; var vu := a.visible(sel); var pris: bool = a.pris.has(sel); var ix := Vector2(cx - l * 0.5 + 72, y + 74); _cadre(c, [0, 1, 2, 3, 4, 2][n.t] if vu else 6, ix, 48.0, k if vu else Color(0.42, 0.34, 0.64)); hud.icone(c, n.ic if vu else 50, ix + Vector2(0, 4), 58, Color(0.1, 0.04, 0.18, 0.6)); hud.icone(c, n.ic if vu else 50, ix, 58, Color.WHITE); var tx := cx - l * 0.5 + 140.0; var lt := l - 160.0
		var genre: String = ["Point", "Point majeur", "Nouveau sort", "Fusion", "Point clé", "Centre"][n.t]; if n.dir != "": genre = "Voie"
		if n.so != "" and n.t != Arbre.SORT: genre += " · " + Donnees.SORTS[n.so].nom
		hud.ecrire(c, hud.gras, Vector2(tx, y + 38), genre, 24, Color(1.0, 0.94, 0.7)); var st := 38; var nom: String = n.nom if vu else "Point inconnu"
		while hud.titre.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, st).x > lt and st > 24: st -= 2
		hud.ecrire(c, hud.titre, Vector2(tx, y + 76), nom, st, Color.WHITE); var li: PackedStringArray = hud.lignes(hud.texte, n.desc if vu else "Débloque un point juste à côté pour découvrir ce qu'il cache.", 27, lt)
		for i in li.size(): hud.ecrire(c, hud.texte, Vector2(tx, y + 110 + i * 30), li[i], 27, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 0.2)
		var ra := a.raison(sel)
		if vu and ra != "" and not pris: hud.ecrire(c, hud.gras, Vector2(tx, y + 112 + li.size() * 30), ra, 23, Color(1.0, 0.66, 0.6))
		if pris: hud.ecrire(c, hud.titre, Vector2(bx + 20, by + 52), "Débloqué", 32, Color(0.6, 1.0, 0.5))
		elif a.prenable(sel): hud.bouton(c, "debloquer", Rect2(bx, by, l * 0.56, 84), "Débloquer", hud.VERT, 40)
		else: hud.rond(c, Rect2(bx, by, l * 0.56, 84), Color(0.2, 0.14, 0.32), 28.0); hud.ecrire(c, hud.titre, Vector2(bx, by + 54), "Aucun point" if ra == "" else "Verrouillé", 32, Color(0.62, 0.55, 0.78), HORIZONTAL_ALIGNMENT_CENTER, l * 0.56)
	if a.depart: hud.bouton(c, "arbre_menu", Rect2(cx + l * 0.5 - 18 - l * 0.33, by, l * 0.33, 84), "Menu", hud.VIOLET, 32)
	else: hud.bouton(c, "arbre_fermer", Rect2(cx + l * 0.5 - 18 - l * 0.33, by, l * 0.33, 84), "Fermer" if g.retour == g.PAUSE else "Jouer", hud.BLEU, 34)
