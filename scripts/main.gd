extends Node
enum { MENU, JEU, ARBRE, PAUSE, MORT, COFFRE, STUFF }
const RYTHME := 1.22 # vitesse generale du jeu ; le chronometre, lui, reste a l'heure
var etat := MENU
var temps := 0.0; var horloge := 0.0; var niveau := 1; var xp := 0; var victimes := 0; var arbre: Arbre; var stuff: Stuff; var arbre_auto := true; var a_ouvrir := false; var tresor := {}; var _phenix := false; var retour := MENU; var arret := 0.0; var lenteur := 1.0
var joueur: Joueur; var monstres: Monstres; var projectiles: Projectiles; var tirs_ennemis: TirsEnnemis; var sorts: Sorts; var effets: Effets; var butin: Butin; var decor: Decor; var boss: Boss; var rendu: Rendu; var hud; var sons: Sons
var montrer_chiffres := true; var secousses_ok := true; var son_ok := true; var rayon_monde := 1250.0; var stats := {}; var record := {"temps": 0.0, "victimes": 0, "rois": 0, "niveau": 0}; var rois := 0; var releve := false
var _dir := Vector2.ZERO; var _doigt := -1; var _base := Vector2.ZERO; var _bout := Vector2.ZERO; var _apparition := 0.0; var _elite := 100.0; var _nuee := 75.0; var _prochain_roi := Donnees.DUREE_AVANT_BOSS; var auto_dir = null

func _ready() -> void:
	randomize(); joueur = Joueur.new(self); monstres = Monstres.new(self); projectiles = Projectiles.new(self); tirs_ennemis = TirsEnnemis.new(self); sorts = Sorts.new(self); effets = Effets.new(self); butin = Butin.new(self); decor = Decor.new(self); boss = Boss.new(self); arbre = Arbre.new(self); stuff = Stuff.new(self); _charger()
	sons = Sons.new(); add_child(sons); sons.regler(son_ok); rendu = Rendu.new(); add_child(rendu); rendu.preparer(self); rendu.ajuster(); hud = load("res://scripts/hud.gd").new(); hud.g = self; var c := CanvasLayer.new(); c.layer = 1; add_child(c); c.add_child(hud)
	reinitialiser(); etat = MENU; sons.jouer_musique("nuit")
	if OS.has_feature("web"): JavaScriptBridge.pwa_update_available.connect(_mettre_a_jour)
	if OS.has_feature("web"): _essai_web()
	if "--essai" in OS.get_cmdline_user_args(): add_child(load("res://outils/essai.gd").new())

# Une nouvelle version vient d'etre publiee : on l'installe tout de suite si le joueur est au menu.
func _mettre_a_jour() -> void: if etat == MENU: JavaScriptBridge.pwa_update()

func reinitialiser() -> void:
	for o in [joueur, monstres, projectiles, tirs_ennemis, sorts, effets, butin, decor, boss, arbre, stuff]: o.vider()
	rendu.cadavres.clear(); temps = 0.0; niveau = 1; xp = 0; victimes = 0; a_ouvrir = false; tresor = {}; _phenix = false; stats.clear(); arret = 0.0; lenteur = 1.0; _apparition = 0.0; _elite = 100.0; _nuee = 75.0; _prochain_roi = Donnees.DUREE_AVANT_BOSS; rois = 0; releve = false; rendu.camera = joueur.pos + Vector2(0, -20); _lacher(); recalculer(); joueur.vie = joueur.vie_max

func recalculer() -> void:
	var b := arbre.bonus(); var c := stuff.bonus()
	for k in c: if k != "cles": b[k] = b.get(k, 0.0) + c[k]
	b.cles.merge(c.cles); joueur.recalculer(b)

func commencer() -> void:
	reinitialiser(); arbre.points = 1 + (4 if joueur.a("etoile") else 0); etat = ARBRE; retour = JEU; rendu.fondu = 1.0; hud.changer(); sons.jouer("niveau"); sons.jouer_musique("nuit"); rendu.eteindre(true)

