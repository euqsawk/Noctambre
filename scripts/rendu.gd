class_name Rendu
extends Node
# Chaine d'images : lumiere -> monde -> halos (4 tailles) -> image finale.
# Les vues sont imbriquees car Godot dessine toujours les vues enfants avant leur parent.
const MAX_CORPS := 420
const TAILLE_HEROS := 146.0
const TAILLE_ROI := 460.0
var g
var camera := Vector2.ZERO; var demi := Vector2(360, 780); var zoom := 1.0; var qualite := 1.0; var hdr := true; var vue := Vector2(720, 1560)
var v_fin: SubViewport; var r_ecran: TextureRect; var v_lum: SubViewport; var v_monde: SubViewport; var v_halo: Array[SubViewport] = []
var m_final: ShaderMaterial; var m_ciel: ShaderMaterial; var m_ombre: ShaderMaterial; var m_sol: ShaderMaterial; var m_corps: ShaderMaterial; var m_magie: ShaderMaterial; var m_joueur: ShaderMaterial; var m_roi: ShaderMaterial; var m_brume: ShaderMaterial; var m_halo: Array[ShaderMaterial] = []
var n_sol: MeshInstance2D; var n_brume: MeshInstance2D; var n_joueur: MeshInstance2D; var n_roi: MeshInstance2D; var ambiance: ColorRect; var r_final: ColorRect; var r_halo: Array[ColorRect] = []
var mm_ombre: MultiMesh; var mm_sol: MultiMesh; var mm_a: MultiMesh; var mm_b: MultiMesh; var mm_c: MultiMesh; var n_b: Node; var n_c: Node; var _devant := false; var b_c := PackedFloat32Array(); var mm_air: MultiMesh; var mm_lum: MultiMesh
var b_ombre := PackedFloat32Array(); var b_a := PackedFloat32Array(); var b_b := PackedFloat32Array()
var cadavres: Array = []; var lueurs := PackedColorArray(); var leger := false; var eteint := false
var _cles := PackedInt64Array(); var _taille := Vector2i.ZERO; var _ips := 60.0; var _attente := 1.5; var _juge := false; var _ips_avant := 0.0; var _q_avant := 1.0; var _l_avant := false; var aberration := 1.0
var flou := 0.0; var fondu := 1.0; var danger := 0.0

func _sm(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); return m
func _quad() -> QuadMesh: var q := QuadMesh.new(); q.size = Vector2(1, -1); return q
func _mm(n: int, perso := true) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_2D; m.use_colors = true; m.use_custom_data = perso; m.mesh = _quad(); m.instance_count = n; m.visible_instance_count = 0; return m
# Godot calcule la zone occupee par un groupe une seule fois, puis cesse de le dessiner des qu'il la croit hors ecran.
# Comme nos groupes suivent le heros partout, on declare une zone immense : ils sont toujours dessines.
func _noeud_mm(p: Node, m: MultiMesh, mat: ShaderMaterial) -> MultiMeshInstance2D:
	var i := MultiMeshInstance2D.new(); m.custom_aabb = AABB(Vector3(-1e7, -1e7, -1), Vector3(2e7, 2e7, 2)); i.multimesh = m; i.material = mat; p.add_child(i)
	RenderingServer.canvas_item_set_custom_rect(i.get_canvas_item(), true, Rect2(-1e7, -1e7, 2e7, 2e7)); return i
func _noeud(p: Node, mat: ShaderMaterial) -> MeshInstance2D: var i := MeshInstance2D.new(); i.mesh = _quad(); i.material = mat; p.add_child(i); return i
func _vue(p: Node) -> SubViewport:
	var v := SubViewport.new(); v.disable_3d = true; v.gui_disable_input = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.use_hdr_2d = hdr; v.size = Vector2i(64, 64); p.add_child(v); return v

