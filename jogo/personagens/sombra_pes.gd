class_name SombraPes extends Node2D
## 04 · sombra de contato: dois tons, encolhe e clareia conforme os pés se afastam do chão.
var raio := 11
var _d := 0.0
var _y := 0.0

func _ready() -> void:
	z_index = -1

func _physics_process(_dt: float) -> void:
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -3), global_position + Vector2(0, 110), 17)
	var b := get_world_2d().direct_space_state.intersect_ray(q)
	var y := (b.position as Vector2).y - global_position.y if not b.is_empty() else 999.0
	if y != _y:
		_y = y
		queue_redraw()

func _draw() -> void:
	if _y > 100.0: return
	var k := clampf(1.0 - _y / 90.0, 0.2, 1.0)
	var r := int(raio * k)
	var o := Vector2(0, roundf(global_position.y + _y) - global_position.y)
	var a := 0.42 * k
	draw_rect(Rect2(o + Vector2(-r, 0), Vector2(r * 2, 2)), Color(0.063, 0.047, 0.141, a))
	draw_rect(Rect2(o + Vector2(-r + 3, 2), Vector2(maxi(2, r * 2 - 6), 1)), Color(0.063, 0.047, 0.141, a * 0.6))