func durete() -> float: return 1.0 + 1.1 * pow(temps / 900.0, 1.4)
func visible(x: float, y: float, m: float) -> bool: return absf(x - rendu.camera.x) < rendu.demi.x + m and absf(y - rendu.camera.y) < rendu.demi.y + m
func point_hors_ecran() -> Vector2:
	var d := rendu.demi + Vector2(70, 90); var a := randf() * TAU
	if joueur.vit.length() > 60.0 and randf() < 0.45: a = joueur.vit.angle() + randf_range(-0.8, 0.8)
	var u := Vector2.from_angle(a); var k := minf(d.x / maxf(absf(u.x), 0.001), d.y / maxf(absf(u.y), 0.001)); return rendu.camera + u * k * randf_range(1.0, 1.15)
func compter_degats(src: String, d: float) -> void: stats[src] = stats.get(src, 0.0) + d
func annoncer(t: String, s: String, c: Color) -> void: hud.annonces.append({"t": t, "s": s, "c": c, "a": 0.0})
func vibrer(ms: int) -> void: if secousses_ok and OS.has_feature("mobile"): Input.vibrate_handheld(ms)

func gagner_xp(v: int, x: float, y: float) -> void:
	xp += maxi(roundi(v * joueur.savoir + randf_range(-0.49, 0.49)), 1); sons.jouer("gemme", randf_range(0.95, 1.25)); effets.etincelle(x, y, randf_range(-60, 60), -90.0, Butin.teinte(v), 9.0, 0.3)
	while xp >= Donnees.xp_pour(niveau): xp -= Donnees.xp_pour(niveau); niveau += 1; arbre.points += 2 if niveau % 5 == 0 else 1; a_ouvrir = true; sons.jouer("niveau"); effets.anneau(joueur.pos.x, joueur.pos.y, 260.0, 0.6, Color(1.0, 0.75, 0.35), 1.5)
func ramasser(o: Dictionary) -> void:
	if o.g == "coeur": joueur.soigner(30.0); sons.jouer("carte", 1.3); effets.anneau(joueur.pos.x, joueur.pos.y, 90.0, 0.5, Color(1.0, 0.25, 0.35), 1.3)
	elif o.g == "aimant": butin.tout_attirer(); sons.jouer("carte", 0.9); effets.anneau(joueur.pos.x, joueur.pos.y, 420.0, 0.7, Color(0.35, 0.6, 1.0), 1.3)
	else:
		var t := stuff.tirer(stuff.niveau_butin(), joueur.flair + temps / 1800.0, o.get("m", 0)); stuff.ajouter(t); effets.explosion(o.x, o.y, 100.0, Stuff.COULEURS[t.r], 0.6)
		if t.r >= 3: tresor = t; etat = COFFRE; _lacher(); rendu.eteindre(true); hud.changer()
		else: sons.jouer("coffre", 1.0 + 0.12 * t.r); hud.trouvailles.append({"o": t, "a": 0.0})

func sur_mort(i: int) -> void:
	var x := monstres.px[i]; var y := monstres.py[i]; var d: Dictionary = Donnees.MONSTRES[monstres.genre[i]]; victimes += 1
	if monstres.elite[i] == 2: boss.tomber(); arret = 0.12; lenteur = 0.25; sons.jouer("comete", 0.6); return
	rendu.ajouter_cadavre(i); butin.poser(x, y, d.xp * (10 if monstres.elite[i] == 1 else 1)); sons.jouer("mort", randf_range(0.8, 1.2))
	if effets.n_part_libre() > 120: effets.gerbe(x, y - 14.0, 4, d.lueur, 170.0, 8.0, 0.45)
	if monstres.elite[i] == 1:
		butin.objet("coffre", x, y); if joueur.a("chasseur") and randf() < 0.6: butin.objet("coffre", x + 70.0, y + 10.0)
		effets.explosion(x, y, 95.0, d.lueur, 1.0); arret = 0.05
	if joueur.a("vampire"): joueur.soigner(0.3)
	if joueur.a("frenesie"): joueur.elan = minf(joueur.elan + 0.02, 0.35)
	if monstres.elite[i] == 0 and randf() < 0.0035: butin.objet("coeur", x, y)
	elif randf() < 0.0011: butin.objet("aimant", x, y)
