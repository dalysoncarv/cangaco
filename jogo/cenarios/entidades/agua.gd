class_name Agua extends Node2D
## Açude: 07 reflexo recortado pela água, 08 cáusticas só no que está submerso. O nível sobe quando a condição vale.

@export var largura := 10
@export var fundo := 3            # profundidade em tiles
@export var seco := 0.0           # nível inicial 0..1 quando a condição não vale
@export var condicao := "agua"
var nivel := 0.0
var _r: ColorRect
var _copia: BackBufferCopy
var _mat: ShaderMaterial

func _ready() -> void:
	add_to_group("agua")
	# parede submersa atrás da água
	var parede := Node2D.new()
	parede.z_index = -2
	parede.draw.connect(_desenhar_parede.bind(parede))
	add_child(parede)
	_copia = BackBufferCopy.new()
	_copia.z_index = 12
	# no Compatibility 4.8 a cópia por retângulo devolve preto; a tela inteira tem 640×360 e só é copiada com água visível
	_copia.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_copia)
	_r = ColorRect.new()
	_r.z_index = 12
	_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://cenarios/shaders/agua.gdshader")
	_mat.set_shader_parameter("caustica", load("res://cenarios/efeitos/caustica.png"))
	_r.material = _mat
	add_child(_r)
	nivel = 1.0 if Jogo.condicao(condicao) else seco
	_por()
	Jogo.marca_mudou.connect(func(_m: String) -> void:
		if Jogo.condicao(condicao) and nivel < 1.0: encher())
	Config.mudou.connect(_por)

const PEDRA := {1: preload("res://cenarios/tilesets/sertao.png"), 2: preload("res://cenarios/tilesets/vila.png"), 3: preload("res://cenarios/tilesets/vale.png"), 20: preload("res://cenarios/tilesets/verde.png")}
func _desenhar_parede(n: Node2D) -> void:
	var f := 3
	var p := get_parent()
	while p and not p is Sala: p = p.get_parent()
	if p: f = (p as Sala).fase()
	for y in fundo:
		for x in largura:
			n.draw_texture_rect_region(PEDRA.get(f, PEDRA[3]), Rect2(x * 16, y * 16, 16, 16), Rect2((x % 8) * 16, (8 + y % 8) * 16, 16, 16), Color(0.75, 0.78, 0.95))

func encher(tempo := 3.2) -> void:
	create_tween().tween_method(func(v: float) -> void:
		nivel = v
		_por(), nivel, 1.0, tempo)

func _por() -> void:
	var h := fundo * 16.0
	var topo := roundf(h * (1.0 - nivel))
	_r.visible = nivel > 0.02
	_r.position = Vector2(0, topo)
	_r.size = Vector2(largura * 16.0, maxf(1.0, h - topo))
	_mat.set_shader_parameter("tamanho", _r.size)
	_mat.set_shader_parameter("reflexo", 1.0 if int(Config.obter("efeitos")) == 1 else 0.0)

func _process(_dt: float) -> void:
	_mat.set_shader_parameter("origem", _r.global_position.round())
	var tela := get_viewport_transform() * Rect2(_r.global_position, _r.size)
	_copia.visible = _r.visible and tela.intersects(Rect2(0, 0, 640, 360))
