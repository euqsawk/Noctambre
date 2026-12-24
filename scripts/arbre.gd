class_name Arbre
extends RefCounted
# La Constellation : un arbre geant. Six cotes, un par sort. On ne connait un point que si un voisin est debloque.
enum { PETIT, NOTABLE, SORT, FUSION, CLE, COEUR }
const COTES := ["fleche", "foudre", "comete", "nova", "lames", "esprit"]
const ECARTS := [-20.0, -6.7, 6.7, 20.0]
const RAYONS := [21.0, 34.0, 60.0, 46.0, 50.0, 44.0]
# cle -> [nom, icone, valeur d'un petit point, texte]
const STATS := {
	"deg": ["Force", 6, 0.05, "Dégâts +%d %%"], "hate": ["Hâte", 7, 0.04, "Tous les sorts %d %% plus rapides"], "aire": ["Ampleur", 8, 0.05, "Zones +%d %%"], "vie": ["Vitalité", 9, 14.0, "Vie maximale +%d"],
	"vitesse": ["Foulée", 10, 0.03, "Déplacement +%d %%"], "aimant": ["Aimant", 11, 0.18, "Ramassage +%d %%"], "crit": ["Précision", 12, 0.03, "Chance de critique +%d %%"], "regen": ["Sève", 13, 0.3, "Rend %s vie par seconde"],
	"armure": ["Écorce", 46, 0.03, "Dégâts reçus -%d %%"], "xp": ["Savoir", 47, 0.06, "Expérience +%d %%"], "butin": ["Flair", 48, 0.08, "Chance d'objets rares +%d %%"], "critdeg": ["Cruauté", 40, 0.16, "Dégâts critiques +%d %%"]}
const CLES := {
	"verre": ["Âme de verre", 54, "Dégâts +60 %, mais vie maximale -40 %", {"deg": 0.6}], "colosse": ["Colosse", 38, "Vie +90 et dégâts reçus -12 %, mais déplacement -8 %", {"vie": 90.0, "armure": 0.12, "vitesse": -0.08}], "berserk": ["Berserk", 40, "Plus ta vie est basse, plus tu frappes fort (jusqu'à +80 %)", {}],
	"vampire": ["Vampire", 26, "Chaque monstre tué rend un peu de vie", {}], "phenix": ["Phénix", 37, "Tu renais une fois par partie, dans une explosion", {}], "frenesie": ["Frénésie", 7, "Chaque monstre tué accélère tes sorts (jusqu'à +35 %)", {}],
	"bourreau": ["Bourreau", 12, "Achève les monstres sous 15 % de vie", {}], "erudit": ["Érudit", 47, "Expérience +35 %", {"xp": 0.35}], "chasseur": ["Chasseur", 48, "Les élites donnent souvent un deuxième coffre", {"butin": 0.25}],
	"carapace": ["Carapace", 46, "Bloque un coup toutes les 12 secondes", {}], "maree": ["Grande marée", 11, "Toute l'expérience vient à toi toutes les 20 secondes", {}], "echo": ["Double écho", 31, "Tes sorts ont 18 % de chances de partir deux fois", {}]}
const ORDRE_A := ["verre", "vampire", "colosse", "frenesie", "bourreau", "erudit"]
const ORDRE_B := ["phenix", "echo", "berserk", "chasseur", "carapace", "maree"]
const TOUR := ["vie", "deg", "vitesse", "hate", "crit", "aire", "aimant", "armure", "xp", "regen", "critdeg", "butin"]

static var N: Array = []
static var LIENS: Array = [] # [a, b, rayon de l'arc ou 0]
static var PAR_ID := {}
var g; var pris := {}; var connus := {}; var points := 0; var depart := true; var dernier := 0; var nouveaux := {}

