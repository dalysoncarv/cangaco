class_name Mola extends Area2D
## Zabumba deitada: quem cai no couro é lançado para cima, com dash novo.

@export var forca := 480.0
var _s: Sprite2D
var _t := 9.0

func _ready() -> void:
	add_to_group("mola")
	collision_layer = 0
	collision_mask = 2
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/zabumba_mola.png")
	_s.hframes = 3
	_s.position = Vector2(0, -13)
	add_child(_s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(26, 12)
	f.shape = r
	f.position = Vector2(0, -14)
	add_child(f)

func _physics_process(dt: float) -> void:
	_t += dt
	_s.frame = 1 if _t < 0.06 else 2 if _t < 0.16 else 0
	if _t < 0.2: return
	for b in get_overlapping_bodies():
		var s := b as Severino
		if s and s.no_controle() and s.velocity.y >= -20.0:
			s.quicar(forca)
			_t = 0.0
			Som.tocar("mola", 0.0, 0.03)
			Efeito.poeira(get_parent(), position + Vector2(0, -20))
			return
