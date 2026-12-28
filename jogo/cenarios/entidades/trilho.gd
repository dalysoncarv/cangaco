class_name Trilho extends Area2D
## Trilho que corre debaixo do trem. Cair aqui custa um coração.

const VEL := 420.0
@export var largura := 100
var _t := 0.0
var _tex: Texture2D

func _ready() -> void:
	add_to_group("perigo_fixo")
	z_index = -2
	collision_layer = 8
	collision_mask = 2
	_tex = load("res://cenarios/objetos/trilho.png")
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura * 16, 12)
	f.shape = r
	f.position = Vector2(largura * 8, 4)
	add_child(f)
	body_entered.connect(func(c: Node2D) -> void:
		if c is Severino: c.cair_em_perigo())

func distancia(p: Vector2) -> float: return absf(p.y - global_position.y)

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	var cam: float = Jogo.mundo.camera.position.x if Jogo.mundo else 320.0
	var x0 := floorf((cam - 380.0) / 48.0) * 48.0 - fmod(_t * VEL, 48.0)
	for i in 18: draw_texture(_tex, Vector2(roundf(x0 + i * 48), 0))
	draw_rect(Rect2(cam - 400, 22, 800, 60), Color("#3C2430"))
	# riscos de vento passando
	for i in 7:
		var x := cam + 340.0 - fmod(_t * (640.0 + i * 70.0) + i * 173.0, 720.0)
		draw_rect(Rect2(roundf(x), -290 + i * 39 % 230, 26 + i * 5, 1), Color(1, 1, 1, 0.20))