func preparer(jeu) -> void:
	g = jeu
	if OS.has_feature("web"):
		var r = JavaScriptBridge.eval("(function(){try{var c=document.createElement('canvas').getContext('webgl2');return c&&c.getExtension('EXT_color_buffer_float')?1:0}catch(e){return 0}})()", true)
		hdr = int(r) == 1
	v_fin = _vue(self); v_fin.use_hdr_2d = false; var haut: Node = v_fin; var noms: Array[SubViewport] = []
	for i in 4: var v := _vue(haut); noms.push_front(v); haut = v
	v_halo = noms; v_monde = _vue(v_halo[0]); v_lum = _vue(v_monde)
	# Lumiere
	ambiance = ColorRect.new(); m_ciel = _sm("ambiance"); m_ciel.set_shader_parameter("t_bruit", load("res://textures/bruit.png")); ambiance.material = m_ciel; v_lum.add_child(ambiance); mm_lum = _mm(Effets.MAX_LUM); _noeud_mm(v_lum, mm_lum, _sm("lumiere"))
	# Monde
	var tl := v_lum.get_texture(); var bruit: Texture2D = load("res://textures/bruit.png")
	m_sol = _sm("sol"); m_sol.set_shader_parameter("t_herbe", load("res://textures/sol_herbe.png")); m_sol.set_shader_parameter("t_terre", load("res://textures/sol_terre.png")); n_sol = _noeud(v_monde, m_sol)
	m_corps = _sm("corps"); m_magie = _sm("magie"); m_joueur = _sm("acteur"); m_roi = _sm("acteur"); m_brume = _sm("brume"); m_ombre = _sm("ombre"); m_roi.set_shader_parameter("teinte", Vector3(1.0, 0.85, 0.6))
	for t in [[m_joueur, "heros"], [m_roi, "roi"]]: t[0].set_shader_parameter("t_couleur", load("res://textures/%s_couleur.png" % t[1])); t[0].set_shader_parameter("t_relief", load("res://textures/%s_relief.png" % t[1]))
	for t in [["m", "monstres"], ["d", "decor"], ["h", "heros"], ["r", "roi"]]: m_ombre.set_shader_parameter(t[0] + "_couleur", load("res://textures/%s_couleur.png" % t[1]))
	for t in [["m_couleur", "monstres_couleur"], ["m_relief", "monstres_relief"], ["d_couleur", "decor_couleur"], ["d_relief", "decor_relief"]]: m_corps.set_shader_parameter(t[0], load("res://textures/%s.png" % t[1]))
	mm_ombre = _mm(MAX_CORPS); _noeud_mm(v_monde, mm_ombre, m_ombre); mm_sol = _mm(Effets.MAX_SOL); _noeud_mm(v_monde, mm_sol, m_magie)
	mm_a = _mm(MAX_CORPS); _noeud_mm(v_monde, mm_a, m_corps); n_roi = _noeud(v_monde, m_roi); n_joueur = _noeud(v_monde, m_joueur); mm_b = _mm(MAX_CORPS); n_b = _noeud_mm(v_monde, mm_b, m_corps); mm_c = _mm(MAX_CORPS); n_c = _noeud_mm(v_monde, mm_c, m_corps); mm_air = _mm(Effets.MAX_AIR); _noeud_mm(v_monde, mm_air, m_magie)
	m_brume.set_shader_parameter("t_bruit", bruit); n_brume = _noeud(v_monde, m_brume)
	for m in [m_sol, m_corps, m_joueur, m_roi]: m.set_shader_parameter("t_lumiere", tl)
	for a in [b_ombre, b_a, b_b, b_c]: a.resize(MAX_CORPS * 16)
	# Halos puis image finale
	var src: Texture2D = v_monde.get_texture()
	for i in 4:
		var m := _sm("bloom"); m.set_shader_parameter("src", src); m.set_shader_parameter("tri", i == 0); var r := ColorRect.new(); r.material = m; v_halo[i].add_child(r); m_halo.append(m); r_halo.append(r); src = v_halo[i].get_texture()
	m_final = _sm("final"); m_final.set_shader_parameter("t_monde", v_monde.get_texture())
	for i in 4: m_final.set_shader_parameter("b%d" % (i + 1), v_halo[i].get_texture())
	r_final = ColorRect.new(); r_final.material = m_final; r_final.mouse_filter = Control.MOUSE_FILTER_IGNORE; v_fin.add_child(r_final); r_ecran = TextureRect.new(); r_ecran.texture = v_fin.get_texture(); r_ecran.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r_ecran.stretch_mode = TextureRect.STRETCH_SCALE; r_ecran.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; r_ecran.mouse_filter = Control.MOUSE_FILTER_IGNORE; var c := CanvasLayer.new(); c.layer = 0; add_child(c); c.add_child(r_ecran)
	for d in Donnees.MONSTRES: lueurs.append(d.lueur)

