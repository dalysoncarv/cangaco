class_name Espelho extends Node2D
## Espelho do sol: um tiro ou o lenço o acende por algum tempo. Com os três acesos, a luz volta ao céu.

signal acendeu
var duracao := 10.0
var travado := false                # durante a luz e no fim ninguém apaga nem acende
var _resta := 0.0
var _s: Sprite2D
var _luz: Luz

func _ready() -> void:
	add_to_group("espelho")
	add_to_group("interagivel")
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/espelho.png")
	_s.hframes = 3
	_s.position = Vector2(0, -29)
	add_child(_s)
	_luz = Luz.new()
	_luz.cor = Color("#FFE8A0")
	_luz.raio = 0.9
	_luz.position = Vector2(0, -38)
	add_child(_luz)
	_luz.visible = false
	var a := Area2D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(38, 52)
	f.shape = r
	f.position = Vector2(0, -28)
	a.add_child(f)
	add_child(a)

func aceso() -> bool: return _resta > 0.0
func centro() -> Vector2: return global_position + Vector2(0, -38)

func receber_golpe(_o: Vector2, _d: Vector2) -> bool:
	if travado: return false
	if not aceso():
		Som.tocar_em("espelho_vira", global_position, 0.0, true)
		Efeito.impacto(get_parent(), position + Vector2(0, -38))
	_resta = duracao
	acendeu.emit()
	return true

func apagar() -> void:
	_resta = 0.0
	travado = false

func pode_interagir() -> bool: return not travado and not aceso()
func rotulo_interacao() -> String: return "VIRAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -66)
func interagir() -> void: receber_golpe(Vector2.ZERO, Vector2.ZERO)

func _physics_process(dt: float) -> void:
	if _resta > 0.0 and not travado:
		_resta = maxf(0.0, _resta - dt)
		if _resta == 0.0: Som.tocar_em("luz_pisca", global_position, 0.0, true)
	# apagando: pisca cada vez mais depressa, para dar tempo de voltar
	var fraco := _resta < 2.6 and not travado
	_s.frame = 0 if _resta <= 0.0 else 1 if fraco and int(_resta * (7.0 if _resta > 1.2 else 13.0)) % 2 == 0 else 2
	_luz.visible = _resta > 0.0
