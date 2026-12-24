class_name Donnees
# Toutes les donnees de jeu : sorts, directions, fusions, passifs, monstres.
# Regle des builds : un sort accepte 2 directions sur 4. Deux directions au rang 3 ouvrent leur fusion.

const MAX_SORTS := 4
const MAX_PASSIFS := 4
const DIRECTIONS_PAR_SORT := 2
const RANG_MAX := 3

const SORTS := {
	"fleche": {"nom": "Flèche d'ambre", "couleur": Color(1.0, 0.6, 0.18), "icone": 0, "degats": 14.0, "delai": 0.85,
		"desc": "Part tout droit vers l'ennemi le plus proche.",
		"dir": {
			"volee": {"nom": "Volée", "rangs": ["+1 flèche par tir", "+1 flèche par tir", "+2 flèches, et un tir sur quatre part en cercle"]},
			"traque": {"nom": "Traque", "rangs": ["Les flèches se guident vers les ennemis", "Guidage plus vif, et 1 rebond vers une autre cible", "Un ennemi tué libère un éclat guidé"]},
			"celerite": {"nom": "Célérité", "rangs": ["Vitesse +40 %, traverse 1 ennemi", "Traverse 2 ennemis de plus, dégâts +25 %", "Traverse tout, dégâts +12 % par ennemi percé"]},
			"rupture": {"nom": "Rupture", "rangs": ["La flèche explose à l'impact", "Explosion plus large qui enflamme", "L'explosion projette 4 éclats"]}},
		"fusions": {"celerite+rupture": "Lance solaire", "celerite+traque": "Regard du faucon", "celerite+volee": "Averse d'ambre", "rupture+traque": "Essaim de braises", "rupture+volee": "Barrage d'aurore", "traque+volee": "Meute dorée"}},
	"lames": {"nom": "Couronne spectrale", "couleur": Color(0.62, 0.45, 1.0), "icone": 1, "degats": 15.0, "delai": 0.0,
		"desc": "Des lames tournent autour de toi.",
		"dir": {
			"multitude": {"nom": "Multitude", "rangs": ["+1 lame", "+1 lame", "+2 lames sur un second anneau inversé"]},
			"maree": {"nom": "Marée", "rangs": ["Les lames s'éloignent et reviennent", "Portée +35 %", "À pleine portée, les dégâts doublent"]},
			"envol": {"nom": "Envol", "rangs": ["Toutes les 4 s, les lames fusent vers les ennemis", "Toutes les 2,5 s, et elles percent", "Chaque lame lancée explose au retour"]},
			"givre": {"nom": "Morsure", "rangs": ["Les lames ralentissent de 30 %", "Ralentissent de 50 %", "Un ennemi ralenti touché 4 fois est gelé"]}},
		"fusions": {"envol+givre": "Valse polaire", "envol+maree": "Ressac", "envol+multitude": "Nuée de faux", "givre+maree": "Mer de glace", "givre+multitude": "Couronne d'hiver", "maree+multitude": "Astrolabe"}},
	"foudre": {"nom": "Foudre captive", "couleur": Color(0.4, 0.72, 1.0), "icone": 2, "degats": 24.0, "delai": 1.5,
		"desc": "Frappe un ennemi au hasard près de toi.",
		"dir": {
			"chaine": {"nom": "Chaîne", "rangs": ["Saute sur 2 ennemis", "Saute sur 2 ennemis de plus", "Se divise en deux à chaque saut"]},
			"tempete": {"nom": "Tempête", "rangs": ["+1 éclair", "+1 éclair", "+2 éclairs, délai -20 %"]},
			"surcharge": {"nom": "Surcharge", "rangs": ["La cible explose en étincelles", "Étourdit 0,6 s", "Un ennemi tué relance un éclair"]},
			"pylone": {"nom": "Pylône", "rangs": ["Laisse un pylône qui frappe pendant 4 s", "Le pylône frappe deux fois plus vite", "Les pylônes se relient par un arc mortel"]}},
		"fusions": {"chaine+pylone": "Réseau vivant", "chaine+surcharge": "Réaction en chaîne", "chaine+tempete": "Colère du ciel", "pylone+surcharge": "Champ de mines", "pylone+tempete": "Forêt d'éclairs", "surcharge+tempete": "Orage noir"}},
	"comete": {"nom": "Comète", "couleur": Color(1.0, 0.32, 0.14), "icone": 3, "degats": 40.0, "delai": 2.8,
		"desc": "Une comète s'écrase sur un groupe d'ennemis.",
		"dir": {
			"brasier": {"nom": "Brasier", "rangs": ["Laisse un sol en feu 3 s", "Le feu dure 5 s et s'élargit", "Un ennemi mort dans le feu l'étend"]},
			"pluie": {"nom": "Pluie", "rangs": ["+1 comète plus petite", "+2 comètes plus petites", "+3 comètes, délai -20 %"]},
			"titan": {"nom": "Titan", "rangs": ["Zone +35 %, dégâts +30 %", "Zone +35 %, repousse fort", "Une onde de choc balaie tout l'écran"]},
			"gouffre": {"nom": "Gouffre", "rangs": ["Attire les ennemis avant l'impact", "Attire plus fort et plus loin", "Laisse un trou noir pendant 2 s"]}},
		"fusions": {"brasier+gouffre": "Gueule de l'enfer", "brasier+pluie": "Apocalypse", "brasier+titan": "Soleil mourant", "gouffre+pluie": "Constellation vorace", "gouffre+titan": "Effondrement", "pluie+titan": "Fin des mondes"}},
	"nova": {"nom": "Nova de givre", "couleur": Color(0.45, 0.95, 1.0), "icone": 4, "degats": 17.0, "delai": 2.6,
		"desc": "Un anneau de glace jaillit de toi.",
		"dir": {
			"gel": {"nom": "Gel", "rangs": ["Gèle 0,8 s", "Gèle 1,4 s", "Un ennemi gelé tué éclate et blesse les autres"]},
			"echo": {"nom": "Écho", "rangs": ["L'anneau se répète une fois", "Se répète deux fois", "Chaque écho est plus grand et plus fort"]},
			"epines": {"nom": "Épines", "rangs": ["Projette 6 éclats de glace", "Projette 10 éclats", "Les éclats rebondissent d'ennemi en ennemi"]},
			"blizzard": {"nom": "Blizzard", "rangs": ["Un froid permanent blesse et ralentit autour de toi", "Zone +40 %", "Le froid tire les ennemis en spirale"]}},
		"fusions": {"blizzard+echo": "Hiver sans fin", "blizzard+epines": "Tempête de verre", "blizzard+gel": "Zéro absolu", "echo+epines": "Rosace de cristal", "echo+gel": "Glas de givre", "epines+gel": "Jardin de lames"}},
	"esprit": {"nom": "Feu follet", "couleur": Color(0.4, 1.0, 0.5), "icone": 5, "degats": 15.0, "delai": 0.9,
		"desc": "Un esprit te suit et attaque tout seul.",
		"dir": {
			"essaim": {"nom": "Essaim", "rangs": ["+1 esprit", "+1 esprit", "+2 esprits, ils attaquent plus vite"]},
			"garde": {"nom": "Garde", "rangs": ["Les esprits repoussent ce qui approche", "Bloquent un coup toutes les 12 s", "Bloquent toutes les 6 s et foudroient l'attaquant"]},
			"canon": {"nom": "Canon", "rangs": ["Tirent deux fois plus fort", "Leurs tirs traversent 2 ennemis", "Leurs tirs deviennent des rayons"]},
			"sacrifice": {"nom": "Sacrifice", "rangs": ["Foncent et explosent, puis renaissent", "Explosion +50 %", "Renaissent aussitôt s'ils tuent"]}},
		"fusions": {"canon+essaim": "Chœur des âmes", "canon+garde": "Sentinelles", "canon+sacrifice": "Dernier souffle", "essaim+garde": "Cercle des anciens", "essaim+sacrifice": "Marée verte", "garde+sacrifice": "Martyrs"}},
}

