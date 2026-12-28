class_name Corvo extends Figura
## Abre as asas, marca o chão, mergulha em linha reta sem corrigir e pousa cansado.

enum E { POUSADO, ALERTA, MERGULHO, CANSADO, VOLTA, DERROTA }
@export var alcance := 185.0
@export var atraso := 0.0
var estado := E.POUSADO
var _t := 0.0
var _casa := Vector2.ZERO
var _marca := Vector2.ZERO
var _dir := Vector2.DOWN
var _contato: Area2D
var _alvo_area: Area2D
const VEL := 340.0

func _ready() -> void:
	add_to_group("inimigo")
	montar_figura("res://personagens/inimigos/corvo.tres", Vector2(22, 38), 0)
	_casa = position
	_t = -atraso
	_alvo_area = area(4, 0, Vector2(24, 24), Vector2(0, -12))
	_contato = area(8, 2, Vector2(18, 14), Vector2(0, -12))

func _physics_process(dt: float) -> void:
	_t += dt
	var s := severino()
	if s == null: return
	match estado:
		E.POUSADO:
			tocar("pousado")
			var d := s.global_position - global_position
			if absf(d.x) > 4.0: virar(int(signf(d.x)))
			if _t > 0.7 and absf(d.x) < alcance and d.y > 20.0 and d.y < 200.0 and s.no_controle() and na_tela(20.0) and ve(s.centro(), Vector2(0, -20)):
				_marcar(s)
		E.ALERTA:
			if _t >= 0.75 * (1.35 if Config.obter("assistida") else 1.0):
				_dir = (_marca - global_position).normalized()
				_ir(E.MERGULHO)
				tocar("mergulho")
				Som.tocar_em("corvo_mergulho", global_position, 0.0, true)
		E.MERGULHO:
			position += _dir * VEL * dt
			for c in _contato.get_overlapping_bodies():
				if c is Severino: c.sofrer(global_position)
			if global_position.y >= _marca.y - 1.0:
				global_position = _marca
				_ir(E.CANSADO)
				tocar("cansado")
				Efeito.poeira(get_parent(), global_position)
				Som.tocar_em("corvo_pousa", global_position)
		E.CANSADO:
			if _t > 1.7:
				_ir(E.VOLTA)
				tocar("voo")
				Som.tocar_em("asas", global_position, -4.0)
		E.VOLTA:
			var d := _casa - position
			if not ve(global_position + d + Vector2(0, -12), Vector2(0, -12)): d = Vector2(0, -60)   # sobe até enxergar o poleiro
			if absf(d.x) > 4.0: virar(int(signf(d.x)))
			position += d.normalized() * minf(150.0 * dt, d.length())
			if d.length() < 2.0:
				position = _casa
				_ir(E.POUSADO)
	queue_redraw()

func _marcar(s: Severino) -> void:
	var x := s.global_position.x + clampf(s.velocity.x * 0.35, -46.0, 46.0)
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, s.global_position.y - 12), Vector2(x, s.global_position.y + 170), 17)
	var b := get_world_2d().direct_space_state.intersect_ray(q)
	if b.is_empty(): return
	# mergulho só com caminho livre: antes ele cortava blocos na diagonal
	if not ve(b.position + Vector2(0, -14), Vector2(0, -12)): return
	_marca = b.position
	virar(int(signf(_marca.x - global_position.x)) if absf(_marca.x - global_position.x) > 2.0 else olhar)
	_ir(E.ALERTA)
	tocar("alerta")
	Som.tocar_em("corvo_grita", global_position, 0.0, true)

func _draw() -> void:
	# sombra-alvo no chão: cresce até o mergulho
	if estado != E.ALERTA and estado != E.MERGULHO: return
	var u := 1.0 if estado == E.MERGULHO else clampf(_t / 0.75, 0.2, 1.0)
	var o := (_marca - global_position).round()
	var r := int(20.0 * u)
	draw_rect(Rect2(o + Vector2(-r, 0), Vector2(r * 2, 3)), Color(0.063, 0.047, 0.141, 0.7))
	draw_rect(Rect2(o + Vector2(-r + 4, -1), Vector2(maxi(2, r * 2 - 8), 1)), Color("#C771F5"))
	if int(_t * 12.0) % 2 == 0:
		for l: int in [-1, 1]: draw_rect(Rect2(o + Vector2(l * (r + 4) - 1, -6), Vector2(3, 7)), Color("#E51F3A"))

func _ir(e: E) -> void:
	estado = e
	_t = 0.0

func receber_golpe(_o: Vector2, _d: Vector2) -> bool:
	if estado == E.DERROTA: return true
	if estado != E.CANSADO: return false
	_ir(E.DERROTA)
	_alvo_area.set_deferred("monitorable", false)
	sprite.play("derrota")
	clarao()
	Som.tocar_em("corvo_cai", global_position)
	Efeito.estilhacos(get_parent(), global_position + Vector2(0, -14), Color("#704084"), 9)
	var t := create_tween()
	t.tween_interval(0.9)
	t.tween_property(sprite, "modulate:a", 0.0, 0.25)
	t.tween_callback(queue_free)
	return true
