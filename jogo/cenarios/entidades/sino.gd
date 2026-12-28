class_name Sino extends Node2D
@export var marca := "sino"
var _s: AnimatedSprite2D
func _ready() -> void:
	_s = AnimatedSprite2D.new()
	_s.sprite_frames = load("res://cenarios/objetos/sino.tres")
	_s.material = Luz.metal(0.2)
	_s.play("parado")
	add_child(_s)
func tocar() -> void:
	_s.play("toca")
	Som.tocar_em("sino", global_position, 0.0)
	await get_tree().create_timer(3.2, false).timeout
	if is_instance_valid(_s): _s.play("parado")
