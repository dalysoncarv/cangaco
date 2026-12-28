class_name Vilao extends CharacterBody2D
## Vilões das fases 4 a 16. Corpo físico de verdade: parede, chão, beirada e tábua valem para eles também.

@export_enum("alma", "faca", "vulto", "vermelho", "rifle", "capuz", "pistoleiro", "atirador", "espingarda", "dinamite", "escudo") var especie := "alma"
@export var condicao := ""         # só entra em cena quando a marca permite
@export var persegue := false      # capanga chamado para a briga: não fica rondando a própria casa
enum E { RONDA, PREPARO, ATAQUE, DOR, MORTO }
const GRAV := 900.0
const CORES := {"alma": "#8CE8F8", "faca": "#D0E8FF", "vulto": "#78E0A8", "vermelho": "#FF6050", "rifle": "#FFD080", "capuz": "#F080C0", "pistoleiro": "#FF7050", "atirador": "#70E0A8", "espingarda": "#FFC050", "dinamite": "#C088FF", "escudo": "#90C0FF"}
const GRITOS := ["Pega ele!", "Ninguém passa!", "Ordem do Bigode!", "Volta pra vila!", "É o Severino!"]
var vida := 2
var estado := E.RONDA
var corpo: Sprite2D
var _t := 0.0
var _anda := 0.0
var _lado := 1
var _casa := Vector2.ZERO
var _contato: Area2D
var _alvo: Area2D
var _mira := Vector2.ZERO
var _mat: ShaderMaterial
var _escudo := false
const TEIMOSIA := 6                # tiros de frente que a tábua aguenta antes de se partir
var tabua := TEIMOSIA
var _treme := 0.0
var _segundo := -1.0
var _grito: Label

func _ready() -> void:
	add_to_group("inimigo")
	collision_layer = 0
	collision_mask = 1 | 16 | 32
	floor_snap_length = 4.0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 30)
	f.shape = r
	f.position = Vector2(0, -15)
	add_child(f)
	if especie == "alma":
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		collision_mask = 1
		position.y -= 10.0
	else: add_child(SombraPes.new())
	corpo = Sprite2D.new()
	corpo.texture = load("res://personagens/inimigos/vilao_%s.png" % especie)
	corpo.hframes = 8
	corpo.offset = Vector2(2, -23)
	_mat = Mundo.material_personagem()
	corpo.material = _mat
	corpo.add_to_group("figura")
	if Jogo.mundo: _mat.set_shader_parameter("cor_luz", Jogo.mundo.luz_atual())
	add_child(corpo)
	if especie == "alma": add_child(_brilho())
	_alvo = _area(4, 0, Vector2(22, 36), Vector2(0, -18))
	_contato = _area(8, 2, Vector2(14, 26), Vector2(0, -14))
	_casa = position
	_t = fmod(position.x * 0.13, 1.2)
	_lado = -1
	_escudo = especie == "escudo"
	if condicao != "":
		_ver_condicao("")
		Jogo.marca_mudou.connect(_ver_condicao)

func _ver_condicao(_m: String) -> void:
	var sim: bool = Jogo.condicao(condicao)
	if estado == E.MORTO: return
	visible = sim
	set_physics_process(sim)
	_alvo.set_deferred("monitorable", sim)
	_contato.set_deferred("monitoring", sim)

func _brilho() -> Sprite2D:
	var h := Luz.halo(Color("#70E8FF"), 0.9, 0.8)
	h.position = Vector2(0, -20)
	return h

func _area(camada: int, mascara: int, tam: Vector2, centro: Vector2) -> Area2D:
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

func _sev() -> Severino:
	return get_tree().get_first_node_in_group("severino") as Severino

func _ve(p: Vector2) -> bool:
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -20), p, 1)).is_empty()

func _tem_chao(lado: int) -> bool:
	var de := global_position + Vector2(lado * 13, -4)
	return not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 22), 17)).is_empty()

