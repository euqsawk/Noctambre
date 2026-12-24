extends Control
# Interface : tout est dessine a la main, au pixel de l'ecran, au-dessus de l'image finale.
var g
var annonces: Array = []; var coffre := false; var haut := 0.0; var bas := 0.0
var titre: Font; var logo: Font; var texte: Font; var gras: Font; var ico: Texture2D; var zones: Array = []; var cartes: Array = []; var _presse := ""; var _age := 0.0; var _xp_vu := 0.0; var _m_titre: ShaderMaterial; var _titre: Control; var _dessus: Control; var _t_inset := 0.0; var _styles := {}; var _fixe: Control; var _t_fixe := 0.0
const OR := Color(1.0, 0.78, 0.2); const PALE := Color(1, 1, 1); const GRIS := Color(0.62, 0.55, 0.75); const ENCRE := Color(0.13, 0.05, 0.2); const VERT := Color(0.36, 0.82, 0.3); const BLEU := Color(0.28, 0.6, 1.0); const VIOLET := Color(0.58, 0.4, 0.95); const ROUGE := Color(1.0, 0.36, 0.34)
const ICO_DIR := {"fleche": 14, "lames": 18, "foudre": 22, "comete": 26, "nova": 30, "esprit": 34}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; titre = load("res://fonts/titre.woff2"); logo = load("res://fonts/logo.woff2"); texte = load("res://fonts/texte.woff2"); gras = load("res://fonts/texte_gras.woff2"); ico = load("res://textures/icones.png")
	for i in 3:
		var r := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/carte.gdshader"); r.material = m; r.mouse_filter = MOUSE_FILTER_IGNORE; r.visible = false; add_child(r); cartes.append(r)
	_m_titre = ShaderMaterial.new(); _m_titre.shader = load("res://shaders/titre.gdshader"); _titre = Control.new(); _titre.material = _m_titre; _titre.mouse_filter = MOUSE_FILTER_IGNORE; _titre.draw.connect(_dessiner_titre); add_child(_titre)
	_fixe = Control.new(); _fixe.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _fixe.mouse_filter = MOUSE_FILTER_IGNORE; _fixe.draw.connect(_dessiner_fixe); add_child(_fixe)
	_dessus = Control.new(); _dessus.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _dessus.mouse_filter = MOUSE_FILTER_IGNORE; _dessus.draw.connect(_dessiner_dessus); add_child(_dessus)

func changer() -> void: _age = 0.0; _presse = ""
func icone_dir(sort: String, dir: String) -> int: return ICO_DIR[sort] + Donnees.SORTS[sort].dir.keys().find(dir)

func _process(dt: float) -> void:
	size = g.rendu.vue; _age += dt; _t_inset -= dt
	if _t_inset <= 0.0 and OS.has_feature("web"):
		_t_inset = 2.0; var r = JavaScriptBridge.eval("(function(){var d=document.getElementById('nz');if(!d){d=document.createElement('div');d.id='nz';d.style.cssText='position:fixed;top:0;left:0;width:0;height:0;visibility:hidden;padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom)';document.body.appendChild(d)}var s=getComputedStyle(d);return parseFloat(s.paddingTop)+';'+parseFloat(s.paddingBottom)+';'+window.innerHeight})()", true)
		var q := str(r).split(";"); if q.size() == 3 and float(q[2]) > 0.0: haut = float(q[0]) / float(q[2]) * size.y; bas = float(q[1]) / float(q[2]) * size.y
	for i in range(annonces.size() - 1, -1, -1):
		if i == 0: annonces[i].a += dt
		if annonces[i].a > 2.8: annonces.remove_at(i)
	_m_titre.set_shader_parameter("temps", g.horloge); _titre.visible = g.etat == g.MENU; _titre.position = Vector2(size.x * 0.5, haut + size.y * 0.235); _titre.queue_redraw(); queue_redraw(); _placer_cartes(); _t_fixe -= dt; _fixe.visible = g.etat == g.JEU; _dessus.visible = g.etat != g.JEU
	if _dessus.visible: _dessus.queue_redraw()
	if _fixe.visible and _t_fixe <= 0.0: _t_fixe = 0.1; _fixe.queue_redraw()

