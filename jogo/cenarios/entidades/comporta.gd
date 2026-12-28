class_name Comporta extends Node2D
## Comporta de ferro do açude: silhueta central da arena. Sobe quando a última trava é solta.

@export var marca := "agua"
var _folha: Sprite2D
var _jorro: Array[AnimatedSprite2D] = []

func _ready() -> void:
	_folha = Sprite2D.new()
	_folha.texture = load("res://cenarios/objetos/comporta_folha.png")
	_folha.material = Luz.metal(0.35)
	_folha.centered = false
	_folha.position = Vector2(-25, -114)
	add_child(_folha)
	var m := Sprite2D.new()
	m.texture = load("res://cenarios/objetos/comporta_moldura.png")
	m.centered = false
	m.position = Vector2(-37, -129)
	add_child(m)
	for i in 3:
		var j := AnimatedSprite2D.new()
		j.sprite_frames = load("res://cenarios/objetos/jorro.tres")
		j.position = Vector2(-16 + i * 16, -10)
		j.play("corre")
		j.frame = i
		j.visible = Jogo.tem(marca)
		add_child(j)
		_jorro.append(j)
	if Jogo.tem(marca): _folha.position.y = -196

## já aberta desde antes: sem som nem tremor
func abrir_ja() -> void:
	_folha.position.y = -196
	for j in _jorro: j.visible = true

func abrir() -> void:
	Som.tocar("comporta", 0.0, 0.0, true)
	Jogo.mundo.tremer(3.0, 1.6)
	var t := create_tween()
	t.tween_property(_folha, "position:y", -120.0, 0.5)
	t.tween_interval(0.35)
	t.tween_property(_folha, "position:y", -196.0, 1.8).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_callback(func() -> void:
		for j in _jorro: j.visible = true
		Som.tocar("agua_solta", 0.0, 0.0, true)).set_delay(0.3)
