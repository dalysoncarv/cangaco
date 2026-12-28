class_name BalaLuger extends Node2D
## Bala de 9 mm: varre o caminho a cada quadro, então nunca atravessa parede nem alvo. Rastro quente que afina.

const VEL := 640.0
var dir := Vector2.RIGHT
var _t := 0.0
var _rastro: Array[Vector2] = []
var _corpo: Sprite2D

func _ready() -> void:
	z_index = 7
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	_corpo = Sprite2D.new()
	_corpo.texture = load("res://personagens/bala_luger.png")
	_corpo.rotation = dir.angle()
	_corpo.flip_v = dir.x < 0.0
	_corpo.material = m
	add_child(_corpo)
	add_child(Luz.halo(Color("#FFC860"), 1.0, 0.45))
	_rastro.append(position)

func _physics_process(dt: float) -> void:
	_t += dt
	var de := global_position
	var ate := de + dir * VEL * dt
	var q := PhysicsRayQueryParameters2D.create(de - dir * 4.0, ate + dir * 5.0, 1 | 4)
	q.collide_with_areas = true
	q.hit_from_inside = true
	for tentativa in 4:
		var b := get_world_2d().direct_space_state.intersect_ray(q)
		if b.is_empty(): break
		var dono: Node = b.collider if b.collider is StaticBody2D or b.collider is TileMapLayer or b.collider is AnimatableBody2D else (b.collider as Node).get_parent()
		if not dono.has_method("receber_golpe"):
			if b.collider is Area2D:
				q.exclude = q.exclude + [b.rid]
				continue
			faisca(get_parent(), b.position, b.normal)
			queue_free()
			return
		if dono.receber_golpe(de, dir):
			Som.tocar_em("bala_acerta", b.position, -2.0)
			Efeito.impacto(get_parent(), b.position)
			if Jogo.mundo: Jogo.mundo.impacto(0.035)
		else:
			faisca(get_parent(), b.position, -dir)
		queue_free()
		return
	global_position = ate
	_rastro.append(position)
	if _rastro.size() > 5: _rastro.pop_front()
	if _t > 0.9 or (Jogo.mundo and not Jogo.mundo.na_tela(global_position, -80.0)): queue_free()
	queue_redraw()

func _draw() -> void:
	var n := _rastro.size()
	for i in n - 1:
		var u := float(i + 1) / n
		var cor := Color("#FF6A28").lerp(Color("#FFF0B0"), u)
		draw_line(_rastro[i] - position, _rastro[i + 1] - position, Color(cor, u * 0.85), 1.0 + u * 2.0)

static func faisca(pai: Node, pos: Vector2, normal: Vector2) -> void:
	Som.tocar_em("bala_parede", pos, -5.0)
	var f := Faisca.new()
	f.position = pos
	f.normal = normal
	pai.add_child(f)