const PASSIFS := {
	"puissance": {"nom": "Puissance", "desc": "Dégâts +12 %", "max": 5, "couleur": Color(1.0, 0.4, 0.3), "icone": 6},
	"hate": {"nom": "Hâte", "desc": "Sorts 8 % plus rapides", "max": 5, "couleur": Color(1.0, 0.85, 0.35), "icone": 7},
	"ampleur": {"nom": "Ampleur", "desc": "Zones +12 %", "max": 5, "couleur": Color(0.7, 0.5, 1.0), "icone": 8},
	"vitalite": {"nom": "Vitalité", "desc": "Vie maximale +20, soigne 20", "max": 5, "couleur": Color(1.0, 0.3, 0.45), "icone": 9},
	"foulee": {"nom": "Foulée", "desc": "Déplacement +8 %", "max": 5, "couleur": Color(0.5, 1.0, 0.8), "icone": 10},
	"aimant": {"nom": "Aimant", "desc": "Ramassage +35 %", "max": 4, "couleur": Color(0.45, 0.7, 1.0), "icone": 11},
	"chance": {"nom": "Œil fatal", "desc": "Critiques +8 % (dégâts x2)", "max": 5, "couleur": Color(1.0, 0.7, 0.9), "icone": 12},
	"seve": {"nom": "Sève", "desc": "Rend 0,6 point de vie par seconde", "max": 5, "couleur": Color(0.5, 1.0, 0.45), "icone": 13},
}