func boss_vaincu(p: Vector2) -> void:
	rois += 1; effets.explosion(p.x, p.y - 100.0, 420.0, Color(1.0, 0.6, 0.25), 2.0); effets.onde(p.x, p.y, 1000.0, 1.0); sons.jouer("fin"); sons.jouer_musique("nuit"); butin.tout_attirer(); joueur.soigner(60.0)
	for i in range(monstres.n - 1, -1, -1): monstres.vie[i] = 0.0
	for i in 3: butin.objet("coffre", p.x + (i - 1) * 90.0, p.y + absf(i - 1) * 20.0, 3 if i == 1 else 2)
	annoncer("Le Roi creux est tombé", "La nuit continue sans fin", Color(1.0, 0.75, 0.35)); _prochain_roi = temps + 300.0; _sauver_record()

func encercler(nb: int, r: float) -> void:
	for i in nb: var a := TAU * i / nb; var x := joueur.pos.x + cos(a) * r; var y := joueur.pos.y + sin(a) * r; monstres.ajouter(_tirer_genre(), x, y, vie_mult()); effets.lancer(Effets.BOULE, x, y, 0, 0, 70, 70, Color(0.6, 0.2, 1.0), 0.4, 60)
func vie_mult() -> float: var m := temps / 60.0; return (1.0 + 0.16 * m + 0.05 * m * m) * pow(1.2, maxf(m - 8.0, 0.0))
func _tirer_genre() -> int:
	var m := temps / 60.0; var tot := 0.0; var w := []
	for i in 8: var d: Dictionary = Donnees.MONSTRES[i]; var p: float = 0.0 if m < d.entree else d.poids * minf((m - d.entree) * 0.6 + 0.4, 1.0) * (1.0 if i > 0 else maxf(1.0 - m * 0.07, 0.2)); w.append(p); tot += p
	var x := randf() * tot
	for i in 8:
		x -= w[i]
		if x <= 0.0 and w[i] > 0.0: return i
	return 0
func _vagues(dt: float) -> void:
	var m := temps / 60.0; var cible := minf(24.0 + 15.0 * m + 6.0 * sin(m * 3.1), 250.0) * (0.35 if boss.actif else 1.0); _apparition += dt * (3.0 + cible * 0.2) if monstres.n < cible else 0.0
	while _apparition >= 1.0: _apparition -= 1.0; var p := point_hors_ecran(); if monstres.n < cible: monstres.ajouter(_tirer_genre(), p.x, p.y, vie_mult())
	if boss.actif: return
	if temps > _elite: _elite += maxf(62.0 - m * 1.3, 32.0); var p := point_hors_ecran(); if monstres.ajouter(_tirer_genre(), p.x, p.y, vie_mult(), 1) >= 0: annoncer("", "Une élite rôde", Color(1.0, 0.7, 0.3)); sons.jouer("boss", 1.8, -8.0)
	if temps > _nuee:
		_nuee += randf_range(48.0, 70.0); var k := 3 if randf() < 0.6 and m > 1.0 else 0
		if randf() < 0.45: encercler(int(10 + m * 1.6), 400.0)
		else:
			var p := point_hors_ecran()
			for i in int(12 + m * 2.0): monstres.ajouter(k, p.x + randf_range(-110, 110), p.y + randf_range(-110, 110), vie_mult())
	if temps > _prochain_roi: _prochain_roi = 1e9; boss.appeler(); sons.jouer_musique("roi")

