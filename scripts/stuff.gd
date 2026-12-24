class_name Stuff
extends RefCounted
# Le stuff : six emplacements, cinq raretes, un sac garde a vie.
const PLACES := ["tete", "torse", "mains", "pieds", "arme", "bijou"]
const NOM_PLACE := {"tete": "Tête", "torse": "Torse", "mains": "Mains", "pieds": "Pieds", "arme": "Arme", "bijou": "Bijou"}
const RARETES := ["Commun", "Magique", "Rare", "Épique", "Légendaire"]
const COULEURS := [Color(0.72, 0.72, 0.8), Color(0.34, 0.62, 1.0), Color(1.0, 0.82, 0.25), Color(0.76, 0.42, 1.0), Color(1.0, 0.46, 0.14)]
const POIDS := [44.0, 32.0, 16.5, 6.0, 1.5]
const FORCE := [1.0, 1.25, 1.5, 1.85, 2.3]
const NB := [1, 2, 3, 4, 4]
const PLAGES := {"deg": [0.04, 0.07], "hate": [0.03, 0.05], "aire": [0.04, 0.07], "vie": [9.0, 16.0], "vitesse": [0.02, 0.04], "aimant": [0.1, 0.2], "crit": [0.02, 0.04], "regen": [0.2, 0.4], "armure": [0.02, 0.035], "xp": [0.03, 0.06], "butin": [0.05, 0.1], "critdeg": [0.08, 0.16]}
const MAJEURE := {"tete": ["crit", "xp"], "torse": ["vie", "armure"], "mains": ["hate", "critdeg"], "pieds": ["vitesse", "aimant"], "arme": ["deg"], "bijou": ["aire", "butin"]}
const BASES := {"tete": ["Bonnet", "Chapeau", "Chapeau", "Couvre-chef", "Couronne"], "torse": ["Tunique", "Robe", "Robe", "Manteau", "Armure"], "mains": ["Mitaines", "Gants", "Gants", "Gantelets", "Poings"], "pieds": ["Sabots", "Bottes", "Bottes", "Bottines", "Grandes bottes"], "arme": ["Bâton", "Bâton", "Crosse", "Sceptre", "Grand bâton"], "bijou": ["Breloque", "Pendentif", "Amulette", "Talisman", "Relique"]}
const FINS := {"deg": "de force", "hate": "de hâte", "aire": "d'ampleur", "vie": "de vie", "vitesse": "du vent", "aimant": "d'aimant", "crit": "du faucon", "regen": "de sève", "armure": "d'écorce", "xp": "du savant", "butin": "du chanceux", "critdeg": "du bourreau"}
# Pouvoirs legendaires : [emplacement, nom, texte]
const LEGENDES := {
	"etoile": ["tete", "Couronne de l'étoile filante", "Tu commences chaque partie avec 4 points de plus"], "berserk": ["tete", "Cornes de l'ogre", "Plus ta vie est basse, plus tu frappes fort"], "epines": ["torse", "Carapace de ronces", "Les monstres qui te touchent explosent"], "aura": ["torse", "Manteau de braise", "Tu brûles tout ce qui s'approche"],
	"echo": ["mains", "Gants du double écho", "Tes sorts ont 18 % de chances de partir deux fois"], "orage": ["mains", "Poings d'orage", "Tes coups déclenchent parfois une décharge"], "trainee": ["pieds", "Bottes de comète", "Tu laisses une traînée de feu derrière toi"], "maree": ["pieds", "Bottes de la grande marée", "Toute l'expérience vient à toi toutes les 20 secondes"],
	"bourreau": ["arme", "Faux du dernier souffle", "Achève les monstres sous 15 % de vie"], "frenesie": ["arme", "Bâton de la frénésie", "Chaque monstre tué accélère tes sorts"], "phenix": ["bijou", "Plume de phénix", "Tu renais une fois par partie"], "vampire": ["bijou", "Larme du vampire", "Chaque monstre tué rend un peu de vie"]}
const SAC_MAX := 60
var g; var sac: Array = []; var equipe := {}; var poussiere := 0; var trouves: Array = []
func _init(jeu) -> void: g = jeu
func vider() -> void: trouves.clear()

