class_name Examinavel extends Node2D
## Objeto que pode ser examinado: folheto, aviso, corrente, escada.

@export var dialogo := ""
@export var evento := ""
@export var rotulo := "EXAMINAR"
@export var condicao := ""
@export var icone := ""
@export var altura := 34
var _sprite: Sprite2D

func _ready() -> void:
	add_to_group("interagivel")
	if icone != "":
		_sprite = Sprite2D.new()
		_sprite.texture = load("res://%s.png" % icone)
		_sprite.position = Vector2(0, -altura + 14)
		add_child(_sprite)

func _process(_dt: float) -> void:
	if _sprite: _sprite.visible = Jogo.condicao(condicao)

func pode_interagir() -> bool: return Jogo.condicao(condicao)
func rotulo_interacao() -> String: return rotulo
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -altura - 8)
func interagir() -> void:
	if evento != "": Jogo.mundo.evento(evento, self)
	elif dialogo != "": Jogo.mundo.conversar(dialogo)
