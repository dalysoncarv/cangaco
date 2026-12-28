extends Node2D
## Segmento longo do lenço: puxão até a argola e chicotada curta. Desenhado pixel a pixel, sem suavização.

var _argola: Node2D = null
var _t := 0.0
var _chicote := 0.0
var _dir := Vector2.RIGHT
const DUR := 0.17

func puxar(a: Node2D) -> void:
	_argola = a
	_t = 0.0

func soltar() -> void:
	_argola = null

func chicotear(d: Vector2) -> void:
	_chicote = DUR
	_dir = d

func _physics_process(dt: float) -> void:
	_t += dt
	_chicote = maxf(0.0, _chicote - dt)
	queue_redraw()

func _draw() -> void:
	if _argola and is_instance_valid(_argola):
		_faixa(Vector2(0, -17), to_local(_argola.global_position), 2.5 * maxf(0.0, 1.0 - _t * 6.0), 4)
	elif _chicote > 0.0:
		var u := 1.0 - _chicote / DUR
		var alcance := 42.0 * sin(minf(1.0, u * 1.35) * PI * 0.5) * (1.0 if u < 0.7 else (1.0 - u) / 0.3)
		var n := _dir.orthogonal()
		_faixa(Vector2(0, -17) + _dir * 5.0, Vector2(0, -17) + _dir * maxf(8.0, alcance) + n * (1.0 - u) * -5.0, 6.0 * (1.0 - u), 5)
		if u < 0.55:
			var p := (Vector2(0, -17) + _dir * alcance).round()
			for k in 3: draw_rect(Rect2(p + n.round() * (k * 3 - 3), Vector2(2, 2)), Color("#FFF9ED"))

func _faixa(a: Vector2, b: Vector2, onda: float, larg: int) -> void:
	var d := b - a
	var comp := int(d.length())
	if comp < 2: return
	var dir := d / comp
	var nor := dir.orthogonal()
	var pts: Array[Vector2] = []
	for i in comp + 1:
		var u := float(i) / comp
		pts.append((a + dir * i + nor * sin(u * PI * 2.5 - _t * 30.0) * onda * sin(u * PI)).round())
	for p in pts: draw_rect(Rect2(p - Vector2(larg / 2 + 1, larg / 2 + 1), Vector2(larg + 2, larg + 2)), Color("#100C24"))
	for p in pts: draw_rect(Rect2(p - Vector2(larg / 2, larg / 2), Vector2(larg, larg)), Color("#8c1434"))
	for p in pts: draw_rect(Rect2(p - Vector2(larg / 2, larg / 2), Vector2(larg, larg - 1)), Color("#E51F3A"))
	if comp > 14 and Jogo.tem("remendo_comprado"):
		# remendo de chita comprado na feira
		var r := pts[int(comp * 0.55)] - Vector2(2, 2)
		draw_rect(Rect2(r, Vector2(5, 5)), Color("#FFD154"))
		draw_rect(Rect2(r + Vector2(1, 1), Vector2(1, 1)), Color("#2E70CC"))
		draw_rect(Rect2(r + Vector2(3, 3), Vector2(1, 1)), Color("#2E70CC"))
		draw_rect(Rect2(r + Vector2(3, 1), Vector2(1, 1)), Color("#E51F3A"))
	for i in pts.size():
		if i % 7 < 4: draw_rect(Rect2(pts[i] - Vector2(larg / 2, larg / 2), Vector2(1, 1)), Color("#ff6a5e"))
