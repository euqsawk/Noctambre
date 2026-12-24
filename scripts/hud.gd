extends Control
# Interface : tout est dessine a la main, au pixel de l'ecran, au-dessus de l'image finale.
var g
var annonces: Array = []; var trouvailles: Array = []; var ecrans := {}; var t_objets: Texture2D; var haut := 0.0; var bas := 0.0
var titre: Font; var logo: Font; var texte: Font; var gras: Font; var ico: Texture2D; var zones: Array = []; var _presse := ""; var _age := 0.0; var _xp_vu := 0.0; var _m_titre: ShaderMaterial; var _titre: Control; var _dessus: Control; var _t_inset := 0.0; var _styles := {}; var _fixe: Control; var _t_fixe := 0.0
const OR := Color(1.0, 0.78, 0.2); const PALE := Color(1, 1, 1); const GRIS := Color(0.62, 0.55, 0.75); const ENCRE := Color(0.13, 0.05, 0.2); const VERT := Color(0.36, 0.82, 0.3); const BLEU := Color(0.28, 0.6, 1.0); const VIOLET := Color(0.58, 0.4, 0.95); const ROUGE := Color(1.0, 0.36, 0.34)
const ICO_DIR := {"fleche": 14, "lames": 18, "foudre": 22, "comete": 26, "nova": 30, "esprit": 34}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; titre = load("res://fonts/titre.woff2"); logo = load("res://fonts/logo.woff2"); texte = load("res://fonts/texte.woff2"); gras = load("res://fonts/texte_gras.woff2"); ico = load("res://textures/icones.png")
	_m_titre = ShaderMaterial.new(); _m_titre.shader = load("res://shaders/titre.gdshader"); _titre = Control.new(); _titre.material = _m_titre; _titre.mouse_filter = MOUSE_FILTER_IGNORE; _titre.draw.connect(_dessiner_titre); add_child(_titre)
	_fixe = Control.new(); _fixe.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _fixe.mouse_filter = MOUSE_FILTER_IGNORE; _fixe.draw.connect(_dessiner_fixe); add_child(_fixe)
	_dessus = Control.new(); _dessus.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _dessus.mouse_filter = MOUSE_FILTER_IGNORE; _dessus.draw.connect(_dessiner_dessus); add_child(_dessus); t_objets = load("res://textures/objets.png")
	for e in [[g.ARBRE, "arbre"], [g.STUFF, "stuff"], [g.COFFRE, "coffre"]]: var n: Control = load("res://scripts/ecran_%s.gd" % e[1]).new(); n.g = g; n.hud = self; add_child(n); n.preparer(); ecrans[e[0]] = n

func changer() -> void:
	_age = 0.0; _presse = ""
	for e in ecrans:
		if e == g.etat: ecrans[e].ouvrir()
		elif ecrans[e].visible: ecrans[e].fermer()
func ecran_actif() -> bool: return ecrans.has(g.etat)
# Un ecran plein recoit les glissements ; ses boutons gardent la priorite.
func entree_ecran(e: InputEvent) -> bool:
	var n = ecrans[g.etat]
	if e is InputEventScreenTouch:
		if e.pressed:
			if _sous(e.position) != "": appuyer(e.position)
			else: n.debut(e.index, e.position)
		elif _presse != "": relacher(e.position)
		else: n.fin(e.index, e.position)
		return true
	if e is InputEventScreenDrag: n.glisse(e.index, e.position); return true
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: n.zoomer(e.position, 1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.89); return true
	return false
func icone_dir(sort: String, dir: String) -> int: return ICO_DIR[sort] + Donnees.SORTS[sort].dir.keys().find(dir)

