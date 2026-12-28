class_name Catavento extends Node2D
## Torre de cata-vento com roda animada. Gira só quando a água volta.

@export var condicao := "agua"
@export var quarto := ""        # marca que dá um quarto de volta
var _roda: AnimatedSprite2D
var _som := 0.0

func _ready() -> void:
	var t := Sprite2D.new()
	t.texture = load("res://cenarios/objetos/torre_vento.png")
	t.centered = false
	t.position = Vector2(-31, -128)
	add_child(t)
	_roda = AnimatedSprite2D.new()
	_roda.sprite_frames = load("res://cenarios/objetos/roda.tres")
	_roda.position = Vector2(0, -124)
	add_child(_roda)
	_atualizar("")
	Jogo.marca_mudou.connect(_atualizar)

func _atualizar(m: String) -> void:
	if Jogo.condicao(condicao):
		_roda.play("gira")
	else:
		_roda.play("parada")
		if quarto != "" and m == quarto:
			Som.tocar_em("eixo", global_position)
			create_tween().tween_property(_roda, "rotation", PI / 2.0, 1.3).set_trans(Tween.TRANS_ELASTIC)
		elif quarto != "" and Jogo.tem(quarto):
			_roda.rotation = PI / 2.0

func _process(dt: float) -> void:
	if _roda.animation == &"gira":
		_som -= dt
		if _som <= 0.0:
			_som = 2.4
			Som.tocar_em("eixo", global_position, -14.0)
