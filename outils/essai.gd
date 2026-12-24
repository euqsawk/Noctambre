extends Node
# Banc d'essai (jamais exporte) : joue tout seul, prend des captures, mesure l'equilibrage.
# --essai scene=menu|jeu|cartes|pause|mort|roi  temps=300  build=fleche:volee3+traque3!,nova:gel2  duree=6  sortie=/tmp/x  captures=3  vite=1
var g; var o := {"scene": "jeu", "temps": "0", "build": "", "passifs": "", "duree": "6", "sortie": "/tmp/essai", "captures": "1", "vite": "0", "graine": "1", "dieu": "1", "pas": "0.0333"}
var _t := 0.0; var _pris := 0; var _sim := false; var _journal := 0.0
func _ready() -> void:
	g = get_parent()
	for a in OS.get_cmdline_user_args(): if "=" in a: o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	g.rendu._attente = 1e9; seed(int(o.graine)); process_priority = 100; await get_tree().process_frame; _lancer()
func _build() -> void:
	if o.build != "":
		g.sorts.pris.clear()
		for s in o.build.split(","):
			var id: String = s.get_slice(":", 0); g.sorts.apprendre(id)
			if ":" in s:
				var r: String = s.get_slice(":", 1); if r.ends_with("!"): g.sorts.pris[id].fusion = true; r = r.trim_suffix("!")
				for d in r.split("+"): g.sorts.pris[id].dir[d.substr(0, d.length() - 1)] = int(d.right(1))
	if o.passifs != "":
		for s in o.passifs.split(","): g.sorts.passifs[s.get_slice(":", 0)] = int(s.get_slice(":", 1))
		g.joueur.recalculer(g.sorts.passifs); g.joueur.vie = g.joueur.vie_max
func _lancer() -> void:
	if o.scene == "menu": return
	if o.scene == "parcours": _parcours(); return
	g.commencer(); _build(); var t0 := float(o.temps); g.temps = t0
	if t0 > 1.0: g._elite = t0 + 20.0; g._nuee = t0 + 12.0
	if t0 > 1.0: g.niveau = int(3 + t0 / 25.0); g.hud.annonces.clear()
	g.auto_dir = Vector2.ZERO
	if o.scene == "roi": g.boss.appeler(); g.sons.jouer_musique("roi")
	if o.vite == "1": _simuler(); return
	var avance := 0.0
	while avance < float(o.get("chauffe", "4")) and t0 > 1.0: avance += 0.0333; _un_pas(0.0333)
	if o.scene == "perf": _mesurer(); return
	if o.scene == "cartes": g.ouvrir_cartes()
	elif o.scene == "longues": g.sorts.pris["comete"] = {"dir": {"titan": 3, "brasier": 3}, "fusion": false, "t": 1.0, "n": 0}; g.choix = [{"type": "fusion", "sort": "comete", "cle": "brasier+titan"}, {"type": "direction", "sort": "fleche", "dir": "volee", "rang": 3}, {"type": "sort", "sort": "lames"}]; g.sorts.pris.fleche.dir = {"traque": 2, "volee": 2}; g.etat = g.CARTES; g.hud.changer()
	elif o.scene == "pause": g.pause()
	elif o.scene == "mort": g.joueur.vie = 0.0; g.mourir()
# Eloigne tout le monde du point de depart APRES quelques images affichees, comme dans une vraie partie.
func _partir_loin() -> void:
	var v := Vector2(float(o.loin), float(o.loin) * 0.6); g.joueur.pos += v; g.rendu.camera += v
	for i in g.monstres.n: g.monstres.px[i] += v.x; g.monstres.py[i] += v.y
	for i in g.butin.n: g.butin.x[i] += v.x; g.butin.y[i] += v.y
	o.erase("loin")
func _un_pas(dt: float) -> void:
	g.effets.debut_image(); g.etat = g.JEU; _piloter(); g.horloge += dt; g.temps += dt; g.joueur.avancer(dt, g._direction()); g.rayon_monde = g.rendu.demi.length() + 420.0; g._vagues(dt); g.monstres.ranger(); g.sorts.avancer(dt); g.projectiles.avancer(dt); g.boss.avancer(dt); g.monstres.avancer(dt); g.tirs_ennemis.avancer(dt); g.butin.avancer(dt); g.effets.avancer(dt); g.rendu.camera = g.joueur.pos; g.arret = 0.0; g.lenteur = 1.0
	if o.dieu == "1": g.joueur.vie = g.joueur.vie_max; g.cartes_dues = 0
