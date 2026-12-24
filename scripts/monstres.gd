class_name Monstres
extends RefCounted
# Les monstres vivent dans des tableaux compacts, pas dans des noeuds : c'est ce qui permet
# d'en afficher plusieurs centaines sur un telephone. La grille evite de comparer chacun a tous.

const MAX := 320
const CASE := 64.0
const COTE := 44
const DEMI := COTE * CASE * 0.5

var g
var n := 0
var px := PackedFloat32Array(); var py := PackedFloat32Array()
var kx := PackedFloat32Array(); var ky := PackedFloat32Array()
var vie := PackedFloat32Array(); var vie_max := PackedFloat32Array()
var vit := PackedFloat32Array(); var ray := PackedFloat32Array(); var taille := PackedFloat32Array(); var deg := PackedFloat32Array()
var phase := PackedFloat32Array(); var eclat := PackedFloat32Array(); var minuteur := PackedFloat32Array(); var sens := PackedFloat32Array()
var froid := PackedFloat32Array(); var froid_t := PackedFloat32Array(); var gel := PackedFloat32Array(); var coups_froid := PackedFloat32Array()
var imm := PackedFloat32Array(); var feu := PackedFloat32Array(); var feu_t := PackedFloat32Array()
var genre := PackedInt32Array(); var elite := PackedInt32Array(); var uid := PackedInt32Array()
var tete := PackedInt32Array(); var suiv := PackedInt32Array()
var ox := 0.0; var oy := 0.0
var _uid := 1
var _image := 0
const k_roi := Donnees.ROI
var _tab_f: Array

func _init(jeu) -> void:
	g = jeu
	_tab_f = [px, py, kx, ky, vie, vie_max, vit, ray, taille, deg, phase, eclat, minuteur, sens, froid, froid_t, gel, coups_froid, feu, feu_t, imm]
	for t in _tab_f: t.resize(MAX)
	for t in [genre, elite, uid, suiv]: t.resize(MAX)
	tete.resize(COTE * COTE)

func vider() -> void:
	n = 0; tete.fill(-1)

func ajouter(k: int, x: float, y: float, mult_vie: float, est_elite := 0) -> int:
	if n >= MAX: return -1
	var d: Dictionary = Donnees.MONSTRES[k]; var i := n; n += 1
	var e := 1.45 if est_elite == 1 else 1.0
	px[i] = x; py[i] = y; kx[i] = 0.0; ky[i] = 0.0
	vie[i] = d.vie * mult_vie * (9.0 if est_elite == 1 else 1.0); vie_max[i] = vie[i]
	vit[i] = d.vitesse * randf_range(1.06, 1.3); ray[i] = d.rayon * e; taille[i] = d.taille * e * randf_range(0.94, 1.07); deg[i] = d.degats * (1.6 if est_elite == 1 else 1.0)
	phase[i] = randf() * 8.0; eclat[i] = 0.0; minuteur[i] = randf_range(1.0, 3.0); sens[i] = 1.0
	froid[i] = 0.0; froid_t[i] = 0.0; gel[i] = 0.0; coups_froid[i] = 0.0; feu[i] = 0.0; feu_t[i] = 0.0; imm[i] = 0.0
	genre[i] = k; elite[i] = est_elite; uid[i] = _uid; _uid += 1
	return i

func _retirer(i: int) -> void:
	n -= 1
	if i == n: return
	px[i] = px[n]; py[i] = py[n]; kx[i] = kx[n]; ky[i] = ky[n]; vie[i] = vie[n]; vie_max[i] = vie_max[n]
	vit[i] = vit[n]; ray[i] = ray[n]; taille[i] = taille[n]; deg[i] = deg[n]; phase[i] = phase[n]; eclat[i] = eclat[n]; minuteur[i] = minuteur[n]; sens[i] = sens[n]
	froid[i] = froid[n]; froid_t[i] = froid_t[n]; gel[i] = gel[n]; coups_froid[i] = coups_froid[n]; feu[i] = feu[n]; feu_t[i] = feu_t[n]; imm[i] = imm[n]
	genre[i] = genre[n]; elite[i] = elite[n]; uid[i] = uid[n]

