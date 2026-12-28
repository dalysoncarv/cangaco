class_name Efeito extends RefCounted
## Fábrica de efeitos curtos desenhados em pixels.

static func animado(pai: Node, pos: Vector2, recurso: String, anim := "some", espelha := false) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = load(recurso)
	s.position = pos.round()
	s.flip_h = espelha
	s.z_index = 8
	pai.add_child(s)
	s.play(anim)
	s.animation_finished.connect(s.queue_free)
	return s

static func poeira(pai: Node, pos: Vector2, espelha := false) -> void:
	animado(pai, pos + Vector2(0, -6), "res://cenarios/objetos/poeira.tres", "some", espelha)

static func impacto(pai: Node, pos: Vector2) -> void:
	animado(pai, pos, "res://cenarios/objetos/impacto.tres")

static func estilhacos(pai: Node, pos: Vector2, cor: Color, n := 6, forca := 90.0) -> void:
	if Config.obter("movimento_reduzido"):
		n = maxi(2, n / 3)
	var e := Estilhacos.new()
	e.position = pos.round()
	e.cor = cor
	e.quantos = n
	e.forca = forca
	pai.add_child(e)