func _process(dt: float) -> void:
	size = g.rendu.vue; _age += dt; _t_inset -= dt
	if _t_inset <= 0.0 and OS.has_feature("web"):
		_t_inset = 2.0; var r = JavaScriptBridge.eval("(function(){var d=document.getElementById('nz');if(!d){d=document.createElement('div');d.id='nz';d.style.cssText='position:fixed;top:0;left:0;width:0;height:0;visibility:hidden;padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom)';document.body.appendChild(d)}var s=getComputedStyle(d);return parseFloat(s.paddingTop)+';'+parseFloat(s.paddingBottom)+';'+window.innerHeight})()", true)
		var q := str(r).split(";"); if q.size() == 3 and float(q[2]) > 0.0: haut = float(q[0]) / float(q[2]) * size.y; bas = float(q[1]) / float(q[2]) * size.y
	if g.etat == g.JEU:
		for i in range(trouvailles.size() - 1, -1, -1):
			trouvailles[i].a += dt
			if trouvailles[i].a > 3.2: trouvailles.remove_at(i)
		if trouvailles.size() > 2: trouvailles.pop_front()
	for i in range(annonces.size() - 1, -1, -1):
		if i == 0: annonces[i].a += dt
		if annonces[i].a > 2.8: annonces.remove_at(i)
	_m_titre.set_shader_parameter("temps", g.horloge); _titre.visible = g.etat == g.MENU; _titre.position = Vector2(size.x * 0.5, haut + size.y * 0.235); _titre.queue_redraw(); queue_redraw(); _t_fixe -= dt; _fixe.visible = g.etat == g.JEU; _dessus.visible = g.etat in [g.MENU, g.PAUSE, g.MORT]
	if _dessus.visible: _dessus.queue_redraw()
	if _fixe.visible and _t_fixe <= 0.0: _t_fixe = 0.1; _fixe.queue_redraw()

func largeur() -> float: return minf(size.x, 760.0)
# --- Boutons -----------------------------------------------------------------
func zone(nom: String, r: Rect2) -> void: zones.append([nom, r])
func _sous(p: Vector2) -> String:
	for i in range(zones.size() - 1, -1, -1): if zones[i][1].has_point(p): return zones[i][0]
	return ""
func appuyer(p: Vector2) -> bool:
	var z := _sous(p)
	if z == "" and g.etat == g.JEU: return false
	_presse = z; return z != "" or g.etat != g.JEU
func relacher(p: Vector2) -> void:
	var z := _sous(p); var q := _presse; _presse = ""
	if z == "" or z != q or _age < 0.3: return
	if g.etat == g.STUFF and z != "stuff_fermer": ecrans[g.STUFF].action(z); return
	match z:
		"jouer", "rejouer": g.commencer()
		"pause": g.pause()
		"reprendre": g.reprendre()
		"menu": g.menu()
		"abandon": g._sauver_record(); g.menu()
		"relever": g.se_relever()
		"arbre": g.ouvrir_arbre()
		"arbre_fermer": g.fermer_arbre()
		"arbre_menu": g.menu()
		"arbre_auto": g.arbre_auto = not g.arbre_auto; g.sauver()
		"debloquer": ecrans[g.ARBRE].prendre()
		"stuff": g.ouvrir_stuff()
		"stuff_fermer": g.fermer_stuff()
		"coffre_equiper": g.fermer_coffre(true)
		"coffre_garder": g.fermer_coffre(false)
		"son": g.son_ok = not g.son_ok; g.sons.regler(g.son_ok); g.sauver()
		"secousses": g.secousses_ok = not g.secousses_ok; g.sauver()
		"chiffres": g.montrer_chiffres = not g.montrer_chiffres; g.sauver()

# --- Outils de dessin --------------------------------------------------------
func ecrire(c: CanvasItem, f: Font, p: Vector2, t: String, s: int, k: Color, al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, contour := 0.24) -> void:
	if al == HORIZONTAL_ALIGNMENT_CENTER and l < 0.0: l = 700.0; p.x -= 350.0
	elif al == HORIZONTAL_ALIGNMENT_RIGHT and l < 0.0: l = 500.0; p.x -= 500.0
	if contour > 0.0: c.draw_string_outline(f, p + Vector2(0, s * 0.045), t, al, l, s, maxi(int(s * contour), 5), Color(ENCRE.r, ENCRE.g, ENCRE.b, k.a))
	c.draw_string(f, p, t, al, l, s, k)
