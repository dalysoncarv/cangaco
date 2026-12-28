class_name Bicho extends Figura
## Cabra ou galinha: caminho curto, pausas e susto quando alguém chega perto. Nunca causa dano.

@export_enum("cabra", "galinha") var especie := "cabra"
@export var de := 0
@export var ate := 0
@export var cruza := false        # começa parada e atravessa quando Severino se aproxima
var _t := 0.0
var _parado := 1.5
var _susto := 0.0
var _voz := 4.0

func _ready() -> void:
	montar_figura("res://personagens/animais/%s.tres" % especie, Vector2(18, 28) if especie == "cabra" else Vector2(8, 13), 12 if especie == "cabra" else 6)
	_t = fmod(position.x, 3.0)
	if cruza: _parado = 9999.0

func _physics_process(dt: float) -> void:
	_voz -= dt
	_susto = maxf(0.0, _susto - dt)
	var s := severino()
	var perto := s != null and absf(s.global_position.x - global_position.x) < (120.0 if cruza else 46.0) and absf(s.global_position.y - global_position.y) < 60.0
	if perto and _susto <= 0.0 and _parado > 0.0:
		_susto = 2.6
		_parado = 0.0
		virar((-1 if position.x > (de + ate) * 8.0 else 1) if cruza else int(signf(global_position.x - s.global_position.x)))
		if _voz <= 0.0:
			_voz = 5.0
			Som.tocar_em(especie, global_position, -5.0)
		cruza = false
	if _parado > 0.0:
		_parado -= dt
		tocar("repouso")
		if _parado <= 0.0 and randf() < 0.6: virar(-olhar)
		return
	tocar("andar")
	position.x += olhar * (62.0 if _susto > 0.0 else 22.0) * (1.0 if especie == "cabra" else 0.8) * dt
	if position.x < de * 16.0 or position.x > ate * 16.0:
		position.x = clampf(position.x, de * 16.0, ate * 16.0)
		virar(-olhar)
		_parado = randf_range(1.2, 3.0)
	_t += dt
	if _t > 3.4:
		_t = 0.0
		_parado = randf_range(0.8, 2.6)
