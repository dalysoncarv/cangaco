class_name Dinamite extends Node2D
## Banana de dinamite: voa em arco, quica, chia e explode. O lenço (ou uma bala) manda de volta para quem jogou.

const GRAV := 640.0
const PAVIO := 0.8           # depois do primeiro quique
const RAIO := 46.0
var velocity := Vector2.ZERO
var devolvida := false
var _t := 0.0
var _chao := -1.0
var _s: Sprite2D
var _alvo: Area2D

static func arremessar(pai: Node, de: Vector2, ate: Vector2) -> Dinamite:
	var d := Dinamite.new()
	var v := ate - de
	var tempo := clampf(absf(v.x) / 190.0, 0.6, 1.15)
	d.velocity = Vector2(v.x / tempo, v.y / tempo - 0.5 * GRAV * tempo)
	d.position = de
	pai.add_child(d)
	return d

func _ready() -> void:
	add_to_group("projetil")
	z_index = 6
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/dinamite.png")
	_s.hframes = 2
	add_child(_s)
	add_child(Luz.halo(Color("#FF9040"), 0.8, 0.35))
	_alvo = Area2D.new()
	_alvo.collision_layer = 4
	_alvo.collision_mask = 0
	var f := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 12
	f.shape = c
	_alvo.add_child(f)
	add_child(_alvo)
	Som.tocar_em("pavio", global_position, -4.0, true)

func _physics_process(dt: float) -> void:
	_t += dt
	velocity.y = minf(velocity.y + GRAV * dt, 420.0)
	var passo := velocity * dt
	var q := PhysicsRayQueryParameters2D.create(global_position, global_position + passo + velocity.normalized() * 5.0, 17)
	var b := get_world_2d().direct_space_state.intersect_ray(q)
	if b.is_empty(): position += passo
	else:
		global_position = b.position + b.normal * 5.0
		if devolvida and absf(b.normal.x) > 0.5: explodir(); return
		velocity = velocity.bounce(b.normal) * Vector2(0.5, 0.38)
		if _chao < 0.0:
			_chao = 0.0
			Som.tocar_em("pouso_madeira", global_position, -6.0)
	if _chao >= 0.0: _chao += dt
	_s.rotation = snappedf(_t * 9.0 * signf(velocity.x), PI / 4.0) if absf(velocity.x) > 30.0 else 0.0
	_s.frame = int(_t * 14.0) % 2
	var resta := PAVIO - _chao if _chao >= 0.0 else PAVIO
	_s.modulate = Color(2.2, 2.0, 1.6) if resta < 0.45 and int(_t * 18.0) % 2 == 0 else Color.WHITE
	queue_redraw()
	if devolvida:
		for v in get_tree().get_nodes_in_group("inimigo"):
			if v is Vilao and v.estado != Vilao.E.MORTO and v.visible and (v.global_position + Vector2(0, -16)).distance_to(global_position) < 24.0: explodir(); return
		for c in get_tree().get_nodes_in_group("chefe"):
			if (c.global_position + Vector2(0, -36)).distance_to(global_position) < 40.0: explodir(); return
	if _chao >= PAVIO or _t > 4.0: explodir()

## roda de perigo no chão: mostra até onde a explosão alcança
func _draw() -> void:
	if _chao < 0.0: return
	var u := clampf(_chao / PAVIO, 0.0, 1.0)
	for i in 20:
		var a := i * TAU / 20.0 + _t
		draw_rect(Rect2((Vector2(cos(a), sin(a)) * RAIO).round(), Vector2(2, 2)), Color(1.0, 0.35, 0.25, 0.35 + 0.6 * u))

func receber_golpe(_o: Vector2, dir: Vector2) -> bool:
	devolvida = true
	_t = 0.0
	_chao = -1.0
	velocity = Vector2(dir.x * 300.0, -150.0 + dir.y * 200.0)
	return true

func explodir() -> void:
	if is_queued_for_deletion(): return
	var pai := get_parent()
	Explosao.soltar(pai, position)
	Som.tocar_em("explosao", global_position, 0.0, true)
	if Jogo.mundo and Jogo.mundo.na_tela(global_position, -40.0): Jogo.mundo.tremer(5.0, 0.3)
	var s := get_tree().get_first_node_in_group("severino") as Severino
	if s and s.centro().distance_to(global_position) < RAIO + 6.0 and _livre(s.centro()): s.sofrer(global_position)
	if devolvida:
		for v in get_tree().get_nodes_in_group("inimigo"):
			if v is Vilao and v.visible and (v.global_position + Vector2(0, -16)).distance_to(global_position) < RAIO + 14.0:
				v.explodir(Vector2(signf(v.global_position.x - global_position.x), 0))
		for c in get_tree().get_nodes_in_group("chefe"):
			if c.has_method("atordoar") and (c.global_position + Vector2(0, -36)).distance_to(global_position) < RAIO + 30.0: c.atordoar()
	queue_free()

func _livre(p: Vector2) -> bool:
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(global_position, p, 1)).is_empty()
