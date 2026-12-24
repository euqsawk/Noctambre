extends Node
# Banc d'essai (jamais exporte) : joue tout seul, prend des captures, mesure l'equilibrage.
# --essai scene=menu|jeu|cartes|pause|mort|roi  temps=300  build=fleche:volee3+traque3!,nova:gel2  duree=6  sortie=/tmp/x  captures=3  vite=1
var g; var o := {"scene": "jeu", "temps": "0", "build": "", "points": "0", "stuff": "", "duree": "6", "sortie": "/tmp/essai", "captures": "1", "vite": "0", "graine": "1", "dieu": "1", "pas": "0.0333"}
var _t := 0.0; var _pris := 0; var _sim := false; var _journal := 0.0
func _ready() -> void:
	g = get_parent()
	for a in OS.get_cmdline_user_args(): if "=" in a: o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	if o.scene == "relire": print("RELU sac ", g.stuff.sac.size(), " equipe ", g.stuff.equipe.keys(), " poussiere ", g.stuff.poussiere, " decouverts ", g.arbre.connus.size(), " vie ", g.joueur.vie_max, " premier ", g.stuff.sac[0].nom if g.stuff.sac.size() > 0 else ""); get_tree().quit(); return
	if o.scene == "ecrire":
		g.stuff.sac.clear(); g.stuff.equipe.clear(); g.arbre.connus.clear(); g.stuff.poussiere = 77
		for k in 5: g.stuff.ajouter(g.stuff.creer("torse", 4, 3))
		g.stuff.equiper(g.stuff.sac[0]); g.arbre.points = 1; g.arbre.prendre(Arbre.PAR_ID["sort_nova"]); g.sauver(); get_tree().quit(); return
	g.arbre.connus.clear(); g.stuff.sac.clear(); g.stuff.equipe.clear(); g.stuff.poussiere = 85; g.recalculer(); g.rendu._attente = 1e9; seed(int(o.graine)); process_priority = 100; await get_tree().process_frame; _lancer()
func _build() -> void:
	if o.build != "":
		g.sorts.pris.clear()
		for s in o.build.split(","):
			var id: String = s.get_slice(":", 0); g.sorts.apprendre(id)
			g.arbre.pris[Arbre.PAR_ID["sort_" + id]] = true
			if ":" in s:
				var r: String = s.get_slice(":", 1); var fu := r.ends_with("!"); r = r.trim_suffix("!")
				for d in r.split("+"): g.sorts.pris[id].dir[d.substr(0, d.length() - 1)] = int(d.right(1))
				if fu: var q: Array = g.sorts.pris[id].dir.keys(); g.sorts.pris[id].fusion.append(Donnees.cle_fusion(q[0], q[1]))
	if o.build != "": g.arbre.depart = false; g.arbre.points = 0
	else: # l'arbre se remplit comme dans une vraie partie
		g.arbre.points += int(o.points)
		if o.has("depart"): g.arbre.prendre(Arbre.PAR_ID["sort_" + o.depart])
		while g.arbre.points > 0 and _prendre_auto(): pass
	g.joueur.vie = g.joueur.vie_max
func _lancer() -> void:
	if o.scene == "menu": return
	if o.scene == "parcours": _parcours(); return
	if o.stuff != "": for p in Stuff.PLACES: g.stuff.equipe[p] = g.stuff.creer(p, int(o.stuff), int(o.get("niv", "1")))
	g.commencer(); _build()
	g.fermer_arbre(); var t0 := float(o.temps); g.temps = t0
	if t0 > 1.0: g._elite = t0 + 20.0; g._nuee = t0 + 12.0
	if t0 > 1.0: g.niveau = int(3 + t0 / 25.0); g.hud.annonces.clear()
	g.auto_dir = Vector2.ZERO
	if o.scene == "roi": g.boss.appeler(); g.sons.jouer_musique("roi")
	if o.vite == "1": _simuler(); return
	var avance := 0.0
	while avance < float(o.get("chauffe", "4")) and t0 > 1.0: avance += 0.0333; _un_pas(0.0333)
	if o.scene == "perf": _mesurer(); return
	if o.scene == "arbre": g.arbre.points = 3; g.ouvrir_arbre()
	elif o.scene == "depart": g.reinitialiser(); g.arbre.points = 1; g.etat = g.ARBRE; g.rendu.eteindre(true); g.hud.changer()
	elif o.scene == "stuff": for k in 23: g.stuff.ajouter(g.stuff.tirer(5, 2.0))
	elif o.scene == "coffre": g.tresor = g.stuff.creer(o.get("place", "tete"), int(o.get("rar", "4")), 6); g.etat = g.COFFRE; g.rendu.eteindre(true); g.hud.changer()
	elif o.scene == "pause": g.pause()
	if o.scene == "stuff": g.menu(); g.ouvrir_stuff(); if o.has("fiche"): var es = g.hud.ecrans[g.STUFF]; es.choisir(es._tri[int(o.fiche)], "sac")
	if o.scene == "mort": for k in 6: g.stuff.ajouter(g.stuff.tirer(5, 1.0)); g.releve = o.has("fini")
	if o.scene == "mort": g.joueur.vie = 0.0; g.mourir()
	if o.has("toast"): g.hud.trouvailles.append({"o": g.stuff.creer("pieds", 2, 4), "a": 0.0}); g.hud.trouvailles.append({"o": g.stuff.creer("arme", 1, 4), "a": -0.4}); g.arbre.points = 2; g.arbre_auto = false
