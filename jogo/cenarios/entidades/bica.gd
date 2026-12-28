class_name Bica extends Node2D
## Bica e tanque. Correm quando a condição é satisfeita; o som cresce conforme Severino se aproxima.

@export var condicao := "agua"
@export var tanque := true
var _jorro: AnimatedSprite2D
var _tanque: Sprite2D
var _som: AudioStreamPlayer2D

func _ready() -> void:
	if tanque:
		_tanque = Sprite2D.new()
		_tanque.centered = false
		_tanque.position = Vector2(-32, -25)
		add_child(_tanque)
	var c := Sprite2D.new()
	c.texture = load("res://cenarios/objetos/coluna.png")
	c.position = Vector2(-17, -37)
	add_child(c)
	_jorro = AnimatedSprite2D.new()
	_jorro.sprite_frames = load("res://cenarios/objetos/jorro.tres")
	_jorro.position = Vector2(7, -32)
	_jorro.play("corre")
	add_child(_jorro)
	var b := Sprite2D.new()
	b.texture = load("res://cenarios/objetos/bica.png")
	b.position = Vector2(-5, -62)
	add_child(b)
	_som = AudioStreamPlayer2D.new()
	_som.stream = load("res://audio/ambientes/agua.ogg")
	if _som.stream is AudioStreamOggVorbis: _som.stream.loop = true
	_som.bus = "Ambiente"
	_som.max_distance = 420.0
	_som.attenuation = 1.6
	add_child(_som)
	_atualizar("")
	Jogo.marca_mudou.connect(_atualizar)

func _atualizar(_m: String) -> void:
	var corre := Jogo.condicao(condicao)
	_jorro.visible = corre
	if _tanque: _tanque.texture = load("res://cenarios/objetos/tanque_%s.png" % ("cheio" if corre else "seco"))
	if corre and not _som.playing: _som.play()
	elif not corre: _som.stop()
