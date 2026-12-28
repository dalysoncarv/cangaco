class_name Mecanismo extends Node2D
## Trava, válvula ou corda acionada pela chicotada do lenço. Não arrasta o jogador.
## Alternativa acessível: também responde a "examinar".

@export_enum("trava", "valvula", "corda") var tipo := "trava"
@export var marca := ""
@export var evento := ""
@export var exige := ""
var _sprite: Node2D
var _area: Area2D
var usado := false

func _ready() -> void:
	add_to_group("mecanismo")
	add_to_group("interagivel")
	usado = Jogo.tem(marca)
	if tipo == "corda":
		var s := Sprite2D.new()
		s.texture = load("res://cenarios/objetos/corda.png")
		s.centered = false
		s.position = Vector2(-5, -90)
		_sprite = s
	else:
		var a := AnimatedSprite2D.new()
		a.sprite_frames = load("res://cenarios/objetos/%s.tres" % tipo)
		a.position = Vector2(0, -14)
		a.play("solta" if usado else "presa")
		_sprite = a
	add_child(_sprite)
	_area = Area2D.new()
	_area.collision_layer = 4
	_area.collision_mask = 0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(12, 78) if tipo == "corda" else Vector2(28, 28)
	f.shape = r
	f.position = Vector2(0, -49) if tipo == "corda" else Vector2(0, -15)
	_area.add_child(f)
	add_child(_area)

func receber_golpe(_origem: Vector2, _dir: Vector2) -> bool:
	acionar()
	return true

func acionar() -> void:
	if usado or not Jogo.condicao(exige):
		return
	usado = true
	Efeito.impacto(get_parent(), global_position + Vector2(0, -14 if tipo != "corda" else -40))
	if tipo == "corda":
		Som.tocar_em("corda", global_position)
		var t := create_tween()
		t.tween_property(_sprite, "position:y", -74.0, 0.16)
		t.tween_property(_sprite, "position:y", -90.0, 0.4).set_trans(Tween.TRANS_BOUNCE)
	else:
		Som.tocar_em("valvula" if tipo == "valvula" else "trava", global_position)
		(_sprite as AnimatedSprite2D).play("gira" if tipo == "valvula" else "solta")
		if tipo == "valvula":
			get_tree().create_timer(1.1, false).timeout.connect(func() -> void: (_sprite as AnimatedSprite2D).play("solta"))
	if marca != "":
		Jogo.marcar(marca)
	if evento != "" and Jogo.mundo:
		Jogo.mundo.evento(evento, self)

# interface de interação (alternativa ao golpe)
func pode_interagir() -> bool: return not usado and Jogo.condicao(exige)
func rotulo_interacao() -> String: return "SOLTAR" if tipo == "trava" else "GIRAR" if tipo == "valvula" else "PUXAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -40 if tipo != "corda" else -96)
func interagir() -> void: acionar()
