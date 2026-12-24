extends SceneTree
# Outil hors jeu : dessine les planches par shader et les enregistre dans textures/.
# shader, fichier, passe, taille finale ; tout est dessine deux fois plus grand puis reduit
const PLANCHES := [["monstres", "monstres_couleur", 0, Vector2i(1536, 1536)], ["monstres", "monstres_relief", 1, Vector2i(768, 768)], ["decor", "decor_couleur", 0, Vector2i(2048, 2048)], ["decor", "decor_relief", 1, Vector2i(1024, 1024)], ["heros", "heros_couleur", 0, Vector2i(2048, 512)], ["heros", "heros_relief", 1, Vector2i(1024, 256)], ["roi", "roi_couleur", 0, Vector2i(3072, 768)], ["roi", "roi_relief", 1, Vector2i(1536, 384)], ["sol", "sol_herbe", 0, Vector2i(1536, 1536)], ["sol", "sol_terre", 1, Vector2i(1024, 1024)], ["bruit", "bruit", -1, Vector2i(512, 512)], ["icones", "icones", -1, Vector2i(1024, 1024)], ["objets", "objets", 0, Vector2i(1344, 1344)], ["noeuds", "noeuds", 0, Vector2i(1024, 512)]]
func _initialize() -> void:
	var seul := OS.get_cmdline_user_args()
	for p in PLANCHES:
		if not seul.is_empty() and not seul.has(p[1]): continue
		var v := SubViewport.new(); v.size = p[3] * (1 if p[2] < 0 else 2); v.disable_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE
		var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bake_%s.gdshader" % p[0]); if p[2] >= 0: m.set_shader_parameter("passe", p[2])
		r.material = m; v.add_child(r); root.add_child(v)
		await process_frame; await process_frame; await process_frame
		var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGB8 if p[0] in ["icones", "bruit", "sol"] else Image.FORMAT_RGBA8)
		if p[2] >= 0:
			pass
			im.resize(p[3].x, p[3].y, Image.INTERPOLATE_BILINEAR)
		if p[0] == "icones":
			var ic := Image.create(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8)
			for y in im.get_height(): for x in im.get_width(): var c := im.get_pixel(x, y); ic.set_pixel(x, y, Color(1, 1, 1, c.r))
			im = ic
		im.save_png("res://textures/%s.png" % p[1]); print("cuit ", p[1], " ", im.get_size()); v.queue_free()
	quit()
