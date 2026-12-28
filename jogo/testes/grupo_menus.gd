extends RefCounted
## Navegação por teclado, do título ao jogo e de volta.
var t: SceneTree

func foco() -> String:
	var f := t.root.gui_get_focus_owner()
	return f.rotulo if f is LinhaMenu else str(f.get_script().get_global_name()) if f and f.get_script() else ""

func ir(alvo: String, k := KEY_DOWN, limite := 12) -> bool:
	for i in limite:
		if foco() == alvo: return true
		await t.tecla(k)
	return foco() == alvo

func titulo() -> void:
	t.jogo.ir_para(t.jogo.TITULO)
	await t.esperar(func() -> bool: return t.current_scene is Titulo and not t.jogo.trocando)
	await t.esperar(func() -> bool: return false, 30)

func rodar(t_: SceneTree) -> void:
	t = t_
	await titulo()
	t.conferir("sem progresso o foco abre em Novo jogo e pula Continuar", foco() == "Novo jogo" and await ir("Seleção de fases", KEY_DOWN, 1), foco())
	await _ponteiro_parado()
	await t.tecla(KEY_ENTER)
	await t.esperar(func() -> bool: return false, 5)
	var no_mapa := foco() == "Mapa"
	# a fase 10 só abre depois de vencer a 9
	for i in 4: await t.tecla(KEY_LEFT)
	await t.tecla(KEY_ENTER)
	await t.esperar(func() -> bool: return false, 10)
	var travou: bool = t.current_scene is Titulo and not t.jogo.trocando
	await t.tecla(KEY_ESCAPE)
	t.conferir("mapa abre, recusa fase fechada e volta", no_mapa and travou and foco() == "Seleção de fases", foco())
	await _config()
	await ir("Novo jogo")
	await t.tecla(KEY_ENTER)
	var entrou: bool = await t.esperar(func() -> bool: return t.jogo.mundo != null and t.jogo.mundo.sala != null and not t.jogo.trocando)
	await t.fisica(20)
	t.conferir("Novo jogo entra em 01A com controle", entrou and t.jogo.mundo.sala.id == "01A" and t.jogo.mundo.sev.no_controle())
	await _pausa()
	await titulo()
	t.conferir("com progresso o foco abre em Continuar", foco() == "Continuar", foco())
	await ir("Novo jogo", KEY_UP)
	await t.tecla(KEY_ENTER)
	await t.esperar(func() -> bool: return false, 6)
	var pergunta := foco() == "Manter partida"
	await t.tecla(KEY_ENTER)
	await t.esperar(func() -> bool: return false, 6)
	t.conferir("Novo jogo pede confirmação e o padrão é manter", pergunta and t.salvar.existe() and t.current_scene is Titulo and foco() == "Novo jogo", foco())
	await ir("Continuar")
	await t.tecla(KEY_ENTER)
	t.conferir("Continuar volta à partida", await t.esperar(func() -> bool: return t.jogo.mundo != null and t.jogo.mundo.sala != null and not t.jogo.trocando))
	await titulo()
	await ir("Créditos"); await t.tecla(KEY_ENTER)
	var cred: bool = await t.esperar(func() -> bool: return t.current_scene is Creditos and not t.jogo.trocando)
	await t.tecla(KEY_ESCAPE)
	t.conferir("Créditos do menu voltam ao título", cred and await t.esperar(func() -> bool: return t.current_scene is Titulo and not t.jogo.trocando))
	# revisitar não apaga o ponto mais avançado
	var d: Dictionary = t.salvar.ler()
	d["sala"] = "03B"; d["sala_avancada"] = "03B"; d["entrada"] = "inicio"; d["fases_abertas"] = [1, 2, 3]
	t.salvar.gravar(d)
	t.jogo.abrir_fase(1)
	await t.esperar(func() -> bool: return t.jogo.mundo != null and t.jogo.mundo.sala != null and not t.jogo.trocando)
	await t.jogo.mundo.trocar_sala("01B", "inicio")
	await t.fisica(10)
	t.conferir("revisitar a fase 1 mantém Continuar em 03B", t.salvar.ler().sala == "03B", t.salvar.ler().sala)

