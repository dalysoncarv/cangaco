extends SceneTree
## Executa rotas isoladas: --script res://testes/rota.gd -- 01A inicio [marcas] ["passos"]
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args()
	var jogo: Node = root.get_node("Jogo")
	root.get_node("Salvar").pasta = "user://testes_saves_%s/" % a[0]
	root.get_node("Jogo").pausar_sem_foco = false
	root.get_node("Config").arquivo = "user://testes_config.cfg"
	jogo.partida = root.get_node("Salvar").partida_nova()
	if a.size() > 2:
		for m in a[2].split(",", false): jogo.partida.marcas[m] = true
	jogo.sala_atual = a[0].substr(0, 3)
	jogo.entrada_atual = a[1]
	change_scene_to_file("res://scripts/mundo.tscn")
	for i in 6: await process_frame
	var bot: Node = load("res://testes/bot.gd").new()
	bot.jogo = jogo
	bot.limite = 1000
	root.add_child(bot)
	jogo.mundo.sev.vida_mudou.connect(func() -> void: print("   vida ", jogo.mundo.sev.vida, " em ", (jogo.mundo.sev.global_position / 16.0).snapped(Vector2(0.1, 0.1))))
	var r: Dictionary = load("res://testes/rotas.gd").SALAS
	var passos: String = a[3] if a.size() > 3 else r[a[0]]
	var erro: String = await bot.rodar(passos)
	bot.soltar_tudo()
	print("%s %s  %s  quadros %d  marcas %s" % [a[0], "OK" if erro == "" else "FALHOU", erro, bot.quadros, jogo.partida.marcas.keys()])
	quit(1 if erro != "" else 0)
