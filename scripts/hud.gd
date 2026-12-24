extends Control
# Interface : tout est dessine a la main, au pixel de l'ecran, au-dessus de l'image finale.
var g
var annonces: Array = []; var coffre := false; var haut := 0.0; var bas := 0.0
var titre: Font; var logo: Font; var texte: Font; var gras: Font; var ico: Texture2D; var zones: Array = []; var cartes: Array = []; var _presse := ""; var _age := 0.0; var _xp_vu := 0.0; var _m_titre: ShaderMaterial; var _titre: Control; var _dessus: Control; var _t_inset := 0.0; var _aide := 0.0
const OR := Color(1.0, 0.78, 0.42); const PALE := Color(0.9, 0.9, 0.95); const GRIS := Color(0.66, 0.68, 0.78)
const ICO_DIR := {"fleche": 14, "lames": 18, "foudre": 22, "comete": 26, "nova": 30, "esprit": 34}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; titre = load("res://fonts/titre.woff2"); logo = load("res://fonts/logo.woff2"); texte = load("res://fonts/texte.woff2"); gras = load("res://fonts/texte_gras.woff2"); ico = load("res://textures/icones.png")
	for i in 3:
		var r := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/carte.gdshader"); r.material = m; r.mouse_filter = MOUSE_FILTER_IGNORE; r.visible = false; add_child(r); cartes.append(r)
	_m_titre = ShaderMaterial.new(); _m_titre.shader = load("res://shaders/titre.gdshader"); _titre = Control.new(); _titre.material = _m_titre; _titre.mouse_filter = MOUSE_FILTER_IGNORE; _titre.draw.connect(_dessiner_titre); add_child(_titre)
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
	_m_titre.set_shader_parameter("temps", g.horloge); _titre.visible = g.etat == g.MENU; _titre.position = Vector2(size.x * 0.5, haut + size.y * 0.235); _titre.queue_redraw(); queue_redraw(); _dessus.queue_redraw(); _placer_cartes()

func largeur() -> float: return minf(size.x, 760.0)
func _placer_cartes() -> void:
	var on: bool = g.etat == g.CARTES; var l := largeur() - 28.0; var h := clampf((size.y - haut - bas - 430.0) / 3.0, 190.0, 284.0); var y0 := haut + 178.0 + maxf((size.y - haut - bas - 430.0 - h * 3.0) * 0.62, 0.0)
	for i in 3:
		var r: ColorRect = cartes[i]; r.visible = on and i < g.choix.size()
		if not r.visible: continue
		var a := clampf((_age - i * 0.07) / 0.28, 0.0, 1.0); a = 1.0 - pow(1.0 - a, 3.0); r.size = Vector2(l, h); r.position = Vector2((size.x - l) * 0.5, y0 + i * (h - 8.0) + (1.0 - a) * 90.0); var c: Dictionary = g.choix[i]; var m: ShaderMaterial = r.material; var k := couleur_carte(c)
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
func ecrire(c: CanvasItem, f: Font, p: Vector2, t: String, s: int, k: Color, al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, ombre := true) -> void:
	if al == HORIZONTAL_ALIGNMENT_CENTER and l < 0.0: l = 700.0; p.x -= 350.0
	elif al == HORIZONTAL_ALIGNMENT_RIGHT and l < 0.0: l = 500.0; p.x -= 500.0
	if ombre: c.draw_string_outline(f, p, t, al, l, s, maxi(int(s * 0.2), 4), Color(0.01, 0.01, 0.03, 0.75 * k.a))
	c.draw_string(f, p, t, al, l, s, k)
func icone(c: CanvasItem, n: int, p: Vector2, s: float, k: Color, halo := 0.7) -> void:
	var r := Rect2(p - Vector2(s, s) * 0.59, Vector2(s, s) * 1.18); c.draw_texture_rect_region(ico, r, Rect2((n % 8) * 128, (n / 8) * 128, 128, 128), Color(k.r, k.g, k.b, k.a)); if halo < 0.0: return
