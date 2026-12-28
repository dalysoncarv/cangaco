class_name Figura extends Node2D
## Base das figuras com sprite: contorno de luz, sombra nos pés, alinhamento à grade e clarão de acerto.

var sprite: AnimatedSprite2D
var olhar := 1
var pes := Vector2.ZERO          # pés dentro do quadro, a partir do canto superior esquerdo
var _mat: ShaderMaterial

func montar_figura(recurso: Variant, ponto_pes: Vector2, sombra := 12) -> void:
	pes = ponto_pes
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = load(recurso) if recurso is String else recurso
	sprite.centered = false
	sprite.offset = -ponto_pes
	_mat = Mundo.material_personagem()
	if Jogo.mundo: _mat.set_shader_parameter("cor_luz", Jogo.mundo.luz_atual())
	sprite.material = _mat
	sprite.add_to_group("figura")
	if sombra > 0:
		var s := SombraPes.new()
		s.raio = sombra
		add_child(s)
	add_child(sprite)

func virar(d: int) -> void:
	if d == 0: return
	olhar = d
	sprite.flip_h = d < 0
	var w := sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_width()
	sprite.offset = Vector2(-pes.x if d > 0 else -(w - pes.x), -pes.y)

func tocar(nome: String) -> void:
	if sprite.animation != nome or not sprite.is_playing(): sprite.play(nome)

func clarao() -> void:
	if not Config.obter("flashes"): return
	_mat.set_shader_parameter("clarao", 0.9)
	create_tween().tween_method(func(v: float) -> void: _mat.set_shader_parameter("clarao", v), 0.9, 0.0, 0.16)

func _process(_dt: float) -> void:
	if sprite: sprite.global_position = global_position.round()

func area(camada: int, mascara: int, tam: Vector2, centro: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = camada
	a.collision_mask = mascara
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = tam
	f.shape = r
	f.position = centro
	a.add_child(f)
	add_child(a)
	return a

func severino() -> Severino:
	return get_tree().get_first_node_in_group("severino") as Severino

func na_tela(margem := 14.0) -> bool:
	return Jogo.mundo != null and Jogo.mundo.na_tela(global_position + Vector2(0, -16), margem)

func ve(alvo: Vector2, de := Vector2(0, -22)) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position + de, alvo, 1)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()