func ranger() -> void:
	ox = g.joueur.pos.x - DEMI; oy = g.joueur.pos.y - DEMI; tete.fill(-1)
	for i in n:
		var cx := int((px[i] - ox) / CASE); var cy := int((py[i] - oy) / CASE)
		if cx < 0 or cy < 0 or cx >= COTE or cy >= COTE: continue
		var c := cy * COTE + cx; suiv[i] = tete[c]; tete[c] = i

func avancer(dt: float) -> void:
	_image += 1
	var jx: float = g.joueur.pos.x; var jy: float = g.joueur.pos.y
	var ralenti: float = 1.0; var acc: float = 1.0 + minf(g.temps / 900.0, 1.6) * 0.35
	for i in n:
		var x := px[i]; var y := py[i]; var dx := jx - x; var dy := jy - y; var dist := sqrt(dx * dx + dy * dy) + 0.001
		# Trop loin : on le replace devant le joueur, la horde ne se perd jamais.
		if dist > g.rayon_monde and k_roi != genre[i]:
			var p: Vector2 = g.point_hors_ecran(); px[i] = p.x; py[i] = p.y; continue
		if eclat[i] > 0.0: eclat[i] = maxf(eclat[i] - dt * 7.0, 0.0)
		if froid_t[i] > 0.0:
			froid_t[i] -= dt
			if froid_t[i] <= 0.0: froid[i] = 0.0; coups_froid[i] = 0.0
		var k := genre[i]
		if gel[i] > 0.0: gel[i] -= dt
		else:
			if imm[i] > 0.0: imm[i] -= dt
			ralenti = 1.0 - froid[i]; var v := vit[i] * acc * ralenti; var ux := dx / dist; var uy := dy / dist
			if k == 4: # l'oeil garde ses distances et tire
				if dist < 300.0: v *= -0.6
				elif dist < 380.0: v *= 0.1
				minuteur[i] -= dt * ralenti
				if minuteur[i] <= 0.0 and dist < 560.0: minuteur[i] = 2.6; g.tirs_ennemis.tirer(x, y, ux, uy, 190.0, deg[i], 0)
			elif k == 5: # le rodeur se ramasse puis bondit
				minuteur[i] -= dt * ralenti
				if minuteur[i] < 0.0:
					v *= 4.6 if minuteur[i] > -0.38 else 1.0
					if minuteur[i] < -0.38: minuteur[i] = randf_range(2.4, 3.6)
				elif minuteur[i] < 0.45: v *= 0.12
			elif k == 6: # le pretre soigne les autres
				if dist < 340.0: v *= 0.05
				minuteur[i] -= dt * ralenti
				if minuteur[i] <= 0.0: minuteur[i] = 3.0; _soigner(x, y)
			elif k == k_roi:
				var q: Vector2 = g.boss.elan; v *= g.boss.allure * (1.0 if q != Vector2.ZERO else clampf(dist / 230.0, 1.0, 3.6))
				if q != Vector2.ZERO: ux = q.x; uy = q.y
			elif k == 1: var o := sin(g.temps * 2.0 + float(uid[i])) * 0.55; var tx := ux - uy * o; uy = uy + ux * o; ux = tx
			x += ux * v * dt; y += uy * v * dt
			phase[i] = fmod(phase[i] + v * dt * (0.16 if k != 3 else 0.13) * (84.0 / taille[i]), 8.0)
			if phase[i] < 0.0: phase[i] += 8.0
			if absf(dx) > 6.0: sens[i] = 1.0 if dx > 0.0 else -1.0
		x += kx[i] * dt; y += ky[i] * dt; var fr := maxf(1.0 - dt * 7.0, 0.0); kx[i] *= fr; ky[i] *= fr
		# Separation, une image sur deux par monstre.
		if (i + _image) & 1 == 0:
			var cx := int((x - ox) / CASE); var cy := int((y - oy) / CASE)
			if cx >= 0 and cy >= 0 and cx < COTE and cy < COTE:
				var j := tete[cy * COTE + cx]; var garde := 0; var ri := ray[i]
				while j != -1 and garde < 6:
					if j != i and j < n:
						var ex := x - px[j]; var ey := y - py[j]; var s := ri + ray[j]; var q := ex * ex + ey * ey
						if q < s * s and q > 0.01: var l := sqrt(q); var f := (s - l) / l * 0.3; x += ex * f; y += ey * f
					j = suiv[j]; garde += 1
		px[i] = x; py[i] = y
		if dist < ray[i] + 15.0 and gel[i] <= 0.0: g.joueur.toucher(deg[i], x, y)
	# Brulures et morts, en partant de la fin car on retire en route.
	for i in range(n - 1, -1, -1):
		if feu_t[i] > 0.0:
			feu_t[i] -= dt; vie[i] -= feu[i] * dt
			if randf() < dt * 5.0: g.effets.etincelle(px[i] + randf_range(-9, 9), py[i] - taille[i] * randf_range(0.1, 0.5), 0.0, -45.0, Color(1.0, 0.42, 0.1), 7.0, 0.5)
		if vie[i] <= 0.0: _mourir(i)

