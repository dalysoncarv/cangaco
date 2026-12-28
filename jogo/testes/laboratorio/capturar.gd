extends SceneTree
## Grava uma imagem por recurso. Uso: --script res://testes/laboratorio/capturar.gd -- pasta
func _initialize() -> void:
	await process_frame
	var lab: Node2D = load("res://testes/laboratorio/laboratorio.tscn").instantiate()
	root.add_child(lab)
	for i in 12:
		lab.mostrar(i)
		for q in 24: await process_frame
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [OS.get_cmdline_user_args()[0], i + 1])
	quit()