# Quand un ecran cache tout le decor, on arrete de le dessiner : la batterie dit merci.
func eteindre(oui: bool) -> void:
	r_ecran.visible = not oui; eteint = oui
	for v in ([v_fin, v_monde, v_lum] as Array) + v_halo: v.render_target_update_mode = SubViewport.UPDATE_DISABLED if oui else SubViewport.UPDATE_ALWAYS
func ajuster() -> void:
	vue = get_viewport().get_visible_rect().size; zoom = maxf(vue.x / 1300.0, 1.0); demi = vue * 0.5 / zoom; r_ecran.size = vue
	var t := Vector2i((vue / zoom * qualite).round()).max(Vector2i(64, 64))
	if t == _taille: return
	_taille = t; v_monde.size = t; v_fin.size = t; r_final.size = t; v_lum.size = Vector2i(maxi(t.x / 4, 16), maxi(t.y / 4, 16)); var s := t
	m_final.set_shader_parameter("ratio", vue.y / vue.x)
	for i in 4:
		m_halo[i].set_shader_parameter("px", Vector2.ONE / Vector2(s)); s = Vector2i(maxi(s.x / 2, 8), maxi(s.y / 2, 8)); v_halo[i].size = s; r_halo[i].size = s
		if i > 0: m_final.set_shader_parameter("p%d" % (i + 1), Vector2.ONE / Vector2(s))
	for m in [m_corps, m_joueur, m_roi]: m.set_shader_parameter("pas_lumiere", Vector2(1.6, 1.6) / Vector2(v_lum.size))

# Baisse ou remonte la finesse selon la fluidite mesuree sur le telephone.
func adapter(dt: float) -> void:
	_ips = lerpf(_ips, 1.0 / maxf(dt, 0.001), 0.06); _attente -= dt
	if _attente > 0.0: return
	if _juge: # Baisser n'a rien change (mode economie d'energie, ecran a 30 Hz) : on rend l'image nette.
		_juge = false
		if _ips < _ips_avant * 1.08: qualite = _q_avant; leger = _l_avant; n_brume.visible = not leger; _attente = 30.0; return
	if _ips < 48.0 and (qualite > 0.55 or not leger):
		_ips_avant = _ips; _q_avant = qualite; _l_avant = leger; _juge = true; _attente = 1.6
		if qualite > 0.75: qualite = maxf(qualite - 0.25, 0.7)
		elif not leger: leger = true; n_brume.visible = false
		else: qualite = 0.55
	elif _ips > 57.0 and not leger and qualite < 1.3 and qualite * vue.x < get_window().size.x * 0.95: qualite = minf(qualite + 0.1, 1.3); _attente = 8.0

# Ombre portee : la silhouette, couchee vers le bas a droite puisque le soleil vient d'en haut a gauche.
func _ombre(o: int, x: float, y: float, sx: float, s: float, image: float, type: float, pied: float, force: float) -> void:
	var b := b_ombre; var ux := -0.5 * s; var uy := -0.34 * s; b[o] = sx; b[o + 1] = ux; b[o + 3] = x - ux * pied; b[o + 4] = 0.0; b[o + 5] = uy; b[o + 7] = y - uy * pied; b[o + 8] = 1.0; b[o + 9] = 1.0; b[o + 10] = 1.0; b[o + 11] = force; b[o + 12] = image; b[o + 13] = 0.0; b[o + 14] = 0.0; b[o + 15] = type