func _soigner(x: float, y: float) -> void:
	g.effets.anneau(x, y, 130.0, 0.6, Color(0.8, 0.3, 1.0), 0.6)
	for j in dans_cercle(x, y, 130.0): vie[j] = minf(vie[j] + vie_max[j] * 0.25, vie_max[j])

func _mourir(i: int) -> void:
	g.sur_mort(i); _retirer(i)

func blesser(i: int, d: float, source: String, rx := 0.0, ry := 0.0) -> void:
	if i >= n or vie[i] <= 0.0: return
	var crit: bool = randf() < g.joueur.critique
	if crit: d *= g.joueur.critdeg
	d *= g.joueur.vive; g.compter_degats(source, minf(d, vie[i])); vie[i] -= d; eclat[i] = 1.0
	if g.joueur.bourreau and vie[i] > 0.0 and elite[i] < 2 and vie[i] < vie_max[i] * 0.15: vie[i] = 0.0
	var masse := 0.0 if elite[i] == 2 else 1.0 if elite[i] == 0 and genre[i] != 2 and genre[i] != 7 else 0.25
	kx[i] += rx * masse; ky[i] += ry * masse
	g.effets.chiffre(px[i], py[i] - taille[i] * 0.55, d, crit)
	if vie[i] <= 0.0: g.sorts.sur_mise_a_mort(i, source)
	if g.joueur.orage and source != "orage" and randf() < 0.06: g.sorts.explosion(px[i], py[i], 64.0, d / g.joueur.vive * 0.7, "orage", Color(0.45, 0.75, 1.0))

func refroidir(i: int, force: float, duree: float) -> void:
	froid[i] = maxf(froid[i], force * (1.0 if elite[i] == 0 else 0.5 if elite[i] == 1 else 0.2)); froid_t[i] = maxf(froid_t[i], duree)

# Apres un degel, un monstre resiste un moment : sinon la glace bloquerait toute la horde en permanence.
func geler(i: int, duree: float) -> void:
	if gel[i] <= 0.0 and imm[i] > 0.0: return
	imm[i] = 1.8
	if elite[i] < 2: gel[i] = maxf(gel[i], duree * (1.0 if elite[i] == 0 else 0.3))

func enflammer(i: int, dps: float, duree: float) -> void:
	feu[i] = maxf(feu[i], dps); feu_t[i] = maxf(feu_t[i], duree)

func dans_cercle(x: float, y: float, r: float) -> PackedInt32Array:
	var res := PackedInt32Array(); var m := r + (90.0 if g.boss.actif else 42.0)
	var x0 := maxi(int((x - m - ox) / CASE), 0); var x1 := mini(int((x + m - ox) / CASE), COTE - 1)
	var y0 := maxi(int((y - m - oy) / CASE), 0); var y1 := mini(int((y + m - oy) / CASE), COTE - 1)
	for cy in range(y0, y1 + 1):
		for cx in range(x0, x1 + 1):
			var j := tete[cy * COTE + cx]
			while j != -1:
				if j < n and vie[j] > 0.0:
					var ex := px[j] - x; var ey := py[j] - y; var s := r + ray[j]
					if ex * ex + ey * ey < s * s: res.append(j)
				j = suiv[j]
	return res

func plus_proche(x: float, y: float, r: float, sauf := -1) -> int:
	var best := -1; var bd := r * r
	for j in dans_cercle(x, y, r):
		if uid[j] == sauf: continue
		var ex := px[j] - x; var ey := py[j] - y; var q := ex * ex + ey * ey
		if q < bd: bd = q; best = j
	return best
