extends Node2D

var _t := randf() * 6.0
var _casa := 0.0
var _lado := 1.0

func _ready() -> void:
	_casa = position.x
	z_index = 4

func _process(dt: float) -> void:
	_t += dt
	var s := get_tree().get_first_node_in_group("severino") as Node2D
	var susto := s != null and s.global_position.distance_to(global_position) < 40.0
	if susto: _lado = signf(global_position.x - s.global_position.x)
	elif sin(_t * 0.7) > 0.6: _lado = signf(sin(_t * 0.23))
	if susto or sin(_t * 1.3) > 0.2:
		var q := PhysicsPointQueryParameters2D.new()
		q.position = global_position + Vector2(_lado * 9.0, -6)
		q.collision_mask = 1
		if get_world_2d().direct_space_state.intersect_point(q, 1).is_empty():
			position.x = clampf(position.x + _lado * (60.0 if susto else 12.0) * dt, _casa - 40.0, _casa + 40.0)
	queue_redraw()

func _draw() -> void:
	var f := 1.0 if _lado >= 0.0 else -1.0
	var bica := 3.0 if sin(_t * 3.0) > 0.7 else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(f, 1))
	draw_rect(Rect2(-5, -9, 9, 6), Color("#d9c4a0"))
	draw_rect(Rect2(-7, -11, 3, 4), Color("#d8c8b0"))
	draw_rect(Rect2(2, -13 + bica, 4, 5), Color("#d9c4a0"))
	draw_rect(Rect2(3, -15 + bica, 2, 2), Color("#d22832"))
	draw_rect(Rect2(6, -11 + bica, 2, 1), Color("#ffa81f"))
	draw_rect(Rect2(4, -12 + bica, 1, 1), Color("#14101c"))
	draw_rect(Rect2(-2, -3, 1, 3), Color("#ffa81f"))
	draw_rect(Rect2(2, -3, 1, 3), Color("#ffa81f"))
