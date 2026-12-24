class_name Effets
extends RefCounted
# Tout ce qui brille passe ici : deux couches (au sol, en l'air), les lumieres, les chiffres, les ondes.

enum { FLECHE, LAME, FOLLET, GLACE, TIR_ENNEMI, ETINCELLE, ANNEAU, ECLAIR, CIBLE, BOULE, FEU_SOL, TROU, PYLONE, RAYON, GEMME, COMETE, SOIN, COFFRE, RUNE, FUMEE }
const MAX_AIR := 900
const MAX_SOL := 420
const MAX_PART := 380
const MAX_LUM := 110
const PAS := 16

var g
var air := PackedFloat32Array(); var sol := PackedFloat32Array(); var lum := PackedFloat32Array()
var n_air := 0; var n_sol := 0; var n_lum := 0
var np := 0
var ax := PackedFloat32Array(); var ay := PackedFloat32Array(); var avx := PackedFloat32Array(); var avy := PackedFloat32Array(); var at := PackedFloat32Array(); var ad := PackedFloat32Array()
var asx := PackedFloat32Array(); var asy := PackedFloat32Array(); var agr := PackedFloat32Array(); var arot := PackedFloat32Array(); var afr := PackedFloat32Array(); var ag := PackedFloat32Array()
var ac := PackedColorArray(); var ak := PackedInt32Array(); var acouche := PackedInt32Array(); var alum := PackedFloat32Array()
var chiffres: Array = []
var ondes: Array = []
var secousse := 0.0

func _init(jeu) -> void:
	g = jeu; air.resize(MAX_AIR * PAS); sol.resize(MAX_SOL * PAS); lum.resize(MAX_LUM * PAS)
	for t in [ax, ay, avx, avy, at, ad, asx, asy, agr, arot, afr, ag, ac, ak, acouche, alum]: t.resize(MAX_PART)

func vider() -> void:
	np = 0; chiffres.clear(); ondes.clear(); secousse = 0.0

func debut_image() -> void:
	n_air = 0; n_sol = 0; n_lum = 0

func poser(k: int, x: float, y: float, rot: float, sx: float, sy: float, c: Color, v01 := 0.0, graine := 0.0, param := 0.0, au_sol := false) -> void:
	var o: int; var b: PackedFloat32Array
	var cs := cos(rot); var sn := sin(rot)
	if au_sol:
		if n_sol >= MAX_SOL: return
		o = n_sol * PAS; n_sol += 1
		sol[o] = cs * sx; sol[o + 1] = -sn * sy; sol[o + 3] = x; sol[o + 4] = sn * sx; sol[o + 5] = cs * sy; sol[o + 7] = y
		sol[o + 8] = c.r; sol[o + 9] = c.g; sol[o + 10] = c.b; sol[o + 11] = c.a; sol[o + 12] = k; sol[o + 13] = v01; sol[o + 14] = fposmod(graine, 61.0); sol[o + 15] = param
	else:
		if n_air >= MAX_AIR: return
		o = n_air * PAS; n_air += 1
		air[o] = cs * sx; air[o + 1] = -sn * sy; air[o + 3] = x; air[o + 4] = sn * sx; air[o + 5] = cs * sy; air[o + 7] = y
		air[o + 8] = c.r; air[o + 9] = c.g; air[o + 10] = c.b; air[o + 11] = c.a; air[o + 12] = k; air[o + 13] = v01; air[o + 14] = fposmod(graine, 61.0); air[o + 15] = param

func lumiere(x: float, y: float, r: float, c: Color, force := 1.0) -> void:
	if n_lum >= MAX_LUM: return
	var o := n_lum * PAS; n_lum += 1
	lum[o] = r * 2.0; lum[o + 1] = 0.0; lum[o + 3] = x; lum[o + 4] = 0.0; lum[o + 5] = r * 2.0; lum[o + 7] = y
	lum[o + 8] = c.r * force; lum[o + 9] = c.g * force; lum[o + 10] = c.b * force; lum[o + 11] = 1.0

# Particule autonome. gr = croissance par seconde, fr = frottement, gv = gravite, l = rayon de lumiere.
func lancer(k: int, x: float, y: float, vx: float, vy: float, sx: float, sy: float, c: Color, duree: float, gr := 0.0, fr := 0.0, gv := 0.0, rot := 0.0, au_sol := false, l := 0.0) -> void:
	if np >= MAX_PART: return
	var i := np; np += 1
	ax[i] = x; ay[i] = y; avx[i] = vx; avy[i] = vy; at[i] = 0.0; ad[i] = duree; asx[i] = sx; asy[i] = sy; agr[i] = gr; afr[i] = fr; ag[i] = gv; arot[i] = rot; ac[i] = c; ak[i] = k; acouche[i] = 1 if au_sol else 0; alum[i] = l

