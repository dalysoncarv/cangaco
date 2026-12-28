class_name Coletavel extends Area2D
## Item permanente: a marca impede duplicação ao recarregar.

@export_enum("moeda", "matriz", "coracao") var tipo := "moeda"
@export var marca := ""
@export var oculto := false
var _sprite: Node2D
var _t := 0.0

func _ready() -> void:
	if marca != "" and Jogo.tem(marca):
		queue_free()
		return
	collision_layer = 0
	collision_mask = 2
	if tipo == "moeda":
		var a := AnimatedSprite2D.new()
		a.sprite_frames = load("res://cenarios/objetos/moeda.tres")
		a.play("gira")
		_sprite = a
	else:
		var s := Sprite2D.new()
		s.texture = load("res://cenarios/objetos/matriz.png" if tipo == "matriz" else "res://icones/coracao.png")
		_sprite = s
	add_child(_sprite)
	add_child(Luz.halo(Color("#FFD154"), 0.7, 0.55))
	var f := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 10
	f.shape = c
	add_child(f)
	body_entered.connect(_pegar)
	if oculto:
		visible = false
		set_deferred("monitoring", false)

func revelar() -> void:
	if visible:
		return
	visible = true
	set_deferred("monitoring", true)
	Som.tocar_em("revela", global_position)
	var y := position.y
	position.y = y + 14
	create_tween().tween_property(self, "position:y", y, 0.35).set_trans(Tween.TRANS_BACK)

func _process(dt: float) -> void:
	_t += dt
	_sprite.position.y = roundf(sin(_t * 3.0) * 2.0)

func _pegar(c: Node2D) -> void:
	if not c is Severino or not visible:
		return
	if tipo == "coracao":
		if c.vida >= c.VIDA_MAX:
			return
		c.curar(2)
	if marca != "":
		Jogo.marcar(marca)
	Som.tocar("moeda" if tipo != "matriz" else "item", 0.0, 0.0)
	Efeito.impacto(get_parent(), global_position)
	if Jogo.mundo:
		Jogo.mundo.evento("pegou_" + tipo, self)
	queue_free()
