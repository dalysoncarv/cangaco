class_name Folego extends Area2D
## Caju: devolve o dash e a estamina no ar. Volta a brotar em instantes.

const VOLTA := 2.6
var _s: Sprite2D
var _halo: Sprite2D
var _t := 0.0
var _falta := 0.0

func _ready() -> void:
	add_to_group("folego")
	collision_layer = 0
	collision_mask = 2
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/caju.png")
	_s.hframes = 2
	add_child(_s)
	_halo = Luz.halo(Color("#FFB040"), 0.9, 0.6)
	add_child(_halo)
	var f := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 13
	f.shape = c
	add_child(f)
	_t = position.x

func _physics_process(dt: float) -> void:
	_t += dt
	_s.position.y = roundf(sin(_t * 2.6) * 2.0)
	if _falta > 0.0:
		_falta -= dt
		if _falta <= 0.0:
			_s.frame = 0
			_halo.visible = true
			Efeito.estilhacos(get_parent(), position, Color("#FFD070"), 5, 50.0)
		return
	for b in get_overlapping_bodies():
		var s := b as Severino
		if s and s.no_controle() and (not s.tem_dash or s.estamina < 90.0):
			s.tomar_folego()
			_falta = VOLTA
			_s.frame = 1
			_halo.visible = false
			Som.tocar("folego", -2.0, 0.02)
			Efeito.estilhacos(get_parent(), position, Color("#FF8040"), 9, 110.0)
			Jogo.mundo.impacto(0.04)
			return
