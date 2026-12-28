class_name Estilhacos extends Node2D
var cor := Color.WHITE
var quantos := 6
var forca := 90.0
var _p: Array = []
var _t := 0.0
func _ready() -> void:
	z_index = 9
	for i in quantos:
		_p.append([Vector2(randf_range(-6, 6), randf_range(-3, 3)), Vector2(randf_range(-1, 1), randf_range(-1.6, -0.3)) * forca, randi_range(1, 3)])
func _process(dt: float) -> void:
	_t += dt
	for q: Array in _p:
		q[1].y += 520.0 * dt
		q[0] += q[1] * dt
	if _t > 0.7:
		queue_free()
	queue_redraw()
func _draw() -> void:
	for q: Array in _p:
		var k := (q[0] as Vector2).round()
		var s: int = q[2] if _t < 0.4 else maxi(1, q[2] - 1)
		draw_rect(Rect2(k, Vector2(s, s)), cor if s > 1 else cor.lightened(0.3))