# Robot : fuit la foule, va vers les gemmes.
func _piloter() -> void:
	var p: Vector2 = g.joueur.pos; var f := Vector2.ZERO; var m = g.monstres
	for j in m.dans_cercle(p.x, p.y, 210.0): var d := Vector2(p.x - m.px[j], p.y - m.py[j]); var l: float = maxf(d.length() - m.ray[j], 6.0); f += d.normalized() * 4200.0 / (l * l) * (3.0 if m.genre[j] == 8 else 1.0)
	for i in g.tirs_ennemis.n: var d := Vector2(p.x - g.tirs_ennemis.x[i], p.y - g.tirs_ennemis.y[i]); var l := d.length(); if l < 130.0: f += Vector2(-g.tirs_ennemis.vy[i], g.tirs_ennemis.vx[i]).normalized() * signf(Vector2(g.tirs_ennemis.vx[i], g.tirs_ennemis.vy[i]).cross(d)) * 90.0 / maxf(l, 10.0)
	for z in g.boss.zones: var d := Vector2(p.x - z.x, p.y - z.y); if d.length() < z.r + 30.0: f += d.normalized() * 3.0
	var best := 1e9; var c := Vector2.ZERO
	for i in g.butin.n: var d := Vector2(g.butin.x[i] - p.x, g.butin.y[i] - p.y); var l: float = d.length() / (1.0 + 0.2 * g.butin.v[i]); if l < best and g.butin.att[i] == 0.0: best = l; c = d.normalized()
	for q in g.butin.objets: var d := Vector2(q.x - p.x, q.y - p.y); if d.length() < 700.0: c = d.normalized() * 1.5
	f += c * 0.75; f += Vector2.from_angle(g.horloge * 0.35) * 0.25; g.auto_dir = f.normalized() if f.length() > 0.15 else Vector2.ZERO
# Temps moyen de chaque partie du jeu, en microsecondes par image.
func _mesurer() -> void:
	set_process(false); g.set_process(false); var t := {}; var n := 240
	for k in n:
		_piloter(); g.effets.debut_image(); var dt := 0.0166; g.temps += dt; g.horloge += dt; g.joueur.vie = g.joueur.vie_max; g.cartes_dues = 0
		for e in [["joueur", func(): g.joueur.avancer(dt, g._direction())], ["vagues", func(): g._vagues(dt)], ["grille", func(): g.monstres.ranger()], ["sorts", func(): g.sorts.avancer(dt)], ["projectiles", func(): g.projectiles.avancer(dt)], ["monstres", func(): g.monstres.avancer(dt)], ["tirs", func(): g.tirs_ennemis.avancer(dt)], ["butin", func(): g.butin.avancer(dt)], ["effets", func(): g.effets.avancer(dt)], ["poses", func(): g.butin.dessiner(); g.projectiles.dessiner(); g.tirs_ennemis.dessiner()], ["rendu", func(): g.rendu.camera = g.joueur.pos; g.rendu.dessiner(dt)], ["hud", func(): g.hud._process(dt)]]:
			var a := Time.get_ticks_usec(); e[1].call(); t[e[0]] = t.get(e[0], 0) + Time.get_ticks_usec() - a
		await get_tree().process_frame
	var tot := 0.0; var l := ""
	for k in t: tot += t[k] / float(n); l += "%s %d  " % [k, t[k] / n]
	print("PERF total %d us | %s| monstres %d effets %d air %d" % [tot, l, g.monstres.n, g.effets.np, g.effets.n_air]); get_tree().quit()
func _choisir_auto() -> void:
	var best := 0; var bp := -1.0
	for i in g.choix.size():
		var c: Dictionary = g.choix[i]; var p := randf()
		if c.type == "fusion": p += 10.0
		elif c.type == "direction": p += 1.0 + c.rang * 0.6
		elif c.type == "sort": p += 2.0
		if p > bp: bp = p; best = i
	g.choisir(best)