func largeur() -> float: return minf(size.x, 760.0)
func _placer_cartes() -> void:
	var on: bool = g.etat == g.CARTES; var l := largeur() - 28.0; var h := clampf((size.y - haut - bas - 430.0) / 3.0, 196.0, 270.0); var y0 := haut + 178.0 + maxf((size.y - haut - bas - 430.0 - h * 3.0) * 0.62, 0.0)
	for i in 3:
		var r: ColorRect = cartes[i]; r.visible = on and i < g.choix.size()
		if not r.visible: continue
		var a := clampf((_age - i * 0.07) / 0.28, 0.0, 1.0); a = 1.0 - pow(1.0 - a, 3.0); r.size = Vector2(l, h); r.position = Vector2((size.x - l) * 0.5, y0 + i * (h - 14.0) + (1.0 - a) * 90.0); var c: Dictionary = g.choix[i]; var m: ShaderMaterial = r.material; var k := couleur_carte(c)
		m.set_shader_parameter("taille", r.size); m.set_shader_parameter("couleur", Vector3(k.r, k.g, k.b)); m.set_shader_parameter("temps", g.horloge); m.set_shader_parameter("age", clampf((_age - i * 0.07) * 1.3, 0.0, 1.0)); m.set_shader_parameter("presse", 1.0 if _presse == "carte%d" % i else 0.0); m.set_shader_parameter("fusion", 1.0 if c.type == "fusion" else 0.0); m.set_shader_parameter("graine", float(i) * 2.1)
func couleur_carte(c: Dictionary) -> Color:
	if c.type == "passif": return Donnees.PASSIFS[c.id].couleur
	if c.type == "soin": return Color(1.0, 0.3, 0.4)
	return Donnees.SORTS[c.sort].couleur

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
	if z == "" or z != q or _age < 0.35: return
	if z.begins_with("carte"): g.choisir(int(z.substr(5))); return
	match z:
		"jouer", "rejouer": g.commencer()
		"pause": g.pause()
		"reprendre": g.reprendre()
		"menu": g.menu()
		"abandon": g._sauver_record(); g.menu()
		"relever": g.se_relever()
		"relancer": g.relancer()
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
	else: _voile(0.55 * clampf(_age / 0.2, 0.0, 1.0))