# Eloigne tout le monde du point de depart APRES quelques images affichees, comme dans une vraie partie.
func _partir_loin() -> void:
	var v := Vector2(float(o.loin), float(o.loin) * 0.6); g.joueur.pos += v; g.rendu.camera += v
	for i in g.monstres.n: g.monstres.px[i] += v.x; g.monstres.py[i] += v.y
	for i in g.butin.n: g.butin.x[i] += v.x; g.butin.y[i] += v.y
	o.erase("loin")
func _un_pas(dt: float) -> void:
	g.etat = g.JEU; _piloter(); g.horloge += dt; g.etape(dt * g.RYTHME); g.rendu.camera = g.joueur.pos; g.arret = 0.0; g.lenteur = 1.0
	if o.dieu == "1": g.joueur.vie = g.joueur.vie_max; g.a_ouvrir = false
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
		_piloter(); g.effets.debut_image(); var dt := 0.0166; g.temps += dt; g.horloge += dt; g.joueur.vie = g.joueur.vie_max; g.a_ouvrir = false
		for e in [["joueur", func(): g.joueur.avancer(dt, g._direction())], ["vagues", func(): g._vagues(dt)], ["grille", func(): g.monstres.ranger()], ["sorts", func(): g.sorts.avancer(dt)], ["projectiles", func(): g.projectiles.avancer(dt)], ["monstres", func(): g.monstres.avancer(dt)], ["tirs", func(): g.tirs_ennemis.avancer(dt)], ["butin", func(): g.butin.avancer(dt)], ["effets", func(): g.effets.avancer(dt)], ["poses", func(): g.butin.dessiner(); g.projectiles.dessiner(); g.tirs_ennemis.dessiner()], ["rendu", func(): g.rendu.camera = g.joueur.pos; g.rendu.dessiner(dt)], ["hud", func(): g.hud._process(dt)]]:
			var a := Time.get_ticks_usec(); e[1].call(); t[e[0]] = t.get(e[0], 0) + Time.get_ticks_usec() - a
		await get_tree().process_frame
	var tot := 0.0; var l := ""
	for k in t: tot += t[k] / float(n); l += "%s %d  " % [k, t[k] / n]
	print("PERF total %d us | %s| monstres %d effets %d air %d" % [tot, l, g.monstres.n, g.effets.np, g.effets.n_air]); get_tree().quit()
# Joueur automatique : avance vers les gros points de ses sorts, prend un nouveau sort de temps en temps.
func _prendre_auto() -> bool:
	var d: PackedInt32Array = g.arbre.disponibles(); if d.is_empty(): return false
	var best := -1; var bp := -1.0
	for i in d:
		var n: Dictionary = Arbre.N[i]; var p := randf() * 1.4
		if n.fus != "": p += 9.0
		elif n.dir != "": p += 2.5 + n.rang * 0.8
		elif n.t == Arbre.SORT: p += 1.6
		elif n.t == Arbre.CLE: p += 2.5
		elif n.so != "": p += 1.5
		for v in n.v: if not g.arbre.pris.has(v) and (Arbre.N[v].dir != "" or Arbre.N[v].fus != "") and g.sorts.pris.has(Arbre.N[v].so): p += 0.8; break
		if p > bp: bp = p; best = i
	return g.arbre.prendre(best)
# Traverse tous les ecrans en appuyant sur les vrais boutons.
func _touche(nom: String) -> void:
	for i in 12: await get_tree().process_frame
	g.hud._age = 1.0; await get_tree().process_frame; await get_tree().process_frame
	for z in g.hud.zones:
		if z[0] == nom:
			var e := InputEventScreenTouch.new(); e.index = 0; e.pressed = true; e.position = get_viewport().get_final_transform() * z[1].get_center(); Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame; var f := InputEventScreenTouch.new(); f.index = 0; f.pressed = false; f.position = e.position; Input.parse_input_event(f); await get_tree().process_frame; await get_tree().process_frame; print("bouton ", nom, " -> etat ", g.etat); return
	print("ERREUR bouton absent ", nom, " etat ", g.etat, " ", g.hud.zones.map(func(q): return q[0]))
