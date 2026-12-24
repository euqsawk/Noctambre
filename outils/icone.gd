extends SceneTree
func _initialize() -> void:
	var v := SubViewport.new(); v.size = Vector2i(1024, 1024); v.render_target_update_mode = SubViewport.UPDATE_ONCE; var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bake_appli.gdshader"); r.material = m; v.add_child(r); root.add_child(v)
	await process_frame; await process_frame; await process_frame
	for t in [512, 180, 144]: var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(t, t, Image.INTERPOLATE_LANCZOS); im.save_png("res://icons/icone_%d.png" % t)
	quit()
