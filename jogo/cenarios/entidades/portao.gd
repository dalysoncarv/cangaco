class_name Portao extends StaticBody2D
## Portão de ferro que sobe quando a marca indicada fica verdadeira.

@export var marca := ""
@export var altura := 3
var _forma: CollisionShape2D
var _corpo: Node2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_corpo = Node2D.new()
	add_child(_corpo)
	var tex: Texture2D = load("res://cenarios/objetos/portao.png")
	var alt := altura * 16
	var y := 0
	while y < alt:
		var s := Sprite2D.new()
		s.material = Luz.metal(0.35)
		s.texture = tex
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, 16, mini(48, alt - y))
		s.position = Vector2(0, -alt + y)
		_corpo.add_child(s)
		y += 48
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(12, alt)
	_forma.shape = r
	_forma.position = Vector2(8, -alt / 2.0)
	add_child(_forma)
	if Jogo.tem(marca):
		_corpo.visible = false
		_forma.disabled = true
	else:
		Jogo.marca_mudou.connect(_mudou)

func _mudou(m: String) -> void:
	if m != marca or not Jogo.tem(marca):
		return
	Som.tocar_em("portao", global_position)
	_forma.set_deferred("disabled", true)
	var t := create_tween()
	t.tween_property(_corpo, "position:y", -altura * 16.0 + 6.0, 0.9).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void: _corpo.visible = false)