static func _n(id: String, t: int, r: float, a: float, cote: int, sort: String, nom: String, desc: String, ic: int, e := {}, plus := {}) -> int:
	var p := Vector2.from_angle(deg_to_rad(a)) * r; var n := {"id": id, "t": t, "p": p, "c": cote, "so": sort, "nom": nom, "desc": desc, "ic": ic, "e": e, "v": PackedInt32Array(), "dir": "", "rang": 0, "fus": "", "cle": ""}
	n.merge(plus, true); N.append(n); PAR_ID[id] = N.size() - 1; return N.size() - 1
static func _lien(a: int, b: int, arc := 0.0) -> void:
	N[a].v.append(b); N[b].v.append(a); LIENS.append([a, b, arc])
static func texte(k: String, v: float) -> String:
	if k.begins_with("deg_"): return "Dégâts de %s +%d %%" % [Donnees.SORTS[k.substr(4)].nom, roundi(v * 100)]
	if k.begins_with("vit_"): return "%s : cadence +%d %%" % [Donnees.SORTS[k.substr(4)].nom, roundi(v * 100)]
	if k.begins_with("aire_"): return "%s : zones +%d %%" % [Donnees.SORTS[k.substr(5)].nom, roundi(v * 100)]
	var s: Array = STATS[k]
	if k == "vie": return s[3] % roundi(v)
	if k == "regen": return s[3] % ("%.1f" % v).replace(".", ",")
	return s[3] % roundi(v * 100)
static func _stat(id: String, t: int, r: float, a: float, cote: int, k: String, mult := 1.0, nom := "") -> int:
	var v: float = STATS[k][2] * mult; return _n(id, t, r, a, cote, "", nom if nom != "" else STATS[k][0], texte(k, v), STATS[k][1], {k: v})
static func _du_sort(id: String, r: float, a: float, c: int, i: int, mult := 1.0) -> int:
	var so: String = COTES[c]; var k: String = ["deg_", "vit_", "aire_"][i % 3] + so; var v: float = [0.09, 0.07, 0.08][i % 3] * mult; return _n(id, PETIT, r, a, c, so, ["Puissance", "Cadence", "Portée"][i % 3], texte(k, v), Donnees.SORTS[so].icone if i % 3 == 0 else [6, 7, 8][i % 3], {k: v})