func rond(c: CanvasItem, r: Rect2, k: Color, ray := 12.0, bord := Color.TRANSPARENT, ep := 0.0) -> void:
	var s := StyleBoxFlat.new(); s.bg_color = k; s.set_corner_radius_all(int(ray)); s.border_color = bord; s.set_border_width_all(int(ep)); s.anti_aliasing = true; c.draw_style_box(s, r)
func bouton(c: CanvasItem, nom: String, r: Rect2, t: String, k: Color, s := 34, plein := false) -> void:
	zone(nom, r); var a := 1.0 if _presse == nom else 0.0; if a > 0.0: r = r.grow(-3.0)
	for i in 3: rond(c, r.grow(4.0 + i * 5.0), Color(k.r, k.g, k.b, 0.05 + 0.05 * a), 18.0 + i * 5.0)
	rond(c, r, Color(k.r * 0.32, k.g * 0.32, k.b * 0.32, 0.95) if plein else Color(0.04, 0.045, 0.075, 0.9), 14.0, Color(k.r, k.g, k.b, 0.85), 2.0); ecrire(c, titre, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + s * 0.35), t, s, Color(1, 0.96, 0.88), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
func losanges(c: CanvasItem, p: Vector2, n: int, sur: int, k: Color, s := 7.0, neuf := false) -> void:
	for i in sur:
		var o := p + Vector2(i * s * 2.7, 0); var pts := PackedVector2Array([o + Vector2(0, -s), o + Vector2(s, 0), o + Vector2(0, s), o + Vector2(-s, 0)]); var plein := i < n
		if plein: c.draw_colored_polygon(pts, k if not (neuf and i == n - 1) else k.lerp(Color.WHITE, 0.4 + 0.4 * sin(g.horloge * 7.0)))
		pts.append(pts[0]); c.draw_polyline(pts, Color(k.r, k.g, k.b, 0.9 if plein else 0.35), 1.5, true)
static func duree(t: float) -> String: return "%02d:%02d" % [int(t) / 60, int(t) % 60]
static func court(v: float) -> String: return "%d" % int(v) if v < 10000.0 else ("%.1f k" % (v / 1000.0)).replace(".", ",") if v < 1e6 else ("%.2f M" % (v / 1e6)).replace(".", ",")

# --- Dessin ------------------------------------------------------------------
func _draw() -> void:
	zones.clear()
	if g.etat == g.MENU: _degrade()
	elif g.etat == g.JEU: _jeu()
	elif g.etat == g.MORT: _voile(0.62 * clampf(_age / 0.8, 0.0, 1.0))
	else: _voile(0.5 * clampf(_age / 0.2, 0.0, 1.0))
func _degrade() -> void:
	var n := Color(0.005, 0.007, 0.018, 0.88); var z := Color(0.005, 0.007, 0.018, 0.0); var a := size.y * 0.42; var b := size.y * 0.62
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, a), Vector2(0, a)]), PackedColorArray([n, n, z, z])); draw_polygon(PackedVector2Array([Vector2(0, b), Vector2(size.x, b), size, Vector2(0, size.y)]), PackedColorArray([z, z, n, n]))
func _voile(a: float) -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.008, 0.01, 0.022, a))
func _dessiner_dessus() -> void:
	match g.etat:
		g.MENU: _menu(_dessus)
		g.CARTES: _cartes(_dessus)
		g.PAUSE: _pause(_dessus)
		g.MORT: _mort(_dessus)
