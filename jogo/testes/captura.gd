extends SceneTree
## Captura quadros reais do jogo em janela. Uso: --script res://testes/captura.gd -- pasta sala entrada quadros [comandos] [marcas]
## comandos: "60:+direita,90:+pular,96:-pular"  marcas: "agua,sino"
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)      # nunca rouba o teclado de quem está usando o computador
	await process_frame
	var a := OS.get_cmdline_user_args()
	var pasta := a[0]
	var jogo: Node = root.get_node("Jogo")
	var salvar: Node = root.get_node("Salvar")
	salvar.pasta = "user://testes_saves/"
	jogo.pausar_sem_foco = false
	root.get_node("Config").arquivo = "user://testes_config.cfg"
	jogo.partida = salvar.partida_nova()
	if a.size() > 5:
		for m in a[5].split(",", false): jogo.partida.marcas[m] = true
	jogo.sala_atual = a[1]
	jogo.entrada_atual = a[2]
	change_scene_to_file("res://scripts/mundo.tscn")
	await process_frame
	await process_frame
	var quadros: Array = Array(a[3].split(",")).map(func(s: String) -> int: return int(s))
	var cmds: Dictionary = {}
	if a.size() > 4:
		for c in a[4].split(",", false):
			var p := c.split(":")
			cmds[int(p[0])] = cmds.get(int(p[0]), []) + [p[1]]
	for q in range(0, int(quadros.max()) + 1):
		for c: String in cmds.get(q, []):
			if c.begins_with("@"):
				var xy := c.substr(1).split("/")
				jogo.mundo.sev.global_position = Vector2(float(xy[0]) * 16, float(xy[1]) * 16)
				continue
			if c == "*vencer":      # derruba o chefe, para fotografar o final
				var b: Node = get_first_node_in_group("chefe")
				b.marcas = 1; b._aberto = true; b._ir(8); b.estado = 1; b.receber_golpe(Vector2.ZERO, Vector2.RIGHT)
				continue
			var e := InputEventAction.new()
			e.action = c.substr(1)
			e.pressed = c.begins_with("+")
			Input.parse_input_event(e)
		await physics_frame
		await process_frame
		if q in quadros:
			await RenderingServer.frame_post_draw
			if OS.has_environment("SEM_HUD") and jogo.mundo: jogo.mundo.hud.visible = false; await RenderingServer.frame_post_draw
			var im := root.get_viewport().get_texture().get_image()
			var arq := "%s/%s_%s_%d.png" % [pasta, a[1], a[2], q]
			im.save_png(arq)
			var s: Node = jogo.mundo.sev if jogo.mundo else null
			print(arq, " ", im.get_size(), " ", s.global_position / 16.0 if s else "", " câmera ", root.get_camera_2d().get_screen_center_position() if root.get_camera_2d() else "", " fps ", Engine.get_frames_per_second())
	quit()
