class_name Capsula extends Node2D
## Cápsula ejetada: gira, quica no chão de verdade e some.

var _v := Vector2.ZERO
var _t := 0.0
var _giro := 0.0
var _quiques := 0

static func soltar(pai: Node, pos: Vector2, lado: int) -> void:
	var c := Capsula.new()
	c.position = pos + Vector2(lado * 2, -4)
	c._v = Vector2(lado * randf_range(45, 85), randf_range(-150, -110))
	c._giro = randf_range(14, 26) * lado
	pai.add_child(c)

func _ready() -> void: z_index = 7

func _physics_process(dt: float) -> void:
	_t += dt
	if _t > 2.2: queue_free()
	if _quiques > 3: return
	_v.y += 620.0 * dt
	var q := PhysicsRayQueryParameters2D.create(global_position, global_position + _v * dt + Vector2(0, 1), 17)
	var b := get_world_2d().direct_space_state.intersect_ray(q)
	if b.is_empty():
		position += _v * dt
		rotation += _giro * dt
		return
	_quiques += 1
	if _quiques == 1: Som.tocar_em("capsula", global_position, -13.0)
	if absf(b.normal.x) > 0.5: _v.x *= -0.4
	else: _v = Vector2(_v.x * 0.55, -absf(_v.y) * 0.42)
	_giro *= 0.6
	if _quiques > 3: rotation = roundf(rotation / PI) * PI

func _draw() -> void:
	draw_rect(Rect2(-2, -1, 4, 2), Color("#E8B040"))
	draw_rect(Rect2(-2, -1, 4, 1), Color("#FFE890"))
	draw_rect(Rect2(-2, -1, 1, 2), Color("#8C5818"))
