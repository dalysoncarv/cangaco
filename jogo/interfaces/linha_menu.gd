class_name LinhaMenu extends Control
## Linha de menu com foco: botão, opção com setas, barra de valor, comando remapeável ou fileira de abas.

signal mudou(valor: Variant)
signal acionado

const SETA_E := preload("res://interfaces/tema/seta_e.png")
const SETA_D := preload("res://interfaces/tema/seta_d.png")
const PINO := preload("res://interfaces/tema/pino.png")

var tipo := "botao"
var rotulo := ""
var icone: Texture2D
var opcoes: Array = []
var indice := 0
var valor := 1.0
var minimo := 0.0
var maximo := 1.0
var passo := 0.1
var porcento := true
var coluna := 118.0             # onde começa o valor
var ativo := true
var esperando := false          # aguardando a nova tecla
var teclas: Array = ["", ""]
var _foco: StyleBoxTexture
var _aba: StyleBoxTexture
var _aba_foco: StyleBoxTexture
var _botao: StyleBoxTexture
var _botao_foco: StyleBoxTexture

static func nova(tipo_: String, rotulo_: String, tam: Vector2, icone_ := "") -> LinhaMenu:
	var l := LinhaMenu.new()
	l.tipo = tipo_
	l.rotulo = rotulo_
	l.custom_minimum_size = tam
	l.size = tam
	if icone_ != "": l.icone = load("res://icones/%s.png" % icone_)
	return l

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL if ativo else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_foco = Ui.moldura("linha_foco", 6, 0)
	_aba = Ui.moldura("aba", 6, 0)
	_aba_foco = Ui.moldura("aba_foco", 6, 0)
	_botao = Ui.moldura("botao", 6, 0)
	_botao_foco = Ui.moldura("botao_foco", 6, 0)
	focus_entered.connect(func() -> void:
		Som.tocar("menu_move", -6.0)
		queue_redraw())
	focus_exited.connect(queue_redraw)

static var _ponteiro := Vector2.INF
## O ponteiro só muda a seleção quando anda de verdade: parado sob um menu que acabou de abrir, não rouba o foco.
static func ponteiro_andou(p: Vector2) -> bool:
	var andou := _ponteiro != Vector2.INF and p.distance_to(_ponteiro) > 1.0
	if andou or _ponteiro == Vector2.INF: _ponteiro = p
	return andou

func definir_ativo(v: bool) -> void:
	ativo = v
	focus_mode = Control.FOCUS_ALL if v else Control.FOCUS_NONE
	queue_redraw()

func _mexer(d: int) -> void:
	match tipo:
		"opcao", "abas":
			if opcoes.size() < 2: return
			indice = posmod(indice + d, opcoes.size())
			mudou.emit(indice)
			Som.tocar("menu_move", -3.0)
		"barra":
			var v := clampf(snappedf(valor + d * passo, 0.01), minimo, maximo)
			if v != valor:
				valor = v
				mudou.emit(valor)
				Som.tocar("menu_move", -3.0)
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not ativo or esperando: return
	if e.is_action_pressed("ui_left", true) and tipo != "botao" and tipo != "comando":
		_mexer(-1); accept_event()
	elif e.is_action_pressed("ui_right", true) and tipo != "botao" and tipo != "comando":
		_mexer(1); accept_event()
	elif e.is_action_pressed("ui_accept") and not e.is_echo():
		if tipo in ["botao", "comando"]:
			Som.tocar("menu_ok", -2.0)
			acionado.emit()
		elif tipo == "opcao": _mexer(1)
		accept_event()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		grab_focus()
		match tipo:
			"botao", "comando":
				Som.tocar("menu_ok", -2.0)
				acionado.emit()
			"opcao": _mexer(-1 if e.position.x < coluna + (size.x - coluna) / 2.0 else 1)
			"barra": _por_mouse(e.position.x)
			"abas":
				var n := clampi(int(e.position.x / (size.x / opcoes.size())), 0, opcoes.size() - 1)
				if n != indice:
					indice = n
					mudou.emit(n)
					Som.tocar("menu_ok", -4.0)
					queue_redraw()
	elif e is InputEventMouseMotion:
		if ponteiro_andou(e.global_position) and not has_focus() and tipo != "abas": grab_focus()
		if tipo == "barra" and e.button_mask & MOUSE_BUTTON_MASK_LEFT: _por_mouse(e.position.x)

