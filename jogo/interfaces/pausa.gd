extends CanvasLayer
## Pausa: tudo para, inclusive o cronômetro. Aqui também se troca o chapéu e se recomeça a sala.

var aberta := false
var _raiz: Control
var _botoes: Array[LinhaMenu] = []
var _filho: Control

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS

func _notification(o: int) -> void:
	if o == NOTIFICATION_APPLICATION_FOCUS_OUT and Jogo.pausar_sem_foco and pode_abrir(): abrir()

func pode_abrir() -> bool:
	var m: Mundo = Jogo.mundo
	return not aberta and m != null and m.sala != null and not m.ocupado and not Jogo.em_conversa and not Jogo.trocando and m.sev.estado != Severino.Estado.MORTO

func _input(e: InputEvent) -> void:
	if e.is_echo(): return
	if not aberta:
		if e.is_action_pressed("pausar") and pode_abrir():
			get_viewport().set_input_as_handled()
			abrir()
		return
	if is_instance_valid(_filho): return
	if e.is_action_pressed("pausar") or e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		fechar()

func abrir() -> void:
	aberta = true
	get_tree().paused = true
	Som.tocar("menu_ok", -6.0)
	Som.conversa(true)
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.theme = Ui.tema()
	add_child(_raiz)
	var veu := ColorRect.new()
	veu.color = Color(0.04, 0.03, 0.1, 0.62)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(veu)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", Ui.moldura("painel", 12, 0))
	p.position = Vector2(196, 34)
	p.size = Vector2(248, 292)
	_raiz.add_child(p)
	var m: Mundo = Jogo.mundo
	var f: Dictionary = Dados.fase(m.sala.fase())
	_titulo("PAUSA", 46, Ui.OURO, 2)
	_titulo("%d · %s" % [m.sala.fase(), f.get("nome", "")], 76, Ui.CREME)
	_titulo("%s · %s" % [m.sala.titulo, Jogo.formatar_tempo(float(Jogo.partida["tempo_fase"].get(str(m.sala.fase()), 0.0)))], 92, Ui.APAGADO.lightened(0.25))
	_botoes.clear()
	var y := 116
	y = _botao("Continuar", y, fechar)
	y = _botao("Recomeçar sala", y, func() -> void:
		fechar()
		m.recomecar_sala())
	if Jogo.tem("matriz_entregue"):
		var c := LinhaMenu.nova("opcao", "Chapéu", Vector2(208, 24), "chapeu_ouro")
		c.opcoes = ["Couro", "Pesponto"]
		c.coluna = 86
		c.indice = 1 if str(Jogo.partida["chapeu"]) == "ouro" else 0
		c.position = Vector2(216, y)
		c.mudou.connect(func(i: int) -> void:
			Jogo.partida["chapeu"] = "ouro" if i == 1 else "couro"
			m.sev.atualizar_chapeu()
			m.hud.atualizar()
			Salvar.gravar(Jogo.partida)
			Som.tocar("chapeu", -6.0))
		_raiz.add_child(c)
		_botoes.append(c)
		y += 28
	y = _botao("Configurações", y, func() -> void:
		var t := Configuracoes.new()
		_abrir_filho(t, t.fechou))
	y = _botao("Seleção de fases", y, func() -> void:
		var t := Mapa.new()
		_abrir_filho(t, t.fechou))
	y = _botao("Voltar ao título", y, func() -> void:
		Salvar.gravar(Jogo.partida)
		aberta = false
		Som.conversa(false)
		Jogo.ir_para(Jogo.TITULO))
	p.size.y = y + 8 - p.position.y
	for i in _botoes.size():
		var b := _botoes[i]
		b.focus_neighbor_top = b.get_path_to(_botoes[posmod(i - 1, _botoes.size())])
		b.focus_neighbor_bottom = b.get_path_to(_botoes[(i + 1) % _botoes.size()])
	_botoes[0].grab_focus()

func _titulo(t: String, y: float, cor: Color, esc := 1) -> void:
	var l := Ui.rotulo(t, cor, esc > 1)
	l.scale = Vector2(esc, esc)
	l.size = Vector2(232.0 / esc, 16)
	l.position = Vector2(204, y)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raiz.add_child(l)

func _botao(t: String, y: int, f: Callable) -> int:
	var b := LinhaMenu.nova("botao", t, Vector2(208, 24))
	b.position = Vector2(216, y)
	b.acionado.connect(f)
	_raiz.add_child(b)
	_botoes.append(b)
	return y + 28

func _abrir_filho(t: Control, sinal: Signal) -> void:
	_filho = t
	var antes := get_viewport().gui_get_focus_owner()
	for b in _botoes: b.focus_mode = Control.FOCUS_NONE
	add_child(t)
	sinal.connect(func() -> void:
		_filho = null
		for b in _botoes: b.focus_mode = Control.FOCUS_ALL
		if is_instance_valid(antes): antes.grab_focus())

func fechar() -> void:
	if not aberta: return
	aberta = false
	_raiz.queue_free()
	Som.conversa(false)
	Som.tocar("menu_volta", -6.0)
	# a tecla que fechou a pausa não pode virar pulo nem reabrir o menu
	await get_tree().process_frame
	if aberta: return
	var m: Mundo = Jogo.mundo
	if m: m.sev.esquecer_comandos()
	get_tree().paused = false
