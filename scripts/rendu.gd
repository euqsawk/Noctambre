class_name Rendu
extends Node
# Chaine d'images : lumiere -> monde -> halos (4 tailles) -> image finale.
# Les vues sont imbriquees car Godot dessine toujours les vues enfants avant leur parent.
const MAX_CORPS := 420
var g
var camera := Vector2.ZERO; var demi := Vector2(360, 780); var zoom := 1.0; var qualite := 1.0; var hdr := true; var vue := Vector2(720, 1560)
var v_lum: SubViewport; var v_monde: SubViewport; var v_halo: Array[SubViewport] = []
var m_final: ShaderMaterial; var m_sol: ShaderMaterial; var m_corps: ShaderMaterial; var m_magie: ShaderMaterial; var m_joueur: ShaderMaterial; var m_roi: ShaderMaterial; var m_brume: ShaderMaterial; var m_halo: Array[ShaderMaterial] = []
var n_sol: MeshInstance2D; var n_brume: MeshInstance2D; var n_joueur: MeshInstance2D; var n_roi: MeshInstance2D; var ambiance: ColorRect; var r_final: ColorRect; var r_halo: Array[ColorRect] = []
var mm_ombre: MultiMesh; var mm_sol: MultiMesh; var mm_a: MultiMesh; var mm_b: MultiMesh; var mm_air: MultiMesh; var mm_lum: MultiMesh
var b_ombre := PackedFloat32Array(); var b_a := PackedFloat32Array(); var b_b := PackedFloat32Array()
var cadavres: Array = []
var _cles := PackedInt64Array(); var _taille := Vector2i.ZERO; var _ips := 60.0; var _attente := 3.0; var aberration := 1.0
var flou := 0.0; var fondu := 1.0; var danger := 0.0

func _sm(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); return m
func _quad() -> QuadMesh: var q := QuadMesh.new(); q.size = Vector2(1, -1); return q
func _mm(n: int, perso := true) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_2D; m.use_colors = true; m.use_custom_data = perso; m.mesh = _quad(); m.instance_count = n; m.visible_instance_count = 0; return m
func _noeud_mm(p: Node, m: MultiMesh, mat: ShaderMaterial) -> MultiMeshInstance2D: var i := MultiMeshInstance2D.new(); i.multimesh = m; i.material = mat; p.add_child(i); return i
func _noeud(p: Node, mat: ShaderMaterial) -> MeshInstance2D: var i := MeshInstance2D.new(); i.mesh = _quad(); i.material = mat; p.add_child(i); return i
func _vue(p: Node) -> SubViewport:
	var v := SubViewport.new(); v.disable_3d = true; v.gui_disable_input = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.use_hdr_2d = hdr; v.size = Vector2i(64, 64); p.add_child(v); return v

