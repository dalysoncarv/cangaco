class_name Luz extends Node2D
## Fonte de luz: PointLight2D que revela as normais + halo aditivo curto (11 · brilho emissivo).

@export var cor := Color("#FFBE78")
@export var energia := 0.9
@export var raio := 1.0
@export var tremula := false
@export var condicao := ""
var _luz: PointLight2D
var _t := 0.0

static func halo(c: Color, forca := 0.6, escala := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/efeitos/halo.png")
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	s.material = m
	s.modulate = Color(c, forca * 0.22)
	s.scale = Vector2.ONE * escala
	s.add_to_group("halo")
	return s

## Material de metal polido (normais e rugosidade próprias) para argolas, comportas, portões e sinos.
static func metal(rugosidade := 0.18) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/metal.gdshader")
	m.set_shader_parameter("rugosidade", rugosidade)
	return m

func _ready() -> void:
	_luz = PointLight2D.new()
	_luz.texture = load("res://cenarios/efeitos/luz.png")
	_luz.color = cor
	_luz.energy = energia * 0.6
	_luz.texture_scale = 2.0 * raio
	_luz.height = 22.0
	add_child(_luz)
	add_child(halo(cor, 0.7, raio))
	_t = position.x
	set_process(tremula)
	_atualizar("")
	Jogo.marca_mudou.connect(_atualizar)

func _atualizar(_m: String) -> void:
	visible = Jogo.condicao(condicao)

func _process(dt: float) -> void:
	_t += dt
	_luz.energy = energia * 0.6 * (0.88 + 0.12 * roundf(sin(_t * 9.0) * 2.0) / 2.0)