static func construire() -> void:
	if not N.is_empty(): return
	var coeur := _n("coeur", COEUR, 0.0, 0.0, -1, "", "Cœur de la nuit", "Vie maximale +25 et dégâts +8 %", 45, {"vie": 25.0, "deg": 0.08}); var portes := []; var milieux := []; var br := []; var tete := []; var it := 0
	for c in 6: # portes, rayons vers le coeur
		var a := -90.0 + 60.0 * c; var so: String = COTES[c]; var d: Dictionary = Donnees.SORTS[so]; var p := _n("sort_" + so, SORT, 330.0, a, c, so, d.nom, "Apprend ce sort. " + d.desc, d.icone); portes.append(p)
		var r1 := _stat("ray_%d_0" % c, PETIT, 118.0, a, -1, TOUR[c * 2]); var r2 := _stat("ray_%d_1" % c, PETIT, 222.0, a, -1, TOUR[c * 2 + 1]); _lien(coeur, r1); _lien(r1, r2); _lien(r2, p)
	for c in 6: # petite couronne entre les portes
		var a := -90.0 + 60.0 * c; var prec: int = portes[c]
		for k in 3:
			var n := _stat("cour_%d_%d" % [c, k], PETIT, 330.0, a + 15.0 * (k + 1), -1, TOUR[(c * 3 + k * 5 + 1) % 12]); _lien(prec, n, 330.0); prec = n
			if k == 1: milieux.append(n)
		_lien(prec, portes[(c + 1) % 6], 330.0)
	for c in 6: # les quatre voies de chaque sort
		var a := -90.0 + 60.0 * c; var so: String = COTES[c]; var d: Dictionary = Donnees.SORTS[so]; var dirs: Array = d.dir.keys(); var r2s := []; var r3s := []; var os := []
		for j in 4:
			var b: float = a + ECARTS[j]; var di: String = dirs[j]; var dd: Dictionary = d.dir[di]; var ic: int = 14 + Donnees.SORTS.keys().find(so) * 4 + j; var ra := []
			for k in 3: ra.append(_n("%s_%s_%d" % [so, di, k + 1], NOTABLE, [480.0, 705.0, 935.0][k], b, c, so, dd.nom + ["", " II", " III"][k], dd.rangs[k], ic, {}, {"dir": di, "rang": k + 1}))
			_lien(portes[c], ra[0])
			for k in 2:
				for q in 2: var m := _du_sort("%s_%s_p%d%d" % [so, di, k, q], [592.0, 820.0][k], b + [-3.3, 3.3][q] * [1.0, 0.75][k], c, k + q + j); _lien(ra[k], m); _lien(m, ra[k + 1])
			var o := _du_sort("%s_%s_o" % [so, di], 1065.0, b, c, j, 1.7); _lien(ra[2], o); r2s.append(ra[1]); r3s.append(ra[2]); os.append(o)
		for j in 3: var m := _du_sort("%s_x%d" % [so, j], 705.0, a + (ECARTS[j] + ECARTS[j + 1]) * 0.5, c, j + 1, 1.3); _lien(r2s[j], m, 705.0); _lien(m, r2s[j + 1], 705.0)
		var f := {}
		for q in [[0, 1, 1010.0, -13.35], [1, 2, 1010.0, 0.0], [2, 3, 1010.0, 13.35], [0, 2, 1195.0, -13.35], [0, 3, 1195.0, 0.0], [1, 3, 1195.0, 13.35]]:
			var cle := Donnees.cle_fusion(dirs[q[0]], dirs[q[1]]); f[[q[0], q[1]]] = _n("%s_f_%s" % [so, cle], FUSION, q[2], a + q[3], c, so, d.fusions[cle], "Unit %s et %s : dégâts du sort +50 %%, les deux voies passent au rang ultime" % [d.dir[dirs[q[0]]].nom, d.dir[dirs[q[1]]].nom], d.icone, {}, {"fus": cle})
		for j in 3: _lien(r3s[j], f[[j, j + 1]]); _lien(f[[j, j + 1]], r3s[j + 1])
		for q in [[[0, 2], 0, 1], [[0, 3], 1, 2], [[1, 3], 2, 3]]: _lien(os[q[1]], f[q[0]]); _lien(f[q[0]], os[q[2]])
		var ma := _n("%s_maitre" % so, CLE, 1345.0, a, c, so, "Maîtrise : " + d.nom, "Dégâts du sort +50 %, cadence +25 %, zones +20 %", d.icone, {"deg_" + so: 0.5, "vit_" + so: 0.25, "aire_" + so: 0.2}, {"cle": "maitre"}); _lien(f[[0, 3]], ma); _lien(f[[0, 2]], ma); _lien(f[[1, 3]], ma); br.append(r2s); tete.append(os)
	for c in 6: # colonnes entre deux sorts : bonus generaux et points cles
		var a := -60.0 + 60.0 * c; var t := []; var ka: String = ORDRE_A[c]; var kb: String = ORDRE_B[c]; var s1: String = TOUR[(c * 5 + 1) % 12]; var s2: String = TOUR[(c * 7 + 4) % 12]
		t.append(_stat("col_%d_0" % c, PETIT, 455.0, a, -1, TOUR[(c * 2 + 3) % 12])); t.append(_stat("col_%d_1" % c, NOTABLE, 575.0, a, -1, s1, 3.0, "Grande " + STATS[s1][0].to_lower() if s1 in ["deg", "hate", "vie", "vitesse", "crit", "regen", "critdeg"] else "Grand don : " + STATS[s1][0].to_lower())); t.append(_stat("col_%d_2" % c, PETIT, 705.0, a, -1, TOUR[(c + 6) % 12], 1.3)); t.append(_stat("col_%d_3" % c, PETIT, 825.0, a, -1, TOUR[(c * 5 + 8) % 12], 1.3))
		t.append(_n("cle_" + ka, CLE, 950.0, a, -1, "", CLES[ka][0], CLES[ka][2], CLES[ka][1], CLES[ka][3], {"cle": ka})); t.append(_stat("col_%d_5" % c, PETIT, 1080.0, a, -1, TOUR[(c + 9) % 12], 1.6)); t.append(_stat("col_%d_6" % c, NOTABLE, 1205.0, a, -1, s2, 3.6, "Don ancien : " + STATS[s2][0].to_lower())); t.append(_n("cle_" + kb, CLE, 1345.0, a, -1, "", CLES[kb][0], CLES[kb][2], CLES[kb][1], CLES[kb][3], {"cle": kb}))
		_lien(milieux[c], t[0])
		for k in 7: _lien(t[k], t[k + 1])
		_lien(br[c][3], t[2], 705.0); _lien(t[2], br[(c + 1) % 6][0], 705.0); _lien(tete[c][3], t[5], 1070.0); _lien(t[5], tete[(c + 1) % 6][0], 1070.0)