# Texte sur plusieurs lignes, avec un interligne serre. Renvoie le nombre de lignes.
func lignes(f: Font, t: String, s: int, l: float) -> PackedStringArray:
	var r := PackedStringArray(); var en := ""
	for m in t.split(" "):
		var e := m if en == "" else en + " " + m
		if en != "" and f.get_string_size(e, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > l: r.append(en); en = m
		else: en = e
	r.append(en); return r
func icone(c: CanvasItem, n: int, p: Vector2, s: float, k: Color) -> void:
	c.draw_texture_rect_region(ico, Rect2(p - Vector2(s, s) * 0.59, Vector2(s, s) * 1.18), Rect2((n % 8) * 128, (n / 8) * 128, 128, 128), k)
func rond(c: CanvasItem, r: Rect2, k: Color, ray := 12.0, bord := Color.TRANSPARENT, ep := 0.0) -> void:
	var cle := hash([k, int(ray), bord, int(ep)]); var s: StyleBoxFlat = _styles.get(cle)
	if s == null:
		if _styles.size() > 500: _styles.clear()
		s = StyleBoxFlat.new(); s.bg_color = k; s.set_corner_radius_all(int(ray)); s.corner_detail = clampi(int(ray * 0.4), 3, 8); s.border_color = bord; s.set_border_width_all(int(ep)); s.anti_aliasing = true; _styles[cle] = s
	c.draw_style_box(s, r)
# Pastille coloree avec une icone blanche
func pastille(c: CanvasItem, n: int, p: Vector2, t: float, k: Color, a := 1.0, ronde := false) -> void:
	var ray := t * (0.5 if ronde else 0.3); var r := Rect2(p - Vector2(t, t) * 0.5, Vector2(t, t)); rond(c, r.grow(3.5), Color(ENCRE.r, ENCRE.g, ENCRE.b, a), ray + 3.0); rond(c, r, Color(k.r * 0.62, k.g * 0.55, k.b * 0.7, a), ray); rond(c, Rect2(r.position, Vector2(t, t * 0.93)), Color(k.r * 0.95, k.g * 0.9, k.b * 0.95, a), ray); icone(c, n, p + Vector2(0, t * 0.05), t * 0.78, Color(ENCRE.r, ENCRE.g, ENCRE.b, a * 0.55)); icone(c, n, p, t * 0.78, Color(1, 1, 1, a))
func bouton(c: CanvasItem, nom: String, r: Rect2, t: String, k: Color, s := 34, ic := -1) -> void:
	zone(nom, r.grow(6.0)); var e := 6.0 if _presse == nom else 0.0; var ray := minf(r.size.y * 0.34, 30.0); rond(c, r.grow(6.0), ENCRE, ray + 6.0); rond(c, r, Color(k.r * 0.58, k.g * 0.5, k.b * 0.62), ray); var f := Rect2(r.position + Vector2(0, e), r.size - Vector2(0, 9.0)); rond(c, f, k, ray); rond(c, Rect2(f.position + Vector2(9, 5), Vector2(f.size.x - 18.0, f.size.y * 0.34)), Color(1, 1, 1, 0.22), ray * 0.6)
	var x := f.position.x; var l := f.size.x; if ic >= 0: icone(c, ic, Vector2(x + 34.0, f.get_center().y), minf(f.size.y * 0.62, 44.0), Color.WHITE); x += 40.0; l -= 46.0
	ecrire(c, titre, Vector2(x, f.get_center().y + s * 0.36), t, s, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, l)
# Un objet de la planche : colonne, ligne.
func objet(c: CanvasItem, col: int, lig: int, p: Vector2, t: float, a := 0.0) -> void:
	if a != 0.0: c.draw_set_transform(p, a, Vector2.ONE); c.draw_texture_rect_region(t_objets, Rect2(-t * 0.5, -t * 0.5, t, t), Rect2(col * 224, lig * 224, 224, 224)); c.draw_set_transform(Vector2.ZERO); return
	c.draw_texture_rect_region(t_objets, Rect2(p - Vector2(t, t) * 0.5, Vector2(t, t)), Rect2(col * 224, lig * 224, 224, 224))
func case_objet(c: CanvasItem, o: Dictionary, r: Rect2, choisi: bool, place := -1) -> void:
	var ray := r.size.x * 0.2
	if o.is_empty(): rond(c, r.grow(4.0), ENCRE, ray + 4.0); rond(c, r, Color(0.2, 0.13, 0.32), ray); if place >= 0: c.draw_texture_rect_region(t_objets, Rect2(r.position + r.size * 0.16, r.size * 0.68), Rect2(place * 224, 0, 224, 224), Color(0.12, 0.06, 0.2, 0.75)); return
	var k: Color = Stuff.COULEURS[o.r]; if choisi: rond(c, r.grow(9.0), Color.WHITE, ray + 9.0)
	rond(c, r.grow(4.0), ENCRE, ray + 4.0); rond(c, r, k, ray); rond(c, r.grow(-r.size.x * 0.055), Color(k.r * 0.42 + 0.07, k.g * 0.38 + 0.04, k.b * 0.44 + 0.1), ray * 0.78); rond(c, Rect2(r.position + r.size * 0.1, Vector2(r.size.x * 0.8, r.size.y * 0.26)), Color(1, 1, 1, 0.1), ray * 0.5); objet(c, Stuff.PLACES.find(o.p), o.r, r.get_center(), r.size.x * 0.88)
	if o.plus > 0: ecrire(c, titre, Vector2(r.position.x, r.end.y - 9), "+%d" % o.plus, int(r.size.x * 0.23), Color(1.0, 0.92, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8.0)
	if o.neuf and place < 0: c.draw_circle(r.position + Vector2(r.size.x - 10, 12), 14.0, ENCRE, true, -1.0, true); c.draw_circle(r.position + Vector2(r.size.x - 10, 12), 10.0, ROUGE, true, -1.0, true)
# Le chapeau et la robe portes changent la couleur du heros.
func habiller(m: ShaderMaterial) -> void:
	for q in [["chapeau", "tete"], ["robe", "torse"]]: var r: int = g.stuff.equipe[q[1]].r if g.stuff.equipe.has(q[1]) else -1; var k: Vector3 = [Vector3(0.72, 0.56, 0.42), Vector3(0.32, 0.58, 1.0), Vector3(0.24, 0.74, 0.56), Vector3(0.64, 0.36, 0.96), Vector3(0.96, 0.32, 0.22)][r] if r >= 0 else Vector3(0.2, 0.42, 0.95); m.set_shader_parameter(q[0], k)
	m.set_shader_parameter("habille", 1.0)
func barre(c: CanvasItem, r: Rect2, v: float, k: Color) -> void:
	rond(c, r.grow(4.0), ENCRE, r.size.y * 0.5 + 4.0); rond(c, r, Color(0.27, 0.17, 0.38), r.size.y * 0.5)
	if v > 0.005: var l := maxf(r.size.x * clampf(v, 0.0, 1.0), r.size.y); rond(c, Rect2(r.position, Vector2(l, r.size.y)), k, r.size.y * 0.5); rond(c, Rect2(r.position + Vector2(r.size.y * 0.3, r.size.y * 0.16), Vector2(maxf(l - r.size.y * 0.6, 1.0), r.size.y * 0.27)), Color(1, 1, 1, 0.45), r.size.y * 0.14)
func etoiles(c: CanvasItem, p: Vector2, n: int, sur: int, s := 11.0, neuf := false, a := 1.0) -> void:
	for i in sur:
		var o := p + Vector2(i * s * 2.15, 0); var g1 := PackedVector2Array(); var g2 := PackedVector2Array(); var z := 1.0 + (0.16 * sin(g.horloge * 7.0) if neuf and i == n - 1 else 0.0)
		for q in 10: var u := Vector2.from_angle(-PI * 0.5 + q * PI / 5.0) * (1.0 if q % 2 == 0 else 0.52); g1.append(o + u * (s + 3.5) * z); g2.append(o + u * s * z)
		c.draw_colored_polygon(g1, Color(ENCRE.r, ENCRE.g, ENCRE.b, a)); c.draw_colored_polygon(g2, (Color(1.0, 0.86, 0.22, a) if i < n else Color(0.36, 0.26, 0.48, a)))
static func duree(t: float) -> String: return "%02d:%02d" % [int(t) / 60, int(t) % 60]
static func court(v: float) -> String: return "%d" % int(v) if v < 10000.0 else ("%.1f k" % (v / 1000.0)).replace(".", ",") if v < 1e6 else ("%.2f M" % (v / 1e6)).replace(".", ",")

# --- Dessin ------------------------------------------------------------------
func _draw() -> void:
	zones.clear()
	if g.etat == g.MENU: _degrade(); _contour_titre()
	elif g.etat == g.JEU: _jeu()
	elif g.etat == g.MORT: _voile(0.6 * clampf(_age / 0.8, 0.0, 1.0))
	elif g.etat == g.PAUSE: _voile(0.55 * clampf(_age / 0.2, 0.0, 1.0))
func _degrade() -> void:
	var n := Color(0.11, 0.05, 0.27, 0.72); var z := Color(0.11, 0.05, 0.27, 0.0); var a := size.y * 0.4; var b := size.y * 0.64
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, a), Vector2(0, a)]), PackedColorArray([n, n, z, z])); draw_polygon(PackedVector2Array([Vector2(0, b), Vector2(size.x, b), size, Vector2(0, size.y)]), PackedColorArray([z, z, n, n]))
func _voile(a: float) -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.04, 0.22, a))
func _dessiner_dessus() -> void:
	match g.etat:
		g.MENU: _menu(_dessus)
		g.PAUSE: _pause(_dessus)
		g.MORT: _mort(_dessus)
