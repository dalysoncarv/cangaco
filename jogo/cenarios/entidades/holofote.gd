class_name Holofote extends Node2D
## Refletor da fazenda: varre o terreno. Ficar na luz chama os capangas.

@export var angulo := 90.0           # centro da varredura, em graus (90 = para baixo)
@export var varre := 34.0
@export var ciclo := 5.0
@export var alcance := 230.0
@export var abertura := 9.0
@export var reforco := "pistoleiro,pistoleiro"
var _t := 0.0
var _visto := 0.0
var _pausa := 0.0
var _ang := 0.0

func _ready() -> void:
	add_to_group("holofote")
	z_index = 4
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/refletor.png")
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, 34, 30)
	s.position = Vector2(-2, -8)
	add_child(s)
	_t = position.x * 0.01

func na_luz(p: Vector2) -> bool:
	var d := p - global_position
	if d.length() > alcance or absf(angle_difference(d.angle(), _ang)) > deg_to_rad(abertura): return false
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(global_position + d.normalized() * 8.0, p, 1)).is_empty()

func _physics_process(dt: float) -> void:
	_pausa = maxf(0.0, _pausa - dt)
	var s := get_tree().get_first_node_in_group("severino") as Severino
	var pega := s != null and _pausa <= 0.0 and s.no_controle() and na_luz(s.centro())
	# quem é visto tem um instante para sair; a luz o acompanha devagar
	if pega:
		_visto += dt * (0.7 if Config.obter("assistida") else 1.0)
		_ang = rotate_toward(_ang, (s.centro() - global_position).angle(), 0.35 * dt)
		if _visto > 0.55: _alarme(s)
	else:
		_visto = maxf(0.0, _visto - dt * 1.5)
		_t += dt
		_ang = deg_to_rad(angulo + sin(_t * TAU / ciclo) * varre)
	queue_redraw()

func _alarme(s: Severino) -> void:
	_visto = 0.0
	_pausa = 7.0
	Som.tocar("alarme", 0.0, 0.0, true)
	Jogo.mundo.hud.avisar("ALARME!  Viram Severino")
	var perto := get_tree().get_nodes_in_group("inimigo").filter(func(v: Node) -> bool: return v is Vilao and v.persegue and v.estado != Vilao.E.MORTO)
	if perto.size() >= 3: return
	var lado := -1
	for e in reforco.split(",", false):
		var v := Vilao.new()
		v.especie = e
		v.persegue = true
		var p := s.global_position + Vector2(lado * 130.0, -10.0)
		lado = -lado
		var q := PhysicsRayQueryParameters2D.create(p + Vector2(0, -90), p + Vector2(0, 140), 17)
		var b := get_world_2d().direct_space_state.intersect_ray(q)
		if b.is_empty() or b.position.y < p.y - 80.0: continue
		v.position = get_parent().to_local(b.position + Vector2(0, -40))
		get_parent().add_child(v)
		Efeito.poeira(get_parent(), get_parent().to_local(b.position))
		v.gritar("Achei!")

func _draw() -> void:
	var c := Color("#FFF0A8") if _visto <= 0.0 else Color("#FF7050") if int(_visto * 24.0) % 2 == 0 else Color("#FFD080")
	var fraco := 0.10 if _pausa <= 0.0 else 0.03
	for k in 3:
		var a := deg_to_rad(abertura * (1.0 - k * 0.27))
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(cos(_ang - a), sin(_ang - a)) * alcance, Vector2(cos(_ang), sin(_ang)) * alcance * 1.02, Vector2(cos(_ang + a), sin(_ang + a)) * alcance]), Color(c, fraco + k * 0.03))
	draw_circle(Vector2.ZERO, 6.0, Color(c, 0.8))