func _physics_process(dt: float) -> void:
	_t += dt
	var s := _sev()
	if s == null or Jogo.mundo == null: return
	if especie != "alma": velocity.y = minf(velocity.y + GRAV * dt, 360.0)
	if estado == E.MORTO:
		velocity.x = move_toward(velocity.x, 0.0, 300.0 * dt)
		if especie != "alma": move_and_slide()
		return
	var perto: bool = Jogo.mundo.na_tela(global_position, -40.0)
	var d := s.global_position - global_position
	match estado:
		E.RONDA:
			_ronda(dt, d, perto)
			if perto and s.no_controle() and _t > _pausa() and _alcanca(d) and _ve(s.centro()):
				_ir(E.PREPARO)
				_lado = 1 if d.x >= 0.0 else -1
				_mira = s.centro()
				Som.tocar_em("alma" if especie == "alma" else "sentinela_mira", global_position, -6.0, true)
		E.PREPARO:
			velocity.x = move_toward(velocity.x, 0.0, 700.0 * dt)
			if especie == "alma": velocity = velocity.move_toward(Vector2.ZERO, 400.0 * dt)
			if _t < _aviso() - 0.2: _mira = s.centro()
			if _t >= _aviso(): _atacar(s, d)
		E.ATAQUE: _no_ataque(dt)
		E.DOR:
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * dt)
			if especie == "alma": velocity = velocity.move_toward(Vector2.ZERO, 420.0 * dt)
			if _t > 0.32: _ir(E.RONDA)
	move_and_slide()
	if global_position.y > Jogo.mundo.sala.limites.size.y + 60.0: queue_free()
	for c in _contato.get_overlapping_bodies():
		if c is Severino: c.sofrer(global_position)
	_pintar(dt)

func _pausa() -> float:
	return {"alma": 1.6, "faca": 0.9, "vulto": 1.5, "vermelho": 1.7, "rifle": 1.6, "capuz": 1.1, "pistoleiro": 1.35, "atirador": 1.7, "espingarda": 1.6, "dinamite": 1.9, "escudo": 1.5}[especie]

func _aviso() -> float:
	return {"alma": 0.45, "faca": 0.42, "vulto": 0.5, "vermelho": 0.55, "rifle": 0.75, "capuz": 0.4, "pistoleiro": 0.48, "atirador": 0.8, "espingarda": 0.6, "dinamite": 0.5, "escudo": 0.55}[especie] * (1.4 if Config.obter("assistida") else 1.0)

func _alcanca(d: Vector2) -> bool:
	match especie:
		"alma": return d.length() < 170.0
		"faca": return absf(d.x) < 130.0 and absf(d.y) < 34.0
		"capuz": return absf(d.x) < 150.0 and absf(d.y) < 80.0
		"vulto": return absf(d.x) < 200.0 and d.y > -90.0
		"vermelho": return absf(d.x) < 200.0 and absf(d.y) < 60.0
		"pistoleiro", "escudo": return absf(d.x) < 230.0 and absf(d.y) < 46.0
		"espingarda": return absf(d.x) < 170.0 and absf(d.y) < 60.0
		"dinamite": return absf(d.x) < 260.0 and absf(d.y) < 170.0
		"atirador": return d.length() < 340.0 and absf(d.y) < 170.0
	return d.length() < 270.0 and absf(d.y) < 130.0

func _ronda(dt: float, d: Vector2, perto: bool) -> void:
	if especie == "alma":
		# flutua em volta de casa; chega perto sem atravessar pedra
		var meta := _casa + Vector2(sin(_t * 0.9 + _casa.x) * 40.0, sin(_t * 2.1) * 10.0) - position
		if perto and d.length() < 210.0: meta = d + Vector2(0, -6)
		velocity = velocity.move_toward(meta.limit_length(1.0) * 42.0, 160.0 * dt)
		if absf(d.x) > 4.0 and perto: _lado = 1 if d.x > 0.0 else -1
		return
	if not is_on_floor(): return
	var longe := absf(d.x)
	if persegue or especie == "escudo" and perto:
		if longe > 6.0: _lado = 1 if d.x > 0.0 else -1
		var quer := {"dinamite": 150.0, "espingarda": 96.0, "atirador": 200.0}.get(especie, 120.0) as float
		var passo := 58.0 if persegue else 26.0
		var anda: float = _lado * passo if longe > quer and _tem_chao(_lado) and not is_on_wall() else 0.0
		velocity.x = move_toward(velocity.x, anda, 300.0 * dt)
		return
	if is_on_wall() and signf(get_wall_normal().x) == -_lado or not _tem_chao(_lado) or absf(position.x - _casa.x) > 72.0 and signf(position.x - _casa.x) == _lado:
		_lado = -_lado
	var vel := {"faca": 44.0, "capuz": 36.0, "vulto": 22.0, "vermelho": 28.0, "rifle": 0.0, "atirador": 0.0, "pistoleiro": 34.0, "espingarda": 26.0, "dinamite": 20.0, "escudo": 24.0}[especie] as float
	if especie in ["rifle", "atirador"] and perto: _lado = 1 if d.x > 0.0 else -1
	velocity.x = move_toward(velocity.x, _lado * vel if _tem_chao(_lado) else 0.0, 300.0 * dt)