func _faixa() -> Vector2:
	return Vector2(coluna, size.x - 42.0)

func _por_mouse(x: float) -> void:
	var f := _faixa()
	var v := clampf(snappedf(minimo + (x - f.x) / (f.y - f.x) * (maximo - minimo), passo), minimo, maximo)
	if v != valor:
		valor = v
		mudou.emit(v)
		queue_redraw()

func _centro(t: String, x0: float, x1: float, y: float, cor: Color, negrito := false) -> void:
	var f := Ui.fonte(negrito)
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_string(f, Vector2(roundf((x0 + x1 - w) / 2.0), y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cor)

func _draw() -> void:
	var foco := has_focus()
	var h := size.y
	var base := roundf(h / 2.0) + 4.0
	if tipo == "abas":
		var w := size.x / opcoes.size()
		for i in opcoes.size():
			var r := Rect2(roundf(i * w) + 2, 0, roundf(w) - 4, h)
			draw_style_box(_aba_foco if i == indice else _aba, r)
			_centro(opcoes[i], r.position.x, r.end.x, base, Ui.TINTA if i == indice else Ui.CREME, true)
			if foco and i == indice: draw_rect(r.grow(2), Ui.BRANCO, false, 1.0)
		return
	if tipo == "botao":
		draw_style_box(_botao_foco if foco else _botao, Rect2(Vector2.ZERO, size))
		var x := 0.0
		if icone:
			draw_texture(icone, Vector2(8, roundf((h - icone.get_height()) / 2.0)))
			x = 16.0
		_centro(rotulo, x, size.x, base, Ui.TINTA if foco else (Ui.CREME if ativo else Ui.APAGADO), true)
		return
	if foco: draw_style_box(_foco, Rect2(Vector2.ZERO, size))
	var tx := 8.0
	if icone:
		draw_texture(icone, Vector2(6, roundf((h - icone.get_height()) / 2.0)))
		tx = 28.0
	draw_string(Ui.fonte(), Vector2(tx, base), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Ui.BRANCO if foco else Ui.CREME)
	match tipo:
		"opcao":
			var cor := Ui.OURO if foco else Color("#e8a83a")
			if opcoes.size() > 1:
				draw_texture(SETA_E, Vector2(coluna, roundf((h - 11) / 2.0)), cor.lightened(0.2) if foco else Color.WHITE)
				draw_texture(SETA_D, Vector2(size.x - 17, roundf((h - 11) / 2.0)), cor.lightened(0.2) if foco else Color.WHITE)
			_centro(str(opcoes[indice]), coluna + 10, size.x - 18, base, Ui.BRANCO, true)
		"barra":
			var f := _faixa()
			var u := (valor - minimo) / (maximo - minimo)
			var y := roundf(h / 2.0) - 2.0
			draw_rect(Rect2(f.x, y, f.y - f.x, 4), Color("#241740"))
			draw_rect(Rect2(f.x, y, roundf((f.y - f.x) * u), 4), Color("#FFB43C"))
			draw_rect(Rect2(f.x, y, roundf((f.y - f.x) * u), 1), Color("#FFE08A"))
			draw_texture(PINO, Vector2(roundf(f.x + (f.y - f.x) * u) - 4, y - 4))
			var t := "%d%%" % roundi(valor * 100.0) if porcento else "%.2f" % valor
			_centro(t, size.x - 36, size.x - 2, base, Ui.BRANCO)
		"comando":
			var meio := coluna + (size.x - coluna) / 2.0
			if esperando: _centro("Aperte a nova tecla ou botão…", coluna, size.x, base, Ui.OURO, true)
			else:
				_centro(teclas[0], coluna, meio, base, Ui.BRANCO, true)
				_centro(teclas[1], meio, size.x, base, Ui.BRANCO, true)