func _init(jeu) -> void: g = jeu; construire()
func vider() -> void: pris.clear(); points = 0; depart = true; dernier = 0; nouveaux.clear()
func visible(i: int) -> bool: return pris.has(i) or connus.has(N[i].id) or N[i].t == SORT or _voisin(i)
func _voisin(i: int) -> bool:
	for v in N[i].v: if pris.has(v): return true
	return false
# Renvoie "" si on peut prendre le point, sinon la raison.
func raison(i: int) -> String:
	var n: Dictionary = N[i]
	if pris.has(i): return "Débloqué"
	if depart: return "" if n.t == SORT else "Choisis d'abord ton premier sort"
	if not _voisin(i): return "Débloque un point voisin pour y accéder"
	if n.dir != "":
		if not g.sorts.pris.has(n.so): return "Il te faut d'abord le sort %s" % Donnees.SORTS[n.so].nom
		if g.sorts.pris[n.so].dir.get(n.dir, 0) != n.rang - 1: return "Il te faut le rang précédent de cette voie"
	if n.fus != "":
		var s: Dictionary = g.sorts.pris.get(n.so, {})
		if s.is_empty(): return "Il te faut d'abord le sort %s" % Donnees.SORTS[n.so].nom
		for d in n.fus.split("+"): if s.dir.get(d, 0) < 3: return "Il te faut les deux voies au rang III"
	return ""
func prenable(i: int) -> bool: return points > 0 and raison(i) == ""
func prendre(i: int) -> bool:
	if not prenable(i): return false
	var n: Dictionary = N[i]; points -= 1; pris[i] = true; dernier = i; depart = false; decouvrir(i)
	for v in n.v: decouvrir(v)
	if n.t == SORT: g.sorts.apprendre(n.so)
	if n.dir != "": g.sorts.pris[n.so].dir[n.dir] = n.rang
	if n.fus != "": g.sorts.pris[n.so].fusion.append(n.fus)
	g.recalculer(); return true
func decouvrir(i: int) -> void: if not connus.has(N[i].id): connus[N[i].id] = true; nouveaux[i] = true
func disponibles() -> PackedInt32Array:
	var r := PackedInt32Array()
	for i in N.size(): if not pris.has(i) and (depart and N[i].t == SORT or not depart and _voisin(i) and raison(i) == ""): r.append(i)
	return r
func bonus() -> Dictionary:
	var b := {"cles": {}}
	for i in pris:
		for k in N[i].e: b[k] = b.get(k, 0.0) + N[i].e[k]
		if N[i].cle != "" and N[i].cle != "maitre": b.cles[N[i].cle] = true
	return b
