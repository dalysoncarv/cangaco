class_name Configuracoes extends Control
## Geral, Vídeo, Áudio e Controles. Volumes e imagem têm prévia imediata; janela só muda em Aplicar e volta sozinha em 12 s.

signal fechou

const ABAS := ["GERAL", "VÍDEO", "ÁUDIO", "CONTROLES", "CONFORTO"]
const VIDEO := ["resolucao", "tela_cheia", "vsync", "escala"]
var _abas: LinhaMenu
var _corpo: Control
var _aba := 0
var _pendente: Dictionary = {}
var _linhas: Array[LinhaMenu] = []
var _aviso: Label
var _remapeando: LinhaMenu
var _acao_remap := ""
var _previa: TextureRect
var _rodape_v: Tecla

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = Ui.tema()
	var fundo := TextureRect.new()
	fundo.texture = load("res://cenarios/fase03/fundo/ceu.png")
	fundo.modulate = Color(0.45, 0.35, 0.6)
	add_child(fundo)
	var veu := ColorRect.new()
	veu.color = Color(0.063, 0.047, 0.141, 0.72)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veu)
	var eng := Ui.imagem("res://icones/cfg_geral.png")
	eng.scale = Vector2(2, 2)
	eng.position = Vector2(14, 5)
	add_child(eng)
	var t := Ui.rotulo("CONFIGURAÇÕES", Ui.CREME, true)
	t.scale = Vector2(2, 2)
	t.position = Vector2(54, 6)
	add_child(t)
	_painel(Rect2(8, 60, 624, 252))
	_painel(Rect2(8, 314, 624, 40))
	_abas = LinhaMenu.nova("abas", "", Vector2(472, 22))
	_abas.opcoes = ABAS
	_abas.position = Vector2(84, 40)
	_abas.mudou.connect(func(i: int) -> void: _mostrar(i))
	add_child(_abas)
	_corpo = Control.new()
	_corpo.position = Vector2(20, 72)
	_corpo.size = Vector2(600, 230)
	_corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_corpo)
	var volta := LinhaMenu.nova("botao", "Voltar", Vector2(108, 24))
	volta.position = Vector2(20, 322)
	volta.acionado.connect(voltar)
	add_child(volta)
	var aplica := LinhaMenu.nova("botao", "Aplicar", Vector2(108, 24))
	aplica.position = Vector2(512, 322)
	aplica.acionado.connect(aplicar)
	add_child(aplica)
	volta.name = "Voltar"
	aplica.name = "Aplicar"
	_aviso = Ui.rotulo("", Ui.OURO)
	_aviso.position = Vector2(136, 326)
	_aviso.size = Vector2(368, 16)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_aviso)
	Config.dispositivo_mudou.connect(_dizer_dispositivo)
	_mostrar(0)
	_dizer_dispositivo()
	_abas.grab_focus()

func _painel(r: Rect2) -> void:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", Ui.moldura("painel", 12, 0))
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)

func _dizer(texto: String, cor := Ui.OURO) -> void:
	_aviso.text = texto
	_aviso.add_theme_color_override("font_color", cor)

func _dizer_dispositivo() -> void:
	_dizer("Usando %s · LB/RB ou Q/E trocam de aba" % ("controle" if Config.usando_controle else "teclado e mouse"), Ui.APAGADO.lightened(0.25))

# ------------------------------------------------------------------ abas
func _mostrar(i: int) -> void:
	_aba = i
	_abas.indice = i
	_abas.queue_redraw()
	for c in _corpo.get_children():
		_corpo.remove_child(c)
		c.queue_free()
	_linhas.clear()
	_previa = null
	[_geral, _video, _audio, _controles, _conforto][i].call()
	_encadear()