# ligne = ligne dans la planche ; entree = minute d'apparition ; poids = frequence
const MONSTRES := [
	{"nom": "Gobelin", "vie": 16.0, "vitesse": 62.0, "degats": 7.0, "rayon": 21.0, "taille": 96.0, "xp": 1, "entree": 0.0, "poids": 10.0, "lueur": Color(1.0, 0.35, 0.2)},
	{"nom": "Fantôme", "vie": 22.0, "vitesse": 84.0, "degats": 8.0, "rayon": 20.0, "taille": 96.0, "xp": 2, "entree": 1.5, "poids": 7.0, "lueur": Color(0.35, 0.85, 1.0)},
	{"nom": "Ogre", "vie": 130.0, "vitesse": 44.0, "degats": 16.0, "rayon": 36.0, "taille": 158.0, "xp": 6, "entree": 3.0, "poids": 2.4, "lueur": Color(1.0, 0.5, 0.15)},
	{"nom": "Chauve-souris", "vie": 9.0, "vitesse": 128.0, "degats": 5.0, "rayon": 17.0, "taille": 88.0, "xp": 1, "entree": 2.2, "poids": 7.0, "lueur": Color(1.0, 0.25, 0.4)},
	{"nom": "Cyclope", "vie": 48.0, "vitesse": 52.0, "degats": 9.0, "rayon": 24.0, "taille": 106.0, "xp": 4, "entree": 4.5, "poids": 3.0, "lueur": Color(0.5, 1.0, 0.35), "tir": 2.6},
	{"nom": "Loup", "vie": 42.0, "vitesse": 78.0, "degats": 12.0, "rayon": 24.0, "taille": 122.0, "xp": 3, "entree": 6.0, "poids": 4.5, "lueur": Color(1.0, 0.8, 0.3), "bond": 3.2},
	{"nom": "Champimage", "vie": 85.0, "vitesse": 46.0, "degats": 10.0, "rayon": 24.0, "taille": 122.0, "xp": 6, "entree": 8.0, "poids": 1.6, "lueur": Color(0.85, 0.35, 1.0), "soin": 3.0},
	{"nom": "Golem", "vie": 320.0, "vitesse": 36.0, "degats": 22.0, "rayon": 42.0, "taille": 176.0, "xp": 12, "entree": 10.0, "poids": 1.2, "lueur": Color(0.4, 0.75, 1.0)},
	{"nom": "Roi creux", "vie": 1.0, "vitesse": 58.0, "degats": 24.0, "rayon": 74.0, "taille": 430.0, "xp": 0, "entree": 9999.0, "poids": 0.0, "lueur": Color(1.0, 0.3, 0.15)},
]
const ROI := 8

const DUREE_AVANT_BOSS := 900.0

static func cle_fusion(a: String, b: String) -> String:
	return a + "+" + b if a < b else b + "+" + a

static func xp_pour(niveau: int) -> int:
	if niveau < 4: return [5, 9, 15][maxi(niveau, 1) - 1]
	return 4 + 6 * niveau + int(0.36 * niveau * niveau)