# L'heure avance pendant la partie : soir dore, crepuscule rose, nuit bleue, puis lune rousse avec le roi.
const CIELS := [[0.0, Color(0.84, 0.8, 1.05), Color(1.34, 1.16, 0.86), Color(1.0, 0.8, 0.42), 0.3, 0.35], [300.0, Color(0.92, 0.8, 1.04), Color(1.42, 1.1, 0.96), Color(1.0, 0.55, 0.42), 0.3, 0.6], [600.0, Color(0.64, 0.74, 1.15), Color(0.95, 1.15, 1.35), Color(0.45, 0.7, 1.0), 0.26, 1.0], [900.0, Color(0.84, 0.64, 0.9), Color(1.38, 0.94, 0.7), Color(1.0, 0.45, 0.2), 0.32, 0.8], [1200.0, Color(0.84, 0.8, 1.05), Color(1.34, 1.16, 0.86), Color(1.0, 0.8, 0.42), 0.3, 0.35]]
func _ciel(_dt: float) -> void:
	var t := fmod(g.temps, 1200.0); var i := 0
	while i < CIELS.size() - 2 and t > CIELS[i + 1][0]: i += 1
	var a: Array = CIELS[i]; var b: Array = CIELS[i + 1]; var f := smoothstep(0.0, 1.0, (t - a[0]) / (b[0] - a[0])); var om: Color = a[1].lerp(b[1], f); var so: Color = a[2].lerp(b[2], f); var ra: Color = a[3].lerp(b[3], f)
	m_ciel.set_shader_parameter("ombre", Vector3(om.r, om.g, om.b)); m_ciel.set_shader_parameter("soleil", Vector3(so.r, so.g, so.b)); m_brume.set_shader_parameter("rayon", Vector3(ra.r, ra.g, ra.b)); m_brume.set_shader_parameter("force", lerpf(a[4], b[4], f)); var l := lerpf(a[5], b[5], f); m_brume.set_shader_parameter("luciole", Vector3(1.0, 0.86, 0.38) * l)

func ajouter_cadavre(i: int) -> void:
	var m: Monstres = g.monstres
	if cadavres.size() < 60: cadavres.append([m.px[i], m.py[i], m.taille[i], m.genre[i] * 8 + int(m.phase[i]) % 8, m.sens[i], 0.0, m.kx[i], m.ky[i]])