func _encadear() -> void:
	var cadeia: Array = [_abas]
	for l in _linhas:
		if l.ativo: cadeia.append(l)
	cadeia.append_array([get_node("Voltar"), get_node("Aplicar")])
	for k in cadeia.size():
		var c: Control = cadeia[k]
		var a: Control = cadeia[posmod(k - 1, cadeia.size())]
		var d: Control = cadeia[(k + 1) % cadeia.size()]
		c.focus_neighbor_top = c.get_path_to(a)
		c.focus_neighbor_bottom = c.get_path_to(d)
		c.focus_previous = c.focus_neighbor_top
		c.focus_next = c.focus_neighbor_bottom
	for par: Array in [["Voltar", "Aplicar"], ["Aplicar", "Voltar"]]:
		get_node(par[0]).focus_neighbor_left = get_node(par[0]).get_path_to(get_node(par[1]))
		get_node(par[0]).focus_neighbor_right = get_node(par[0]).focus_neighbor_left

func _por(l: LinhaMenu, x: float, y: float) -> LinhaMenu:
	l.position = Vector2(x, y)
	_corpo.add_child(l)
	_linhas.append(l)
	return l

func _valor(chave: String) -> Variant:
	return _pendente.get(chave, Config.obter(chave))

func _opcao(rot: String, icone: String, chave: String, nomes: Array, x: float, y: float, w := 296.0, col := 126.0) -> LinhaMenu:
	var l := LinhaMenu.nova("opcao", rot, Vector2(w, 24), icone)
	l.opcoes = nomes
	l.coluna = col
	l.indice = clampi(int(_valor(chave)), 0, nomes.size() - 1)
	l.mudou.connect(func(i: int) -> void:
		var v: Variant = i
		if typeof(Config.PADRAO[chave]) == TYPE_BOOL: v = i == 1
		if chave in VIDEO:
			_pendente[chave] = v
			if v == Config.obter(chave): _pendente.erase(chave)
			_dizer("Mudança de vídeo pendente. Escolha Aplicar." if not _pendente.is_empty() else "")
		else: Config.definir(chave, v))
	return _por(l, x, y)

func _barra(rot: String, icone: String, chave: String, x: float, y: float, w := 296.0, col := 126.0, de := 0.0, ate := 1.0, porc := true) -> LinhaMenu:
	var l := LinhaMenu.nova("barra", rot, Vector2(w, 24), icone)
	l.coluna = col
	l.minimo = de
	l.maximo = ate
	l.porcento = porc
	l.passo = 0.05 if porc else 0.02
	l.valor = float(Config.obter(chave))
	l.mudou.connect(func(v: float) -> void:
		Config.definir(chave, v)
		if chave == "volume_efeitos": Som.tocar("moeda")
		elif chave == "volume_voz": Som.voz("severino"))
	return _por(l, x, y)

func _resolucoes() -> Array:
	return Config.RESOLUCOES.map(func(r: Vector2i) -> String: return "%d×%d" % [r.x, r.y])

const LD := ["Desligado", "Ligado"]
func _janela(x: float, y: float) -> void:
	_opcao("Resolução", "cfg_tela", "resolucao", _resolucoes(), x, y)
	_opcao("Modo de tela", "cfg_modo", "tela_cheia", ["Janela", "Tela cheia"], x, y + 23)
	_opcao("VSync", "cfg_vsync", "vsync", LD, x, y + 46)
	_barra("Brilho", "cfg_brilho", "brilho", x, y + 69, 296, 126, 0.7, 1.3, false)
	_barra("Contraste", "cfg_contraste", "contraste", x, y + 92, 296, 126, 0.7, 1.3, false)
	_opcao("Escala de pixel", "cfg_escala", "escala", ["Inteira", "Preencher"], x, y + 115)
	_opcao("Câmera", "cfg_modo", "camera", ["Perto", "Longe"], x, y + 138)
	_opcao("Vida no cenário", "cfg_vsync", "vida", LD, x, y + 161)

func _divisoria(r: Rect2) -> void:
	var d := ColorRect.new()
	d.color = Color("#704084")
	d.position = r.position
	d.size = r.size
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corpo.add_child(d)