func _parcours() -> void:
	g.stuff.sac.clear(); g.stuff.equipe.clear(); g.stuff.poussiere = 500; for k in 5: g.stuff.ajouter(g.stuff.creer(Stuff.PLACES[k], k, 3))
	await _touche("son"); await _touche("son"); await _touche("stuff"); var e = g.hud.ecrans[g.STUFF]; print("sac ", g.stuff.sac.size()); e.choisir(e._tri[0], "sac"); await _touche("ameliorer"); print("plus ", e.sel.plus, " poussiere ", g.stuff.poussiere); await _touche("equiper"); print("equipe ", g.stuff.equipe.keys()); e.choisir(e._tri[0], "sac"); await _touche("recycler"); await _touche("recycler"); print("sac ", g.stuff.sac.size()); await _touche("tri_bas"); await _touche("tri_bas"); print("sac ", g.stuff.sac.size()); await _touche("place_arme"); await _touche("retirer"); print("equipe ", g.stuff.equipe.keys()); await _touche("stuff_fermer")
	await _touche("jouer"); var a = g.hud.ecrans[g.ARBRE]; a.sel = Arbre.PAR_ID["sort_nova"]; await _touche("debloquer"); for k in 50: await get_tree().process_frame
	print("etat ", g.etat, " sorts ", g.sorts.pris.keys(), " points ", g.arbre.points); g.gagner_xp(9, 0, 0); for k in 10: await get_tree().process_frame
	print("etat ", g.etat, " points ", g.arbre.points, " choix ", Arbre.N[a.sel].id); await _touche("arbre_auto"); await _touche("arbre_auto"); await _touche("debloquer"); print("sel ", Arbre.N[a.sel].id, " points ", g.arbre.points); await _touche("arbre_fermer"); await _touche("arbre"); await _touche("debloquer"); for k in 40: await get_tree().process_frame
	print("etat ", g.etat, " pris ", g.arbre.pris.size()); await _touche("pause"); await _touche("arbre"); await _touche("arbre_fermer"); await _touche("reprendre"); g.butin.objet("coffre", g.joueur.pos.x, g.joueur.pos.y, 4); for k in 20: await get_tree().process_frame
	print("etat ", g.etat); for k in 200: await get_tree().process_frame; if g.hud.ecrans[g.COFFRE].t > 4.0: break
	await _touche("coffre_equiper"); print("etat ", g.etat, " cles ", g.joueur.cles.keys()); g.stuff.equipe.clear(); g.recalculer(); g.joueur.vie = 1.0; g.joueur.invul = 0.0; g.joueur.toucher(50.0, 0, 0); await _touche("relever"); g.joueur.invul = 0.0; g.joueur.vie = 1.0; g.joueur.toucher(90.0, 0, 0); await _touche("rejouer"); await _touche("arbre_menu"); print("fin etat ", g.etat); get_tree().quit()
func _simuler() -> void:
	var dt := float(o.pas); var mort := false; var msg := []; var t_reel := Time.get_ticks_msec(); o.dieu = "0"; var prochain := 60.0
	while g.temps < float(o.duree) and not mort:
		_un_pas(dt)
		if g.joueur.vie <= 0.0: mort = true
		g.a_ouvrir = false
		while g.arbre.points > 0 and _prendre_auto(): pass
		if g.temps >= prochain: prochain += 60.0; print("%s niv %d vict %d monstres %d vie %d/%d boss %.2f fps_sim %.0f" % [g.hud.duree(g.temps), g.niveau, g.victimes, g.monstres.n, g.joueur.vie, g.joueur.vie_max, g.boss.part if g.boss.actif else -1.0, 0.0])
	var b := ""
	for id in g.sorts.pris: b += "%s%s%s=%s " % [id, str(g.sorts.pris[id].dir.values()).replace(" ", ""), "!".repeat(g.sorts.pris[id].fusion.size()), g.hud.court(g.stats.get(id, 0.0))]
	print("FIN %s mort=%s niv %d vict %d rois %d | %s| %s | reel %.1fs" % [g.hud.duree(g.temps), mort, g.niveau, g.victimes, g.rois, b, "pts %d cles %s stuff %s" % [g.arbre.pris.size(), g.joueur.cles.keys(), str(g.stuff.trouves.map(func(q): return q.r)).replace(" ", "")], (Time.get_ticks_msec() - t_reel) / 1000.0]); get_tree().quit()
func _process(dt: float) -> void:
	if o.vite == "1" or o.scene == "parcours": return
	_t += dt; if o.scene in ["jeu", "roi"]: _piloter(); if o.dieu == "1": g.joueur.vie = maxf(g.joueur.vie, g.joueur.vie_max * 0.7); if g.etat == g.JEU: g.a_ouvrir = false
	if o.has("loin") and Engine.get_process_frames() > 8: _partir_loin()
	var n := int(o.captures); var d := float(o.duree)
	if _pris < n and _t >= d * (_pris + 1) / n:
		_pris += 1; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.save_png("%s_%d.png" % [o.sortie, _pris]); print("capture ", _pris, " monstres ", g.monstres.n, " ips ", Engine.get_frames_per_second(), " qualite ", g.rendu.qualite)
		if _pris >= n: get_tree().quit()