func dessiner(dt: float) -> void:
	if eteint: return
	var j: Joueur = g.joueur; var m: Monstres = g.monstres; var e: Effets = g.effets; var h: float = g.horloge
	var tr := Vector2(sin(h * 61.0) + sin(h * 37.0), cos(h * 53.0) + sin(h * 43.0)) * 9.0 * e.secousse * e.secousse * (1.0 if g.secousses_ok else 0.0)
	var c := camera + tr; var ech := Vector2(_taille) / (demi * 2.0); var t := Transform2D(0.0, ech, 0.0, (demi - c) * ech); v_monde.canvas_transform = t; var el := Vector2(v_lum.size) / (demi * 2.0); v_lum.canvas_transform = Transform2D(0.0, el, 0.0, (demi - c) * el)
	ambiance.position = c - demi - Vector2(20, 20); ambiance.size = demi * 2.0 + Vector2(40, 40); n_sol.position = c; n_sol.scale = demi * 2.0 + Vector2(8, 8); n_brume.position = c; n_brume.scale = n_sol.scale
	_ciel(dt)
	# Joueur et sa lanterne
	var vif := 0.0 if g.etat == g.MORT else 1.0; e.lumiere(j.pos.x + 46.0 * j.sens, j.pos.y - 50.0, 330.0 * (1.0 + 0.04 * sin(h * 9.0)), Color(1.0, 0.68, 0.32), (0.85 + 0.5 * j.geste) * vif); var img := int(j.marche / TAU * 8.0) % 8 if j.allure > 0.12 else 0; var lig := 1 if j.geste > 0.35 else 0; var resp := 1.0 + 0.018 * sin(h * 3.2) * (1.0 - j.allure); var th := TAILLE_HEROS
	n_joueur.scale = Vector2(th * j.sens * (2.0 - resp + 0.06 * j.geste), th * (resp - 0.05 * j.geste)); n_joueur.position = j.pos + Vector2(0, 4.0 - n_joueur.scale.y * 0.375); n_joueur.visible = g.etat != g.MORT and (j.invul <= 0.0 or j.eclat > 0.0 or fmod(h, 0.16) < 0.1)
	if g.hud != null: g.hud.habiller(m_joueur)
	for a in [["image", float(img)], ["ligne", float(lig)], ["eclat", j.eclat * 0.7], ["sens", j.sens]]: m_joueur.set_shader_parameter(a[0], a[1])
	# Corps tries de haut en bas
	var decor: Array = g.decor.actifs(); var nb := 0; _cles.resize(m.n + decor.size() + cadavres.size()); var y0 := c.y - 4000.0; var dx := demi.x + 90.0; var dy := demi.y + 130.0
	for i in m.n: if absf(m.px[i] - c.x) < dx and absf(m.py[i] - c.y) < dy and m.genre[i] != Donnees.ROI: _cles[nb] = (int((m.py[i] - y0) * 16.0) << 16) | i; nb += 1
	for i in decor.size():
		var d: Dictionary = decor[i]
		if absf(d.x - c.x) < demi.x + d.t * 0.6 and d.y - c.y < demi.y + d.t and d.y - c.y > -demi.y - 40.0: _cles[nb] = (int((d.y - y0) * 16.0) << 16) | (i + 1024); nb += 1
		if d.l > 0.0 and absf(d.x - c.x) < demi.x + d.l and absf(d.y - c.y) < demi.y + d.l: var v: float = 1.0 + (0.14 * sin(h * 13.0 + d.x) * sin(h * 7.0 + d.y) if d.k == 6 or d.k == 15 else 0.12 * sin(h * 1.7 + d.x)); e.lumiere(d.x, d.y - d.t * 0.4, d.l, d.c, 0.85 * v); if d.k == 6 and randf() < 0.1: e.etincelle(d.x + randf_range(-14, 14), d.y - 62.0, randf_range(-12, 12), -70.0, Color(1.0, 0.45, 0.1), 7.0, 1.1)
	for i in range(cadavres.size() - 1, -1, -1):
		var q: Array = cadavres[i]; q[5] += dt / 0.5; q[0] += q[6] * dt * 0.5; q[1] += q[7] * dt * 0.5
		if q[5] >= 1.0: cadavres.remove_at(i)
	for i in cadavres.size(): _cles[nb] = (int((cadavres[i][1] - y0) * 16.0) << 16) | (i + 2048); nb += 1
	_cles.resize(nb); _cles.sort(); var na := 0; var nbb := 0; var no := 0; var nc := 0; var jy := j.pos.y; var bo: Boss = g.boss; var y1 := minf(jy, bo.pos.y) if bo.actif else jy; var y2 := maxf(jy, bo.pos.y) if bo.actif else 1e12
	# Boucle chaude : tout est ecrit sur place, sans appel de fonction, car elle tourne pour chaque corps a chaque image.
	var mx := m.px; var my := m.py; var mt := m.taille; var ms := m.sens; var mg := m.genre; var mp := m.phase; var me := m.eclat; var ml := m.elite; var mgel := m.gel; var mf := m.froid; var bom := b_ombre
	for k in nb:
		var id := int(_cles[k] & 0xFFFF); var x: float; var y: float; var s: float; var sens: float; var col: Color; var p0: float; var p1 := 0.0; var p2 := 0.0; var p3 := 0.0; var om := 1.0; var sx: float; var sy: float; var pied := 0.385
		if id < 1024:
			x = mx[id]; y = my[id]; s = mt[id]; sens = ms[id]; p0 = mg[id] * 8 + int(mp[id]) % 8; p1 = me[id]; col = lueurs[mg[id]]; col.a = (0.5 if sens > 0.0 else 0.0); sx = s * (1.0 + 0.2 * p1); sy = s * (1.0 - 0.16 * p1)
			if mgel[id] > 0.0: col.a += 0.47
			elif mf[id] > 0.0: col.a += clampf(mf[id] * 0.9, 0.0, 0.6) * 0.49
			if ml[id] == 1: e.lumiere(x, y - s * 0.3, 190.0, Color(1.0, 0.75, 0.25), 0.9); e.poser(Effets.RUNE, x, y, h, s * 1.15, s * 0.72, Color(1.0, 0.72, 0.2), 0.0, 0.0, 0.0, true)
		elif id < 2048:
			var d: Dictionary = decor[id - 1024]; x = d.x; y = d.y; s = d.t; sens = d.s; p0 = d.k; p3 = 1.0; col = d.c; col.a = 0.5 if sens > 0.0 else 0.0; pied = 0.45; sx = s; sy = s
			if s > 190.0: var cache: bool = (y > jy and y - jy < s * 0.85 and absf(x - j.pos.x) < s * 0.36) or not m.dans_cercle(x, y - s * 0.52, s * 0.2).is_empty(); d.f = move_toward(d.f, 0.58 if cache else 0.0, dt * 3.0); p1 = d.f; om = 1.0 - p1 * 0.7
		else:
			var q: Array = cadavres[id - 2048]; x = q[0]; y = q[1]; s = q[2]; sens = q[4]; p0 = q[3]; p2 = maxf(q[5] * 1.05, 0.01); col = lueurs[int(q[3]) / 8]; col.a = 0.5 if sens > 0.0 else 0.0; om = 0.0; sx = s; sy = s
		var b: PackedFloat32Array; var o: int
		if y <= y1: b = b_a; o = na * 16; na += 1
		elif y > y2: b = b_c; o = nc * 16; nc += 1
		else: b = b_b; o = nbb * 16; nbb += 1
		if o >= MAX_CORPS * 16: continue
		b[o] = sx * sens; b[o + 3] = x; b[o + 5] = sy; b[o + 7] = y - sy * pied; b[o + 8] = col.r; b[o + 9] = col.g; b[o + 10] = col.b; b[o + 11] = col.a; b[o + 12] = p0; b[o + 13] = p1; b[o + 14] = p2; b[o + 15] = p3
		if om > 0.0 and no < MAX_CORPS - 3 and not (leger and p3 < 0.5):
			o = no * 16; no += 1; bom[o] = s * sens; bom[o + 1] = -0.5 * s; bom[o + 3] = x + 0.5 * s * pied; bom[o + 5] = -0.34 * s; bom[o + 7] = y + 0.34 * s * pied; bom[o + 8] = 1.0; bom[o + 9] = 1.0; bom[o + 10] = 1.0; bom[o + 11] = om; bom[o + 12] = p0; bom[o + 15] = p3
	na = mini(na, MAX_CORPS); nbb = mini(nbb, MAX_CORPS); nc = mini(nc, MAX_CORPS)
	if g.etat != g.MORT: _ombre(no * 16, j.pos.x, j.pos.y + 2.0, th * j.sens, th, img + lig * 8, 3.0, 0.375, 1.0); no += 1
	var b: Boss = g.boss; n_roi.visible = b.actif; var dev := not b.actif or b.pos.y > jy
	if dev != _devant:
		_devant = dev
		for n in ([n_joueur, n_b, n_roi] if dev else [n_roi, n_b, n_joueur]): v_monde.move_child(n, n_c.get_index() - 1)
	if b.actif:
		var s := TAILLE_ROI; var saut := absf(sin(h * 3.6)) * 10.0 * clampf(b.allure, 0.0, 1.0); n_roi.position = b.pos + Vector2(0, -s * 0.38 - saut); n_roi.scale = Vector2(s, s); 
		var ir := int(h * 9.0) % 8; var lr := 1 if b.charge > 0.4 else 0; _ombre(no * 16, b.pos.x, b.pos.y, s, s, ir + lr * 8, 4.0, 0.38, 1.0 - clampf(b.fin, 0.0, 1.0)); no += 1
		for a in [["image", float(ir)], ["ligne", float(lr)], ["eclat", b.eclat], ["rage", b.rage], ["mort", clampf((b.fin - 0.8) / 1.6, 0.0, 1.0)]]: m_roi.set_shader_parameter(a[0], a[1])
	e.dessiner()
	mm_a.buffer = b_a; mm_a.visible_instance_count = na; mm_b.buffer = b_b; mm_b.visible_instance_count = nbb; mm_c.buffer = b_c; mm_c.visible_instance_count = nc; mm_ombre.buffer = b_ombre; mm_ombre.visible_instance_count = no
	mm_sol.buffer = e.sol; mm_sol.visible_instance_count = e.n_sol; mm_air.buffer = e.air; mm_air.visible_instance_count = e.n_air; mm_lum.buffer = e.lum; mm_lum.visible_instance_count = e.n_lum
	for q in [m_sol, m_magie, m_brume, m_final, m_ciel, m_corps]: q.set_shader_parameter("temps", fmod(h, 600.0))
	for i in 4:
		var o := Vector4.ZERO
		if i < e.ondes.size(): var w: Array = e.ondes[i]; var p := (Vector2(w[0], w[1]) - c + demi) / (demi * 2.0); o = Vector4(p.x, p.y, w[4] * w[2] / (demi.x * 2.0), w[3] * 0.05 * (1.0 - w[4]))
		m_final.set_shader_parameter("o%d" % i, o)
	m_final.set_shader_parameter("flou", flou); m_final.set_shader_parameter("fondu", fondu); m_final.set_shader_parameter("danger", danger); m_final.set_shader_parameter("aberration", 1.0 + e.secousse * 2.5)
func vers_ecran(x: float, y: float) -> Vector2: return (Vector2(x, y) - camera + demi) * zoom