func _atacar(s: Severino, d: Vector2) -> void:
	_ir(E.ATAQUE)
	match especie:
		"alma": velocity = (_mira - global_position - Vector2(0, -16)).normalized() * 190.0
		"faca": velocity.x = _lado * 235.0
		"capuz": velocity = Vector2(clampf(d.x * 1.35, -190.0, 190.0), -300.0)
		"vulto": _atirar("espinho", [Vector2(_lado * 80, -190), Vector2(_lado * 135, -165), Vector2(_lado * 190, -130)])
		"vermelho": _atirar("bala", [Vector2(_lado * 200, -34), Vector2(_lado * 215, 0), Vector2(_lado * 200, 34)])
		"rifle": _atirar("bala", [(_mira - global_position - Vector2(0, -20)).normalized() * 330.0])
		"atirador": _atirar("bala", [(_mira - global_position - Vector2(0, -20)).normalized() * 430.0])
		"pistoleiro":
			_atirar("bala", [Vector2(_lado * 270.0, 0)])
			_segundo = 0.17
		"escudo": _atirar("bala", [Vector2(_lado * 240.0, 0)])
		"espingarda":
			_atirar("bala", [Vector2(_lado * 262, -58), Vector2(_lado * 272, -4), Vector2(_lado * 262, 50)])
			velocity.x = -_lado * 130.0
		"dinamite":
			Dinamite.arremessar(get_parent(), position + Vector2(_lado * 6, -40), position + _mira - global_position + Vector2(0, 14))
			Som.tocar_em("laco_ar", global_position)

func _no_ataque(dt: float) -> void:
	match especie:
		"alma":
			velocity = velocity.move_toward(Vector2.ZERO, 130.0 * dt)
			if _t > 0.9 or is_on_wall(): _ir(E.RONDA)
		"faca":
			if not _tem_chao(_lado) or is_on_wall():
				velocity.x = 0.0
				_ir(E.RONDA)
			elif _t > 0.3: velocity.x = move_toward(velocity.x, 0.0, 620.0 * dt)
			if _t > 0.62: _ir(E.RONDA)
		"capuz":
			if is_on_wall(): velocity.x = 0.0
			if _t > 0.15 and is_on_floor():
				velocity.x = 0.0
				Efeito.poeira(get_parent(), global_position)
				_ir(E.RONDA)
		_:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * dt)
			if _segundo > 0.0 and _t > _segundo:
				_segundo = -1.0
				_atirar("bala", [Vector2(_lado * 270.0, 0)])
			if _t > 0.4: _ir(E.RONDA)

func _atirar(tipo: String, tiros: Array) -> void:
	for v: Vector2 in tiros:
		Projetil.lancar(get_parent(), tipo, position + Vector2(signf(v.x) * 20.0, -20), v, position + Vector2(0, -20))
	Som.tocar_em("espinhos" if tipo == "espinho" else "espingarda" if especie == "espingarda" else "tiro", global_position, -2.0)
	velocity.x = -_lado * 50.0

func _pintar(dt: float) -> void:
	corpo.flip_h = _lado < 0
	_treme = maxf(0.0, _treme - dt)
	corpo.offset.x = 2.0 * _lado + (roundf(sin(_treme * 90.0) * 1.6) if _treme > 0.0 else 0.0)
	_anda += absf(velocity.x) * dt / 9.0
	match estado:
		E.PREPARO:
			corpo.frame = 6 if especie in ["alma", "vulto", "dinamite"] else int(_t * 10.0) % 2
			_mat.set_shader_parameter("clarao", 0.5 if int(_t * 16.0) % 2 == 0 and _t > _aviso() - 0.3 else 0.0)
		E.ATAQUE: corpo.frame = 6
		E.DOR: corpo.frame = 7
		_:
			if especie == "alma": corpo.frame = int(_t * 7.0) % 6
			elif absf(velocity.x) > 8.0: corpo.frame = 2 + int(_anda) % 4
			else: corpo.frame = int(_t * 2.4) % 2
	if estado != E.PREPARO and estado != E.DOR: _mat.set_shader_parameter("clarao", 0.0)
	queue_redraw()

func _draw() -> void:
	if estado != E.PREPARO: return
	var cor := Color(CORES[especie])
	# aviso igual para todos: losango sobre a cabeça que fecha até o ataque
	var u := clampf(_t / _aviso(), 0.0, 1.0)
	var y := -52.0
	for k: int in [-1, 1]: draw_rect(Rect2(k * (7.0 - u * 6.0) - 1.0, y, 3, 3), cor)
	draw_rect(Rect2(-1, y - 3 + u * 3.0, 3, 3), Color.WHITE if u > 0.7 else cor)
	if especie in ["rifle", "atirador"]:
		var o := Vector2(_lado * 20, -20)
		var dir := (_mira - global_position - Vector2(0, -20)).normalized()
		var fim := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(global_position + o, global_position + o + dir * 260.0, 1))
		var alc: float = 260.0 if fim.is_empty() else (fim.position - global_position - o).length()
		for i in range(0, int(alc), 7): draw_rect(Rect2((o + dir * i).round(), Vector2(3, 1)), Color("#FF5040") if u > 0.6 else cor)