func preparer(jeu) -> void:
	g = jeu
	if OS.has_feature("web"):
		var r = JavaScriptBridge.eval("(function(){try{var c=document.createElement('canvas').getContext('webgl2');return c&&c.getExtension('EXT_color_buffer_float')?1:0}catch(e){return 0}})()", true)
		hdr = int(r) == 1
	var haut: Node = self; var noms: Array[SubViewport] = []
	for i in 4: var v := _vue(haut); noms.push_front(v); haut = v
	v_halo = noms; v_monde = _vue(v_halo[0]); v_lum = _vue(v_monde)
	# Lumiere
	ambiance = ColorRect.new(); ambiance.color = Color(0.052, 0.068, 0.125); v_lum.add_child(ambiance); mm_lum = _mm(Effets.MAX_LUM); _noeud_mm(v_lum, mm_lum, _sm("lumiere"))
	# Monde
	var tl := v_lum.get_texture(); var bruit: Texture2D = load("res://textures/bruit.png")
	m_sol = _sm("sol"); m_sol.set_shader_parameter("t_couleur", load("res://textures/sol_couleur.png")); m_sol.set_shader_parameter("t_relief", load("res://textures/sol_relief.png")); n_sol = _noeud(v_monde, m_sol)
	m_corps = _sm("corps"); m_magie = _sm("magie"); m_joueur = _sm("joueur"); m_roi = _sm("roi"); m_brume = _sm("brume")
	for t in [["m_couleur", "monstres_couleur"], ["m_relief", "monstres_relief"], ["d_couleur", "decor_couleur"], ["d_relief", "decor_relief"]]: m_corps.set_shader_parameter(t[0], load("res://textures/%s.png" % t[1]))
	mm_ombre = _mm(MAX_CORPS); _noeud_mm(v_monde, mm_ombre, _sm("ombre")); mm_sol = _mm(Effets.MAX_SOL); _noeud_mm(v_monde, mm_sol, m_magie)
	mm_a = _mm(MAX_CORPS); _noeud_mm(v_monde, mm_a, m_corps); n_roi = _noeud(v_monde, m_roi); n_joueur = _noeud(v_monde, m_joueur); mm_b = _mm(MAX_CORPS); _noeud_mm(v_monde, mm_b, m_corps); mm_air = _mm(Effets.MAX_AIR); _noeud_mm(v_monde, mm_air, m_magie)
	m_brume.set_shader_parameter("t_bruit", bruit); n_brume = _noeud(v_monde, m_brume)
	for m in [m_sol, m_corps, m_joueur, m_roi, m_brume]: m.set_shader_parameter("t_lumiere", tl)
	for a in [b_ombre, b_a, b_b]: a.resize(MAX_CORPS * 16)
	# Halos puis image finale
	var src: Texture2D = v_monde.get_texture()
	for i in 4:
		var m := _sm("bloom"); m.set_shader_parameter("src", src); m.set_shader_parameter("tri", i == 0); var r := ColorRect.new(); r.material = m; v_halo[i].add_child(r); m_halo.append(m); r_halo.append(r); src = v_halo[i].get_texture()
	m_final = _sm("final"); m_final.set_shader_parameter("t_monde", v_monde.get_texture())
	for i in 4: m_final.set_shader_parameter("b%d" % (i + 1), v_halo[i].get_texture())
	r_final = ColorRect.new(); r_final.material = m_final; r_final.mouse_filter = Control.MOUSE_FILTER_IGNORE; var c := CanvasLayer.new(); c.layer = 0; add_child(c); c.add_child(r_final)

func ajuster() -> void:
	vue = get_viewport().get_visible_rect().size; zoom = maxf(vue.x / 1300.0, 1.0); demi = vue * 0.5 / zoom; r_final.size = vue
	var t := Vector2i((vue / zoom * qualite).round()).max(Vector2i(64, 64))
	if t == _taille: return
	_taille = t; v_monde.size = t; v_lum.size = Vector2i(maxi(t.x / 4, 16), maxi(t.y / 4, 16)); var s := t
	m_final.set_shader_parameter("ratio", vue.y / vue.x)
	for i in 4:
		m_halo[i].set_shader_parameter("px", Vector2.ONE / Vector2(s)); s = Vector2i(maxi(s.x / 2, 8), maxi(s.y / 2, 8)); v_halo[i].size = s; r_halo[i].size = s
		if i > 0: m_final.set_shader_parameter("p%d" % (i + 1), Vector2.ONE / Vector2(s))
	for m in [m_sol, m_corps, m_joueur, m_roi]: m.set_shader_parameter("pas_lumiere", Vector2(1.6, 1.6) / Vector2(v_lum.size))

# Baisse ou remonte la finesse selon la fluidite mesuree sur le telephone.
func adapter(dt: float) -> void:
	_ips = lerpf(_ips, 1.0 / maxf(dt, 0.001), 0.04); _attente -= dt
	if _attente > 0.0: return
	if _ips < 45.0 and qualite > 0.55: qualite = maxf(qualite - 0.15, 0.5); _attente = 2.5
	elif _ips > 57.5 and qualite < 1.3 and qualite * vue.x < get_window().size.x * 0.95: qualite = minf(qualite + 0.1, 1.3); _attente = 6.0