# Un pas de jeu complet. Utilise aussi par les parties automatiques.
func etape(dt: float) -> void:
	effets.debut_image(); temps += dt / RYTHME; joueur.avancer(dt, _direction()); rayon_monde = rendu.demi.length() + 420.0; _vagues(dt); monstres.ranger(); sorts.avancer(dt); projectiles.avancer(dt); boss.avancer(dt); monstres.avancer(dt); tirs_ennemis.avancer(dt); butin.avancer(dt); effets.avancer(dt)

var _mesure := false; var _cout := 0; var _nb_cout := 0
func _process(dt_reel: float) -> void:
	if not _mesure: _image(dt_reel); return
	var a := Time.get_ticks_usec(); _image(dt_reel); _cout += Time.get_ticks_usec() - a; _nb_cout += 1
func _image(dt_reel: float) -> void:
	# Si le telephone peine, on fait plusieurs pas par image au lieu de ralentir l'action.
	var dt := minf(dt_reel, 0.1); horloge += dt; rendu.ajuster(); effets.debut_image()
	if arret > 0.0: arret -= dt_reel; dt *= 0.08
	lenteur = move_toward(lenteur, 1.0, dt_reel * 0.35); dt *= lenteur * RYTHME
	if etat == JEU:
		var pas := maxi(int(ceil(dt / 0.045)), 1)
		for k in pas:
			etape(dt / pas)
			if etat != JEU: break
		if a_ouvrir and etat == JEU and boss.fin < 0.0: a_ouvrir = false; if arbre_auto and arbre.points > 0: ouvrir_arbre()
		rendu.adapter(dt_reel)
	elif etat == MENU: joueur.avancer(dt, Vector2.from_angle(horloge * 0.12) * 0.3); _roder(dt)
	elif etat == MORT: monstres.ranger(); monstres.avancer(dt * 0.4)
	if etat == MENU or etat == MORT: effets.avancer(dt)
	var but := joueur.pos + Vector2(0, -20) + joueur.vit * 0.12; rendu.camera = rendu.camera.lerp(but, 1.0 - exp(-dt_reel * 6.0))
	if etat != JEU: _dessiner_fige()
	butin.dessiner(); projectiles.dessiner(); tirs_ennemis.dessiner()
	rendu.fondu = move_toward(rendu.fondu, 0.0, dt_reel * 1.4); rendu.flou = move_toward(rendu.flou, 0.85 if etat == PAUSE else 0.55 if etat == MORT else 0.0, dt_reel * 5.0); var p := joueur.vie / joueur.vie_max; rendu.danger = lerpf(rendu.danger, clampf((0.38 - p) * 3.0, 0.0, 1.0) if etat == JEU else 0.0, 0.08)
	rendu.dessiner(dt if etat == JEU or etat == MORT else 0.0)
# Au menu, la horde rode a la limite de la lumiere.
func _roder(dt: float) -> void:
	while monstres.n < 34: var a := randf() * TAU; var r := randf_range(300.0, 620.0); monstres.ajouter([0, 0, 1, 1, 3, 2, 5, 4, 6][monstres.n % 9], joueur.pos.x + cos(a) * r, joueur.pos.y + sin(a) * r, 1.0)
	for i in monstres.n:
		var d := Vector2(monstres.px[i], monstres.py[i]) - joueur.pos; var l := d.length(); var but := 255.0 + float((monstres.uid[i] * 73) % 260); var u := d / maxf(l, 1.0); var v := u * clampf(but - l, -70.0, 60.0) + Vector2(-u.y, u.x) * (24.0 if monstres.uid[i] % 2 == 0 else -24.0); monstres.px[i] += v.x * dt; monstres.py[i] += v.y * dt; monstres.phase[i] = fmod(monstres.phase[i] + dt * 6.0, 8.0); monstres.sens[i] = -1.0 if d.x > 0.0 else 1.0
