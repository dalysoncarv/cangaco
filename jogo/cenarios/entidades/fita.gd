class_name Fita extends Node2D
## Fita vermelha bifurcada presa numa haste. Mostra o sentido do vento antes da rajada.

@export var comprimento := 20
@export var haste := 28
@export var sentido := 1
var _t := 0.0

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-2, -haste, 4, haste), Color("#100C24"))
	draw_rect(Rect2(-1, -haste + 1, 2, haste - 1), Color("#a4573a"))
	draw_rect(Rect2(-2, -haste - 2, 4, 3), Color("#FFD154"))
	var v: Vento = null
	for c: Vento in get_tree().get_nodes_in_group("vento"):
		if c.contem(global_position.x): v = c
	var f := v.intensidade() if v else 0.5 * sentido
	var forte := absf(f)
	var dir := signf(f) if forte > 0.05 else float(sentido)
	for ponta in 2:
		var n := comprimento - ponta * 4
		var ant := Vector2.ZERO
		for i in n:
			var u := float(i) / n
			var x := dir * i * lerpf(0.35, 1.0, minf(1.0, forte * 1.4))
			var y := -haste + 2 + ponta * 2 + u * u * lerpf(18.0, 1.0, minf(1.0, forte * 1.6)) + sin(_t * lerpf(4.0, 22.0, forte) - i * 0.55 + ponta) * (0.6 + 1.4 * u) + (ponta * 4 - 2) * u
			var p := Vector2(x, y).round()
			draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 5)), Color("#100C24"))
			draw_rect(Rect2(p, Vector2(1, 3)), Color("#E51F3A") if ponta == 0 else Color("#8c1434"))
			if ponta == 0: draw_rect(Rect2(p, Vector2(1, 1)), Color("#ff6a5e"))
			ant = p
