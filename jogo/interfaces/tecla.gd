class_name Tecla extends Control
## Desenha a tecla ou o botão ligado a uma ação, conforme o dispositivo em uso e o remapeamento.

const BOTOES := {"A": preload("res://icones/botao_a.png"), "B": preload("res://icones/botao_b.png"), "X": preload("res://icones/botao_x.png"), "Y": preload("res://icones/botao_y.png")}

var acao := "interagir"
var _rot := ""

func _init(a := "interagir") -> void:
	acao = a
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	Config.dispositivo_mudou.connect(atualizar)
	Config.mudou.connect(atualizar)
	atualizar()

func atualizar() -> void:
	_rot = Config.rotulo(acao)
	var w := 15.0
	if not _botao_redondo():
		w = maxf(16.0, Ui.fonte(true).get_string_size(_rot, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 9.0)
	custom_minimum_size = Vector2(ceilf(w), 16)
	size = custom_minimum_size
	queue_redraw()

func _botao_redondo() -> bool:
	return Config.usando_controle and _rot in ["A", "B", "X", "Y"]

func _draw() -> void:
	if _botao_redondo():
		draw_texture(BOTOES[_rot], Vector2.ZERO)
		return
	var w := size.x
	draw_rect(Rect2(1, 0, w - 2, 16), Ui.TINTA)
	draw_rect(Rect2(0, 1, w, 14), Ui.TINTA)
	draw_rect(Rect2(1, 1, w - 2, 12), Color("#FFF0CE"))
	draw_rect(Rect2(1, 13, w - 2, 2), Color("#a4573a") if not Config.usando_controle else Color("#704084"))
	draw_rect(Rect2(1, 1, w - 2, 1), Color("#FFF9ED"))
	var f := Ui.fonte(true)
	draw_string(f, Vector2(floorf((w - f.get_string_size(_rot, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x) / 2.0 + 0.5), 11), _rot, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Ui.TINTA)