# Traverse tous les ecrans en appuyant sur les vrais boutons.
func _touche(nom: String) -> void:
	for i in 12: await get_tree().process_frame
	g.hud._age = 1.0; await get_tree().process_frame; await get_tree().process_frame
	for z in g.hud.zones:
		if z[0] == nom:
			var e := InputEventScreenTouch.new(); e.index = 0; e.pressed = true; e.position = get_viewport().get_final_transform() * z[1].get_center(); Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame; var f := InputEventScreenTouch.new(); f.index = 0; f.pressed = false; f.position = e.position; Input.parse_input_event(f); await get_tree().process_frame; await get_tree().process_frame; print("bouton ", nom, " -> etat ", g.etat); return
	print("ERREUR bouton absent ", nom, " etat ", g.etat, " ", g.hud.zones.map(func(q): return q[0]))
func _parcours() -> void:
	await _touche("son"); print("son ", g.son_ok); await _touche("son"); await _touche("jouer"); print("temps ", g.temps); g.gagner_xp(12, 0, 0); await _touche("relancer"); print("relances ", g.sorts.relances); await _touche("carte1"); print(g.sorts.pris.keys(), g.sorts.passifs); await _touche("pause"); await _touche("secousses"); await _touche("secousses"); await _touche("reprendre")
	g.butin.objet("coffre", g.joueur.pos.x, g.joueur.pos.y); await _touche("carte2"); g.sorts.pris["fleche"].dir = {"volee": 3, "traque": 3}; g.choix = [{"type": "fusion", "sort": "fleche", "cle": "traque+volee"}, {"type": "soin"}, {"type": "passif", "id": "puissance", "rang": 1}]; g.etat = g.CARTES; await _touche("carte0"); print("fusion ", g.sorts.pris.fleche.fusion)
	g.joueur.vie = 1.0; g.joueur.invul = 0.0; g.joueur.toucher(50.0, 0, 0); await _touche("relever"); print("vie ", g.joueur.vie); g.joueur.invul = 0.0; g.joueur.vie = 1.0; g.joueur.toucher(50.0, 0, 0); print("relever present ", g.hud.zones.any(func(q): return q[0] == "relever")); await _touche("rejouer"); print("temps ", g.temps, " sorts ", g.sorts.pris.keys()); await _touche("pause"); await _touche("abandon"); print("fin etat ", g.etat); get_tree().quit()
func _simuler() -> void:
	var dt := float(o.pas); var mort := false; var msg := []; var t_reel := Time.get_ticks_msec(); o.dieu = "0"; var prochain := 60.0
	while g.temps < float(o.duree) and not mort:
		_un_pas(dt)
		if g.joueur.vie <= 0.0: mort = true
		while g.cartes_dues > 0 and not mort: g.ouvrir_cartes(); while g.etat == g.CARTES: _choisir_auto()
		if g.temps >= prochain: prochain += 60.0; print("%s niv %d vict %d monstres %d vie %d/%d boss %.2f fps_sim %.0f" % [g.hud.duree(g.temps), g.niveau, g.victimes, g.monstres.n, g.joueur.vie, g.joueur.vie_max, g.boss.part if g.boss.actif else -1.0, 0.0])
	var b := ""
	for id in g.sorts.pris: b += "%s%s%s=%s " % [id, g.sorts.pris[id].dir, "!" if g.sorts.pris[id].fusion else "", g.hud.court(g.stats.get(id, 0.0))]
	print("FIN %s mort=%s niv %d vict %d rois %d | %s| %s | reel %.1fs" % [g.hud.duree(g.temps), mort, g.niveau, g.victimes, g.rois, b, g.sorts.passifs, (Time.get_ticks_msec() - t_reel) / 1000.0]); get_tree().quit()
func _process(dt: float) -> void:
	if o.vite == "1" or o.scene == "parcours": return
	_t += dt; if o.scene in ["jeu", "roi"]: _piloter(); if o.dieu == "1": g.joueur.vie = maxf(g.joueur.vie, g.joueur.vie_max * 0.7); if g.etat == g.JEU: g.cartes_dues = 0
	if o.has("loin") and Engine.get_process_frames() > 8: _partir_loin()
	var n := int(o.captures); var d := float(o.duree)
	if _pris < n and _t >= d * (_pris + 1) / n:
		_pris += 1; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.save_png("%s_%d.png" % [o.sortie, _pris]); print("capture ", _pris, " monstres ", g.monstres.n, " ips ", Engine.get_frames_per_second(), " qualite ", g.rendu.qualite)
		if _pris >= n: get_tree().quit()
