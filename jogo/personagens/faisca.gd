class_name Faisca extends Node2D
## Riscos de faísca e um sopro de pó onde a bala bate.

var normal := Vector2.UP
var _p: Array = []
var _t := 0.0

func _ready() -> void:
	z_index = 9
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	for i in 4 if Config.obter("movimento_reduzido") else 11:
		_p.append([Vector2.ZERO, normal.rotated(randf_range(-1.1, 1.1)) * randf_range(60, 230), randf_range(0.12, 0.34)])

func _process(dt: float) -> void:
	_t += dt
	for q: Array in _p:
		q[1].y += 480.0 * dt
		q[0] += q[1] * dt
	if _t > 0.42: queue_free()
	queue_redraw()

func _draw() -> void:
	for i in 5:
		var r := 1.5 + _t * 16.0 * (0.6 + i * 0.14)
		var c := normal.rotated((i - 2) * 0.5) * _t * (26.0 + i * 5.0)
		if _t < 0.3: draw_rect(Rect2((c - Vector2(r, r) * 0.5).round(), Vector2(r, r).round()), Color(0.78, 0.7, 0.66, 0.55 * (1.0 - _t / 0.3)))
	for q: Array in _p:
		if _t > q[2]: continue
		var u: float = _t / q[2]
		draw_line(q[0], q[0] - q[1] * 0.022, Color("#FFF8D8").lerp(Color("#FF7028"), u), 1.0)
	if _t < 0.05: draw_circle(Vector2.ZERO, 4.0, Color("#FFF8D8"))
