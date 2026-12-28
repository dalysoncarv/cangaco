extends SceneTree
## Captura menus em janela real. Uso: --script res://testes/telas.gd -- cena saida "quadro:tecla,…" quadros [marcas]
## teclas: cima baixo esq dir ok volta q e  (enviadas como teclado físico)
const T := {"cima": KEY_UP, "baixo": KEY_DOWN, "esq": KEY_LEFT, "dir": KEY_RIGHT, "ok": KEY_ENTER, "volta": KEY_ESCAPE, "q": KEY_Q, "e": KEY_E, "k": KEY_K, "j": KEY_J}
func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)      # nunca rouba o teclado de quem está usando o computador
	await process_frame
	var a := OS.get_cmdline_user_args()
	var jogo: Node = root.get_node("Jogo")
	var salvar: Node = root.get_node("Salvar")
	salvar.pasta = "user://testes_telas_%s/" % a[1].get_file()
	root.get_node("Config").arquivo = "user://testes_config.cfg"
	jogo.pausar_sem_foco = false
	jogo.partida = salvar.partida_nova()
	if a.size() > 4:
		for m in a[4].split(",", false): jogo.partida.marcas[m] = true
		jogo.partida["fases_abertas"] = [1, 2]
		jogo.partida["fases_concluidas"] = [1]
		jogo.partida["melhor_tempo"] = {"1": 243.55}
		jogo.partida["sala"] = "02A"
		jogo.partida["sala_avancada"] = "02A"
		jogo.sala_atual = "02A"
		salvar.gravar(jogo.partida)
	change_scene_to_file(a[0])
	var cmds: Dictionary = {}
	for c in a[2].split(",", false): cmds[int(c.split(":")[0])] = c.split(":")[1]
	var qs: Array = Array(a[3].split(",")).map(func(s: String) -> int: return int(s))
	for q in range(0, int(qs.max()) + 1):
		if cmds.has(q):
			for ap: bool in [true, false]:
				var e := InputEventKey.new()
				e.keycode = T[cmds[q]]
				e.physical_keycode = T[cmds[q]]
				e.pressed = ap
				Input.parse_input_event(e)
				await process_frame
		await process_frame
		if q in qs:
			await RenderingServer.frame_post_draw
			root.get_viewport().get_texture().get_image().save_png("%s_%d.png" % [a[1], q])
	quit()