func _geral() -> void:
	_janela(0, 6)
	_divisoria(Rect2(303, 0, 2, 226))
	_barra("Música", "cfg_musica", "volume_musica", 312, 6, 286, 98)
	_barra("SFX", "cfg_sfx", "volume_efeitos", 312, 34, 286, 98)
	_barra("Voz", "cfg_voz", "volume_voz", 312, 62, 286, 98)
	_divisoria(Rect2(314, 92, 280, 1))
	var l := LinhaMenu.nova("opcao", "Idioma", Vector2(286, 24), "cfg_idioma")
	l.opcoes = ["Português (BR)"]
	l.coluna = 110
	l.ativo = false
	_por(l, 312, 98)
	_opcao("Dificuldade", "cfg_dificuldade", "assistida", ["Normal", "Assistida"], 312, 126, 286, 110)
	_opcao("Cronômetro", "relogio", "cronometro", LD, 312, 154, 286, 110)
	var n := Ui.rotulo("Assistida: dano pela metade, avisos mais longos\ne mais folga nos pulos.", Ui.APAGADO.lightened(0.25))
	n.position = Vector2(318, 184)
	_corpo.add_child(n)

func _video() -> void:
	_janela(0, 6)
	_opcao("Efeitos", "cristal", "efeitos", ["Econômico", "Completo"], 0, 190)
	_opcao("Movimento reduzido", "", "movimento_reduzido", LD, 312, 146, 286, 150)
	_opcao("Clarões", "", "flashes", LD, 312, 174, 286, 150)
	_divisoria(Rect2(303, 0, 2, 226))
	var r := Ui.rotulo("PRÉVIA", Ui.OURO, true)
	r.position = Vector2(318, 2)
	_corpo.add_child(r)
	_previa = TextureRect.new()
	_previa.texture = load("res://interfaces/mapa/fase01.png")
	_previa.position = Vector2(318, 20)
	_previa.size = Vector2(272, 118)
	_previa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_previa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_previa.clip_contents = true
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/previa.gdshader")
	_previa.material = m
	_corpo.add_child(_previa)

func _audio() -> void:
	var y := 8
	for a: Array in [["Geral", "cfg_sfx", "volume_geral"], ["Música", "cfg_musica", "volume_musica"], ["Ambiente", "cfg_ambiente", "volume_ambiente"], ["Efeitos", "cfg_sfx", "volume_efeitos"], ["Vozes", "cfg_voz", "volume_voz"]]:
		_barra(a[0], a[1], a[2], 40, y, 520, 150)
		y += 32
	var n := Ui.rotulo("Todo aviso de perigo tem sinal visual equivalente.\nVolume zero em qualquer barra silencia aquele grupo.", Ui.APAGADO.lightened(0.25))
	n.position = Vector2(48, 180)
	_corpo.add_child(n)

func _conforto() -> void:
	_opcao("A câmera acompanha", "cfg_modo", "camera_ritmo", ["Calma", "Normal", "Rápida"], 40, 6, 520, 220)
	_opcao("Distância da câmera", "cfg_tela", "camera", ["Perto", "Longe"], 40, 32, 520, 220)
	_opcao("Tremor da tela", "cfg_vsync", "tremor", ["Sem tremor", "Fraco", "Forte"], 40, 58, 520, 220)
	_opcao("Tamanho das falas", "cfg_escala", "texto", ["Normal", "Grande"], 40, 84, 520, 220)
	_opcao("Falas aparecem", "cfg_voz", "texto_rapido", ["Letra por letra", "De uma vez"], 40, 110, 520, 220)
	_opcao("Movimento reduzido", "cfg_vsync", "movimento_reduzido", LD, 40, 136, 520, 220)
	_opcao("Dificuldade", "cfg_dificuldade", "assistida", ["Normal", "Assistida"], 40, 162, 520, 220)
	var n := Ui.rotulo("Câmera calma: não balança em pulo curto e vira devagar.\nMovimento reduzido desliga tremor, congelamento e balanço.", Ui.APAGADO.lightened(0.25))
	n.position = Vector2(48, 194)
	_corpo.add_child(n)

