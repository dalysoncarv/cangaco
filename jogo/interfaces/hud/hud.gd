class_name Hud extends CanvasLayer
## Retrato, corações, carga do dash, itens, relógio, dicas de comando e barra do duelo.

const CORACAO := preload("res://icones/coracao.png")
const VAZIO := preload("res://icones/coracao_vazio.png")
const BARRA := preload("res://interfaces/hud/barra_chefe.png")
const MARCA := preload("res://interfaces/hud/marca_chefe.png")

var sev: Severino
var _raiz: Control
var _rosto: TextureRect
var _coracoes: Control
var _dash: TextureRect
var _itens: HBoxContainer
var _relogio: Label
var _relogio_caixa: Control
var _dica: PanelContainer
var _dica_linha: HBoxContainer
var _dica_atual: Node
var _conv: PanelContainer
var _conv_tecla: Tecla
var _conv_rot: Label
var _titulo: Control
var _aviso: PanelContainer
var _aviso_rot: Label
var _chefe: Control
var _marcas := 6
var _marcas_max := 6
var _nome_chefe := "CORONEL DE FERRO"
var _barra: Control
var _est_mostra := 100.0     # rastro claro que desce atrasado
var _nega := 0.0             # pisca em vermelho quando falta fôlego
var _perto := 0.0            # barrinha junto do corpo aparece só quando importa
var _treme := 0.0
var _tw_titulo: Tween
var _tw_aviso: Tween

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = Ui.tema()
	add_child(_raiz)
	_rosto = Ui.imagem("res://interfaces/hud/rosto_severino.png")
	_rosto.position = Vector2(8, 7)
	_raiz.add_child(_rosto)
	_coracoes = Control.new()
	_coracoes.position = Vector2(50, 12)
	_coracoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coracoes.draw.connect(_desenhar_coracoes)
	_raiz.add_child(_coracoes)
	_barra = Control.new()
	_barra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.draw.connect(_desenhar_estamina)
	_raiz.add_child(_barra)
	_dash = Ui.imagem("res://icones/dash.png")
	_dash.position = Vector2(50, 33)
	_raiz.add_child(_dash)
	_itens = Ui.caixa(false, 5) as HBoxContainer
	_itens.position = Vector2(68, 31)
	_raiz.add_child(_itens)
	_relogio_caixa = Control.new()
	_relogio_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relogio_caixa.position = Vector2(546, 8)
	_raiz.add_child(_relogio_caixa)
	_relogio_caixa.add_child(Ui.imagem("res://icones/relogio.png"))
	_relogio = Ui.rotulo_mundo("00:00.00")
	_relogio.position = Vector2(18, 0)
	_relogio_caixa.add_child(_relogio)
	# dica
	_dica = Ui.painel("fala", 8, 7)
	_dica_linha = Ui.caixa(false, 6) as HBoxContainer
	_dica.add_child(_dica_linha)
	_dica.visible = false
	_raiz.add_child(_dica)
	# conversar
	_conv = Ui.painel("fala", 8, 5)
	var l := Ui.caixa(false, 5)
	_conv_tecla = Tecla.new("interagir")
	l.add_child(_conv_tecla)
	_conv_rot = Ui.rotulo("CONVERSAR", Ui.CREME, true)
	l.add_child(_conv_rot)
	_conv.add_child(l)
	_conv.visible = false
	_raiz.add_child(_conv)
	# aviso
	_aviso = Ui.painel("fala", 8, 7)
	_aviso_rot = Ui.rotulo("", Ui.OURO, true)
	_aviso.add_child(_aviso_rot)
	_aviso.visible = false
	_raiz.add_child(_aviso)
	_titulo = Control.new()
	_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_titulo.visible = false
	_raiz.add_child(_titulo)
	_chefe = Control.new()
	_chefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chefe.position = Vector2(222, 326)
	_chefe.visible = false
	_raiz.add_child(_chefe)
	_chefe.draw.connect(_desenhar_chefe)
	Jogo.marca_mudou.connect(func(_m: String) -> void: atualizar())