func _degrade() -> void:
	var n := Color(0.11, 0.05, 0.27, 0.72); var z := Color(0.11, 0.05, 0.27, 0.0); var a := size.y * 0.4; var b := size.y * 0.64
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, a), Vector2(0, a)]), PackedColorArray([n, n, z, z])); draw_polygon(PackedVector2Array([Vector2(0, b), Vector2(size.x, b), size, Vector2(0, size.y)]), PackedColorArray([z, z, n, n]))
func _voile(a: float) -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.04, 0.22, a))
func _dessiner_dessus() -> void:
	match g.etat:
		g.MENU: _menu(_dessus)
		g.CARTES: _cartes(_dessus)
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
	var cx := size.x * 0.5; var y := haut + size.y * 0.235; ecrire(c, gras, Vector2(cx, y + 66), "Choisis tes voies, traverse la nuit !", 32, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); var pu := 3.0 * sin(g.horloge * 3.2); var by := size.y - bas - 350.0
	bouton(c, "jouer", Rect2(cx - 180 - pu, by - pu * 0.4, 360 + pu * 2.0, 118 + pu * 0.8), "Jouer !", VERT, 62)
	if g.record.temps > 0.0: ecrire(c, gras, Vector2(cx, by + 172), "Record  %s  ·  %d monstres  ·  niveau %d" % [duree(g.record.temps), g.record.victimes, g.record.niveau], 27, Color(1.0, 0.9, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
	_options(c, by + 206.0)
func _options(c: CanvasItem, y: float) -> void:
	var cx := size.x * 0.5; var l := 208.0; var i := 0
	for o in [["son", "Son", g.son_ok, 41 if g.son_ok else 42], ["secousses", "Secousses", g.secousses_ok, -1], ["chiffres", "Dégâts", g.montrer_chiffres, -1]]: bouton(c, o[0], Rect2(cx - l * 1.5 - 14 + i * (l + 14), y, l, 66), o[1], VIOLET if o[2] else Color(0.42, 0.36, 0.52), 27, o[3]); i += 1

func _cartes(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var a := clampf(_age / 0.25, 0.0, 1.0); var y: float = cartes[0].position.y - (1.0 - a) * 90.0; var z := 1.0 + 0.4 * pow(1.0 - a, 2.0)
	ecrire(c, titre, Vector2(cx, y - 46), "Coffre magique !" if coffre else "Niveau %d !" % g.niveau, int(62 * z), Color(1.0, 0.85, 0.25, a), HORIZONTAL_ALIGNMENT_CENTER); ecrire(c, gras, Vector2(cx, y - 2), "Choisis une carte", 30, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER)
	for i in g.choix.size():
		var r: ColorRect = cartes[i]; zone("carte%d" % i, Rect2(r.position + Vector2(14, 14), r.size - Vector2(28, 28))); _une_carte(c, g.choix[i], r.position + Vector2(0, 7.0 if _presse == "carte%d" % i else 0.0), r.size, clampf((_age - i * 0.07 - 0.08) / 0.2, 0.0, 1.0))
	var yb: float = cartes[2].position.y + cartes[2].size.y + 6.0
	if g.sorts.relances > 0: bouton(c, "relancer", Rect2(cx - 150, yb, 300, 72), "Relancer (%d)" % g.sorts.relances, BLEU, 32)
	_build(c, yb + 124.0)
func _build(c: CanvasItem, y: float) -> void:
	if y > size.y - bas - 34.0: return
	var n: int = g.sorts.pris.size() + g.sorts.passifs.size(); var x := size.x * 0.5 - (n - 1) * 36.0
	for id in g.sorts.pris: pastille(c, Donnees.SORTS[id].icone, Vector2(x, y), 52, Donnees.SORTS[id].couleur); x += 72.0
	for id in g.sorts.passifs: pastille(c, Donnees.PASSIFS[id].icone, Vector2(x, y), 44, Donnees.PASSIFS[id].couleur, 1.0, true); ecrire(c, titre, Vector2(x + 18, y + 27), str(g.sorts.passifs[id]), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); x += 72.0
func _une_carte(c: CanvasItem, q: Dictionary, p: Vector2, s: Vector2, a: float) -> void:
	var k := couleur_carte(q); var ix := p + Vector2(118, s.y * 0.5 - 4.0); var tx := p.x + 208.0; var lt := s.x - 246.0; var nom := ""; var sur := ""; var desc := ""; var n := 0
	match q.type:
		"sort": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.nom; sur = "Nouveau sort"; desc = d.desc; n = d.icone
		"direction": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.dir[q.dir].nom; sur = d.nom; desc = d.dir[q.dir].rangs[q.rang - 1]; n = icone_dir(q.sort, q.dir)
		"fusion": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.fusions[q.cle]; sur = "Fusion ! " + d.nom; var u: PackedStringArray = q.cle.split("+"); desc = "%s et %s s'unissent : dégâts +70 %%, tout passe au rang ultime" % [d.dir[u[0]].nom, d.dir[u[1]].nom]; n = d.icone
		"passif": var d: Dictionary = Donnees.PASSIFS[q.id]; nom = d.nom; sur = "Talent"; desc = d.desc; n = d.icone
		_: nom = "Souffle"; sur = "Repos"; desc = "Rend 30 points de vie"; n = 38
	var rr := 62.0; c.draw_circle(ix, rr + 7.0, Color(ENCRE.r, ENCRE.g, ENCRE.b, a), true, -1.0, true); c.draw_circle(ix, rr, Color(1.0, 0.98, 0.93, a), true, -1.0, true); c.draw_circle(ix + Vector2(0, 5), rr - 6.0, Color(k.r * 0.3 + 0.68, k.g * 0.3 + 0.68, k.b * 0.3 + 0.68, a), true, -1.0, true); var fo := Color(k.r * 0.62, k.g * 0.5, k.b * 0.66, a)
	if q.type == "fusion": var u: PackedStringArray = q.cle.split("+"); icone(c, icone_dir(q.sort, u[0]), ix + Vector2(-20, -16), 62, fo); icone(c, icone_dir(q.sort, u[1]), ix + Vector2(20, 18), 62, fo)
	else: icone(c, n, ix, 96, fo)
	var pied: bool = q.type == "direction" and g.sorts.pris[q.sort].dir.size() - (1 if g.sorts.pris[q.sort].dir.has(q.dir) else 0) > 0; var li := lignes(texte, desc, 27, lt); var hd := li.size() * 31.0; var y := p.y + s.y * 0.5 - (hd + 74.0 + (36.0 if pied else 0.0)) * 0.5 + 18.0
	ecrire(c, gras, Vector2(tx, y), sur, 25, Color(1.0, 0.95, 0.72, a)); var st := 42
	while titre.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, st).x > lt and st > 26: st -= 2
	ecrire(c, titre, Vector2(tx, y + 42), nom, st, Color(1, 1, 1, a)); for u in li.size(): ecrire(c, texte, Vector2(tx, y + 76 + u * 31.0), li[u], 27, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 0.2)
	if q.type == "direction": etoiles(c, Vector2(p.x + s.x - 118, p.y + 50), q.rang, 3, 13.0, true, a)
	elif q.type == "passif": etoiles(c, Vector2(p.x + s.x - 52 - (Donnees.PASSIFS[q.id].max - 1) * 21.5, p.y + 50), q.rang, Donnees.PASSIFS[q.id].max, 10.0, true, a)
	if pied:
		var autre := ""
		for d in g.sorts.pris[q.sort].dir: if d != q.dir: autre = d
		var tf := "+ %s = %s" % [Donnees.SORTS[q.sort].dir[autre].nom, Donnees.SORTS[q.sort].fusions[Donnees.cle_fusion(q.dir, autre)]]; var yf := y + 76.0 + hd - 20.0; var lf := gras.get_string_size(tf, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; rond(c, Rect2(tx - 10, yf, lf + 24, 34), Color(ENCRE.r, ENCRE.g, ENCRE.b, 0.72 * a), 17.0); c.draw_string(gras, Vector2(tx + 2, yf + 25), tf, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color(1.0, 0.88, 0.35, a))

func _panneau(c: CanvasItem, r: Rect2, k: Color) -> void: rond(c, r.grow(5.0), ENCRE, 25.0); rond(c, r, Color(k.r * 0.45, k.g * 0.38, k.b * 0.52), 20.0); rond(c, Rect2(r.position, r.size - Vector2(0, 7)), Color(k.r * 0.75, k.g * 0.66, k.b * 0.8), 20.0)
func _pause(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var y := haut + 112.0; ecrire(c, titre, Vector2(cx, y), "Pause", 72, OR, HORIZONTAL_ALIGNMENT_CENTER); y += 36.0; var l := largeur() - 60.0; var by := size.y - bas - 330.0; var pas := minf(124.0, (by - 210.0 - y) / 4.0)
	for id in g.sorts.pris:
		var s: Dictionary = g.sorts.pris[id]; var d: Dictionary = Donnees.SORTS[id]; var k: Color = d.couleur; var r := Rect2(cx - l * 0.5, y, l, pas - 16.0); var my := r.size.y * 0.5; _panneau(c, r, k); pastille(c, d.icone, r.position + Vector2(56, my - 3), 62, k); var nom: String = d.nom
		if s.fusion: var ds: Array = s.dir.keys(); nom = d.fusions[Donnees.cle_fusion(ds[0], ds[1])]
		ecrire(c, titre, r.position + Vector2(106, my - 10), nom, 32, Color.WHITE); ecrire(c, gras, Vector2(r.end.x - 18, r.position.y + my - 12), court(g.stats.get(id, 0.0)), 26, Color(1.0, 0.92, 0.6), HORIZONTAL_ALIGNMENT_RIGHT); var x := 124.0
		if s.dir.is_empty(): ecrire(c, gras, r.position + Vector2(106, my + 30), "Aucune voie choisie", 25, PALE)
		for v in s.dir: pastille(c, icone_dir(id, v), r.position + Vector2(x, my + 20), 30, k.lerp(Color.WHITE, 0.15), 1.0, true); ecrire(c, gras, r.position + Vector2(x + 24, my + 29), d.dir[v].nom, 24, PALE); etoiles(c, r.position + Vector2(x + 38 + gras.get_string_size(d.dir[v].nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, my + 20), s.dir[v], 3, 7.0); x += 262.0
		y += pas
	y += 32.0; var np: int = g.sorts.passifs.size(); var xp := cx - (np - 1) * 65.0
	for id in g.sorts.passifs: pastille(c, Donnees.PASSIFS[id].icone, Vector2(xp, y), 50, Donnees.PASSIFS[id].couleur, 1.0, true); etoiles(c, Vector2(xp - (Donnees.PASSIFS[id].max - 1) * 7.5, y + 42), g.sorts.passifs[id], Donnees.PASSIFS[id].max, 7.0); xp += 130.0
	_options(c, by - 96.0); bouton(c, "reprendre", Rect2(cx - 190, by, 380, 100), "Reprendre", VERT, 46); bouton(c, "abandon", Rect2(cx - 150, by + 132, 300, 72), "Quitter la partie", ROUGE, 29)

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
	var by := size.y - bas - 350.0
	if not g.releve: bouton(c, "relever", Rect2(cx - 215, by - 124, 430, 100), "Se relever ! (1 fois)", OR, 38)
	bouton(c, "rejouer", Rect2(cx - 190, by, 380, 96), "Rejouer", VERT, 44); bouton(c, "menu", Rect2(cx - 120, by + 126, 240, 68), "Menu", VIOLET, 30)
