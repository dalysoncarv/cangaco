class_name Argola extends Node2D
## Argola de latão com fita bifurcada: alvo do Laço de Viração.

var _sprite: AnimatedSprite2D
var _alvo := false

func _ready() -> void:
	add_to_group("argola")
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = load("res://cenarios/objetos/argola.tres")
	_sprite.position = Vector2(1, 3)
	_sprite.play("normal")
	_sprite.material = Luz.metal(0.12)
	add_child(_sprite)
	var luz := Luz.halo(Color("#FFD154"), 0.5, 0.35)
	add_child(luz)

func marcar_alvo(v: bool) -> void:
	if v != _alvo:
		_alvo = v
		_sprite.play("alvo" if v else "normal")

func puxada() -> void:
	Som.tocar_em("laco_metal", global_position, -2.0)
	var t := create_tween()
	t.tween_property(_sprite, "rotation", 0.35, 0.06)
	t.tween_property(_sprite, "rotation", -0.2, 0.1)
	t.tween_property(_sprite, "rotation", 0.0, 0.12)
