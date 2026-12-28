class_name Mapa extends Control
## Seleção de fases: cartões ilustrados com medalha, segredos e melhor tempo. Revisitar não mexe no ponto mais avançado.

signal fechou

const LARG := 196.0
const ALT := 214.0
var _fases: Array = []
var _foco := 0
var _pagina := 0
var _d: Dictionary = {}
var _painel: StyleBoxTexture
var _painel_foco: StyleBoxTexture
var _botao: StyleBoxTexture
var _t := 0.0
var _saindo := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	focus_mode = Control.FOCUS_ALL
	focus_neighbor_left = NodePath(".")
	focus_neighbor_right = NodePath(".")
	focus_neighbor_top = NodePath(".")
	focus_neighbor_bottom = NodePath(".")
	_fases = Dados.fases.filter(func(f: Dictionary) -> bool: return bool(f.get("jogavel", false)))
	_d = Salvar.ler()
	if _d.is_empty(): _d = Salvar.partida_nova()
	_painel = Ui.moldura("painel", 12, 0)
	_painel_foco = Ui.moldura("painel_foco", 12, 0)
	_botao = Ui.moldura("linha_foco", 6, 0)
	var ult := int(str(_d.get("sala_avancada", "01A")).substr(0, 2))
	for i in _fases.size():
		if int(_fases[i].numero) == ult: _foco = i
	if ult < 4 and _fases.size() > 3: _foco = 3      # abre nas fases novas
	_pagina = _foco / 3
	grab_focus()

func aberto(i: int) -> bool:
	return int(_fases[i].numero) in [4, 5, 6, 7, 8, 9, 11] or int(_fases[i].numero) in _d["fases_abertas"]

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

var _guardadas: Dictionary = {}     # manter a referência: textura solta some antes de ser desenhada
func _tex(n: String) -> Texture2D:
	if not _guardadas.has(n): _guardadas[n] = load(("res://interfaces/%s.png" % n).simplify_path())
	return _guardadas[n]

func _x(i: int) -> float:
	return 14.0 + (i % 3) * (LARG + 12.0)

func _gui_input(e: InputEvent) -> void:
	if _saindo: return
	if e.is_action_pressed("ui_left", true): _mover(-1)
	elif e.is_action_pressed("ui_right", true): _mover(1)
	elif e.is_action_pressed("ui_accept") and not e.is_echo(): _entrar()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Rect2(170, 284, 300, 30).has_point(e.position): _mover(-3 if e.position.x < 320.0 else 3)
	elif (e is InputEventMouseMotion and LinhaMenu.ponteiro_andou(e.global_position)) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i in range(_pagina * 3, mini(_fases.size(), _pagina * 3 + 3)):
			if Rect2(_x(i), 62, LARG, ALT).has_point(e.position):
				if _foco != i: _mover(i - _foco)
				if e is InputEventMouseButton: _entrar()
	else: return
	accept_event()

func _input(e: InputEvent) -> void:
	if _saindo or e.is_echo(): return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_saindo = true
		Som.tocar("menu_volta", -3.0)
		fechou.emit()
		queue_free()

func _mover(d: int) -> void:
	_foco = posmod(_foco + d, _fases.size())
	_pagina = _foco / 3
	Som.tocar("menu_move", -4.0)

func _entrar() -> void:
	if not aberto(_foco):
		Som.tocar("menu_nega", -2.0)
		return
	_saindo = true
	Som.tocar("menu_ok")
	Jogo.abrir_fase(int(_fases[_foco].numero))

func _texto(t: String, x: float, y: float, cor: Color, neg := false, meio := false) -> void:
	var f := Ui.fonte(neg)
	if meio: x = roundf(x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2.0)
	draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cor)

func _draw() -> void:
	draw_texture(_tex("titulo/ceu"), Vector2.ZERO, Color(0.42, 0.3, 0.55))
	draw_rect(Rect2(0, 0, 640, 360), Color(0.063, 0.047, 0.141, 0.6))
	draw_set_transform(Vector2(320, 36), 0.0, Vector2(2, 2))
	_texto("SELEÇÃO DE FASES", 0, 0, Ui.CREME, true, true)
	draw_set_transform(Vector2.ZERO)
	for i in range(_pagina * 3, mini(_fases.size(), _pagina * 3 + 3)): _cartao(i)
	_texto("<<  Página %d de %d  >>" % [_pagina + 1, ceili(_fases.size() / 3.0)], 320, 304, Ui.OURO, true, true)
	var dica := "← → escolher      Enter visitar      Esc voltar" if not Config.usando_controle else "◄ ► escolher      A visitar      B voltar"
	_texto(dica.replace("◄ ►", "← →"), 320, 330, Ui.CREME, false, true)
	_texto("Visitar uma fase não apaga o ponto mais avançado.", 320, 348, Ui.APAGADO.lightened(0.25), false, true)

func _cartao(i: int) -> void:
	var f: Dictionary = _fases[i]
	var n := int(f.numero)
	var x := _x(i)
	var foco := i == _foco
	var y := 62.0 - (3.0 if foco else 0.0)
	var livre := aberto(i)
	draw_style_box(_painel_foco if foco else _painel, Rect2(x, y, LARG, ALT))
	draw_texture(_tex("mapa/fase%02d" % n), Vector2(x + 6, y + 6), Color.WHITE if livre else Color(0.28, 0.24, 0.4))
	draw_rect(Rect2(x + 6, y + 110, LARG - 12, 1), Ui.OURO if foco else Color("#704084"))
	if not livre:
		draw_texture(_tex("../icones/cadeado"), Vector2(x + LARG / 2 - 8, y + 48))
	_texto("%d" % n, x + 14, y + 130, Ui.OURO, true)
	_texto(str(f.nome) if livre else "Caminho fechado", x + (36 if n > 9 else 28), y + 130, Ui.BRANCO if livre else Ui.APAGADO, true)
	if not livre:
		_texto("Conclua a fase anterior.", x + 14, y + 150, Ui.APAGADO.lightened(0.15))
		return
	_texto(str(f.ato), x + 14, y + 148, Ui.APAGADO.lightened(0.25))
	var seg: Array = f.get("segredos", [])
	var achados := seg.filter(func(m: String) -> bool: return bool((_d["marcas"] as Dictionary).get(m, false))).size()
	var sx := x + 14
	for k in seg.size():
		draw_texture(_tex("../icones/estrela"), Vector2(sx, y + 158), Color.WHITE if k < achados else Color(0.22, 0.17, 0.36))
		sx += 18
	if not seg.is_empty(): _texto("Segredos %d de %d" % [achados, seg.size()], sx + 4, y + 171, Ui.CREME)
	var melhor := float(_d["melhor_tempo"].get(str(n), 0.0))
	draw_texture(_tex("../icones/relogio"), Vector2(x + 14, y + 182))
	_texto(Jogo.formatar_tempo(melhor) if melhor > 0.0 else "Sem tempo", x + 36, y + 195, Ui.CREME)
	if n in _d["fases_concluidas"]:
		draw_texture(_tex("../icones/medalha"), Vector2(x + LARG - 36, y + 178 + (roundf(sin(_t * 3.0)) if foco and not Config.obter("movimento_reduzido") else 0.0)))
