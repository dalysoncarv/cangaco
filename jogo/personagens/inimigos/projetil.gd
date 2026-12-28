class_name Projetil extends Area2D
## Bala ou espinho. Some ao bater em sólido, acertar ou ser limpo pela troca de etapa.

var velocidade := Vector2.ZERO
var tipo := "bala"
var _t := 0.0

## origem: ponto dentro do atirador, no referencial do pai. Se houver parede até a boca, o tiro morre nela.
static func lancar(pai: Node, tipo_: String, pos: Vector2, v: Vector2, origem := Vector2.INF) -> Projetil:
	var p := Projetil.new()
	if origem != Vector2.INF and pai is Node2D and pai.is_inside_tree():
		var n := pai as Node2D
		var b := n.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(n.to_global(origem), n.to_global(pos), 1))
		if not b.is_empty(): pos = n.to_local(b.position) + v.normalized() * 2.0
	p.tipo = tipo_
	p.velocidade = v
	p.position = pos
	pai.add_child(p)
	return p

func _ready() -> void:
	add_to_group("projetil")
	collision_layer = 8
	collision_mask = 3
	z_index = 6
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/%s.png" % {"bala": "bala", "estrela": "estrela_sombra"}.get(tipo, "espinho_tiro"))
	if tipo == "bala":
		s.rotation = velocidade.angle()
		s.add_child(Luz.halo(Color("#FFB050"), 0.9, 0.4))
	elif tipo == "estrela":
		s.add_child(Luz.halo(Color("#C858D8"), 1.2, 0.5))
	else:
		# três inclinações em vez de rotação livre: pixels continuam inteiros
		s.rotation = roundf(velocidade.angle() / (PI / 8.0)) * (PI / 8.0)
	add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(9, 4) if tipo == "bala" else Vector2(7, 5)
	f.shape = r
	add_child(f)
	body_entered.connect(_bateu)

func _physics_process(dt: float) -> void:
	_t += dt
	if tipo == "espinho": velocidade.y += 150.0 * dt
	position += velocidade * dt
	if tipo == "bala": queue_redraw()
	if _t > 4.0 or (_t > 0.4 and Jogo.mundo and not Jogo.mundo.na_tela(global_position, -60.0)):
		queue_free()

## risco quente atrás da bala, para dar tempo de ler a direção
func _draw() -> void:
	if tipo != "bala": return
	var d := velocidade.normalized()
	var alc := minf(_t * velocidade.length(), 22.0)
	for i in 4: draw_line(-d * alc * i / 4.0, -d * alc * (i + 1) / 4.0, Color(1.0, 0.72 - i * 0.12, 0.35, 0.6 - i * 0.14), 2.0 if i < 2 else 1.0)

func _bateu(c: Node2D) -> void:
	if c is Severino:
		if c.sofrer(global_position - velocidade * 0.1):
			Efeito.impacto(get_parent(), global_position)
			queue_free()
		return
	Efeito.estilhacos(get_parent(), global_position, {"bala": Color("#FFBE78"), "estrela": Color("#C858D8")}.get(tipo, Color("#87D9BA")), 4, 60.0)
	Som.tocar_em("ricochete" if tipo == "bala" else "espinho_bate", global_position, -8.0 if tipo != "estrela" else -18.0)
	queue_free()

static func limpar(arvore: SceneTree) -> void:
	for p in arvore.get_nodes_in_group("projetil"): p.queue_free()
