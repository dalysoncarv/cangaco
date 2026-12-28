class_name Vento extends Node2D
## Ciclo de rajada de uma sala: calmaria, aviso (fitas viram e o som some) e rajada.

@export var forca := 78.0
@export var sentido := 1
@export var alterna := false
@export var calmaria := 1.9
@export var aviso := 0.9
@export var duracao := 1.5
@export var de := 0
@export var ate := 999
enum Fase { CALMA, AVISO, RAJADA }
var fase := Fase.CALMA
var _t := 0.0
var _faixas: Array = []

func _ready() -> void:
	add_to_group("vento")
	z_index = 15
	for i in 14:
		_faixas.append(Vector2(randf() * 700.0, randf() * 340.0))

func _physics_process(dt: float) -> void:
	_t += dt
	match fase:
		Fase.CALMA:
			if _t >= calmaria: _ir(Fase.AVISO)
		Fase.AVISO:
			if _t >= aviso * (1.4 if Config.obter("assistida") else 1.0):
				_ir(Fase.RAJADA)
				if _na_faixa(): Som.tocar("rajada", -2.0, 0.03, true)
		Fase.RAJADA:
			if _t >= duracao:
				if alterna: sentido = -sentido
				_ir(Fase.CALMA)
	var alvo := 0.0
	if fase == Fase.AVISO: alvo = 0.45 * sentido
	elif fase == Fase.RAJADA: alvo = 1.0 * sentido
	_mostra = move_toward(_mostra, alvo, dt * 4.0)
	var sev := get_tree().get_first_node_in_group("severino") as Severino
	if sev == null: return
	var dentro := _na_faixa()
	if dentro:
		RenderingServer.global_shader_parameter_set("vento_mundo", _mostra)
		sev.vento = forca * sentido if fase == Fase.RAJADA else 0.0
	elif _estava:
		sev.vento = 0.0
	_estava = dentro

var _mostra := 0.0
var _estava := false
func contem(x: float) -> bool: return x >= de * 16.0 and x <= ate * 16.0
func intensidade() -> float: return _mostra

func _na_faixa() -> bool:
	var sev := get_tree().get_first_node_in_group("severino") as Node2D
	return sev != null and sev.global_position.x >= de * 16.0 and sev.global_position.x <= ate * 16.0

func _ir(f: Fase) -> void:
	fase = f
	_t = 0.0

func _process(dt: float) -> void:
	for i in _faixas.size():
		_faixas[i].x = fposmod(_faixas[i].x + 620.0 * dt * sentido, 740.0)
	queue_redraw()

func _draw() -> void:
	if fase != Fase.RAJADA or not _na_faixa():
		return
	var cam := get_viewport().get_camera_2d()
	if cam == null: return
	var o := (cam.get_screen_center_position() - Vector2(370, 180)).round() - global_position
	var n := 5 if Config.obter("movimento_reduzido") else _faixas.size()
	for i in n:
		var p: Vector2 = (o + _faixas[i]).round()
		draw_rect(Rect2(p, Vector2(22 + i % 4 * 7, 1)), Color(0.83, 0.85, 1.0, 0.5))
		draw_rect(Rect2(p + Vector2(6, 1), Vector2(12, 1)), Color(0.83, 0.85, 1.0, 0.25))

func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("vento_mundo", 0.0)