func ligar(s: Severino) -> void:
	sev = s
	s.vida_mudou.connect(func() -> void:
		_treme = 0.3
		_coracoes.queue_redraw())
	s.dash_mudou.connect(func() -> void: _dash.texture = load("res://icones/dash.png" if s.tem_dash else "res://icones/dash_vazio.png"))
	s.estamina_negada.connect(func() -> void: _nega = 0.4)
	atualizar()

func _desenhar_estamina() -> void:
	if sev == null: return
	var e := sev.estamina
	var cor := Color("#58D0B8") if e >= sev.custo_dash() * 2.0 else Color("#FFC048") if e >= sev.custo_dash() else Color("#F05848")
	if _nega > 0.0 and int(_nega * 20.0) % 2 == 0: cor = Color.WHITE
	_faixa_estamina(Rect2(50, 25, 56, 6), e, cor)
	if _perto > 0.02:
		var p := (na_tela(sev.pos_visual() + Vector2(0, -44)) - Vector2(11, 0)).round()
		_barra.modulate.a = 1.0
		_faixa_estamina(Rect2(p, Vector2(22, 4)), e, cor, minf(1.0, _perto * 3.0))

func _faixa_estamina(r: Rect2, e: float, cor: Color, a := 1.0) -> void:
	_barra.draw_rect(r, Color(Ui.TINTA, a))
	var d := Rect2(r.position + Vector2.ONE, r.size - Vector2(2, 2))
	_barra.draw_rect(d, Color(Color("#38284c"), a))
	_barra.draw_rect(Rect2(d.position, Vector2(roundf(d.size.x * _est_mostra / 100.0), d.size.y)), Color(Color("#FFF0C8"), 0.7 * a))
	_barra.draw_rect(Rect2(d.position, Vector2(roundf(d.size.x * e / 100.0), d.size.y)), Color(cor, a))
	_barra.draw_rect(Rect2(d.position, Vector2(roundf(d.size.x * e / 100.0), 1)), Color(cor.lightened(0.45), a))
	# marcas: cada trecho paga um dash
	var n := 1
	while n * sev.custo_dash() < 100.0:
		_barra.draw_rect(Rect2(d.position + Vector2(roundf(d.size.x * n * sev.custo_dash() / 100.0), 0), Vector2(1, d.size.y)), Color(Ui.TINTA, a))
		n += 1

func atualizar() -> void:
	var ouro := str(Jogo.partida.get("chapeu", "couro")) == "ouro"
	_rosto.texture = load("res://interfaces/hud/rosto_severino%s.png" % ("_ouro" if ouro else ""))
	for c in _itens.get_children(): c.queue_free()
	if Jogo.tem("moeda_feira") and not Jogo.tem("remendo_comprado"): _item("moeda")
	if Jogo.tem("remendo_comprado"): _item("remendo")
	if Jogo.tem("folheto"): _item("folheto")
	if Jogo.tem("matriz_encontrada") and not Jogo.tem("matriz_entregue"): _item("matriz")
	if Jogo.tem("chapa_cobre"): _item("chapa")
	_coracoes.queue_redraw()

func _item(n: String) -> void:
	_itens.add_child(Ui.imagem("res://icones/%s.png" % n))

func _desenhar_coracoes() -> void:
	var v := sev.vida if sev else 8
	for i in 4:
		var p := Vector2(i * 14, 0)
		if _treme > 0.0 and not Config.obter("movimento_reduzido"): p.y += roundf(sin(_treme * 60.0 + i) * 1.4)
		var resto := v - i * 2
		_coracoes.draw_texture(CORACAO if resto >= 2 else VAZIO, p)
		if resto == 1:
			_coracoes.draw_texture_rect_region(CORACAO, Rect2(p, Vector2(6, 10)), Rect2(0, 0, 6, 10))

