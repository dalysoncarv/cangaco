class_name Raiz extends Node2D
## Raiz do Mandacaru-Rei: a terra racha primeiro, depois o espinho sobe.

var espera := 0.5
var _t := 0.0
var _area: Area2D

static func brotar(pai: Node, pos: Vector2, atraso: float) -> void:
	var r := Raiz.new()
	r.position = pos
	r.espera = atraso + 0.45
	pai.add_child(r)

func _ready() -> void:
	z_index = 5
	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	var f := CollisionShape2D.new()
	var q := RectangleShape2D.new()
	q.size = Vector2(14, 34)
	f.shape = q
	f.position = Vector2(0, -17)
	_area.add_child(f)
	add_child(_area)

func _physics_process(dt: float) -> void:
	var antes := _t
	_t += dt
	if antes < espera and _t >= espera:
		Som.tocar_em("espinhos", global_position, -3.0)
		Efeito.poeira(get_parent(), global_position)
	if _t > espera and _t < espera + 0.5:
		for c in _area.get_overlapping_bodies():
			if c is Severino: c.sofrer(global_position)
	if _t > espera + 0.75: queue_free()
	queue_redraw()

func _draw() -> void:
	if _t < espera:
		var u := clampf(_t / espera, 0.0, 1.0)
		var w := 5.0 + u * 11.0
		draw_rect(Rect2(-w, -2, w * 2, 2), Color("#E51F3A") if int(_t * 14.0) % 2 == 0 else Color("#5c2838"))
		for i in 4: draw_rect(Rect2(roundf(-w + i * w * 0.62 + sin(_t * 40.0 + i) * 2.0), -4 - int(_t * 30.0 + i * 3) % 5, 2, 2), Color("#C88850"))
		return
	var k := _t - espera
	var h := 40.0 * (minf(1.0, k / 0.07) if k < 0.5 else maxf(0.0, 1.0 - (k - 0.5) / 0.22))
	for y in int(h):
		var g := (1.0 - y / 42.0) * 8.0 + sin(y * 0.6) * 1.0
		var x := roundf(sin(y * 0.16) * 3.0)
		draw_rect(Rect2(x - g - 1, -y, g * 2 + 2, 1), Color("#14101c"))
		draw_rect(Rect2(x - g, -y, g * 2, 1), Color("#1f6c44"))
		draw_rect(Rect2(x + g * 0.1, -y, g * 0.7, 1), Color("#58b058"))
		if y % 9 == 4:
			draw_rect(Rect2(x - g - 4, -y, 4, 1), Color("#FFF8E0"))
			draw_rect(Rect2(x + g, -y - 2, 4, 1), Color("#FFF8E0"))
