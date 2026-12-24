class_name Sons
extends Node
const NOMS := ["fleche", "lame", "foudre", "comete", "glace", "esprit", "explosion", "gemme", "niveau", "carte", "touche", "mort", "coffre", "boss", "fusion", "fin", "legendaire"]
const VOL := {"fleche": -15.0, "lame": -11.0, "foudre": -9.0, "comete": -6.0, "glace": -10.0, "esprit": -15.0, "explosion": -11.0, "gemme": -17.0, "mort": -18.0, "touche": -4.0, "niveau": -5.0, "carte": -7.0, "coffre": -4.0, "boss": -2.0, "fusion": -3.0, "fin": -4.0, "legendaire": -2.0}
const ECART := {"gemme": 0.045, "mort": 0.07, "explosion": 0.07, "fleche": 0.06}
var flux := {}; var dernier := {}; var voix: Array[AudioStreamPlayer] = []; var musique: AudioStreamPlayer; var actif := true; var _i := 0; var _morceau := ""; var _suivant := ""; var _vol := 0.0
func _ready() -> void:
	for n in NOMS: if ResourceLoader.exists("res://sons/%s.wav" % n): flux[n] = load("res://sons/%s.wav" % n)
	for i in 14: var p := AudioStreamPlayer.new(); add_child(p); voix.append(p)
	musique = AudioStreamPlayer.new(); add_child(musique)
func jouer(nom: String, hauteur := 1.0, vol := 0.0) -> void:
	if not actif or not flux.has(nom): return
	var t := Time.get_ticks_msec() * 0.001
	if t - dernier.get(nom, -1.0) < ECART.get(nom, 0.05): return
	dernier[nom] = t; var p := voix[_i]; _i = (_i + 1) % voix.size(); p.stream = flux[nom]; p.pitch_scale = clampf(hauteur, 0.3, 3.0); p.volume_db = VOL.get(nom, -8.0) + vol; p.play()
func jouer_musique(m: String) -> void: _suivant = m
func regler(oui: bool) -> void:
	actif = oui; AudioServer.set_bus_mute(0, not oui)
func _process(dt: float) -> void:
	if _suivant != _morceau:
		_vol = maxf(_vol - dt * 1.5, 0.0)
		if _vol <= 0.0:
			_morceau = _suivant; var f := "res://sons/%s.ogg" % _morceau
			if ResourceLoader.exists(f): var s: AudioStreamOggVorbis = load(f); s.loop = true; musique.stream = s; musique.play()
	else: _vol = minf(_vol + dt * 0.8, 1.0)
	musique.volume_db = linear_to_db(maxf(_vol * 0.5, 0.0001))