func _dessiner_titre() -> void:
	var s := maxi(int(minf(size.x * 0.128, 98.0)), 8); var l := logo.get_string_size("Noctambre", HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; _titre.draw_string(logo, Vector2(-l * 0.5, 0), "Noctambre", HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color.WHITE)

func _jeu() -> void:
	var j: Joueur = g.joueur; var cx := size.x * 0.5
	# Vie, sous les pieds
	var e: Vector2 = g.rendu.vers_ecran(j.pos.x, j.pos.y) + Vector2(0, 17); var p := j.vie / j.vie_max
	if p < 0.999: rond(self, Rect2(e.x - 38, e.y, 76, 9), Color(0.02, 0.02, 0.04, 0.8), 4.0); rond(self, Rect2(e.x - 36, e.y + 2, maxf(72.0 * p, 5.0), 5), Color(1.0, 0.22, 0.25).lerp(Color(1.0, 0.75, 0.35), p), 3.0)
	for c in g.effets.chiffres:
		var v: float = c[3] / 0.65; var q: Vector2 = g.rendu.vers_ecran(c[0], c[1]) + Vector2(0, -46.0 * (1.0 - pow(1.0 - v, 2.5))); var s: float = (30.0 if c[4] else 22.0) * (1.0 + 0.5 * maxf(0.15 - v, 0.0) / 0.15); var k := Color(1.0, 0.72, 0.2) if c[4] else Color(1, 1, 1); k.a = clampf((1.0 - v) * 2.5, 0.0, 1.0)
		if q.y < haut + 110.0 or (q.x < 150.0 and q.y < haut + 330.0): continue
		ecrire(self, gras, q, str(maxi(int(c[2]), 1)), int(s), k, HORIZONTAL_ALIGNMENT_CENTER)
	# Experience
	var y := haut + 14.0; var w := size.x - 32.0; _xp_vu = lerpf(_xp_vu, float(g.xp) / Donnees.xp_pour(g.niveau), 0.2); rond(self, Rect2(16, y, w, 12), Color(0.02, 0.025, 0.05, 0.85), 6.0, Color(0.3, 0.45, 0.8, 0.45), 1.0)
	if _xp_vu > 0.01: rond(self, Rect2(18, y + 2, maxf((w - 4) * minf(_xp_vu, 1.0), 8.0), 8), Color(0.3, 0.62, 1.0), 4.0); rond(self, Rect2(18, y + 2, maxf((w - 4) * minf(_xp_vu, 1.0), 8.0), 3), Color(0.75, 0.92, 1.0, 0.8), 2.0)
	ecrire(self, titre, Vector2(cx, y + 64), duree(g.temps), 42, Color(1, 0.96, 0.88), HORIZONTAL_ALIGNMENT_CENTER); ecrire(self, titre, Vector2(18, y + 48), "Niv. %d" % g.niveau, 26, Color(0.72, 0.86, 1.0))
	var br := Rect2(size.x - 74, y + 20, 62, 62); zone("pause", br.grow(8)); icone(self, 39, br.get_center(), 40, Color(1, 1, 1, 0.8)); icone(self, 40, Vector2(size.x - 96, y + 40), 25, GRIS); ecrire(self, gras, Vector2(size.x - 114, y + 49), str(g.victimes), 25, PALE, HORIZONTAL_ALIGNMENT_RIGHT)
	# Sorts et passifs
	var i := 0
	for id in g.sorts.pris:
		var s: Dictionary = g.sorts.pris[id]; var k: Color = Donnees.SORTS[id].couleur; var o := Vector2(40, y + 88 + i * 54); rond(self, Rect2(o - Vector2(22, 22), Vector2(44, 44)), Color(0.02, 0.025, 0.05, 0.6), 10.0, Color(k.r, k.g, k.b, 0.9 if s.fusion else 0.4), 2.0 if s.fusion else 1.0); icone(self, Donnees.SORTS[id].icone, o, 34, k.lerp(Color.WHITE, 0.25)); var n := 0
		for d in s.dir: icone(self, icone_dir(id, d), o + Vector2(38 + n * 46, -7), 21, k.lerp(Color.WHITE, 0.5)); losanges(self, o + Vector2(30 + n * 46, 14), s.dir[d], 3, k, 3.0); n += 1
		i += 1
	# Boss
	var b: Boss = g.boss
	if b.actif: var bw := minf(size.x - 180.0, 520.0); var by := y + 108.0; cx = (150.0 + size.x - 20.0) * 0.5; ecrire(self, titre, Vector2(cx, by), "Le Roi creux", 27, Color(1.0, 0.7, 0.5), HORIZONTAL_ALIGNMENT_CENTER); rond(self, Rect2(cx - bw * 0.5, by + 12, bw, 14), Color(0.03, 0.01, 0.015, 0.9), 7.0, Color(1.0, 0.35, 0.2, 0.7), 1.0); rond(self, Rect2(cx - bw * 0.5 + 2, by + 14, maxf((bw - 4) * maxf(b.part, 0.0), 8.0), 10), Color(1.0, 0.24, 0.12), 5.0); cx = size.x * 0.5
	if not annonces.is_empty():
		var a: Dictionary = annonces[0]; var v: float = clampf(a.a / 0.35, 0.0, 1.0) * clampf((2.8 - a.a) / 0.6, 0.0, 1.0); var ay := haut + size.y * 0.235; var k: Color = a.c; k.a = v
		if a.t != "": ecrire(self, titre, Vector2(cx, ay - 12.0 * (1.0 - v)), a.t, 50 if titre.get_string_size(a.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x < size.x - 40.0 else 38, k.lerp(Color(1, 1, 1, v), 0.35), HORIZONTAL_ALIGNMENT_CENTER); draw_line(Vector2(cx - 130 * v, ay + 18), Vector2(cx + 130 * v, ay + 18), Color(k.r, k.g, k.b, v * 0.6), 1.5, true)
		ecrire(self, gras, Vector2(cx, ay + 50), a.s, 28, Color(0.92, 0.92, 1.0, v), HORIZONTAL_ALIGNMENT_CENTER)
	# Joystick
	var js: Array = g.joystick()
	if js[0]: draw_circle(js[1], 74.0, Color(1, 1, 1, 0.035)); draw_arc(js[1], 74.0, 0.0, TAU, 48, Color(1.0, 0.85, 0.6, 0.28), 2.0, true); draw_circle(js[2], 27.0, Color(1.0, 0.75, 0.4, 0.28)); draw_arc(js[2], 27.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.6, 0.6), 2.0, true)
	elif g.temps < 5.0: var a := clampf(5.0 - g.temps, 0.0, 1.0) * clampf(g.temps - 0.6, 0.0, 1.0); ecrire(self, gras, Vector2(cx, size.y - bas - 210), "Pose ton pouce et glisse pour bouger", 30, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER); ecrire(self, texte, Vector2(cx, size.y - bas - 172), "Les sorts partent tout seuls", 26, Color(0.8, 0.82, 0.95, a), HORIZONTAL_ALIGNMENT_CENTER)

func _menu(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var y := haut + size.y * 0.235; ecrire(c, texte, Vector2(cx, y + 46), "Choisis ta voie, traverse la nuit", 30, Color(0.82, 0.86, 1.0, 0.95), HORIZONTAL_ALIGNMENT_CENTER); var pu := 0.5 + 0.5 * sin(g.horloge * 2.4); var by := size.y - bas - 330.0
	bouton(c, "jouer", Rect2(cx - 235, by, 470, 100), "Entrer dans la nuit", Color(1.0, 0.62 + 0.12 * pu, 0.26), 34, true)
	if g.record.temps > 0.0: ecrire(c, gras, Vector2(cx, by + 142), "Record  %s   ·   %d victimes   ·   niveau %d" % [duree(g.record.temps), g.record.victimes, g.record.niveau], 25, GRIS, HORIZONTAL_ALIGNMENT_CENTER)
	_options(c, by + 176.0)
func _options(c: CanvasItem, y: float) -> void:
	var cx := size.x * 0.5; var l := 208.0; var i := 0
	for o in [["son", "Son", g.son_ok], ["secousses", "Secousses", g.secousses_ok], ["chiffres", "Dégâts", g.montrer_chiffres]]:
		var r := Rect2(cx - l * 1.5 - 8 + i * (l + 8), y, l, 60); zone(o[0], r); var k := OR if o[2] else GRIS; rond(c, r, Color(0.03, 0.035, 0.06, 0.85), 12.0, Color(k.r, k.g, k.b, 0.6 if o[2] else 0.25), 1.0); ecrire(c, gras, Vector2(r.position.x, y + 39), o[1] + (" : oui" if o[2] else " : non"), 24, Color(k.r, k.g, k.b, 1.0 if o[2] else 0.7), HORIZONTAL_ALIGNMENT_CENTER, l, false); i += 1

func _cartes(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var a := clampf(_age / 0.25, 0.0, 1.0); var y: float = cartes[0].position.y - (1.0 - a) * 90.0
	ecrire(c, titre, Vector2(cx, y - 52), "Coffre de l'élite" if coffre else "Niveau %d" % g.niveau, 50, Color(1.0, 0.86, 0.6, a), HORIZONTAL_ALIGNMENT_CENTER); ecrire(c, texte, Vector2(cx, y - 12), "Choisis une voie", 27, Color(0.8, 0.84, 1.0, a), HORIZONTAL_ALIGNMENT_CENTER)
	for i in g.choix.size():
		var r: ColorRect = cartes[i]; zone("carte%d" % i, Rect2(r.position + Vector2(18, 18), r.size - Vector2(36, 36))); _une_carte(c, g.choix[i], r.position, r.size, clampf((_age - i * 0.07 - 0.08) / 0.2, 0.0, 1.0))
	var yb: float = cartes[2].position.y + cartes[2].size.y + 8.0
	if g.sorts.relances > 0: bouton(c, "relancer", Rect2(cx - 150, yb, 300, 68), "Relancer (%d)" % g.sorts.relances, Color(0.6, 0.7, 1.0), 26)
	_build(c, yb + 112.0)
func _build(c: CanvasItem, y: float) -> void:
	if y > size.y - bas - 30.0: return
	var n: int = g.sorts.pris.size() + g.sorts.passifs.size(); var x := size.x * 0.5 - (n - 1) * 34.0
	for id in g.sorts.pris: var k: Color = Donnees.SORTS[id].couleur; var o := Vector2(x, y); rond(c, Rect2(o - Vector2(27, 27), Vector2(54, 54)), Color(0.03, 0.035, 0.06, 0.8), 12.0, Color(k.r, k.g, k.b, 0.5), 1.0); icone(c, Donnees.SORTS[id].icone, o, 40, k.lerp(Color.WHITE, 0.2)); x += 68.0
	for id in g.sorts.passifs: var k: Color = Donnees.PASSIFS[id].couleur; var o := Vector2(x, y); icone(c, Donnees.PASSIFS[id].icone, o + Vector2(0, -5), 30, k); ecrire(c, gras, o + Vector2(0, 27), str(g.sorts.passifs[id]), 19, PALE, HORIZONTAL_ALIGNMENT_CENTER); x += 68.0
func _une_carte(c: CanvasItem, q: Dictionary, p: Vector2, s: Vector2, a: float) -> void:
	var k := couleur_carte(q); k.a = a; var ix := p + Vector2(112, s.y * 0.5); var tx := p.x + 202.0; var lt := s.x - 236.0; var nom := ""; var sur := ""; var desc := ""; var n := 0; var y := p.y + s.y * 0.5 - 50.0
	match q.type:
		"sort": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.nom; sur = "Nouveau sort · 4 voies"; desc = d.desc; n = d.icone
		"direction": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.dir[q.dir].nom; sur = d.nom; desc = d.dir[q.dir].rangs[q.rang - 1]; n = icone_dir(q.sort, q.dir)
		"fusion": var d: Dictionary = Donnees.SORTS[q.sort]; nom = d.fusions[q.cle]; sur = "Fusion · " + d.nom; var u: PackedStringArray = q.cle.split("+"); desc = "%s et %s s'unissent : dégâts +70 %%, les deux voies passent au rang ultime" % [d.dir[u[0]].nom, d.dir[u[1]].nom]; n = d.icone
		"passif": var d: Dictionary = Donnees.PASSIFS[q.id]; nom = d.nom; sur = "Talent"; desc = d.desc; n = d.icone
		_: nom = "Souffle"; sur = "Repos"; desc = "Rend 30 points de vie"; n = 38
	c.draw_circle(ix, 62.0, Color(k.r * 0.16, k.g * 0.16, k.b * 0.16, 0.75 * a)); c.draw_arc(ix, 62.0, 0, TAU, 64, Color(k.r, k.g, k.b, 0.55 * a), 1.5, true); c.draw_arc(ix, 68.0, g.horloge * 0.6, g.horloge * 0.6 + 4.2, 48, Color(k.r, k.g, k.b, 0.8 * a), 2.5, true)
	if q.type == "fusion": var u: PackedStringArray = q.cle.split("+"); icone(c, icone_dir(q.sort, u[0]), ix + Vector2(-22, -8), 56, k.lerp(Color(1, 1, 1, a), 0.4)); icone(c, icone_dir(q.sort, u[1]), ix + Vector2(22, 14), 56, k.lerp(Color(1, 1, 1, a), 0.15))
	else: icone(c, n, ix, 98, k.lerp(Color(1, 1, 1, a), 0.25))
	ecrire(c, gras, Vector2(tx, y), sur, 23, Color(k.r, k.g, k.b, a).lerp(Color(1, 1, 1, a), 0.25)); ecrire(c, titre, Vector2(tx, y + 40), nom, 36 if titre.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x < lt else 28, Color(1, 0.97, 0.9, a)); c.draw_multiline_string(texte, Vector2(tx, y + 74), desc, HORIZONTAL_ALIGNMENT_LEFT, lt, 26, 3, Color(0.86, 0.88, 0.96, a))
	if q.type == "direction":
		losanges(c, Vector2(p.x + s.x - 98, y - 8), q.rang, 3, k, 8.0, true); var s2: Dictionary = g.sorts.pris[q.sort]; var autre := ""
		for d in s2.dir: if d != q.dir: autre = d
		if autre != "": var fu: String = Donnees.SORTS[q.sort].fusions[Donnees.cle_fusion(q.dir, autre)]; ecrire(c, gras, Vector2(tx, p.y + s.y - 38), "Avec %s : %s" % [Donnees.SORTS[q.sort].dir[autre].nom, fu], 21, Color(1.0, 0.82, 0.5, 0.95 * a))
	elif q.type == "passif": losanges(c, Vector2(p.x + s.x - 60 - (Donnees.PASSIFS[q.id].max - 1) * 19, y - 8), q.rang, Donnees.PASSIFS[q.id].max, k, 7.0, true)

func _pause(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var y := haut + 120.0; ecrire(c, titre, Vector2(cx, y), "Pause", 58, Color(1.0, 0.86, 0.6), HORIZONTAL_ALIGNMENT_CENTER); y += 40.0; var l := largeur() - 60.0
	for id in g.sorts.pris:
		var s: Dictionary = g.sorts.pris[id]; var d: Dictionary = Donnees.SORTS[id]; var k: Color = d.couleur; var r := Rect2(cx - l * 0.5, y, l, 112); rond(c, r, Color(0.03, 0.035, 0.06, 0.85), 14.0, Color(k.r, k.g, k.b, 0.5), 1.0); icone(c, d.icone, r.position + Vector2(56, 56), 62, k.lerp(Color.WHITE, 0.2)); var nom: String = d.nom
		if s.fusion: var ds: Array = s.dir.keys(); nom = d.fusions[Donnees.cle_fusion(ds[0], ds[1])]
		ecrire(c, titre, r.position + Vector2(112, 42), nom, 28, Color(1, 0.97, 0.9)); ecrire(c, gras, Vector2(r.end.x - 18, r.position.y + 40), court(g.stats.get(id, 0.0)), 23, GRIS, HORIZONTAL_ALIGNMENT_RIGHT); var x := 128.0
		if s.dir.is_empty(): ecrire(c, texte, r.position + Vector2(112, 82), "Aucune voie choisie", 23, GRIS)
		for v in s.dir: icone(c, icone_dir(id, v), r.position + Vector2(x, 78), 30, k.lerp(Color.WHITE, 0.4)); ecrire(c, gras, r.position + Vector2(x + 24, 86), d.dir[v].nom, 23, PALE); losanges(c, r.position + Vector2(x + 34 + gras.get_string_size(d.dir[v].nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x, 79), s.dir[v], 3, k, 5.0); x += 240.0
		y += 122.0
	y += 34.0; var np: int = g.sorts.passifs.size(); var xp := cx - (np - 1) * 60.0
	for id in g.sorts.passifs: var k: Color = Donnees.PASSIFS[id].couleur; icone(c, Donnees.PASSIFS[id].icone, Vector2(xp, y), 44, k); losanges(c, Vector2(xp - (Donnees.PASSIFS[id].max - 1) * 6.0, y + 38), g.sorts.passifs[id], Donnees.PASSIFS[id].max, k, 4.5); xp += 120.0
	var by := size.y - bas - 330.0; _options(c, by - 84.0); bouton(c, "reprendre", Rect2(cx - 190, by, 380, 90), "Reprendre", Color(1.0, 0.68, 0.3), 36, true); bouton(c, "abandon", Rect2(cx - 150, by + 116, 300, 68), "Quitter la partie", Color(0.6, 0.65, 0.8), 25)

func _mort(c: CanvasItem) -> void:
	var cx := size.x * 0.5; var a := clampf((_age - 0.5) / 0.6, 0.0, 1.0); var y := haut + size.y * 0.13; ecrire(c, titre, Vector2(cx, y), "La nuit t'a pris", 54, Color(1.0, 0.55, 0.42, a), HORIZONTAL_ALIGNMENT_CENTER); y += 66.0
	ecrire(c, titre, Vector2(cx, y + 20), duree(g.temps), 74, Color(1, 0.96, 0.88, a), HORIZONTAL_ALIGNMENT_CENTER); if g.temps >= g.record.temps and g.temps > 5.0: ecrire(c, gras, Vector2(cx, y + 60), "Nouveau record", 28, Color(1.0, 0.8, 0.35, a), HORIZONTAL_ALIGNMENT_CENTER)
	y += 120.0; ecrire(c, gras, Vector2(cx, y), "Niveau %d   ·   %d victimes   ·   %d roi%s" % [g.niveau, g.victimes, g.rois, "s" if g.rois > 1 else ""], 28, Color(0.85, 0.87, 0.98, a), HORIZONTAL_ALIGNMENT_CENTER); y += 44.0; var tot := 1.0; var l := largeur() - 120.0
	for id in g.stats: tot = maxf(tot, g.stats[id])
	for id in g.sorts.pris:
		var k: Color = Donnees.SORTS[id].couleur; var v: float = g.stats.get(id, 0.0); var x := cx - l * 0.5; icone(c, Donnees.SORTS[id].icone, Vector2(x + 20, y + 26), 40, Color(k.r, k.g, k.b, a)); ecrire(c, gras, Vector2(x + 54, y + 20), Donnees.SORTS[id].nom, 23, Color(0.92, 0.92, 1.0, a)); ecrire(c, gras, Vector2(x + l, y + 20), court(v), 23, Color(0.92, 0.92, 1.0, a), HORIZONTAL_ALIGNMENT_RIGHT)
		rond(c, Rect2(x + 54, y + 30, l - 54, 10), Color(0.05, 0.05, 0.08, 0.9 * a), 5.0); rond(c, Rect2(x + 54, y + 30, maxf((l - 54) * v / tot * clampf((_age - 0.8) / 0.8, 0.0, 1.0), 6.0), 10), Color(k.r, k.g, k.b, a), 5.0); y += 66.0
	if a < 1.0: return
	var by := size.y - bas - 350.0
	if not g.releve: bouton(c, "relever", Rect2(cx - 210, by - 116, 420, 92), "Se relever (1 fois)", Color(1.0, 0.72, 0.32), 32, true)
	bouton(c, "rejouer", Rect2(cx - 190, by, 380, 88), "Rejouer", Color(0.55, 0.72, 1.0), 34, g.releve); bouton(c, "menu", Rect2(cx - 120, by + 112, 240, 64), "Menu", Color(0.6, 0.65, 0.8), 25)
