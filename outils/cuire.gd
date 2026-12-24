extends SceneTree
# Outil hors jeu : dessine les planches par shader et les enregistre dans textures/.
const PLANCHES := [["monstres", "monstres_couleur", 0, 1536], ["monstres", "monstres_relief", 1, 1536], ["decor", "decor_couleur", 0, 1536], ["decor", "decor_relief", 1, 1536], ["sol", "sol_couleur", 0, 1536], ["sol", "sol_relief", 1, 1536], ["bruit", "bruit", -1, 512], ["icones", "icones", -1, 1024]]
func _initialize() -> void:
	var seul := OS.get_cmdline_user_args()
	for p in PLANCHES:
		if not seul.is_empty() and not seul.has(p[1]): continue
		var v := SubViewport.new(); v.size = Vector2i(p[3], p[3]); v.disable_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE
		var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bake_%s.gdshader" % p[0]); if p[2] >= 0: m.set_shader_parameter("passe", p[2])
		r.material = m; v.add_child(r); root.add_child(v)
		await process_frame; await process_frame; await process_frame
		var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8 if p[0] != "icones" and p[0] != "bruit" and p[1] != "sol_couleur" else Image.FORMAT_RGB8)
		if p[0] == "monstres" or p[0] == "decor": if p[2] == 0: im.fix_alpha_edges()
		if p[0] == "icones":
			var ic := Image.create(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8)
			for y in im.get_height(): for x in im.get_width(): var c := im.get_pixel(x, y); var w := lerpf(0.72, 1.0, c.g) if c.r > 0.0 else 0.8; ic.set_pixel(x, y, Color(w, w, w, maxf(c.r, c.b * 0.4)))
			im = ic
		im.save_png("res://textures/%s.png" % p[1]); print("cuit ", p[1], " ", im.get_size()); v.queue_free()
	quit()