func _ir(e: E) -> void:
	estado = e
	_t = 0.0

## o escudo segura bala pela frente, mas racha a cada tiro: quem insiste quebra. O lenço arranca a tábua de uma vez.
func receber_golpe(_o: Vector2, dir: Vector2) -> bool:
	if estado == E.MORTO or (estado == E.DOR and _t < 0.12): return estado != E.MORTO
	if _escudo:
		var s := _sev()
		if s and s._golpe_t > 0.0 and absf(s.global_position.x - global_position.x) < 90.0:
			quebrar_escudo()
			velocity = Vector2(dir.x * 90.0, -60.0)
			_ir(E.DOR)
			return true
		if dir.x * _lado < 0.0:
			_castigar(dir)
			return not _escudo
	vida -= 1
	velocity = Vector2(dir.x * 120.0, -90.0 if especie != "alma" else dir.y * 90.0)
	_mat.set_shader_parameter("clarao", 0.95)
	create_tween().tween_method(func(v: float) -> void: _mat.set_shader_parameter("clarao", v), 0.95, 0.0, 0.18)
	Efeito.estilhacos(get_parent(), global_position + Vector2(0, -22), Color(CORES[especie]), 6 if vida > 0 else 14, 90.0 if vida > 0 else 150.0)
	corpo.frame = 7
	if vida > 0:
		Som.tocar_em("sentinela_dano", global_position, -3.0)
		_ir(E.DOR)
		return true
	_ir(E.MORTO)
	Som.tocar_em("alma" if especie == "alma" else "sentinela_cai", global_position)
	_contato.set_deferred("monitoring", false)
	_alvo.set_deferred("monitorable", false)
	var tw := create_tween()
	if especie == "alma": tw.tween_property(corpo, "position:y", -30.0, 0.5)
	else: tw.tween_property(corpo, "rotation", dir.x * 1.45 if dir.x != 0.0 else 1.45, 0.22).set_trans(Tween.TRANS_BOUNCE)
	tw.tween_property(corpo, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)
	return true

## cada bala na tábua conta: trinca, solta lasca, e na última o escudo voa e o homem fica tonto
func _castigar(dir: Vector2) -> void:
	tabua -= 1
	_treme = 0.16
	velocity.x = dir.x * 46.0
	if tabua <= 0:
		quebrar_escudo()
		velocity = Vector2(dir.x * 120.0, -80.0)
		gritar("Meu escudo!")
		_ir(E.DOR)
		if Jogo.mundo: Jogo.mundo.tremer(2.5, 0.14)
		return
	var passo := 0 if tabua > TEIMOSIA * 2 / 3 else 1 if tabua > TEIMOSIA / 3 else 2
	if passo > 0: corpo.texture = load("res://personagens/inimigos/vilao_escudo_r%d.png" % passo)
	Som.tocar_em("escudo_bate_%d" % passo, global_position, -1.0)
	Efeito.estilhacos(get_parent(), global_position + Vector2(_lado * 14, -20), Color("#E8A864"), 3 + passo * 2, 90.0)

func quebrar_escudo() -> void:
	if not _escudo: return
	_escudo = false
	corpo.texture = load("res://personagens/inimigos/vilao_escudo_sem.png")
	Som.tocar_em("escudo_quebra", global_position)
	Efeito.estilhacos(get_parent(), global_position + Vector2(_lado * 12, -20), Color("#B87444"), 14, 150.0)

## a dinamite devolvida não respeita escudo nem conta vida
func explodir(dir: Vector2) -> void:
	if estado == E.MORTO: return
	quebrar_escudo()
	estado = E.RONDA
	vida = 1
	receber_golpe(global_position, dir)

func gritar(texto := "") -> void:
	if is_instance_valid(_grito): return
	_grito = Ui.rotulo_mundo(texto if texto != "" else GRITOS[randi() % GRITOS.size()], Color("#FFD0A0"))
	add_child(_grito)
	_grito.position = Vector2(-_grito.get_minimum_size().x / 2.0, -78).round()
	_grito.z_index = 30
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(_grito, "modulate:a", 0.0, 0.3)
	tw.tween_callback(_grito.queue_free)
