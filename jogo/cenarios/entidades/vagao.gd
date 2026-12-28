class_name Vagao extends StaticBody2D
## Vagão do trem do algodão: teto firme, rodas girando. O tipo "locomotiva" tem caldeira para andar em cima.

@export var largura := 20            # em tiles
@export_enum("vagao", "locomotiva") var tipo := "vagao"
var _rodas: Array[Sprite2D] = []
var _t := 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	set_meta("superficie", "madeira")
	if tipo == "locomotiva":
		_solido(Rect2(66, 0, 126, 60))
		_solido(Rect2(4, -23, 70, 82))
		_parte("locomotiva", Rect2(0, 0, 224, 148), Vector2(0, -41))
		return
	_solido(Rect2(0, 0, largura * 16, 80))
	_parte("vagao", Rect2(0, 0, 16, 92), Vector2.ZERO)
	var x := 16
	while x < largura * 16 - 16:
		var w := mini(64, largura * 16 - 16 - x)
		_parte("vagao", Rect2(16, 0, w, 92), Vector2(x, 0))
		x += w
	_parte("vagao", Rect2(80, 0, 16, 92), Vector2(largura * 16 - 16, 0))
	for k: float in [24.0, 54.0, largura * 16 - 54.0, largura * 16 - 24.0]:
		var s := Sprite2D.new()
		s.texture = load("res://cenarios/objetos/roda_trem.png")
		s.hframes = 4
		s.position = Vector2(k, 88)
		add_child(s)
		_rodas.append(s)

func _solido(r: Rect2) -> void:
	var f := CollisionShape2D.new()
	var q := RectangleShape2D.new()
	q.size = r.size
	f.shape = q
	f.position = r.get_center()
	add_child(f)

func _parte(tex: String, r: Rect2, p: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/%s.png" % tex)
	s.centered = false
	s.region_enabled = true
	s.region_rect = r
	s.position = p
	add_child(s)

func _process(dt: float) -> void:
	_t += dt
	for s in _rodas: s.frame = int(_t * 22.0) % 4