func tirer(niv: int, chance: float, mini_rar := 0) -> Dictionary:
	var w := []; var tot := 0.0
	for r in 5: var p: float = 0.0 if r < mini_rar else POIDS[r] * (1.0 if r < 2 else 1.0 + chance * (0.6 + 0.3 * r)); w.append(p); tot += p
	var x := randf() * tot; var rar := 4
	for r in 5:
		x -= w[r]
		if x <= 0.0 and w[r] > 0.0: rar = r; break
	return creer(PLACES[randi() % 6], rar, niv)
func creer(place: String, rar: int, niv: int, pouvoir := "") -> Dictionary:
	var o := {"p": place, "r": rar, "n": niv, "a": [], "u": "", "plus": 0, "neuf": true, "k": randi()}; var dispo: Array = PLAGES.keys(); var maj: String = MAJEURE[place].pick_random()
	if rar == 4:
		var l := []
		for u in LEGENDES: if LEGENDES[u][0] == place: l.append(u)
		o.u = pouvoir if pouvoir != "" else l.pick_random()
	for i in NB[rar]:
		var c: String = maj if i == 0 else dispo.pick_random(); dispo.erase(c); var pl: Array = PLAGES[c]; var v: float = randf_range(pl[0], pl[1]) * FORCE[rar] * (1.0 + 0.05 * (niv - 1)) * (1.5 if i == 0 else 1.0)
		if rar >= 2 and i == NB[rar] - 1 and randf() < 0.55: c = "deg_" + Donnees.SORTS.keys().pick_random(); v = randf_range(0.08, 0.14) * FORCE[rar] * (1.0 + 0.05 * (niv - 1))
		o.a.append([c, v])
	o.nom = LEGENDES[o.u][1] if o.u != "" else BASES[place][rar] + " " + FINS[maj]; return o
static func valeur(o: Dictionary, i: int) -> float: return o.a[i][1] * (1.0 + 0.1 * o.plus)
static func score(o: Dictionary) -> float:
	var s := 6.0 if o.u != "" else 0.0
	for i in o.a.size(): var k: String = o.a[i][0]; s += valeur(o, i) / (0.055 if k.begins_with("deg_") else (PLAGES[k][0] + PLAGES[k][1]) * 0.5)
	return s
func ajouter(o: Dictionary) -> bool:
	trouves.append(o)
	if sac.size() >= SAC_MAX: # sac plein : le moins bon objet non equipe part en poussiere
		var pire := -1; var s := 1e9
		for i in sac.size(): if score(sac[i]) < s: s = score(sac[i]); pire = i
		if score(o) < s: poussiere += gain(o); return false
		poussiere += gain(sac[pire]); sac.remove_at(pire)
	sac.append(o); g.sauver(); return true
static func gain(o: Dictionary) -> int: return [2, 5, 14, 45, 140][o.r] + o.plus * 8
static func cout(o: Dictionary) -> int: return int([6, 10, 18, 32, 50][o.r] * pow(1.42, o.plus))
func equiper(o: Dictionary) -> void:
	sac.erase(o); if equipe.has(o.p): sac.append(equipe[o.p])
	equipe[o.p] = o; o.neuf = false; g.recalculer(); g.sauver()
func retirer(place: String) -> void: if equipe.has(place) and sac.size() < SAC_MAX: sac.append(equipe[place]); equipe.erase(place); g.recalculer(); g.sauver()
func recycler(o: Dictionary) -> void: if sac.has(o): sac.erase(o); poussiere += gain(o); g.sauver()
func ameliorer(o: Dictionary) -> bool:
	if o.plus >= 10 or poussiere < cout(o): return false
	poussiere -= cout(o); o.plus += 1; g.recalculer(); g.sauver(); return true
func bonus() -> Dictionary:
	var b := {"cles": {}}
	for p in equipe:
		var o: Dictionary = equipe[p]
		for i in o.a.size(): b[o.a[i][0]] = b.get(o.a[i][0], 0.0) + valeur(o, i)
		if o.u != "": b.cles[o.u] = true
	return b
func niveau_butin() -> int: return 1 + int(g.temps / 120.0) + g.rois * 3