func _controles() -> void:
	var c := Ui.rotulo("AÇÃO", Ui.OURO, true)
	c.position = Vector2(8, -6)
	_corpo.add_child(c)
	for q: Array in [["TECLADO", 260], ["CONTROLE", 434]]:
		var t := Ui.rotulo(q[0], Ui.OURO, true)
		t.position = Vector2(q[1], -6)
		_corpo.add_child(t)
	var y := 10
	for a in Config.ACOES:
		var l := LinhaMenu.nova("comando", Config.NOMES_ACOES[a], Vector2(596, 17))
		l.coluna = 200
		l.teclas = [Config.rotulo(a, false), Config.rotulo(a, true)]
		l.acionado.connect(_comecar_remap.bind(l, a))
		_por(l, 0, y)
		y += 17
	var r := LinhaMenu.nova("botao", "Restaurar padrões", Vector2(180, 22))
	r.acionado.connect(func() -> void:
		Config.restaurar_comandos()
		_mostrar(3)
		_dizer("Comandos padrão restaurados.")
		_linhas[-1].grab_focus())
	_por(r, 208, y + 3)

# ------------------------------------------------------------------ remapear
func _comecar_remap(l: LinhaMenu, acao: String) -> void:
	await get_tree().process_frame
	_remapeando = l
	_acao_remap = acao
	l.esperando = true
	l.queue_redraw()
	_dizer("Esc cancela")

func _input(e: InputEvent) -> void:
	if not visible: return
	if _remapeando:
		_ouvir(e)
		return
	if get_node_or_null("Confirma"): return
	var q := 0
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_Q: q = -1
		elif e.physical_keycode == KEY_E: q = 1
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_LEFT_SHOULDER: q = -1
		elif e.button_index == JOY_BUTTON_RIGHT_SHOULDER: q = 1
	if q != 0:
		get_viewport().set_input_as_handled()
		Som.tocar("menu_move", -3.0)
		_mostrar(posmod(_aba + q, ABAS.size()))
		_abas.grab_focus()
	elif e.is_action_pressed("ui_cancel") and not e.is_echo():
		get_viewport().set_input_as_handled()
		voltar()

func _ouvir(e: InputEvent) -> void:
	var serve: bool = (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed) or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.6)
	if not serve: return
	get_viewport().set_input_as_handled()
	var l := _remapeando
	_remapeando = null
	l.esperando = false
	if e is InputEventKey and e.physical_keycode == KEY_ESCAPE and _acao_remap != "pausar":
		_dizer("Comando mantido.")
	else:
		var n: InputEvent
		if e is InputEventKey:
			n = InputEventKey.new()
			n.physical_keycode = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		elif e is InputEventJoypadButton:
			n = InputEventJoypadButton.new()
			n.button_index = e.button_index
		else:
			n = InputEventJoypadMotion.new()
			n.axis = e.axis
			n.axis_value = signf(e.axis_value)
		n.device = -1
		var erro := Config.remapear(_acao_remap, n)
		if erro != "":
			Som.tocar("menu_nega")
			_dizer(erro, Color("#ff8a7a"))
		else:
			Som.tocar("menu_ok")
			_dizer("%s agora usa %s." % [Config.NOMES_ACOES[_acao_remap], Config.rotulo_evento(n)])
	l.teclas = [Config.rotulo(_acao_remap, false), Config.rotulo(_acao_remap, true)]
	l.queue_redraw()

# ------------------------------------------------------------------ aplicar e voltar
func aplicar() -> void:
	if _pendente.is_empty():
		Config.gravar()
		_dizer("Preferências guardadas.")
		return
	var antes: Dictionary = {}
	for k: String in _pendente:
		antes[k] = Config.obter(k)
		Config.valores[k] = _pendente[k]
	_pendente.clear()
	Config.aplicar_video()
	var c := Confirma.abrir(self, "Manter estas mudanças de vídeo?", "Manter", "Desfazer", 12.0)
	c.name = "Confirma"
	c.respondeu.connect(func(sim: bool) -> void:
		if not sim:
			for k: String in antes: Config.valores[k] = antes[k]
			Config.aplicar_video()
			_dizer("Vídeo anterior restaurado.")
		else:
			_dizer("Mudança de vídeo mantida.")
		Config.gravar()
		_mostrar(_aba))

func voltar() -> void:
	_pendente.clear()
	Config.gravar()
	Som.tocar("menu_volta", -3.0)
	fechou.emit()
	queue_free()