func _process(dt: float) -> void:
	if _treme > 0.0:
		_treme = maxf(0.0, _treme - dt)
		_coracoes.queue_redraw()
	if sev and is_instance_valid(sev):
		_est_mostra = maxf(sev.estamina, _est_mostra - 70.0 * dt)
		_nega = maxf(0.0, _nega - dt)
		_perto = 0.8 if sev.estamina < 99.0 and sev.no_controle() else maxf(0.0, _perto - dt)
		_barra.queue_redraw()
	_relogio_caixa.visible = bool(Config.obter("cronometro"))
	_relogio.text = Jogo.formatar_tempo(float(Jogo.partida.get("tempo", 0.0)))
	if _chefe.visible: _chefe.queue_redraw()
	if _dica_atual and not is_instance_valid(_dica_atual): ocultar_dica(null)
	elif _dica.visible and _dica_atual:
		_ancorar(_dica, (_dica_atual as Node2D).global_position + Vector2(0, -78))
		_dica.visible = not Jogo.em_conversa

func na_tela(p: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * p

func _ancorar(c: Control, mundo_pos: Vector2) -> void:
	c.size = Vector2.ZERO
	var p := na_tela(mundo_pos) - Vector2(c.size.x / 2.0, c.size.y)
	c.position = p.clamp(Vector2(6, 50), Vector2(634, 354) - c.size).round()

# --- dicas ------------------------------------------------------------------
func mostrar_dica(d: Node) -> void:
	_dica_atual = d
	for c in _dica_linha.get_children():
		_dica_linha.remove_child(c)
		c.queue_free()
	for a in str(d.acoes).split(",", false):
		if a == "+": _dica_linha.add_child(Ui.rotulo("+", Ui.OURO, true))
		else: _dica_linha.add_child(Tecla.new(a))
	_dica_linha.add_child(Ui.rotulo(d.texto))
	_dica.visible = true

func ocultar_dica(d: Node) -> void:
	if d == null or d == _dica_atual:
		_dica.visible = false
		_dica_atual = null

func mostrar_interacao(alvo: Node) -> void:
	if alvo == null:
		_conv.visible = false
		return
	_conv_rot.text = alvo.rotulo_interacao()
	_conv.visible = true
	_ancorar(_conv, alvo.ponto_interacao())

# --- avisos -----------------------------------------------------------------
func avisar(texto: String) -> void:
	_aviso_rot.text = texto
	_aviso.size = Vector2.ZERO
	_aviso.visible = true
	_aviso.position = Vector2(roundf(320 - _aviso.size.x / 2.0), 46)
	if _tw_aviso: _tw_aviso.kill()
	_tw_aviso = create_tween()
	_tw_aviso.tween_interval(2.6)
	_tw_aviso.tween_callback(func() -> void: _aviso.visible = false)

func mostrar_titulo(fase: String, sala: String) -> void:
	for c in _titulo.get_children(): c.queue_free()
	var a := Ui.rotulo_mundo(fase, Ui.OURO)
	var b := Ui.rotulo_mundo(sala, Ui.BRANCO)
	_titulo.add_child(a)
	_titulo.add_child(b)
	a.position = Vector2(14, 58)
	b.position = Vector2(14, 74)
	_titulo.visible = true
	if _tw_titulo: _tw_titulo.kill()
	_tw_titulo = create_tween()
	_titulo.position.x = -160
	_tw_titulo.tween_property(_titulo, "position:x", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tw_titulo.tween_interval(2.2)
	_tw_titulo.tween_property(_titulo, "position:x", -240.0, 0.25)
	_tw_titulo.tween_callback(func() -> void: _titulo.visible = false)

# --- chefe ------------------------------------------------------------------
func mostrar_chefe(ligado: bool, marcas := 6, maximo := 6, nome := "CORONEL DE FERRO") -> void:
	_nome_chefe = nome
	_marcas = marcas
	_marcas_max = maximo
	_chefe.visible = ligado

func _desenhar_chefe() -> void:
	var f := Ui.fonte(true)
	var nome := _nome_chefe
	var x := roundf(98 - f.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2.0)
	_chefe.draw_string(f, Vector2(x + 1, -3), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Ui.TINTA)
	_chefe.draw_string(f, Vector2(x, -4), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Ui.CREME)
	_chefe.draw_texture(BARRA, Vector2.ZERO)
	for i in _marcas:
		_chefe.draw_texture(MARCA, Vector2(4 + i * 31, 3))

func esconder(v: bool) -> void:
	_raiz.visible = not v
