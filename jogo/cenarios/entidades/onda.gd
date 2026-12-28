class_name Onda extends Node2D
## Onda rasteira de luz ou de areia: corre pelo chão e se pula por cima.

var vx := 170.0
var ate := 0.0                     # some ao passar deste x, no referencial do pai
var cor := Color("#A8E8FF")
var _t := 0.0

static func soltar(pai: Node, pos: Vector2, vx_: float, ate_: float, cor_ := Color("#A8E8FF")) -> void:
	var o := Onda.new()
	o.position = pos
	o.vx = vx_
	o.ate = ate_
	o.cor = cor_
	pai.add_child(o)

func _ready() -> void:
	add_to_group("feixe")
	z_index = 7
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m

func _physics_process(dt: float) -> void:
	_t += dt
	if _t > 0.35: position.x += vx * dt
	var s := get_tree().get_first_node_in_group("severino") as Severino
	if s and _t > 0.35 and absf(s.global_position.x - global_position.x) < 11.0 and s.global_position.y > global_position.y - 15.0 and s.global_position.y < global_position.y + 6.0: s.sofrer(global_position)
	if (position.x - ate) * signf(vx) > 0.0: queue_free()
	queue_redraw()

func _draw() -> void:
	var d := signf(vx)
	var u := clampf(_t / 0.35, 0.0, 1.0)
	for i in 14:
		var h := roundf((20.0 - i * 1.4) * u * (0.85 + 0.15 * sin(_t * 26.0 + i)))
		draw_rect(Rect2(-d * i * 3.0 - 1.0 + d * 8.0, -h, 3, h), Color(cor.lerp(Color.WHITE, 1.0 - i / 9.0) if i < 9 else cor, 0.95 - i * 0.06))
