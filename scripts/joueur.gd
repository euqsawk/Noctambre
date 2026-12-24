class_name Joueur
extends RefCounted
var g
var pos := Vector2.ZERO; var vit := Vector2.ZERO; var regard := Vector2.RIGHT; var sens := 1.0
var vie := 100.0; var vie_max := 100.0; var puissance := 1.0; var vive := 1.0; var hate := 1.0; var aire := 1.0; var critique := 0.05; var critdeg := 2.0; var vitesse := 212.0; var aimant := 120.0; var regen := 0.0; var armure := 0.0; var savoir := 1.0; var flair := 0.0
var invul := 0.0; var eclat := 0.0; var geste := 0.0; var marche := 0.0; var allure := 0.0; var dernier := ""; var elan := 0.0
var b := {}; var cles := {}; var bourreau := false; var orage := false; var _cara := 0.0; var _maree := 0.0; var _pas := 0.0; var _aura := 0.0

func _init(jeu) -> void: g = jeu
func vider() -> void: pos = Vector2.ZERO; vit = Vector2.ZERO; invul = 0.0; eclat = 0.0; elan = 0.0; _cara = 0.0; _maree = 20.0
func a(cle: String) -> bool: return cles.has(cle)

# b = somme des bonus de l'arbre et du stuff
func recalculer(bonus: Dictionary) -> void:
	b = bonus; cles = bonus.cles; var avant := vie_max; puissance = 1.0 + b.get("deg", 0.0); hate = 1.0 + b.get("hate", 0.0); aire = 1.0 + b.get("aire", 0.0); vie_max = maxf((100.0 + b.get("vie", 0.0)) * (0.6 if a("verre") else 1.0), 20.0); vitesse = 212.0 * (1.0 + b.get("vitesse", 0.0)); aimant = 120.0 * (1.0 + b.get("aimant", 0.0)); critique = 0.05 + b.get("crit", 0.0); critdeg = 2.0 + b.get("critdeg", 0.0); regen = b.get("regen", 0.0); armure = minf(b.get("armure", 0.0), 0.65); savoir = 1.0 + b.get("xp", 0.0); flair = b.get("butin", 0.0)
	vie = clampf(vie + maxf(vie_max - avant, 0.0), 0.0, vie_max); bourreau = a("bourreau"); orage = a("orage"); vive = puissance
func soigner(v: float) -> void: vie = minf(vie + v, vie_max)
func lancer_sort() -> void: geste = 1.0

func toucher(d: float, x: float, y: float, qui := "") -> void:
	if invul > 0.0 or g.etat != g.JEU: return
	if a("carapace") and _cara <= 0.0: _cara = 12.0; invul = 0.6; g.sons.jouer("carte", 0.7); g.effets.anneau(pos.x, pos.y, 110.0, 0.4, Color(0.5, 1.0, 0.45), 1.5); return
	if g.sorts.bloquer(x, y): invul = 0.6; g.sons.jouer("carte", 0.8); return
	vie -= d * g.durete() * (1.0 - armure); invul = 0.5; eclat = 1.0; dernier = qui; g.effets.secousse = minf(g.effets.secousse + 0.45, 1.0); g.effets.onde(pos.x, pos.y, 150.0, 0.4); g.effets.gerbe(pos.x, pos.y - 20.0, 12, Color(1.0, 0.15, 0.12), 260.0, 9.0, 0.5); g.sons.jouer("touche", randf_range(0.9, 1.1)); g.arret = 0.07; g.vibrer(35)
	if a("epines"): g.sorts.explosion(pos.x, pos.y, 130.0, 20.0 + 6.0 * g.niveau, "epines", Color(0.45, 1.0, 0.35))
	if vie <= 0.0: vie = 0.0; g.mourir()

func avancer(dt: float, dir: Vector2) -> void:
	invul = maxf(invul - dt, 0.0); eclat = maxf(eclat - dt * 4.0, 0.0); geste = maxf(geste - dt * 5.0, 0.0); vie = minf(vie + regen * dt, vie_max)
	vit = vit.lerp(dir * vitesse, minf(dt * 14.0, 1.0)); pos += vit * dt; allure = lerpf(allure, clampf(vit.length() / 150.0, 0.0, 1.0), minf(dt * 10.0, 1.0)); marche += dt * (3.0 + 9.0 * allure)
	if dir.length() > 0.2: regard = dir.normalized()
	if absf(dir.x) > 0.12: sens = signf(dir.x)
	if g.etat != g.JEU or cles.is_empty(): return
	# Points cles et pouvoirs legendaires
	elan = maxf(elan - dt * 0.09, 0.0); _cara -= dt; vive = puissance * (1.0 + 0.8 * (1.0 - vie / vie_max) if a("berserk") else 1.0)
	if a("maree"):
		_maree -= dt
		if _maree <= 0.0: _maree = 20.0; g.butin.tout_attirer(); g.effets.anneau(pos.x, pos.y, 420.0, 0.7, Color(0.35, 0.6, 1.0), 1.2)
	if a("trainee") and allure > 0.5:
		_pas -= dt
		if _pas <= 0.0: _pas = 0.22; g.sorts.feux.append({"x": pos.x, "y": pos.y + 4.0, "r": 40.0, "t": 2.0, "c": 0.0, "deg": 3.0 + 0.5 * g.niveau})
	if a("aura"):
		g.effets.poser(Effets.FEU_SOL, pos.x, pos.y, 0.0, 285.0, 230.0, Color(1.0, 0.4, 0.1, 0.42), 0.0, 3.0, 0.0, true); _aura -= dt
		if _aura <= 0.0: _aura = 0.4; for j in g.monstres.dans_cercle(pos.x, pos.y, 125.0): g.monstres.blesser(j, 4.0 + 0.7 * g.niveau, "aura")
