class_name Fogueira extends Node2D
func _ready() -> void:
	var a := AnimatedSprite2D.new()
	a.sprite_frames = load("res://cenarios/objetos/fogueira.tres")
	a.centered = false
	var t := a.sprite_frames.get_frame_texture("arde", 0)
	a.position = Vector2(-t.get_width() / 2.0, -t.get_height() + 1).round()
	a.play("arde")
	add_child(a)
	var l := Luz.new()
	l.cor = Color("#F78650"); l.raio = 1.3; l.tremula = true
	l.position = Vector2(0, -16)
	add_child(l)
