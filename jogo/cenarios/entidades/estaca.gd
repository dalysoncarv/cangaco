class_name Estaca extends Area2D
## Estaca de ferro no caminho do carrinho: fica atrás do trilho e só a ponta machuca. Pule quando passar por ela.

func _ready() -> void:
	add_to_group("perigo_fixo")
	collision_layer = 8
	collision_mask = 2
	z_index = -1
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/estaca.png")
	s.position = Vector2(0, 37 - 16)
	add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(9, 11)
	f.shape = r
	f.position = Vector2(0, -8)
	add_child(f)

func _physics_process(_dt: float) -> void:
	for c in get_overlapping_bodies():
		if c is Severino: c.sofrer(global_position + Vector2(8, 0))

func distancia(p: Vector2) -> float: return p.distance_to(global_position + Vector2(0, -6))
