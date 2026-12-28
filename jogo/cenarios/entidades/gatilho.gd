class_name Gatilho extends Area2D
## Dispara um evento do capítulo na primeira passagem.

@export var evento := ""
@export var marca := ""
@export var condicao := ""
@export var largura := 2
@export var altura := 8

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura, altura) * 16.0
	f.shape = r
	f.position = Vector2(0, -altura * 8.0)
	add_child(f)

func _physics_process(_dt: float) -> void:
	if (marca != "" and Jogo.tem(marca)) or not Jogo.condicao(condicao) or Jogo.em_conversa:
		return
	for c in get_overlapping_bodies():
		if c is Severino and c.no_controle():
			if marca != "": Jogo.marcar(marca)
			Jogo.mundo.evento(evento, self)
			return