func etincelle(x: float, y: float, vx: float, vy: float, c: Color, t := 8.0, d := 0.45) -> void:
	lancer(ETINCELLE, x, y, vx, vy, t, t, c, d, -t * 0.8, 2.5)

func gerbe(x: float, y: float, nb: int, c: Color, v := 180.0, t := 9.0, d := 0.5) -> void:
	for i in nb:
		var a := randf() * TAU; var w := v * randf_range(0.35, 1.0)
		lancer(ETINCELLE, x, y, cos(a) * w, sin(a) * w, t * 2.4, t * 0.75, c, d * randf_range(0.6, 1.1), 0.0, 4.0, 0.0, a)

func anneau(x: float, y: float, r: float, d: float, c: Color, ep := 1.0) -> void:
	lancer(ANNEAU, x, y, 0, 0, r * 0.4, r * 0.4, c * Color(ep, ep, ep, 1), d, r * 1.6 / d, 0, 0, randf() * TAU, true)

func explosion(x: float, y: float, r: float, c: Color, force := 1.0) -> void:
	lancer(BOULE, x, y, 0, 0, r * 1.5, r * 1.5, c, 0.38, r * 2.2, 0, 0, randf() * TAU, false, r * 3.2)
	lancer(ANNEAU, x, y, 0, 0, r * 0.7, r * 0.7, c, 0.34, r * 5.0, 0, 0, randf() * TAU, true)
	if n_part_libre() > 60: gerbe(x, y, int(5 + 5 * force), c, r * 3.6, 8.0, 0.5)
	secousse = minf(secousse + 0.08 * force * r / 60.0, 1.0)
	if r > 80.0: onde(x, y, r * 2.4, 0.5 * force)

func n_part_libre() -> int: return MAX_PART - np

func eclair(x0: float, y0: float, x1: float, y1: float, c: Color, ep := 26.0, d := 0.2) -> void:
	var dx := x1 - x0; var dy := y1 - y0; var l := sqrt(dx * dx + dy * dy)
	lancer(ECLAIR, (x0 + x1) * 0.5, (y0 + y1) * 0.5, 0, 0, l, ep * 2.2, c, d, 0, 0, 0, atan2(dy, dx))

func onde(x: float, y: float, r: float, f: float) -> void:
	if ondes.size() >= 4: ondes.pop_front()
	ondes.append([x, y, r, f, 0.0])

func chiffre(x: float, y: float, d: float, crit: bool) -> void:
	if not g.montrer_chiffres or (chiffres.size() > 34 and not crit): return
	for c in chiffres: # on additionne les coups rapproches au lieu d'empiler des nombres illisibles
		if c[3] < 0.14 and absf(c[0] - x) < 24.0 and absf(c[1] - y) < 34.0: c[2] += d; c[4] = c[4] or crit; return
	chiffres.append([x, y, d, 0.0, crit])

func avancer(dt: float) -> void:
	secousse = maxf(secousse - dt * 2.4, 0.0)
	for i in range(np - 1, -1, -1):
		at[i] += dt
		if at[i] >= ad[i]:
			np -= 1
			if i != np:
				ax[i] = ax[np]; ay[i] = ay[np]; avx[i] = avx[np]; avy[i] = avy[np]; at[i] = at[np]; ad[i] = ad[np]; asx[i] = asx[np]; asy[i] = asy[np]; agr[i] = agr[np]; arot[i] = arot[np]; afr[i] = afr[np]; ag[i] = ag[np]; ac[i] = ac[np]; ak[i] = ak[np]; acouche[i] = acouche[np]; alum[i] = alum[np]
			continue
		var f := maxf(1.0 - afr[i] * dt, 0.0); avx[i] *= f; avy[i] = avy[i] * f + ag[i] * dt; ax[i] += avx[i] * dt; ay[i] += avy[i] * dt
		if agr[i] != 0.0: asx[i] = maxf(asx[i] + agr[i] * dt, 1.0); asy[i] = maxf(asy[i] + agr[i] * dt, 1.0)
	for i in range(chiffres.size() - 1, -1, -1):
		chiffres[i][3] += dt
		if chiffres[i][3] > 0.65: chiffres.remove_at(i)
	for i in range(ondes.size() - 1, -1, -1):
		ondes[i][4] += dt / 0.55
		if ondes[i][4] >= 1.0: ondes.remove_at(i)

func dessiner() -> void:
	for i in np:
		var v := at[i] / ad[i]; poser(ak[i], ax[i], ay[i], arot[i], asx[i], asy[i], ac[i], v, float(i % 17) * 0.37, 0.0, acouche[i] == 1)
		if alum[i] > 0.0: lumiere(ax[i], ay[i], alum[i], ac[i], (1.0 - v) * 1.5)
