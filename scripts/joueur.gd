class_name Joueur
extends RefCounted
var g
var pos := Vector2.ZERO; var vit := Vector2.ZERO; var regard := Vector2.RIGHT; var sens := 1.0
var vie := 100.0; var vie_max := 100.0; var puissance := 1.0; var hate := 1.0; var aire := 1.0; var critique := 0.05; var vitesse := 212.0; var aimant := 120.0; var regen := 0.0
var invul := 0.0; var eclat := 0.0; var geste := 0.0; var marche := 0.0; var allure := 0.0; var dernier := ""

func _init(jeu) -> void: g = jeu

func vider() -> void:
	pos = Vector2.ZERO; vit = Vector2.ZERO; recalculer({}); vie = vie_max; invul = 0.0; eclat = 0.0

func recalculer(p: Dictionary) -> void:
	puissance = 1.0 + 0.12 * p.get("puissance", 0); hate = 1.0 + 0.087 * p.get("hate", 0); aire = 1.0 + 0.12 * p.get("ampleur", 0); vie_max = 100.0 + 20.0 * p.get("vitalite", 0)
	vitesse = 212.0 * (1.0 + 0.08 * p.get("foulee", 0)); aimant = 120.0 * (1.0 + 0.35 * p.get("aimant", 0)); critique = 0.05 + 0.08 * p.get("chance", 0); regen = 0.6 * p.get("seve", 0)

func soigner(v: float) -> void: vie = minf(vie + v, vie_max)
func lancer_sort() -> void: geste = 1.0

func toucher(d: float, x: float, y: float, qui := "") -> void:
	if invul > 0.0 or g.etat != g.JEU: return
	if g.sorts.bloquer(x, y): invul = 0.6; g.sons.jouer("carte", 0.8); return
	vie -= d * g.durete(); invul = 0.5; eclat = 1.0; dernier = qui; g.effets.secousse = minf(g.effets.secousse + 0.45, 1.0); g.effets.onde(pos.x, pos.y, 150.0, 0.4); g.effets.gerbe(pos.x, pos.y - 20.0, 12, Color(1.0, 0.15, 0.12), 260.0, 9.0, 0.5); g.sons.jouer("touche", randf_range(0.9, 1.1)); g.arret = 0.07; g.vibrer(35)
	if vie <= 0.0: vie = 0.0; g.mourir()

func avancer(dt: float, dir: Vector2) -> void:
	invul = maxf(invul - dt, 0.0); eclat = maxf(eclat - dt * 4.0, 0.0); geste = maxf(geste - dt * 5.0, 0.0); vie = minf(vie + regen * dt, vie_max)
	vit = vit.lerp(dir * vitesse, minf(dt * 14.0, 1.0)); pos += vit * dt; allure = lerpf(allure, clampf(vit.length() / 150.0, 0.0, 1.0), minf(dt * 10.0, 1.0)); marche += dt * (3.0 + 9.0 * allure)
	if dir.length() > 0.2: regard = dir.normalized()
	if absf(dir.x) > 0.12: sens = signf(dir.x)