# Titre : chaque lettre saute a son tour.
func _lettres(f: Callable) -> void:
	var m := "Noctambre"; var s := maxi(int(minf(size.x * 0.137, 108.0)), 8); var l := logo.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; var x := -l * 0.5
	for i in m.length(): var y := -absf(sin(g.horloge * 2.2 - i * 0.42)) * 13.0; f.call(m[i], Vector2(x, y + 8.0 * sin(PI * i / (m.length() - 1.0)) * -1.6), s); x += logo.get_string_size(m[i], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
func _contour_titre() -> void:
	var o := _titre.position
	_lettres(func(t, p, s): draw_string_outline(logo, o + p + Vector2(0, 9), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 38, ENCRE))
	_lettres(func(t, p, s): draw_string_outline(logo, o + p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 30, Color(0.36, 0.2, 0.72)))
	_lettres(func(t, p, s): draw_string_outline(logo, o + p + Vector2(0, 5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 12, ENCRE))
func _dessiner_titre() -> void: _lettres(func(t, p, s): _titre.draw_string(logo, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color.WHITE))

func _jeu() -> void:
	var j: Joueur = g.joueur; var cx := size.x * 0.5
	# Vie, sous les pieds
	var e: Vector2 = g.rendu.vers_ecran(j.pos.x, j.pos.y) + Vector2(0, 20); var p := j.vie / j.vie_max
	if p < 0.999: barre(self, Rect2(e.x - 40, e.y, 80, 11), p, Color(1.0, 0.27, 0.3).lerp(Color(0.45, 0.9, 0.3), clampf(p * 1.4 - 0.3, 0.0, 1.0)))
	for c in g.effets.chiffres:
		var v: float = c[3] / 0.65; var q: Vector2 = g.rendu.vers_ecran(c[0], c[1]) + Vector2(0, -46.0 * (1.0 - pow(1.0 - v, 2.5))); var s: float = (38.0 if c[4] else 27.0) * (1.0 + 0.7 * maxf(0.15 - v, 0.0) / 0.15); var k := Color(1.0, 0.83, 0.2) if c[4] else Color(1, 1, 1); k.a = clampf((1.0 - v) * 2.5, 0.0, 1.0)
		if q.y < haut + 120.0 or (q.x < 170.0 and q.y < haut + 350.0): continue
		ecrire(self, titre, q, str(maxi(int(c[2]), 1)), int(s), k, HORIZONTAL_ALIGNMENT_CENTER)
	zone("pause", Rect2(size.x - 90, haut + 46, 86, 86))
	if g.arbre.points > 0: # des points attendent : gros bouton sous la pause
		var pb := Vector2(size.x - 52, haut + 172); var pu := 1.0 + 0.06 * sin(g.horloge * 6.0); zone("arbre", Rect2(pb - Vector2(50, 50), Vector2(100, 100))); pastille(self, 52, pb, 72.0 * pu, Color(1.0, 0.74, 0.2)); draw_circle(pb + Vector2(-32, 30), 19.0, ENCRE, true, -1.0, true); draw_circle(pb + Vector2(-32, 30), 15.0, ROUGE, true, -1.0, true); ecrire(self, titre, pb + Vector2(-52, 39), str(g.arbre.points), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 40.0)
	for i in trouvailles.size(): # stuff trouve : petite etiquette, sans couper l'action
		var q: Dictionary = trouvailles[i]; var va: float = clampf(q.a / 0.22, 0.0, 1.0) * clampf((3.2 - q.a) / 0.4, 0.0, 1.0); var ko: Color = Stuff.COULEURS[q.o.r]; var ts := 27; var so2 := "%s, rangé dans ton sac" % Stuff.RARETES[q.o.r]; var lt: float = maxf(titre.get_string_size(q.o.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x, gras.get_string_size(so2, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x); var ll := lt + 112.0; var ry := haut + (190.0 if g.boss.actif else 132.0) + i * 92.0; var rx := size.x * 0.5 - ll * 0.5 + (1.0 - va) * 260.0; rond(self, Rect2(rx - 5, ry - 5, ll + 10, 84), Color(ENCRE, va), 27.0); rond(self, Rect2(rx, ry, ll, 74), Color(ko.r * 0.5 + 0.06, ko.g * 0.44 + 0.03, ko.b * 0.52 + 0.1, va), 23.0)
		if va > 0.6: objet(self, Stuff.PLACES.find(q.o.p), q.o.r, Vector2(rx + 44, ry + 37), 74.0 * (1.0 + 0.4 * maxf(0.3 - q.a, 0.0) / 0.3))
		ecrire(self, titre, Vector2(rx + 86, ry + 36), q.o.nom, ts, Color(ko.lerp(Color.WHITE, 0.45), va)); ecrire(self, gras, Vector2(rx + 86, ry + 61), so2, 20, Color(1, 1, 1, va))
	if not annonces.is_empty():
		var a: Dictionary = annonces[0]; var v: float = clampf((2.8 - a.a) / 0.5, 0.0, 1.0); var z: float = 1.0 + 0.5 * pow(maxf(1.0 - a.a / 0.22, 0.0), 2.0); var ay := haut + size.y * 0.255; var k: Color = a.c; k = k.lerp(Color.WHITE, 0.15); k.a = v
		if a.t != "":
			var st := 60
			while titre.get_string_size(a.t, HORIZONTAL_ALIGNMENT_LEFT, -1, st).x > size.x - 50.0 and st > 30: st -= 4
			ecrire(self, titre, Vector2(cx, ay), a.t, int(st * z), k, HORIZONTAL_ALIGNMENT_CENTER)
		ecrire(self, gras, Vector2(cx, ay + 46), a.s, 32, Color(1, 1, 1, v), HORIZONTAL_ALIGNMENT_CENTER)
	# Joystick
	var js: Array = g.joystick()
	if js[0]: draw_circle(js[1], 78.0, Color(0.13, 0.05, 0.2, 0.22), true, -1.0, true); draw_arc(js[1], 78.0, 0.0, TAU, 48, Color(1, 1, 1, 0.55), 5.0, true); draw_circle(js[2], 34.0, Color(0.13, 0.05, 0.2, 0.55), true, -1.0, true); draw_circle(js[2], 29.0, Color(1.0, 0.8, 0.25, 0.95), true, -1.0, true); draw_circle(js[2] + Vector2(-8, -9), 8.0, Color(1, 1, 1, 0.7), true, -1.0, true)
	elif g.temps < 5.0: var a := clampf(5.0 - g.temps, 0.0, 1.0) * clampf(g.temps - 0.6, 0.0, 1.0); ecrire(self, titre, Vector2(cx, size.y - bas - 210), "Pose ton pouce et glisse !", 38, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER); ecrire(self, gras, Vector2(cx, size.y - bas - 166), "Les sorts partent tout seuls", 29, Color(1.0, 0.9, 0.55, a), HORIZONTAL_ALIGNMENT_CENTER)

# Bandeau du haut : redessine dix fois par seconde, ca suffit et ca soulage le telephone.
func _dessiner_fixe() -> void:
	if g.etat != g.JEU: return
	var cx := size.x * 0.5
	# Experience et niveau
	var y := haut + 18.0; _xp_vu = lerpf(_xp_vu, float(g.xp) / Donnees.xp_pour(g.niveau), 0.6); barre(_fixe, Rect2(62, y + 9, size.x - 84.0, 18), _xp_vu, Color(0.25, 0.75, 1.0)); _fixe.draw_circle(Vector2(44, y + 18), 32.0, ENCRE, true, -1.0, true); _fixe.draw_circle(Vector2(44, y + 18), 27.0, Color(0.95, 0.55, 0.1), true, -1.0, true); _fixe.draw_circle(Vector2(44, y + 16.5), 25.0, OR, true, -1.0, true); ecrire(_fixe, titre, Vector2(14, y + 29), str(g.niveau), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60.0)
	ecrire(_fixe, titre, Vector2(cx, y + 82), duree(g.temps), 48, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); var br := Rect2(size.x - 74, y + 44, 54, 54); pastille(_fixe, 39, br.get_center(), 54, VIOLET); icone(_fixe, 40, Vector2(size.x - 104, y + 74), 34, ENCRE); icone(_fixe, 40, Vector2(size.x - 104, y + 72), 27, Color.WHITE); ecrire(_fixe, titre, Vector2(size.x - 124, y + 81), str(g.victimes), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	# Sorts
	var i := 0
	for id in g.sorts.pris:
		var s: Dictionary = g.sorts.pris[id]; var k: Color = Donnees.SORTS[id].couleur; var o := Vector2(44, y + 92 + i * 64); if s.fusion: _fixe.draw_circle(o, 36.0 + 2.0 * sin(g.horloge * 5.0), Color(1.0, 0.9, 0.4, 0.55), true, -1.0, true)
		pastille(_fixe, Donnees.SORTS[id].icone, o, 46, k); var n := 0
		for d in s.dir: pastille(_fixe, icone_dir(id, d), o + Vector2(45 + n * 40, -7), 28, k.lerp(Color.WHITE, 0.12), 1.0, true); etoiles(_fixe, o + Vector2(36 + n * 40, 17), s.dir[d], 3, 4.2); n += 1
		i += 1
	# Boss
	var b: Boss = g.boss
	if b.actif: var x0 := 178.0; var bw := size.x - x0 - 28.0; var by := y + 128.0; barre(_fixe, Rect2(x0, by + 12, bw, 22), maxf(b.part, 0.0), ROUGE); ecrire(_fixe, titre, Vector2(x0 + bw * 0.5 - 200.0, by + 6), "Le Roi creux", 32, Color(1.0, 0.72, 0.25), HORIZONTAL_ALIGNMENT_CENTER, 400.0)

func _menu(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var y := haut + size.y * 0.235; ecrire(c, gras, Vector2(cx, y + 66), "Explore l'arbre, traverse la nuit !", 32, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); var pu := 3.0 * sin(g.horloge * 3.2); var by := size.y - bas - 350.0
	bouton(c, "jouer", Rect2(cx - 180 - pu, by - 118 - pu * 0.4, 360 + pu * 2.0, 118 + pu * 0.8), "Jouer !", VERT, 62); var neufs := 0
	for o in g.stuff.sac: if o.neuf: neufs += 1
	bouton(c, "stuff", Rect2(cx - 160, by + 24, 320, 86), "Équipement", OR, 36, 51)
	if neufs > 0: c.draw_circle(Vector2(cx + 152, by + 26), 24.0, ENCRE, true, -1.0, true); c.draw_circle(Vector2(cx + 152, by + 26), 19.0, ROUGE, true, -1.0, true); ecrire(c, titre, Vector2(cx + 122, by + 36), str(neufs), 27, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 60.0)

	if g.record.temps > 0.0: ecrire(c, gras, Vector2(cx, by + 164), "Record  %s  ·  %d monstres  ·  niveau %d" % [duree(g.record.temps), g.record.victimes, g.record.niveau], 27, Color(1.0, 0.9, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
	_options(c, by + 206.0)
func _options(c: CanvasItem, y: float) -> void:
	var cx := size.x * 0.5; var l := 208.0; var i := 0
	for o in [["son", "Son", g.son_ok, 41 if g.son_ok else 42], ["secousses", "Secousses", g.secousses_ok, -1], ["chiffres", "Dégâts", g.montrer_chiffres, -1]]: bouton(c, o[0], Rect2(cx - l * 1.5 - 14 + i * (l + 14), y, l, 66), o[1], VIOLET if o[2] else Color(0.42, 0.36, 0.52), 27, o[3]); i += 1

func _panneau(c: CanvasItem, r: Rect2, k: Color) -> void: rond(c, r.grow(5.0), ENCRE, 25.0); rond(c, r, Color(k.r * 0.45, k.g * 0.38, k.b * 0.52), 20.0); rond(c, Rect2(r.position, r.size - Vector2(0, 7)), Color(k.r * 0.75, k.g * 0.66, k.b * 0.8), 20.0)
func _pause(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var y := haut + 112.0; ecrire(c, titre, Vector2(cx, y), "Pause", 72, OR, HORIZONTAL_ALIGNMENT_CENTER); y += 36.0; var l := largeur() - 60.0; var by := size.y - bas - 330.0; var pas := minf(124.0, (by - 130.0 - y) / maxf(g.sorts.pris.size(), 4.0))
	for id in g.sorts.pris:
		var s: Dictionary = g.sorts.pris[id]; var d: Dictionary = Donnees.SORTS[id]; var k: Color = d.couleur; var r := Rect2(cx - l * 0.5, y, l, pas - 16.0); var my := r.size.y * 0.5; _panneau(c, r, k); pastille(c, d.icone, r.position + Vector2(56, my - 3), 62, k); var nom: String = d.nom
		if s.fusion: nom = d.fusions[s.fusion[-1]]
		ecrire(c, titre, r.position + Vector2(106, my - 10), nom, 32, Color.WHITE); ecrire(c, gras, Vector2(r.end.x - 18, r.position.y + my - 12), court(g.stats.get(id, 0.0)), 26, Color(1.0, 0.92, 0.6), HORIZONTAL_ALIGNMENT_RIGHT); var x := 124.0
		if s.dir.is_empty(): ecrire(c, gras, r.position + Vector2(106, my + 30), "Aucune voie choisie", 25, PALE)
		for v in s.dir: pastille(c, icone_dir(id, v), r.position + Vector2(x, my + 20), 32, k.lerp(Color.WHITE, 0.15), 1.0, true); etoiles(c, r.position + Vector2(x + 32, my + 20), s.dir[v], 3, 7.5); x += 104.0
		y += pas
	_options(c, by - 96.0); bouton(c, "arbre", Rect2(cx - 316, by, 300, 100), "Arbre", OR, 42, 52); bouton(c, "reprendre", Rect2(cx + 4, by, 312, 100), "Reprendre", VERT, 42); bouton(c, "abandon", Rect2(cx - 150, by + 132, 300, 72), "Quitter la partie", ROUGE, 29)

func _mort(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var a := clampf((_age - 0.5) / 0.4, 0.0, 1.0); var y := haut + size.y * 0.125; ecrire(c, titre, Vector2(cx, y), "La nuit t'a eu !", int(64 + 30 * (1.0 - a)), Color(1.0, 0.45, 0.4, a), HORIZONTAL_ALIGNMENT_CENTER); y += 72.0
	ecrire(c, titre, Vector2(cx, y + 24), duree(g.temps), 88, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER); if g.temps >= g.record.temps and g.temps > 5.0: ecrire(c, titre, Vector2(cx, y + 68), "Nouveau record !", 34, Color(1.0, 0.85, 0.25, a), HORIZONTAL_ALIGNMENT_CENTER)
	y += 122.0; ecrire(c, gras, Vector2(cx, y), "Niveau %d  ·  %d monstres  ·  %d roi%s" % [g.niveau, g.victimes, g.rois, "s" if g.rois > 1 else ""], 30, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER); y += 44.0; var tot := 1.0; var l := largeur() - 110.0
	for id in g.stats: tot = maxf(tot, g.stats[id])
	for id in g.sorts.pris:
		var k: Color = Donnees.SORTS[id].couleur; var v: float = g.stats.get(id, 0.0); var x := cx - l * 0.5; pastille(c, Donnees.SORTS[id].icone, Vector2(x + 24, y + 26), 48, k, a); ecrire(c, gras, Vector2(x + 64, y + 20), Donnees.SORTS[id].nom, 26, Color(1, 1, 1, a)); ecrire(c, gras, Vector2(x + l, y + 20), court(v), 26, Color(1.0, 0.92, 0.6, a), HORIZONTAL_ALIGNMENT_RIGHT)
		if a >= 1.0: barre(c, Rect2(x + 66, y + 34, l - 66, 14), v / tot * clampf((_age - 0.8) / 0.8, 0.0, 1.0), k)
		y += 72.0
	if a < 1.0: return
	var by := size.y - bas - 350.0; var nt: int = g.stuff.trouves.size()
	if nt > 0 and y + 120.0 < by - (124.0 if not g.releve else 0.0):
		ecrire(c, gras, Vector2(cx, y + 18), "Stuff trouvé", 26, Color(1.0, 0.92, 0.6), HORIZONTAL_ALIGNMENT_CENTER); var tri: Array = g.stuff.trouves.duplicate(); tri.sort_custom(func(q, w): return q.r > w.r); var nb := mini(tri.size(), 7)
		for i in nb: case_objet(c, tri[i], Rect2(cx - nb * 44.0 + i * 88.0 + 5, y + 32, 78, 78), false, 0)
	if not g.releve: bouton(c, "relever", Rect2(cx - 215, by - 124, 430, 100), "Se relever ! (1 fois)", OR, 38)
	bouton(c, "rejouer", Rect2(cx - 190, by, 380, 96), "Rejouer", VERT, 44); bouton(c, "stuff", Rect2(cx - 300, by + 126, 290, 74), "Équipement", OR, 30, 51); bouton(c, "menu", Rect2(cx + 10, by + 126, 290, 74), "Menu", VIOLET, 30)
