class_name Balsa extends AnimatableBody2D
## Tábua que vai e volta em ritmo macio. Leva quem está em cima e pode ser atravessada por baixo.

@export var dx := 6.0            # percurso, em tiles
@export var dy := 0.0
@export var ciclo := 5.0
@export_enum("balsa", "elevador") var tipo := "balsa"
var _t := 0.0
var _casa := Vector2.ZERO

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	sync_to_physics = true
	set_meta("superficie", "madeira")
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/%s.png" % tipo)
	s.position = Vector2(0, 5) if tipo == "balsa" else Vector2(0, -17)
	if tipo == "elevador": s.z_index = -1
	add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(62, 7)
	f.shape = r
	f.position = Vector2(0, 3.5)
	f.one_way_collision = true
	add_child(f)
	_casa = position

func _physics_process(dt: float) -> void:
	_t += dt
	var u := 0.5 - 0.5 * cos(_t * TAU / ciclo)
	position = _casa + Vector2(dx, dy) * 16.0 * u
