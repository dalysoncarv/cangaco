extends SceneTree
## Partida inteira, do título aos créditos e à feira, só com teclado e comandos do InputMap. Sem teleporte e sem invulnerabilidade.
const ORDEM := ["01A", "01B", "01C", "01D", "02A", "02B", "02C", "02D", "03A", "03B", "03C", "03D"]
func tecla(k: Key) -> void:
	for v: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k; e.physical_keycode = k; e.pressed = v
		Input.parse_input_event(e)
		await process_frame
		await process_frame

func _initialize() -> void:
	await process_frame
	var jogo: Node = root.get_node("Jogo")
	var salvar: Node = root.get_node("Salvar")
	salvar.pasta = "user://testes_travessia/"
	root.get_node("Config").arquivo = "user://testes_travessia.cfg"
	jogo.pausar_sem_foco = false
	var d := DirAccess.open(salvar.pasta)
	if d: for f in d.get_files(): d.remove(f)
	change_scene_to_file("res://interfaces/titulo/titulo.tscn")
	for i in 30: await process_frame
	await tecla(KEY_ENTER)
	for i in 90: await process_frame
	var bot: Node = load("res://testes/bot.gd").new()
	bot.jogo = jogo
	bot.limite = 1200
	root.add_child(bot)
	var rotas: Dictionary = load("res://testes/rotas.gd").SALAS
	var erro := "" if jogo.mundo else "Novo jogo não abriu o mundo"
	var quedas := 0
	for id: String in ORDEM:
		if erro != "": break
		for tentativa in 4:             # cair e tentar de novo faz parte do jogo
			var passos: String = rotas[id]
			erro = await bot.rodar(passos)
			if erro == "": break
			quedas += 1
			bot.soltar_tudo()
			print("   nova tentativa em %s: %s" % [id, erro])
			for i in 90: await physics_frame
			if jogo.mundo.sala.id != id: erro = ""; break
			jogo.mundo.recomecar_sala()
			for i in 60: await physics_frame
		print("%s  %s  vida %d  tempo %s" % [id, "OK" if erro == "" else "FALHOU " + erro, jogo.partida.vida, jogo.formatar_tempo(jogo.partida.tempo)])
	if erro == "":
		bot.soltar_tudo()
		erro = await bot.rodar("w200 conversa sala=02A w60 conversa")
		for i in 400:
			if erro != "": break
			await process_frame
			if current_scene and current_scene.name == "Creditos": break
		if erro == "" and current_scene.name != "Creditos": erro = "não chegou aos créditos: %s" % current_scene.name
		elif erro == "":
			print("créditos abertos")
			for i in 90: await process_frame
			await tecla(KEY_ESCAPE)
			for i in 200: await process_frame
			if jogo.mundo == null or jogo.mundo.sala.id != "02A" or not jogo.mundo.sev.no_controle(): erro = "sem controle na feira"
			else: print("de volta à feira, com controle. Fases concluídas: %s  melhores tempos: %s" % [jogo.partida.fases_concluidas, jogo.partida.melhor_tempo])
	print("TRAVESSIA %s  %s  repetições %d" % ["OK" if erro == "" else "FALHOU", erro, quedas])
	quit(1 if erro != "" else 0)
