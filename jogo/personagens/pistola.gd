class_name Pistola extends Node2D
## Luger P08 na mão de Severino: mira para a frente, na diagonal e para cima, com coice, clarão, fumaça e cápsula.

const CADENCIA := 0.24
var _lado := 1
var _espera := 0.0
var _coice := 0.0
var _clarao := 0.0
var _memoria := 0.0
var _ang := 0.0
var _arma: Sprite2D
var _fogo: Sprite2D
var _luz: PointLight2D

func _ready() -> void:
	z_index = 8
	var brilho := CanvasItemMaterial.new()
	brilho.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_arma = Sprite2D.new()
	_arma.texture = load("res://personagens/luger.png")
	_arma.hframes = 2
	_arma.centered = false
	_arma.offset = Vector2(-5, -8)          # a origem é a mão no cabo
	add_child(_arma)
	_fogo = Sprite2D.new()
	_fogo.texture = load("res://personagens/luger_clarao.png")
	_fogo.hframes = 3
	_fogo.centered = false
	_fogo.offset = Vector2(14, -16)
	_fogo.material = brilho
	_fogo.visible = false
	add_child(_fogo)
	_luz = PointLight2D.new()
	_luz.texture = load("res://cenarios/efeitos/luz.png")
	_luz.color = Color("#FFC870")
	_luz.texture_scale = 1.5
	_luz.position = Vector2(18, -3)
	_luz.energy = 0.0
	add_child(_luz)

func _process(dt: float) -> void:
	_espera -= dt
	_memoria -= dt
	_coice = move_toward(_coice, 0.0, dt * 7.0)
	_clarao -= dt
	var s := get_tree().get_first_node_in_group("severino") as Severino
	visible = s != null and Jogo.tem("luger") and not s.dancando and s.sprite.visible and s.no_controle()
	_luz.energy = maxf(0.0, _clarao) * 14.0 if Config.obter("flashes") else 0.0
	if s == null or not Jogo.tem("luger"): return
	_lado = s.olhar
	var alvo := 0.0
	if s.mira.y < 0.0: alvo = -PI / 4.0 if s.mira.x != 0.0 else -PI / 2.0
	_ang = lerp_angle(_ang, alvo, 1.0 - exp(-32.0 * dt))
	if absf(angle_difference(_ang, alvo)) < 0.06: _ang = alvo
	# a mão acompanha o balanço do corpo e recua com o tiro
	var passo := sin(s.sprite.frame * PI / 2.0) if s._anim == "corrida" else sin(Time.get_ticks_msec() * 0.004) * 0.5
	var mao := Vector2(7 * _lado, -13.0 + passo) * s.sprite.scale
	var dir := Vector2(cos(_ang) * _lado, sin(_ang))
	global_position = s.pos_visual() + mao - dir * _coice * 4.0
	if Jogo.mundo: global_position = global_position.snapped(Vector2.ONE * Jogo.mundo.pixel())
	scale.x = _lado
	rotation = (_ang - _coice * 0.38) * _lado
	_arma.frame = 1 if _coice > 0.35 else 0
	_fogo.visible = _clarao > -0.09 and _clarao < 0.05 and _coice > 0.0
	_fogo.frame = 0 if _clarao > 0.02 else 1 if _clarao > -0.02 else 2
	if Input.is_action_just_pressed("atirar"): _memoria = 0.12
	if (_memoria > 0.0 or Input.is_action_pressed("atirar")) and _espera <= 0.0 and visible and not Jogo.em_conversa and not get_tree().paused:
		_memoria = 0.0
		_disparar(s, alvo)
	queue_redraw()

func _disparar(s: Severino, ang: float) -> void:
	_espera = CADENCIA
	_coice = 1.0
	_clarao = 0.05
	_ang = ang
	var dir := Vector2(cos(ang) * _lado, sin(ang))
	var mao := s.global_position + Vector2(5 * _lado, -14)
	var boca := mao + dir * 15.0 + Vector2(0, -2 if ang == 0.0 else 0)
	# cano encostado na parede: a bala bate ali, nunca nasce do outro lado
	var q := PhysicsRayQueryParameters2D.create(s.centro(), boca, 1)
	var bate := get_world_2d().direct_space_state.intersect_ray(q)
	Som.tocar("luger", -2.0, 0.035)
	Capsula.soltar(Jogo.mundo.sala, mao, -_lado)
	Jogo.mundo.tremer(1.6, 0.07)
	if s.estado == Severino.Estado.NORMAL: s.velocity -= dir * Vector2(34.0, 22.0)
	if not bate.is_empty():
		BalaLuger.faisca(Jogo.mundo.sala, bate.position, bate.normal)
		return
	var b := BalaLuger.new()
	b.dir = dir
	b.position = boca
	Jogo.mundo.sala.add_child(b)

func _draw() -> void:
	# mão por cima do cabo
	draw_rect(Rect2(-4, -2, 5, 5), Color("#14101c"))
	draw_rect(Rect2(-3, -1, 3, 3), Color("#e8a66a"))
	draw_rect(Rect2(-3, -1, 3, 1), Color("#ffd0a0"))
