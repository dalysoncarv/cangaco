class_name Carrinho extends AnimatableBody2D
## Carrinho da mina: sai quando alguém sobe, corre até o fim do trilho, espera e volta sozinho.

@export var dx := 20.0               # percurso, em tiles
@export var vel := 128.0
const ALTURA := 26.0                 # do trilho até a borda onde se pisa
var _casa := Vector2.ZERO
var _estado := 0                     # 0 parado no começo, 1 indo, 2 parado no fim, 3 voltando
var _v := 0.0
var _t := 0.0
var _som := 0.0
var _s: Sprite2D

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	sync_to_physics = true
	set_meta("superficie", "madeira")
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/carrinho.png")
	_s.hframes = 2
	_s.position = Vector2(0, ALTURA - 17.0)
	add_child(_s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(52, 7)
	f.shape = r
	f.position = Vector2(0, 3.5)
	f.one_way_collision = true
	add_child(f)
	_casa = position
	var trilho := Node2D.new()
	trilho.top_level = true
	trilho.z_index = -1
	add_child(trilho)
	trilho.global_position = global_position + Vector2(-28, ALTURA)
	var tex: Texture2D = load("res://cenarios/objetos/trilho_mina.png")
	trilho.draw.connect(func() -> void:
		var x := 0.0
		var fim := absf(dx) * 16.0 + 56.0
		while x < fim:
			trilho.draw_texture_rect_region(tex, Rect2(x, 0, minf(48.0, fim - x), 14), Rect2(0, 0, minf(48.0, fim - x), 14))
			if int(x / 48.0) % 2 == 0: trilho.draw_rect(Rect2(x + 20, 10, 6, 90), Color("#1c1218"))
			x += 48.0)

func em_cima() -> bool:
	var s := get_tree().get_first_node_in_group("severino") as Severino
	return s != null and s._no_chao and absf(s.global_position.x - global_position.x) < 32.0 and absf(s.global_position.y - global_position.y) < 5.0

func _physics_process(dt: float) -> void:
	_t += dt
	match _estado:
		0:
			if em_cima() and _t > 0.12: _ir(1)
			elif not em_cima(): _t = 0.0
		1:
			_v = move_toward(_v, vel, 260.0 * dt)
			position.x = move_toward(position.x, _casa.x + dx * 16.0, _v * dt)
			if position.x == _casa.x + dx * 16.0: _ir(2)
		2:
			if em_cima(): _t = 0.0
			elif _t > 0.9: _ir(3)
		3:
			_v = move_toward(_v, vel * 1.5, 260.0 * dt)
			position.x = move_toward(position.x, _casa.x, _v * dt)
			if position.x == _casa.x: _ir(0)
	if _v > 0.0:
		_s.frame = int(position.x / 7.0) & 1
		_som -= dt
		if _som <= 0.0:
			_som = 0.9
			Som.tocar_em("carrinho", global_position, -8.0)
			if _estado == 1: Efeito.estilhacos(get_parent(), global_position + Vector2(-18, ALTURA), Color("#FFC860"), 3, 70.0)

func _ir(e: int) -> void:
	_estado = e
	_t = 0.0
	_v = 0.0
	_som = 0.0