func _dessiner_fige() -> void:
	if etat == PAUSE: sorts.avancer(0.0)

func ouvrir_arbre() -> void:
	if etat != JEU and etat != PAUSE: return
	retour = etat; etat = ARBRE; _lacher(); rendu.eteindre(true); hud.changer()
func fermer_arbre() -> void:
	if etat != ARBRE or arbre.depart: return
	etat = retour; rendu.eteindre(false); joueur.invul = maxf(joueur.invul, 0.8); hud.changer()
	if retour == JEU and temps <= 0.0: rendu.fondu = 1.0; annoncer("La nuit s'ouvre", "Survis jusqu'au Roi creux", Color(0.6, 0.75, 1.0))
func fermer_coffre(equiper: bool) -> void:
	if etat != COFFRE: return
	if equiper: stuff.equiper(tresor)
	tresor = {}; etat = JEU; rendu.eteindre(false); joueur.invul = maxf(joueur.invul, 0.8); hud.changer()
func ouvrir_stuff() -> void: if etat == MENU or etat == MORT: retour = etat; etat = STUFF; rendu.eteindre(true); hud.changer()
func fermer_stuff() -> void: if etat == STUFF: etat = retour; rendu.eteindre(false); hud.changer()
func pause() -> void: if etat == JEU: etat = PAUSE; _lacher(); hud.changer()
func reprendre() -> void: if etat == PAUSE: etat = JEU; hud.changer()
func mourir() -> void:
	if joueur.a("phenix") and not _phenix: _phenix = true; releve = false; var r := releve; se_relever(); releve = r; annoncer("Phénix !", "Tu renais de tes cendres", Color(1.0, 0.6, 0.2)); return
	etat = MORT; _lacher(); sons.jouer("fin", 0.7); lenteur = 0.2; effets.explosion(joueur.pos.x, joueur.pos.y, 200.0, Color(1.0, 0.25, 0.15), 1.5); _sauver_record(); hud.changer()
func se_relever() -> void:
	if releve: return
	releve = true; joueur.vie = joueur.vie_max * 0.6; joueur.invul = 3.0; etat = JEU; hud.changer(); effets.explosion(joueur.pos.x, joueur.pos.y, 380.0, Color(1.0, 0.75, 0.35), 2.0); tirs_ennemis.vider(); sons.jouer("fusion")
	for i in monstres.n: var d := Vector2(monstres.px[i], monstres.py[i]) - joueur.pos; if d.length() < 420.0 and monstres.elite[i] < 2: monstres.vie[i] -= 400.0 * vie_mult() * 0.2; monstres.kx[i] += d.normalized().x * 900.0; monstres.ky[i] += d.normalized().y * 900.0
func menu() -> void:
	if OS.has_feature("web") and JavaScriptBridge.pwa_needs_update(): JavaScriptBridge.pwa_update(); return
	reinitialiser(); etat = MENU; rendu.fondu = 1.0; sons.jouer_musique("nuit"); hud.changer()

# --- Un seul pouce : on pose le doigt n'importe ou, il devient le centre du joystick -------------
func _direction() -> Vector2:
	if auto_dir != null: return auto_dir
	var k := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	return k.normalized() if k != Vector2.ZERO else _dir
func _lacher() -> void: _doigt = -1; _dir = Vector2.ZERO
func joystick() -> Array: return [_doigt >= 0, _base, _bout]
func _input(e: InputEvent) -> void:
	if hud.ecran_actif() and hud.entree_ecran(e): return
	if e is InputEventScreenTouch:
		if e.pressed:
			if hud.appuyer(e.position): return
			if etat == JEU and _doigt < 0: _doigt = e.index; _base = e.position; _bout = e.position; _dir = Vector2.ZERO
		elif e.index == _doigt: _lacher()
		if not e.pressed: hud.relacher(e.position)
	elif e is InputEventScreenDrag and e.index == _doigt and etat == JEU:
		_bout = e.position; var d := _bout - _base; var r := 74.0
		if d.length() > r: _base = _bout - d.normalized() * r; d = _bout - _base
		_dir = d / r if d.length() > 9.0 else Vector2.ZERO
		if _dir.length() > 0.35: _dir = _dir.normalized()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE or e.keycode == KEY_P:
			if etat == JEU: pause()
			elif etat == PAUSE: reprendre()
