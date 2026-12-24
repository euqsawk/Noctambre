extends Control
# Ouverture animee, reservee aux objets epiques et legendaires.
var g; var hud; var fond: ColorRect; var m: ShaderMaterial; var avant: Control; var t := 0.0; var _ouvert := false; var _p: Array = []; var _duree := 1.5; var _coups := 0
func preparer() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; fond = ColorRect.new(); m = ShaderMaterial.new(); m.shader = load("res://shaders/rayons.gdshader"); fond.material = m; fond.mouse_filter = MOUSE_FILTER_IGNORE; add_child(fond); avant = Control.new(); avant.mouse_filter = MOUSE_FILTER_IGNORE; avant.draw.connect(_dessiner); add_child(avant)
func ouvrir() -> void: visible = true; t = 0.0; _ouvert = false; _p.clear(); _coups = 0; _duree = 2.3 if g.tresor.r == 4 else 1.6; g.sons.jouer("coffre", 0.8)
func fermer() -> void: visible = false
func debut(_i: int, _p2: Vector2) -> void: if not _ouvert and t > 0.25: t = maxf(t, _duree)
func glisse(_i: int, _p2: Vector2) -> void: pass
func fin(_i: int, _p2: Vector2) -> void: pass
func zoomer(_p2: Vector2, _f: float) -> void: pass
func _process(dt: float) -> void:
	if not visible or g.tresor.is_empty(): return
	size = hud.size; avant.size = size; fond.size = size; t += dt; var o: Dictionary = g.tresor; var k: Color = Stuff.COULEURS[o.r]; var v := clampf(t / _duree, 0.0, 1.0)
	if not _ouvert and int(v * v * (9.0 if o.r == 4 else 6.0)) > _coups: _coups += 1; g.sons.jouer("carte", 0.7 + 0.09 * _coups); g.vibrer(15)
	if t >= _duree and not _ouvert:
		_ouvert = true; g.sons.jouer("legendaire" if o.r == 4 else "fusion"); g.vibrer(80); var ce := Vector2(size.x * 0.5, size.y * 0.42)
		for i in (90 if o.r == 4 else 50): var a := randf() * TAU; var w := randf_range(260.0, 1050.0); _p.append({"p": ce, "v": Vector2(cos(a), sin(a) - 0.35) * w, "t": randf_range(0.8, 2.0), "k": [k, Color(1.0, 0.92, 0.5), Color.WHITE, k.lerp(Color.WHITE, 0.4)][i % 4], "s": randf_range(8.0, 21.0), "a": randf() * TAU})
	for i in range(_p.size() - 1, -1, -1):
		var q: Dictionary = _p[i]; q.t -= dt; q.v.y += 900.0 * dt; q.v *= 1.0 - 1.1 * dt; q.p += q.v * dt; q.a += dt * 5.0
		if q.t <= 0.0: _p.remove_at(i)
	var e := t - _duree; m.set_shader_parameter("taille", size); m.set_shader_parameter("temps", fmod(g.horloge, 900.0)); m.set_shader_parameter("couleur", Vector3(k.r, k.g, k.b)); m.set_shader_parameter("centre", 0.42); m.set_shader_parameter("legende", 1.0 if o.r == 4 else 0.0); m.set_shader_parameter("eveil", 0.35 * v * v if not _ouvert else lerpf(1.0, 0.72, clampf(e, 0.0, 1.0))); m.set_shader_parameter("eclair", clampf(1.0 - e * 3.2, 0.0, 1.0) if _ouvert else 0.0); avant.queue_redraw()
func _dessiner() -> void:
	if g.tresor.is_empty(): return
	var c := avant; var o: Dictionary = g.tresor; var k: Color = Stuff.COULEURS[o.r]; var ce := Vector2(size.x * 0.5, size.y * 0.42); var v := clampf(t / _duree, 0.0, 1.0)
	if not _ouvert:
		var chute := 1.0 - pow(1.0 - clampf(t / 0.3, 0.0, 1.0), 3.0); var tr := v * v * 17.0; var d := Vector2(sin(t * 71.0), cos(t * 57.0)) * tr; var s := 300.0 * (1.0 + 0.16 * v * v + 0.03 * sin(t * 40.0) * v); hud.objet(c, 0, 5, ce + d + Vector2(0, (1.0 - chute) * -700.0), s, sin(t * 43.0) * 0.12 * v * v); hud.ecrire(c, hud.titre, Vector2(ce.x, ce.y + 270), "Quelque chose brille..." if o.r == 3 else "Une lumière immense !", 42, k.lerp(Color.WHITE, 0.45), HORIZONTAL_ALIGNMENT_CENTER); return
	var e := t - _duree; var z := 1.0 + 0.9 * exp(-e * 5.5) * cos(e * 15.0); hud.objet(c, 1, 5, ce + Vector2(0, 215), 250.0 * clampf(1.2 - e * 0.1, 1.0, 1.2)); var ob := ce + Vector2(0, -60.0 * (1.0 - exp(-e * 5.0)) + 9.0 * sin(e * 2.6)); hud.objet(c, Stuff.PLACES.find(o.p), o.r, ob, 330.0 * z, 0.05 * sin(e * 1.9))
	for q in _p:
		if q.t < 0.06: continue
		var g2 := PackedVector2Array()
		for i in 10: g2.append(q.p + Vector2.from_angle(q.a + i * PI / 5.0) * q.s * (1.0 if i % 2 == 0 else 0.45) * minf(q.t * 2.0, 1.0))
		c.draw_colored_polygon(g2, q.k)
	var a := clampf((e - 0.35) / 0.25, 0.0, 1.0); var ha: float = hud.haut; hud.ecrire(c, hud.titre, Vector2(ce.x, ha + size.y * 0.085), Stuff.RARETES[o.r] + " !", int(78 + 46 * exp(-maxf(e - 0.15, 0.0) * 8.0)), Color(k.lerp(Color.WHITE, 0.15), clampf((e - 0.1) / 0.15, 0.0, 1.0)), HORIZONTAL_ALIGNMENT_CENTER)
	if a <= 0.0: return
	var st := 46
	while hud.titre.get_string_size(o.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, st).x > size.x - 50.0 and st > 24: st -= 2
	var y := ce.y + 372.0; hud.ecrire(c, hud.titre, Vector2(ce.x, y), o.nom, st, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER); y += 40.0; var i := 0
	if o.u != "": for tx in hud.lignes(hud.gras, Stuff.LEGENDES[o.u][2], 29, size.x - 90.0): hud.ecrire(c, hud.gras, Vector2(ce.x, y), tx, 29, Color(1.0, 0.86, 0.4, clampf((e - 0.6) / 0.25, 0.0, 1.0)), HORIZONTAL_ALIGNMENT_CENTER); y += 36.0
	for q in o.a.size(): hud.ecrire(c, hud.gras, Vector2(ce.x, y), Arbre.texte(o.a[q][0], Stuff.valeur(o, q)), 27, Color(1, 1, 1, clampf((e - 0.75 - i * 0.12) / 0.2, 0.0, 1.0)), HORIZONTAL_ALIGNMENT_CENTER); y += 33.0; i += 1
	if e > 0.9: var by: float = size.y - hud.bas - 130.0; hud.bouton(c, "coffre_equiper", Rect2(ce.x - 320, by, 310, 96), "Équiper", hud.VERT, 42); hud.bouton(c, "coffre_garder", Rect2(ce.x + 10, by, 310, 96), "Garder", hud.VIOLET, 38)