func _mover_mouse(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
	await t.process_frame
	await t.process_frame

func _ponteiro_parado() -> void:
	var alvo: LinhaMenu = null
	for n in t.current_scene.find_children("*", "", true, false):
		if n is LinhaMenu and n.rotulo == "Créditos": alvo = n
	var p := t.root.get_final_transform() * alvo.get_global_rect().get_center()
	LinhaMenu._ponteiro = Vector2.INF
	await _mover_mouse(p)
	var parado := foco()
	await _mover_mouse(p + Vector2(6, 0))
	t.conferir("ponteiro parado não rouba a seleção; ponteiro em movimento seleciona", parado == "Seleção de fases" and foco() == "Créditos", "%s → %s" % [parado, foco()])
	await ir("Seleção de fases", KEY_UP)

func _config() -> void:
	await ir("Configurações"); await t.tecla(KEY_ENTER)
	await t.esperar(func() -> bool: return false, 6)
	var c: Configuracoes = null
	for n in t.current_scene.get_children():
		if n is Configuracoes: c = n
	if c == null:
		t.conferir("configurações abrem", false)
		return
	var abas: Array = []
	for i in Configuracoes.ABAS.size():
		abas.append(c._linhas.size())
		await t.tecla(KEY_E)
	t.conferir("cinco abas com conteúdo, trocadas por E", c._aba == 0 and abas.min() >= 5, abas)
	# volume por teclado
	await ir("Música")
	var v0: float = t.config.obter("volume_musica")
	await t.tecla(KEY_LEFT); await t.tecla(KEY_LEFT)
	var bus: float = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica"))
	t.conferir("volume responde na hora", t.config.obter("volume_musica") < v0 and bus < linear_to_db(v0) - 0.5, "%.2f → %.2f, %.1f dB" % [v0, t.config.obter("volume_musica"), bus])
	# vídeo: aplicar e deixar o prazo passar
	await ir("Modo de tela", KEY_UP); await t.tecla(KEY_RIGHT)
	var pendente: bool = not bool(t.config.obter("tela_cheia"))
	await ir("Aplicar", KEY_DOWN, 20)
	c.aplicar()
	var mudou: bool = t.config.obter("tela_cheia")
	var q0 := Time.get_ticks_msec()
	var quadros := 0
	while bool(t.config.obter("tela_cheia")) and quadros < 900:
		await t.process_frame
		quadros += 1
	t.conferir("vídeo só muda em Aplicar e volta sozinho em 12 s", pendente and mudou and quadros > 700 and quadros < 740, "%.1f s simulados" % (quadros / 60.0))
	# remapeamento: conflito e aceite
	c._mostrar(3)
	await t.esperar(func() -> bool: return false, 3)
	await ir("Dash"); await t.tecla(KEY_ENTER); await t.esperar(func() -> bool: return false, 3); await t.tecla(KEY_SPACE)
	var recusou: bool = t.config.rotulo("dash", false) == "Shift" and c._aviso.text.contains("já usa")
	await t.tecla(KEY_ENTER); await t.esperar(func() -> bool: return false, 3); await t.tecla(KEY_L)
	var aceitou: bool = t.config.rotulo("dash", false) == "L"
	await ir("Restaurar padrões"); await t.tecla(KEY_ENTER); await t.esperar(func() -> bool: return false, 3)
	t.conferir("remapear recusa conflito, aceita tecla livre e restaura", recusou and aceitou and t.config.rotulo("dash", false) == "Shift", "recusou %s, aceitou %s" % [recusou, aceitou])
	await t.tecla(KEY_ESCAPE)
	await t.esperar(func() -> bool: return false, 4)
	t.conferir("voltar devolve o foco ao título", foco() == "Configurações", foco())

func _pausa() -> void:
	var m: Mundo = t.jogo.mundo
	await t.tecla(KEY_ESCAPE)
	await t.esperar(func() -> bool: return false, 4)
	var parado: bool = t.paused and m.pausa.aberta
	var tempo := float(t.jogo.partida["tempo"])
	await t.esperar(func() -> bool: return false, 60)
	var relogio := float(t.jogo.partida["tempo"]) == tempo
	await ir("Configurações"); await t.tecla(KEY_ENTER); await t.esperar(func() -> bool: return false, 5)
	await t.tecla(KEY_ESCAPE); await t.esperar(func() -> bool: return false, 5)
	var ainda: bool = m.pausa.aberta and foco() == "Configurações"
	await t.tecla(KEY_ESCAPE); await t.esperar(func() -> bool: return false, 5)
	t.conferir("pausa para o mundo e o relógio; configurações voltam à pausa", parado and relogio and ainda and not t.paused and not m.pausa.aberta, "parado %s, relógio %s, volta %s" % [parado, relogio, ainda])
	await t.tecla(KEY_ESCAPE); await t.esperar(func() -> bool: return false, 4)
	await t.tecla(KEY_SPACE)
	await t.fisica(6)
	t.conferir("fechar a pausa com pular não faz Severino pular", not t.paused and m.sev._no_chao)
