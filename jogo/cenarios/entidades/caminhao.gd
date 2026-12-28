class_name Caminhao extends Node2D
## O caminhão do Bigode, com Maria na jaula. Parado ela acena; quando foge, levanta poeira.

const PEDIDOS := ["SEVERINO!", "Aqui!", "Cuidado!", "Me tira daqui!"]
@export var condicao := ""
@export var vazio := false
var vel := 0.0
var acelera := 0.0
var salto := 0.0
var calada := false
var _s: Sprite2D
var _t := 0.0
var _pede := 1.5
var _vy := 0.0
var _poeira := 0.0
var _luz: PointLight2D

func _ready() -> void:
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/caminhao.png")
	_s.hframes = 3
	_s.vframes = 3
	_s.offset = Vector2(0, -51)
	_s.material = Mundo.material_personagem()
	_s.add_to_group("figura")
	if Jogo.mundo: (_s.material as ShaderMaterial).set_shader_parameter("cor_luz", Jogo.mundo.luz_atual())
	add_child(_s)
	_luz = PointLight2D.new()
	_luz.texture = load("res://cenarios/efeitos/luz.png")
	_luz.color = Color("#FFE8A0")
	_luz.energy = 0.5
	_luz.position = Vector2(84, -40)
	add_child(_luz)
	if vazio: _s.frame = 8
	visible = Jogo.condicao(condicao)

func soltar_maria() -> void:
	vazio = true
	_s.frame = 8
	Som.tocar("jaula_abre")
	Efeito.estilhacos(get_parent(), position + Vector2(-20, -40), Color("#98A8BC"), 14, 150.0)

func fugir() -> void:
	calada = true
	acelera = 420.0
	Som.tocar("motor", 0.0, 0.03, true)
	_dizer("SEVERINOOO!")

func _process(dt: float) -> void:
	_t += dt
	vel = minf(vel + acelera * dt, 520.0)
	position.x += vel * dt
	if salto != 0.0 and position.x > salto:
		_vy += 700.0 * dt
		position.y += (_vy - 190.0) * dt
		rotation = clampf((_vy - 190.0) * 0.0009, -0.2, 0.3)
	if absf(vel) > 4.0:
		if not vazio: _s.frame = 4 + int(_t * (8.0 + absf(vel) * 0.05)) % 4
		_poeira -= dt
		if _poeira <= 0.0 and _vy == 0.0:
			_poeira = 0.06
			Efeito.poeira(get_parent(), position + Vector2(-58 * signf(vel), 0), vel < 0.0)
	elif not vazio: _s.frame = int(_t * 3.0) % 4
	if vazio or calada: return
	_pede -= dt
	if _pede <= 0.0 and Jogo.mundo and Jogo.mundo.na_tela(global_position, 10.0):
		_pede = randf_range(3.2, 5.0)
		_dizer(PEDIDOS[randi() % PEDIDOS.size()])

func _dizer(t: String) -> void:
	var l := Ui.rotulo_mundo(t, Color("#FFB8C8"))
	add_child(l)
	l.z_index = 30
	l.position = Vector2(-36 - l.get_minimum_size().x / 2.0, -124).round()
	if not Jogo.em_conversa: Som.voz("maria", 1.1)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 8, 1.1)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)
