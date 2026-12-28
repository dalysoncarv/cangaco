class_name Descanso extends Node2D
## Velas acesas: devolvem a vida cheia e gravam o ponto de retorno.

@export var entrada := "vela"
var _perto := false

func _ready() -> void:
	add_to_group("descanso")
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/velas.png")
	s.position = Vector2(0, -12)
	add_child(s)
	var l := Luz.new()
	l.cor = Color("#FFBE78"); l.raio = 0.8; l.tremula = true
	l.position = Vector2(0, -22)
	add_child(l)
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(30, 48)
	f.shape = r
	f.position = Vector2(0, -24)
	a.add_child(f)
	add_child(a)
	a.body_entered.connect(func(c: Node2D) -> void:
		if c is Severino and c.no_controle():
			c.curar(c.VIDA_MAX)
			Som.tocar("descanso", -4.0, 0.0)
			Jogo.salvar_sala(Jogo.mundo.sala.id, entrada)
			Jogo.mundo.hud.avisar("Progresso guardado"))