func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT or q == NOTIFICATION_WM_GO_BACK_REQUEST or q == NOTIFICATION_APPLICATION_PAUSED: if is_node_ready() and auto_dir == null: pause()

func _sauver_record() -> void: record.temps = maxf(record.temps, temps); record.victimes = maxi(record.victimes, victimes); record.rois = maxi(record.rois, rois); record.niveau = maxi(record.niveau, niveau); sauver()
func sauver() -> void:
	var f := ConfigFile.new()
	for k in record: f.set_value("record", k, record[k])
	f.set_value("options", "son", son_ok); f.set_value("options", "secousses", secousses_ok); f.set_value("options", "chiffres", montrer_chiffres); f.set_value("options", "arbre_auto", arbre_auto); f.set_value("arbre", "connus", PackedStringArray(arbre.connus.keys())); f.set_value("stuff", "sac", stuff.sac); f.set_value("stuff", "equipe", stuff.equipe); f.set_value("stuff", "poussiere", stuff.poussiere); f.save("user://noctambre.cfg")
func _charger() -> void:
	var f := ConfigFile.new()
	if f.load("user://noctambre.cfg") != OK: return
	for k in record: record[k] = f.get_value("record", k, record[k])
	son_ok = f.get_value("options", "son", true); secousses_ok = f.get_value("options", "secousses", true); montrer_chiffres = f.get_value("options", "chiffres", true); arbre_auto = f.get_value("options", "arbre_auto", true); stuff.sac = f.get_value("stuff", "sac", []); stuff.equipe = f.get_value("stuff", "equipe", {}); stuff.poussiere = f.get_value("stuff", "poussiere", 0)
	for k in f.get_value("arbre", "connus", PackedStringArray()): if Arbre.PAR_ID.has(k): arbre.connus[k] = true

# Mesure de vitesse, seulement sur un serveur local (essai automatique avant publication).
func _essai_web() -> void:
	var q := str(JavaScriptBridge.eval("location.hostname=='localhost'?location.search:''", true))
	if not q.begins_with("?mesure"): return
	await get_tree().create_timer(1.0).timeout; commencer(); _mesure = true; rendu._attente = 1e9; arbre.depart = false; arbre_auto = false; fermer_arbre()
	for id in ["fleche", "comete", "nova", "foudre"]: sorts.apprendre(id)
	sorts.pris.fleche.dir = {"volee": 3, "rupture": 3}; sorts.pris.fleche.fusion = ["rupture+volee"]; sorts.pris.comete.dir = {"pluie": 3}; sorts.pris.nova.dir = {"epines": 3, "blizzard": 2}; temps = 600.0; niveau = 30
	await get_tree().create_timer(1.5).timeout; joueur.pos += Vector2(4000, 2500); rendu.camera = joueur.pos # loin du depart : rien ne doit disparaitre
	for k in 60: joueur.vie = joueur.vie_max; xp = 0; etape(0.03) # la foule arrive avant la premiere mesure
	_cout = 0; _nb_cout = 0
	for k in 6:
		joueur.vie = joueur.vie_max * 9.0; xp = -99999; _elite = 1e9; butin.objets.clear(); await get_tree().create_timer(3.0).timeout
		print("MESURE scripts %.2f ms par image, monstres %d, effets %d" % [_cout / 1000.0 / maxi(_nb_cout, 1), monstres.n, effets.np]); _cout = 0; _nb_cout = 0
