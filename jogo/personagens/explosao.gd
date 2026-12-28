class_name Explosao extends Node2D
## Bola de fogo em pixels: clarão, labareda, fumaça e brasas.

var _t := 0.0
var _bolas: Array = []
var _luz: PointLight2D

static func soltar(pai: Node, pos: Vector2) -> void:
	var e := Explosao.new()
	e.position = pos.round()
	pai.add_child(e)
	Efeito.estilhacos(pai, pos, Color("#FFB040"), 16, 210.0)

func _ready() -> void:
	z_index = 9
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	for i in 12:
		var a := i * TAU / 12.0 + randf() * 0.4
		_bolas.append([Vector2(cos(a), sin(a) * 0.8) * randf_range(18.0, 38.0), randf_range(9.0, 17.0), randf() * 0.12])
	_luz = PointLight2D.new()
	_luz.texture = load("res://cenarios/efeitos/luz.png")
	_luz.color = Color("#FFB060")
	_luz.texture_scale = 3.4
	add_child(_luz)

func _process(dt: float) -> void:
	_t += dt
	_luz.energy = maxf(0.0, 1.5 - _t * 5.0) if Config.obter("flashes") else maxf(0.0, 0.5 - _t * 2.0)
	if _t > 0.75: queue_free()
	queue_redraw()

func _bola(p: Vector2, r: float, c: Color) -> void:
	var n := int(r)
	for y in range(-n, n + 1, 2):
		var w := roundf(sqrt(maxf(0.0, r * r - y * y)) / 2.0) * 2.0
		draw_rect(Rect2(roundf(p.x) - w, roundf(p.y) + y, w * 2.0, 2), c)

func _draw() -> void:
	if _t < 0.07 and Config.obter("flashes"):
		_bola(Vector2.ZERO, 40.0, Color("#FFF8E0"))
		return
	for q: Array in _bolas:
		var u := clampf((_t - q[2]) / 0.5, 0.0, 1.0)
		if u <= 0.0 or u >= 1.0: continue
		var p: Vector2 = q[0] * (0.4 + 0.75 * sqrt(u)) + Vector2(0, -26.0 * u * u)
		_bola(p, q[1] * (1.15 - u * 0.7), Color("#FF7028") if u < 0.3 else Color("#A83428") if u < 0.5 else Color(0.2, 0.15, 0.24, 1.0 - u))
	for q: Array in _bolas:
		var u := clampf((_t - q[2]) / 0.3, 0.0, 1.0)
		if u > 0.0 and u < 0.9: _bola(q[0] * (0.3 + 0.6 * sqrt(u)), q[1] * 0.7 * (1.0 - u), Color("#FFE070") if u < 0.4 else Color("#FFA038"))
