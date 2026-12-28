class_name Farol extends Node2D
## O grande sinal no alto da torre. Aceso, chama as vilas do horizonte.

@export var marca := "sinal_aceso"
@export var exige := "a19"          # com a guarda de pé, ninguém acende
var _s: Sprite2D
var _luz: Luz
var _t := 0.0

func _ready() -> void:
	add_to_group("interagivel")
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/farol.png")
	_s.hframes = 4
	_s.position = Vector2(0, -63)
	add_child(_s)
	_luz = Luz.new()
	_luz.cor = Color("#FFB050")
	_luz.raio = 2.2
	_luz.energia = 1.3
	_luz.tremula = true
	_luz.position = Vector2(0, -90)
	add_child(_luz)
	var a := Area2D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(76, 70)
	f.shape = r
	f.position = Vector2(0, -36)
	a.add_child(f)
	add_child(a)
	_luz.visible = aceso()

func aceso() -> bool: return Jogo.tem(marca)
func pode_interagir() -> bool: return not aceso() and Jogo.condicao(exige)
func rotulo_interacao() -> String: return "ACENDER"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -84)
func interagir() -> void: receber_golpe(Vector2.ZERO, Vector2.ZERO)

func receber_golpe(_o: Vector2, _d: Vector2) -> bool:
	if not pode_interagir(): return false
	Jogo.marcar(marca)
	_luz.visible = true
	Som.tocar("farol_acende", 0.0, 0.0, true)
	Efeito.estilhacos(get_parent(), position + Vector2(0, -76), Color("#FFB050"), 26, 220.0)
	Jogo.mundo.evento("sinal", self)
	return true

func _process(dt: float) -> void:
	_t += dt
	_s.frame = 1 + int(_t * 9.0) % 3 if aceso() else 0
