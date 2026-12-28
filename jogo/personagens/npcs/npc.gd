class_name Npc extends Figura
## Morador: alterna atividade, caminhada curta e descanso; vira-se ao conversar e retoma a rotina.

@export var quem := "antonio"
@export var condicao := ""
@export var de := 0
@export var ate := 0
@export var parado := false
@export var vira := 1
@export var salto := 0.0         # em tiles: começa no alto e desce quando Severino chega perto
const PASSO := 20.0
var _t := 0.0
var _rotina := ["trabalho", "repouso", "caminhada", "pausa"]
var _i := 0
var _dur := 3.0
var _reagiu := 0.0
var _antes := 1

func _ready() -> void:
	add_to_group("interagivel")
	add_to_group("npc")
	montar_figura("res://personagens/npcs/%s.tres" % quem, Vector2(26, 56), 11)
	virar(vira)
	_i = int(position.x) % 4
	_dur = 2.0
	_atualizar("")
	Jogo.marca_mudou.connect(_atualizar)
	tocar(_rotina[_i])

func _atualizar(_m: String) -> void:
	visible = Jogo.condicao(condicao)

func _physics_process(dt: float) -> void:
	if not visible: return
	_t += dt
	_reagiu = maxf(0.0, _reagiu - dt)
	var s := severino()
	if s and _reagiu <= 0.0 and absf(s.global_position.x - global_position.x) < 54.0 and absf(s.global_position.y - global_position.y) < 60.0 and _rotina[_i] != "caminhada":
		_reagiu = 12.0
		_antes = olhar
		virar(int(signf(s.global_position.x - global_position.x)))
		sprite.play("reacao")
		if salto > 0.0: _descer()
		_t = 0.0
		_dur = 1.4
		return
	if _t >= _dur: _proxima()
	if sprite.animation == &"caminhada":
		position.x += olhar * PASSO * dt
		if position.x <= de * 16.0 or position.x >= ate * 16.0:
			position.x = clampf(position.x, de * 16.0, ate * 16.0)
			_proxima()

func _descer() -> void:
	var y := position.y + salto * 16.0
	salto = 0.0
	Som.tocar_em("pulo", global_position, -8.0)
	var t := create_tween()
	t.tween_property(self, "position", Vector2(position.x - 26, position.y - 14), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position", Vector2(position.x - 48, y), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _proxima() -> void:
	_t = 0.0
	_i = (_i + 1) % _rotina.size()
	if _rotina[_i] == "caminhada" and (parado or ate <= de): _i = (_i + 1) % _rotina.size()
	_dur = {"trabalho": 4.5, "repouso": 2.6, "caminhada": 2.4, "pausa": 2.2}[_rotina[_i]]
	if _rotina[_i] == "caminhada":
		var x := position.x / 16.0
		virar(1 if x <= de + 0.5 else -1 if x >= ate - 0.5 else -olhar)
	tocar(_rotina[_i])

func pode_interagir() -> bool: return visible
func rotulo_interacao() -> String: return "CONVERSAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -60)

func interagir() -> void:
	var s := severino()
	if s:
		virar(1 if s.global_position.x >= global_position.x else -1)
		s.olhar = -olhar
	sprite.play("repouso")
	sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	Jogo.mundo.capitulo.falar_com(quem, func() -> void:
		sprite.process_mode = Node.PROCESS_MODE_INHERIT
		_t = _dur)