func _ecrire(b: PackedFloat32Array, o: int, x: float, y: float, sx: float, sy: float, c: Color, p0: float, p1: float, p2: float, p3: float) -> void:
	b[o] = sx; b[o + 1] = 0.0; b[o + 3] = x; b[o + 4] = 0.0; b[o + 5] = sy; b[o + 7] = y; b[o + 8] = c.r; b[o + 9] = c.g; b[o + 10] = c.b; b[o + 11] = c.a; b[o + 12] = p0; b[o + 13] = p1; b[o + 14] = p2; b[o + 15] = p3

func ajouter_cadavre(i: int) -> void:
	var m: Monstres = g.monstres
	if cadavres.size() < 60: cadavres.append([m.px[i], m.py[i], m.taille[i], m.genre[i] * 8 + int(m.phase[i]) % 8, m.sens[i], 0.0, m.kx[i], m.ky[i]])

func dessiner(dt: float) -> void:
	var j: Joueur = g.joueur; var m: Monstres = g.monstres; var e: Effets = g.effets; var h: float = g.horloge
	var tr := Vector2(sin(h * 61.0) + sin(h * 37.0), cos(h * 53.0) + sin(h * 43.0)) * 9.0 * e.secousse * e.secousse * (1.0 if g.secousses_ok else 0.0)
	var c := camera + tr; var ech := Vector2(_taille) / (demi * 2.0); var t := Transform2D(0.0, ech, 0.0, (demi - c) * ech); v_monde.canvas_transform = t; var el := Vector2(v_lum.size) / (demi * 2.0); v_lum.canvas_transform = Transform2D(0.0, el, 0.0, (demi - c) * el)
	ambiance.position = c - demi - Vector2(20, 20); ambiance.size = demi * 2.0 + Vector2(40, 40); n_sol.position = c; n_sol.scale = demi * 2.0 + Vector2(8, 8); n_brume.position = c; n_brume.scale = n_sol.scale
	# Joueur et sa lanterne
	var taille := 128.0; var vif := 0.3 if g.etat == g.MORT else 1.0; var feu := 1.0 + 0.05 * sin(h * 11.0) * sin(h * 7.3); e.lumiere(j.pos.x + 34.0 * j.sens, j.pos.y - 62.0, 470.0 * feu, Color(1.0, 0.64, 0.33), (0.95 + 0.4 * j.geste) * vif); e.lumiere(j.pos.x, j.pos.y - 20.0, 210.0, Color(1.0, 0.62, 0.34), 0.25)
	n_joueur.position = j.pos + Vector2(0, -taille * 0.34); n_joueur.scale = Vector2(taille * j.sens, taille); n_joueur.visible = g.etat != g.MORT
	for a in [["temps", h], ["marche", j.marche], ["allure", j.allure], ["eclat", j.eclat], ["geste", j.geste], ["miroir", j.sens]]: m_joueur.set_shader_parameter(a[0], a[1])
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
	_cles.resize(nb); _cles.sort(); var na := 0; var nbb := 0; var no := 0; var jy := j.pos.y
	for k in nb:
		var id := int(_cles[k] & 0xFFFF); var x: float; var y: float; var s: float; var sens: float; var col: Color; var p0: float; var p1 := 0.0; var p2 := 0.0; var p3 := 0.0; var om := 0.62
		if id < 1024:
			x = m.px[id]; y = m.py[id]; s = m.taille[id]; sens = m.sens[id]; p0 = m.genre[id] * 8 + int(m.phase[id]) % 8; p1 = m.eclat[id]; col = Donnees.MONSTRES[m.genre[id]].lueur
			if m.elite[id] == 1: col = Color(col.r + 0.5, col.g + 0.35, col.b + 0.1); e.lumiere(x, y - s * 0.3, 170.0, col, 0.7)
			var gi := 0.96 if m.gel[id] > 0.0 else clampf(m.froid[id] * 0.9, 0.0, 0.6); col.a = (0.5 if sens > 0.0 else 0.0) + gi * 0.49
		elif id < 2048:
			var d: Dictionary = decor[id - 1024]; x = d.x; y = d.y; s = d.t; sens = d.s; p0 = d.k; p3 = 1.0; col = d.c; col.a = 0.5 if sens > 0.0 else 0.0
			var cache: bool = s > 190.0 and y > jy and y - jy < s * 0.85 and absf(x - j.pos.x) < s * 0.34; d.f = move_toward(d.f, 0.62 if cache else 0.0, dt * 3.0); p1 = d.f; om = 0.8 if d.k != 10 and d.k != 14 else 0.0
		else:
			var q: Array = cadavres[id - 2048]; x = q[0]; y = q[1]; s = q[2]; sens = q[4]; p0 = q[3]; p2 = maxf(q[5] * 1.05, 0.01); col = Donnees.MONSTRES[int(q[3]) / 8].lueur; col.a = 0.5 if sens > 0.0 else 0.0; om = 0.0
		var ay := y - s * (0.33 if p3 < 0.5 else 0.44)
		if y <= jy: if na < MAX_CORPS: _ecrire(b_a, na * 16, x, ay, s * sens, s, col, p0, p1, p2, p3); na += 1
		elif nbb < MAX_CORPS: _ecrire(b_b, nbb * 16, x, ay, s * sens, s, col, p0, p1, p2, p3); nbb += 1
		if om > 0.0 and no < MAX_CORPS - 2: _ecrire(b_ombre, no * 16, x, y + s * 0.03, s * om, s * om * 0.36, Color.WHITE, 0, 0, 0, 0); no += 1
	if n_joueur.visible: _ecrire(b_ombre, no * 16, j.pos.x, j.pos.y + 4.0, 74.0, 28.0, Color.WHITE, 0, 0, 0, 0); no += 1
	var b: Boss = g.boss; n_roi.visible = b.actif
	if b.actif:
		var s := 430.0; n_roi.position = b.pos + Vector2(0, -s * 0.34); n_roi.scale = Vector2(s, s); n_roi.z_index = 0; v_monde.move_child(n_roi, n_joueur.get_index() if b.pos.y <= jy else mm_b_index()); _ecrire(b_ombre, no * 16, b.pos.x, b.pos.y + 6.0, 330.0, 120.0, Color.WHITE, 0, 0, 0, 0); no += 1
		for a in [["temps", h], ["eclat", b.eclat], ["rage", b.rage], ["charge", b.charge], ["mort", clampf((b.fin - 0.8) / 1.6, 0.0, 1.0)]]: m_roi.set_shader_parameter(a[0], a[1])
	e.dessiner()
	mm_a.buffer = b_a; mm_a.visible_instance_count = na; mm_b.buffer = b_b; mm_b.visible_instance_count = nbb; mm_ombre.buffer = b_ombre; mm_ombre.visible_instance_count = no
	mm_sol.buffer = e.sol; mm_sol.visible_instance_count = e.n_sol; mm_air.buffer = e.air; mm_air.visible_instance_count = e.n_air; mm_lum.buffer = e.lum; mm_lum.visible_instance_count = e.n_lum
	for q in [m_sol, m_magie, m_brume, m_final]: q.set_shader_parameter("temps", fmod(h, 600.0))
	for i in 4:
		var o := Vector4.ZERO
		if i < e.ondes.size(): var w: Array = e.ondes[i]; var p := (Vector2(w[0], w[1]) - c + demi) / (demi * 2.0); o = Vector4(p.x, p.y, w[4] * w[2] / (demi.x * 2.0), w[3] * 0.05 * (1.0 - w[4]))
		m_final.set_shader_parameter("o%d" % i, o)
	m_final.set_shader_parameter("flou", flou); m_final.set_shader_parameter("fondu", fondu); m_final.set_shader_parameter("danger", danger); m_final.set_shader_parameter("aberration", 1.0 + e.secousse * 2.5)
func mm_b_index() -> int: return n_joueur.get_index() + 1 if n_roi.get_index() > n_joueur.get_index() else n_joueur.get_index()
func vers_ecran(x: float, y: float) -> Vector2: return (Vector2(x, y) - camera + demi) * zoom
