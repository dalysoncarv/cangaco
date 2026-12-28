class_name Dica extends Area2D
## Placa de comando: aparece sobre o mundo quando Severino chega perto. Mostra a tecla ou o botão em uso.

@export var acoes := ""
@export var texto := ""
@export var largura := 6
@export var condicao := ""
@export var ate_marca := ""

func _ready() -> void:
	add_to_group("dica")
	collision_layer = 0
	collision_mask = 2
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura * 16, 130)
	f.shape = r
	f.position = Vector2(0, -50)
	add_child(f)
	body_entered.connect(func(c: Node2D) -> void:
		if c is Severino and Jogo.condicao(condicao) and (ate_marca == "" or not Jogo.tem(ate_marca)) and Jogo.mundo: Jogo.mundo.hud.mostrar_dica(self))
	body_exited.connect(func(c: Node2D) -> void:
		if c is Severino and Jogo.mundo: Jogo.mundo.hud.ocultar_dica(self))
