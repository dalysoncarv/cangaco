class_name Severino extends CharacterBody2D
## Movimento, Laço de Viração, chicotada, dano e retorno. Valores em pixels e segundos, física a 60 Hz.

signal vida_mudou
signal dash_mudou
signal estamina_negada
signal morreu
signal caiu

enum Estado { NORMAL, DASH, LACO, FERIDO, MORTO, CENA }

# --- ajuste de movimento ------------------------------------------------------
const CORRIDA := 145.0
const ACEL_CHAO := 1450.0
const FREIO_CHAO := 1650.0
const ACEL_AR := 1150.0
const FREIO_AR := 620.0
const GRAVIDADE := 1050.0
const PULO := 305.0
const CORTE_PULO := 0.45
const QUEDA_MAX := 340.0
const DESLIZE_PAREDE := 72.0
const PULO_PAREDE := Vector2(168.0, 292.0)
const TRAVA_PAREDE := 0.13
const COIOTE := 0.10
const MEMORIA_PULO := 0.12
const MEMORIA_LENCO := 0.10
const DASH_VEL := 380.0
const DASH_TEMPO := 0.14
const DASH_SOBRA := 0.62
# --- estamina: cada dash gasta; no chão volta depressa, no ar devagar -------------
const ESTAMINA_MAX := 100.0
const CUSTO_DASH := 32.0
const ESTAMINA_CHAO := 72.0
const ESTAMINA_AR := 12.0
const ESTAMINA_PAUSA := 0.32
const QUEDA_RAPIDA := 430.0
# --- lenço --------------------------------------------------------------------
const LACO_ALCANCE := 96.0
const LACO_TEMPO := 0.20
const LACO_SOLTA := 12.0
const LACO_IMPULSO := 250.0
const CHICOTE_ALCANCE := 32.0
const CHICOTE_TEMPO := 0.14
const CHICOTE_PAUSA := 0.30
const MAO := Vector2(0, -17)
# --- vida ---------------------------------------------------------------------
const VIDA_MAX := 8              # em meios corações: quatro corações
const PROTECAO := 0.9

var estado := Estado.NORMAL
var vida := VIDA_MAX
var olhar := 1
var mira := Vector2.ZERO
var vento := 0.0
var tem_dash := true
var alvo: Argola = null
var apoio_seguro := Vector2.ZERO
var protegido := 0.0
var superficie := "areia"

var _coiote := 0.0
var _memoria := 0.0
var _memoria_dash := 0.0
var _memoria_lenco := 0.0
var _pulando := false
var _trava_ar := 0.0
var _lado_parede := 0
var _coiote_parede := 0.0
var _no_chao := false
var _tempo := 0.0
var _dash_dir := Vector2.RIGHT
var _ultima_argola: Argola = null
var _laco_argola: Argola = null
var _golpe_t := 0.0
var _golpe_pausa := 0.0
var _golpe_dir := Vector2.RIGHT
var _golpeados: Array = []
var _apoio_t := 0.0
var _passo := -1
var _anim := ""
var _anim_presa := 0.0
var _vy_antes := 0.0
var _cair_prancha := 0.0
var estamina := ESTAMINA_MAX
var _estamina_pausa := 0.0
var _forma_mola := Vector2.ONE   # estica e amassa, sempre volta a 1
var _pos_antes := Vector2.ZERO   # posição do quadro físico anterior, para desenhar entre um e outro
var _pos_agora := Vector2.ZERO
var _parado := 0.0
var dancando := false
var _ultima_parede := 0         # paredes repetidas rendem menos: uma parede sozinha não vira escada

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var forma: CollisionShape2D = $Forma
@onready var tecido: Node2D = $Tecido

func _ready() -> void:
	add_to_group("severino")
	add_child(SombraPes.new())
	atualizar_chapeu()
	apoio_seguro = global_position
	_pos_antes = global_position
	_pos_agora = global_position
	_tocar_anim("repouso")

func atualizar_chapeu() -> void:
	var ouro := str(Jogo.partida.get("chapeu", "couro")) == "ouro"
	var nome := "severino_ouro" if ouro else "severino"
	var quadros: SpriteFrames = (load("res://personagens/severino/%s.tres" % nome) as SpriteFrames).duplicate()
	var folha: Texture2D = load("res://personagens/severino/%s_danca.png" % nome)
	quadros.add_animation("danca")
	for i in 16:
		var q := AtlasTexture.new()
		q.atlas = folha
		q.region = Rect2(i % 8 * 48, i / 8 * 48, 48, 48)
		quadros.add_frame("danca", q)
	sprite.sprite_frames = quadros
	sprite.set_meta("chapeu", nome)
	if _anim != "": sprite.play(_anim)

func no_controle() -> bool:
	return estado in [Estado.NORMAL, Estado.DASH, Estado.LACO]

func centro() -> Vector2:
	return global_position + MAO

func _assistida() -> float:
	return 1.6 if Config.obter("assistida") else 1.0

# ------------------------------------------------------------------ quadro físico
func _physics_process(dt: float) -> void:
	_passo_fisico(dt)
	_pos_antes = _pos_agora
	_pos_agora = global_position

func _passo_fisico(dt: float) -> void:
	_tempo += dt
	_recuperar(dt)
	protegido = maxf(0.0, protegido - dt)
	_golpe_pausa = maxf(0.0, _golpe_pausa - dt)
	_anim_presa = maxf(0.0, _anim_presa - dt)
	if _cair_prancha > 0.0:
		_cair_prancha -= dt
		set_collision_mask_value(5, _cair_prancha <= 0.0)
	match estado:
		Estado.MORTO:
			return
		Estado.CENA:
			velocity.x = move_toward(velocity.x, _cena_vx, ACEL_CHAO * dt)
			velocity.y = minf(velocity.y + GRAVIDADE * dt, QUEDA_MAX)
			_mover(dt)
			_animar()
			return
	_ler_comandos(dt)
	match estado:
		Estado.NORMAL: _normal(dt)
		Estado.DASH: _dash(dt)
		Estado.LACO: _laco(dt)
		Estado.FERIDO: _ferido(dt)
	_mover(dt)
	_golpear(dt)
	_guardar_apoio(dt)
	_escolher_alvo()
	_animar()

var _cena_vx := 0.0

func _recuperar(dt: float) -> void:
	_estamina_pausa = maxf(0.0, _estamina_pausa - dt)
	if _estamina_pausa > 0.0 or estamina >= ESTAMINA_MAX: return
	estamina = minf(ESTAMINA_MAX, estamina + (ESTAMINA_CHAO if _no_chao else ESTAMINA_AR) * dt)
	if estamina >= ESTAMINA_MAX: Som.tocar("estamina_cheia", -14.0, 0.0)

func custo_dash() -> float:
	return CUSTO_DASH * (0.6 if Config.obter("assistida") else 1.0)

## caju, mola e checkpoint devolvem o fôlego inteiro
func tomar_folego() -> void:
	estamina = ESTAMINA_MAX
	tem_dash = true
	dash_mudou.emit()

## impulso para cima dado por molas; aceita dash logo em seguida
func quicar(vy: float, vx := 0.0) -> void:
	estado = Estado.NORMAL
	velocity.y = -vy
	if vx != 0.0: velocity.x = vx
	_pulando = false
	_no_chao = false
	_coiote = 0.0
	tem_dash = true
	dash_mudou.emit()
	_ultima_argola = null
	_forma_mola = Vector2(0.72, 1.32)
	_tocar_anim("subida", 0.1)

func _ler_comandos(dt: float) -> void:
	mira = Vector2(Input.get_axis("esquerda", "direita"), Input.get_axis("cima", "baixo"))
	mira = Vector2(signf(mira.x) if absf(mira.x) > 0.35 else 0.0, signf(mira.y) if absf(mira.y) > 0.45 else 0.0)
	_memoria = maxf(0.0, _memoria - dt)
	_memoria_dash = maxf(0.0, _memoria_dash - dt)
	if Input.is_action_just_pressed("pular"):
		_memoria = MEMORIA_PULO * _assistida()
	if Input.is_action_just_pressed("dash"):
		_memoria_dash = 0.10
	_memoria_lenco = maxf(0.0, _memoria_lenco - dt)
	if Input.is_action_just_pressed("lenco"):
		_memoria_lenco = MEMORIA_LENCO
	if _memoria_lenco > 0.0 and estado in [Estado.NORMAL, Estado.DASH]:
		_usar_lenco()

func _normal(dt: float) -> void:
	_trava_ar = maxf(0.0, _trava_ar - dt)
	# horizontal
	var quer := mira.x if _trava_ar <= 0.0 else 0.0
	if quer != 0.0 and _golpe_t <= 0.0:
		olhar = int(quer)
	var meta := quer * CORRIDA + vento * (0.32 if _no_chao else 0.95)
	var taxa: float
	if _no_chao:
		taxa = ACEL_CHAO if quer != 0.0 and signf(velocity.x) in [0.0, quer] else FREIO_CHAO
	else:
		taxa = ACEL_AR if quer != 0.0 else FREIO_AR
		if quer != 0.0 and absf(velocity.x) > absf(meta) and signf(velocity.x) == quer:
			taxa = 380.0          # conserva o embalo do laço e do dash
	# gelo da serra: pega embalo e freia mais devagar, sem perder o comando
	if _no_chao and superficie != "madeira" and Jogo.mundo and Jogo.mundo.sala and Jogo.mundo.sala.fase() == 5:
		taxa *= 0.6 if quer != 0.0 else 0.34
	if _trava_ar <= 0.0:
		velocity.x = move_toward(velocity.x, meta, taxa * dt)
	# vertical
	var g := GRAVIDADE
	if _pulando and absf(velocity.y) < 40.0 and Input.is_action_pressed("pular"):
		g *= 0.62                 # ápice um pouco mais longo só enquanto segura
	var teto := QUEDA_RAPIDA if mira.y > 0.0 and velocity.y > 0.0 else QUEDA_MAX
	velocity.y = minf(velocity.y + g * dt, teto) if velocity.y <= teto else move_toward(velocity.y, teto, 900.0 * dt)
	_coiote = maxf(0.0, _coiote - dt)
	_coiote_parede = maxf(0.0, _coiote_parede - dt)
	if _pulando and velocity.y < 0.0 and not Input.is_action_pressed("pular"):
		velocity.y *= CORTE_PULO
		_pulando = false
	if velocity.y >= 0.0:
		_pulando = false
	# parede
	var parede := _parede_perto()
	if parede != 0 and not _no_chao:
		_lado_parede = parede
		_coiote_parede = 0.08
		if velocity.y > DESLIZE_PAREDE and mira.x == parede:
			velocity.y = DESLIZE_PAREDE
			if Engine.get_physics_frames() % 9 == 0:
				Efeito.poeira(get_parent(), global_position + Vector2(parede * 6, -14))
	# pulos: um comando, um salto
	if _memoria > 0.0:
		if _coiote > 0.0:
			if mira.y > 0.0 and _sobre_prancha():
				_cair_prancha = 0.18
				set_collision_mask_value(5, false)
				_memoria = 0.0
				_coiote = 0.0
			else:
				_pular()
		elif _coiote_parede > 0.0:
			_pular_parede()
	if _memoria_dash > 0.0 and tem_dash:
		if estamina >= custo_dash(): _iniciar_dash()
		else:
			_memoria_dash = 0.0
			Som.tocar("dash_vazio", -4.0)
			estamina_negada.emit()

func _pular() -> void:
	_memoria = 0.0
	_coiote = 0.0
	_no_chao = false
	_pulando = true
	velocity.y = -PULO
	_forma_mola = Vector2(0.78, 1.24)
	Som.tocar("pulo")
	Efeito.poeira(get_parent(), global_position)
	_tocar_anim("decolagem", 0.1)

func _pular_parede() -> void:
	_memoria = 0.0
	_coiote_parede = 0.0
	_pulando = true
	velocity = Vector2(-_lado_parede * PULO_PAREDE.x, -PULO_PAREDE.y * (0.62 if _ultima_parede == _lado_parede else 1.0))
	_ultima_parede = _lado_parede
	_forma_mola = Vector2(0.8, 1.2)
	olhar = -_lado_parede
	_trava_ar = TRAVA_PAREDE
	Som.tocar("pulo", -1.0)
	Efeito.poeira(get_parent(), global_position + Vector2(_lado_parede * 7, -8))
	_tocar_anim("decolagem", 0.08)

func _parede_perto() -> int:
	for lado: int in [olhar, -olhar]:
		if test_move(global_transform, Vector2(lado * 3.0, 0)):
			return lado
	return 0

## no alto do pulo, uma prancha que ficou a um triz dos pés conta como alcançada
func _agarrar_prancha() -> void:
	if is_on_floor() or _cair_prancha > 0.0 or estado != Estado.NORMAL or velocity.y < -45.0 or velocity.y > 90.0: return
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -4), global_position + Vector2(0, 1), 16)
	var r := get_world_2d().direct_space_state.intersect_ray(q)
	if r.is_empty() or r.normal.y > -0.9: return
	var sobe: float = r.position.y - global_position.y
	if sobe < 0.0 and not test_move(global_transform, Vector2(0, sobe - 0.5)):
		global_position.y += sobe - 0.2
		velocity.y = 20.0

func _sobre_prancha() -> bool:
	return not test_move(global_transform, Vector2(0, 2)) or _so_prancha()

func _so_prancha() -> bool:
	set_collision_mask_value(5, false)
	var r := test_move(global_transform, Vector2(0, 3))
	set_collision_mask_value(5, true)
	return not r

# ------------------------------------------------------------------ dash
func _iniciar_dash() -> void:
	_memoria_dash = 0.0
	tem_dash = false
	estamina = maxf(0.0, estamina - custo_dash())
	_estamina_pausa = ESTAMINA_PAUSA
	dash_mudou.emit()
	_dash_dir = mira.normalized() if mira != Vector2.ZERO else Vector2(olhar, 0)
	if _dash_dir.x != 0.0:
		olhar = int(signf(_dash_dir.x))
	estado = Estado.DASH
	_tempo = 0.0
	_pulando = false
	velocity = _dash_dir * DASH_VEL
	_forma_mola = Vector2(1.28, 0.76) if absf(_dash_dir.x) > 0.5 else Vector2(0.72, 1.3)
	Som.tocar("dash")
	if Jogo.mundo: Jogo.mundo.tremer(1.5, 0.1)
	Rastro.criar(get_parent(), self, _dash_dir)
	_tocar_anim("dash")

func _dash(_dt: float) -> void:
	# sai um pouco mais forte e termina mais macio: o impulso não acaba num degrau
	velocity = _dash_dir * DASH_VEL * lerpf(1.1, 0.88, clampf(_tempo / DASH_TEMPO, 0.0, 1.0))
	if _memoria > 0.0 and _no_chao_real() and _tempo > 0.03:
		estado = Estado.NORMAL
		velocity.x = _dash_dir.x * 262.0
		_pular()
		return
	if _tempo >= DASH_TEMPO:
		estado = Estado.NORMAL
		velocity = _dash_dir * DASH_VEL * DASH_SOBRA
		if _dash_dir.y < 0.0: velocity.y *= 0.9
	elif int(_tempo * 60.0) % 2 == 0:
		Rastro.fantasma(get_parent(), sprite)

func _no_chao_real() -> bool:
	return test_move(global_transform, Vector2(0, 2))

# ------------------------------------------------------------------ Laço de Viração
func argola_disponivel() -> Argola:
	var melhor: Argola = null
	var nota_melhor := -INF
	var dir := mira.normalized() if mira != Vector2.ZERO else Vector2(olhar, -0.55).normalized()
	var espaco := get_world_2d().direct_space_state
	for a: Argola in get_tree().get_nodes_in_group("argola"):
		if a == _ultima_argola or not a.is_visible_in_tree():
			continue
		var d := a.global_position - centro()
		var dist := d.length()
		if dist > LACO_ALCANCE or dist < LACO_SOLTA:
			continue
		var alinhado := d.normalized().dot(dir)
		if alinhado < (-0.12 if mira != Vector2.ZERO else 0.0):
			continue               # mirando para longe: o botão vira ataque
		var q := PhysicsRayQueryParameters2D.create(centro(), a.global_position, 1)
		var bate := espaco.intersect_ray(q)
		if not bate.is_empty() and (bate.position as Vector2).distance_to(a.global_position) > 6.0:
			continue
		var nota := alinhado * 1.0 - dist / LACO_ALCANCE * 0.35
		if nota > nota_melhor:
			nota_melhor = nota
			melhor = a
	return melhor

func _escolher_alvo() -> void:
	var novo := argola_disponivel() if estado in [Estado.NORMAL, Estado.DASH] else null
	if novo != alvo:
		if is_instance_valid(alvo): alvo.marcar_alvo(false)
		alvo = novo
		if alvo: alvo.marcar_alvo(true)

func _usar_lenco() -> void:
	# a pausa vale só para a chicotada: um laço possível nunca é engolido por ela
	var a := argola_disponivel()
	if a:
		_memoria_lenco = 0.0
		_iniciar_laco(a)
	elif _golpe_pausa <= 0.0:
		_memoria_lenco = 0.0
		_chicotear(mira if mira != Vector2.ZERO else Vector2(olhar, 0))

func _iniciar_laco(a: Argola) -> void:
	_laco_argola = a
	_ultima_argola = a
	estado = Estado.LACO
	_tempo = 0.0
	_pulando = false
	_golpe_pausa = 0.12
	var d := a.global_position - centro()
	if absf(d.x) > 4.0: olhar = int(signf(d.x))
	velocity = d.normalized() * maxf(300.0, d.length() / LACO_TEMPO)
	a.puxada()
	Som.tocar("laco")
	tecido.puxar(a)
	_tocar_anim("laco")
	sprite.frame = 2

func _laco(_dt: float) -> void:
	var d := _laco_argola.global_position - centro()
	var dir := d.normalized()
	if _memoria > 0.0:             # pular durante a tração: arco curto
		_memoria = 0.0
		_soltar_laco(Vector2(clampf(dir.x * 260.0, -215.0, 215.0), -272.0))
		Som.tocar("pulo", -2.0)
		return
	if d.length() <= LACO_SOLTA or _tempo >= LACO_TEMPO + 0.001:
		var v := dir * LACO_IMPULSO
		if dir.y < 0.25: v.y = minf(v.y, -205.0)
		_soltar_laco(v)
		return
	velocity = dir * maxf(300.0, minf(480.0, d.length() / maxf(0.034, LACO_TEMPO - _tempo)))
	if d.length() < velocity.length() / 60.0:
		velocity = dir * d.length() * 60.0

func _soltar_laco(v: Vector2) -> void:
	estado = Estado.NORMAL
	velocity = v
	tecido.soltar()
	_laco_argola = null
	_tocar_anim("decolagem", 0.12)

# ------------------------------------------------------------------ chicotada
func _chicotear(dir: Vector2) -> void:
	_golpe_dir = dir.normalized()
	_golpe_t = CHICOTE_TEMPO
	_golpe_pausa = CHICOTE_PAUSA
	_golpeados.clear()
	tecido.chicotear(_golpe_dir)
	Som.tocar("laco_ar")
	_tocar_anim("laco", 0.2)

func _golpear(dt: float) -> void:
	if _golpe_t <= 0.0:
		return
	_golpe_t -= dt
	var alcance := CHICOTE_ALCANCE + 8.0      # parte da mão, a 8 px do tronco
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(alcance, 16)
	q.shape = r
	q.transform = Transform2D(_golpe_dir.angle(), centro() + _golpe_dir * alcance * 0.5)
	q.collision_mask = 4
	q.collide_with_areas = true
	q.collide_with_bodies = false
	for achado in get_world_2d().direct_space_state.intersect_shape(q, 12):
		var dono: Node = (achado.collider as Node).get_parent()
		if dono in _golpeados or not dono.has_method("receber_golpe"):
			continue
		_golpeados.append(dono)     # só um acerto por alvo por golpe
		var valeu: bool = dono.receber_golpe(centro(), _golpe_dir)
		if valeu:
			if Jogo.mundo: Jogo.mundo.tremer(2.0, 0.08)
		else:
			Som.tocar("bloqueio")
			velocity.x = -_golpe_dir.x * 90.0

# ------------------------------------------------------------------ mover
func _mover(dt: float) -> void:
	_vy_antes = velocity.y
	# quina no teto: desliza até 4 px para o lado em vez de bater
	if velocity.y < 0.0 and test_move(global_transform, Vector2(0, velocity.y * dt)):
		for px: int in [1, 2, 3, 4]:
			var achou := false
			for s: int in [1, -1]:
				var tr := global_transform.translated(Vector2(px * s, 0))
				if not test_move(global_transform, Vector2(px * s, 0)) and not test_move(tr, Vector2(0, velocity.y * dt)):
					global_position.x += px * s
					achou = true
					break
			if achou: break
	_desviar_de_quina(dt)
	var estava := _no_chao
	move_and_slide()
	_agarrar_prancha()
	_no_chao = is_on_floor() and velocity.y >= -1.0
	if _no_chao:
		_coiote = COIOTE * _assistida()
		_ultima_argola = null
		_ultima_parede = 0
		_trava_ar = 0.0
		if estado != Estado.DASH and not tem_dash:
			tem_dash = true
			dash_mudou.emit()
		_ver_chao(dt)
		if not estava and _vy_antes > 120.0:
			Som.tocar("pouso_" + ("madeira" if superficie == "madeira" else "telha" if superficie == "telha" else "terra"), -4.0 if _vy_antes < 250.0 else 0.0)
			Efeito.poeira(get_parent(), global_position)
			var f := clampf(_vy_antes / 340.0, 0.35, 1.1)
			_forma_mola = Vector2(1.0 + 0.3 * f, 1.0 - 0.26 * f)
			if estado == Estado.NORMAL: _tocar_anim("pouso", 0.12)

## beirada quase alcançada: sobe até 6 px em vez de bater o pé; no dash reto também desce até 4 px
func _desviar_de_quina(dt: float) -> void:
	if _no_chao or velocity.x == 0.0 or velocity.y < -60.0: return
	var passo := Vector2(velocity.x * dt, 0)
	if not test_move(global_transform, passo): return
	var tenta := [-1, -2, -3, -4, -5, -6]
	if estado == Estado.DASH and _dash_dir.y == 0.0: tenta += [1, 2, 3, 4]
	for dy: int in tenta:
		var tr := global_transform.translated(Vector2(0, dy))
		if test_move(global_transform, Vector2(0, dy)) or test_move(tr, passo + Vector2(signf(passo.x) * 2.0, 0)): continue
		global_position.y += dy
		if velocity.y > 0.0: velocity.y = 0.0
		return

func _ver_chao(dt: float) -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y > -0.7:
			continue
		var o := c.get_collider()
		if o is Telha:
			o.pisar(dt)
			superficie = "telha"
			return
		if o is Node and (o as Node).has_meta("superficie"):
			superficie = (o as Node).get_meta("superficie")
			return
	if Jogo.mundo and Jogo.mundo.sala:
		superficie = Jogo.mundo.sala.superficie(global_position + Vector2(0, 4))

func _guardar_apoio(dt: float) -> void:
	if not _no_chao or estado != Estado.NORMAL:
		_apoio_t = 0.0
		return
	_apoio_t += dt
	if _apoio_t < 0.08:
		return
	var e := get_world_2d().direct_space_state
	for dx: int in [-11, 11]:
		var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(dx, -4), global_position + Vector2(dx, 8), 17)
		var b := e.intersect_ray(q)
		if b.is_empty() or b.collider is Telha and not (b.collider as Telha).silenciosa or b.collider is AnimatableBody2D or (b.collider as Node).is_in_group("apoio_solto"):
			return
	if Jogo.mundo and Jogo.mundo.sala and Jogo.mundo.sala.perto_de_perigo(global_position):
		return
	apoio_seguro = global_position

# ------------------------------------------------------------------ dano
func curar(meios: int) -> void:
	vida = mini(VIDA_MAX, vida + meios)
	Jogo.partida["vida"] = vida
	vida_mudou.emit()

func _dano(coracoes: int) -> int:
	return coracoes * (1 if Config.obter("assistida") else 2)

## dano comum: um coração e 0,9 s de proteção
func sofrer(origem: Vector2, coracoes := 1) -> bool:
	if protegido > 0.0 or not no_controle() or estado == Estado.DASH and _tempo < 0.08:
		return false
	vida -= _dano(coracoes)
	Jogo.partida["vida"] = maxi(1, vida)
	vida_mudou.emit()
	tecido.soltar()
	Som.tocar("dano", 0.0, 0.03, true)
	if Jogo.mundo: Jogo.mundo.tremer(3.0, 0.16)
	if vida <= 0:
		_morrer()
		return true
	protegido = PROTECAO * _assistida()
	estado = Estado.FERIDO
	_tempo = 0.0
	_golpe_t = 0.0
	velocity = Vector2((1.0 if global_position.x >= origem.x else -1.0) * 130.0, -170.0)
	_piscar()
	_tocar_anim("dano", 0.2)
	return true

func _ferido(dt: float) -> void:
	velocity.y = minf(velocity.y + GRAVIDADE * dt, QUEDA_MAX)
	velocity.x = move_toward(velocity.x, 0.0, 260.0 * dt)
	if _tempo > 0.22:
		estado = Estado.NORMAL

## espinhos e quedas: perde um coração e volta ao último apoio seguro
func cair_em_perigo() -> void:
	if estado in [Estado.MORTO, Estado.CENA]:
		return
	vida -= _dano(1)
	Jogo.partida["vida"] = maxi(1, vida)
	Jogo.partida["quedas"] = int(Jogo.partida.get("quedas", 0)) + 1
	vida_mudou.emit()
	tecido.soltar()
	Som.tocar("dano", 0.0, 0.03, true)
	if vida <= 0:
		_morrer()
		return
	estado = Estado.MORTO
	velocity = Vector2.ZERO
	_tocar_anim("dano")
	caiu.emit()

## chamado pelo mundo com a cortina curta fechada
func voltar_ao_apoio() -> void:
	global_position = apoio_seguro
	velocity = Vector2.ZERO
	estado = Estado.NORMAL
	protegido = PROTECAO * _assistida()
	tomar_folego()
	_ultima_argola = null
	_no_chao = true
	Som.tocar("retorno", -4.0)
	_tocar_anim("retorno", 0.32)
	_piscar()

func _morrer() -> void:
	vida = 0
	vida_mudou.emit()
	estado = Estado.MORTO
	velocity = Vector2.ZERO
	Som.tocar("morte")
	_tocar_anim("morte")
	Efeito.estilhacos(get_parent(), centro(), Color("#E51F3A"), 10, 120.0)
	morreu.emit()

func _piscar() -> void:
	var m := sprite.material as ShaderMaterial
	if m and Config.obter("flashes"):
		m.set_shader_parameter("clarao", 1.0)
		create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("clarao", v), 1.0, 0.0, 0.18)

# ------------------------------------------------------------------ cenas
func entrar_cena(vx := 0.0) -> void:
	if estado == Estado.MORTO: return
	estado = Estado.CENA
	_cena_vx = vx
	_golpe_t = 0.0
	tecido.soltar()
	if vx != 0.0: olhar = int(signf(vx))

func sair_cena() -> void:
	if estado == Estado.CENA:
		estado = Estado.NORMAL
		_cena_vx = 0.0
		esquecer_comandos()

func esquecer_comandos() -> void:
	_memoria = 0.0
	_memoria_dash = 0.0
	_memoria_lenco = 0.0
	_golpe_pausa = 0.15

# ------------------------------------------------------------------ apresentação
func _tocar_anim(nome: String, prende := 0.0) -> void:
	_anim_presa = prende
	if _anim != nome or prende > 0.0:
		_anim = nome
		sprite.play(nome)
		if prende > 0.0: sprite.frame = 0

func _animar() -> void:
	if _dancar(): return
	sprite.flip_h = olhar < 0
	if protegido > 0.0 and estado != Estado.FERIDO:
		sprite.visible = int(protegido * 18.0) % 3 != 0
	else:
		sprite.visible = true
	if _anim_presa <= 0.0 or (_anim == "pouso" and mira.x != 0.0) or (_anim == "retorno" and mira.x != 0.0):
		match estado:
			Estado.NORMAL, Estado.CENA:
				if _no_chao:
					if absf(velocity.x) > 22.0:
						if mira.x != 0.0 and signf(velocity.x) != mira.x and estado == Estado.NORMAL and absf(velocity.x) > 60.0: _tocar_anim("freada")
						else: _tocar_anim("corrida")
					elif _anim == "corrida" and estado == Estado.NORMAL and absf(velocity.x) > 4.0: _tocar_anim("freada")
					else: _tocar_anim("repouso")
				elif _coiote_parede > 0.05 and mira.x == _lado_parede and velocity.y > 0.0:
					olhar = _lado_parede
					_tocar_anim("parede")
				elif velocity.y < 0.0: _tocar_anim("subida")
				else: _tocar_anim("queda")
	# passos no contato dos pés
	if _anim == "corrida" and sprite.frame in [0, 4] and sprite.frame != _passo:
		Som.tocar("passo_" + superficie, -9.0, 0.08)
		if Engine.get_physics_frames() % 2 == 0: Efeito.poeira(get_parent(), global_position + Vector2(-olhar * 6, 0))
	_passo = sprite.frame if _anim == "corrida" else -1

## Na vila do forró, parar é começar a dançar. Os quadros seguem a batida da música, não o relógio.
func _dancar() -> bool:
	var pode: bool = estado == Estado.NORMAL and _no_chao and mira == Vector2.ZERO and absf(velocity.x) < 6.0 and Jogo.mundo != null and Jogo.mundo.sala != null and Jogo.mundo.sala.festa
	_parado = _parado + get_physics_process_delta_time() if pode else 0.0
	var antes := dancando
	dancando = _parado > 0.45
	if not dancando:
		if antes: _tocar_anim("repouso")
		return false
	if _anim != "danca":
		_anim = "danca"
		sprite.play("danca")
		sprite.pause()
	sprite.visible = true
	sprite.flip_h = olhar < 0
	var b := Som.batida()
	var q := int(b * 2.0) % 16
	if q != sprite.frame:
		sprite.frame = q
		if q % 2 == 1: _forma_mola = Vector2(1.08, 0.92)
		if q % 8 == 3: Efeito.poeira(get_parent(), global_position + Vector2(randf_range(-6, 6), 0))
	return true

## Onde a figura é desenhada agora: entre dois quadros físicos, para ficar liso também em 120 ou 144 Hz.
func pos_visual() -> Vector2:
	if _pos_agora.distance_squared_to(_pos_antes) > 1600.0: return global_position
	return _pos_antes.lerp(_pos_agora, clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0))

func _process(dt: float) -> void:
	# alinhamento ao pixel real da tela: só a figura arredonda, a física guarda a fração
	var p := pos_visual()
	if Jogo.mundo: p = p.snapped(Vector2.ONE * Jogo.mundo.pixel())
	_forma_mola = _forma_mola.lerp(Vector2.ONE, 1.0 - exp(-13.0 * dt))
	var e := Vector2.ONE if Config.obter("movimento_reduzido") else _forma_mola
	sprite.scale = e
	sprite.global_position = p + Vector2(0, 2.0 - 24.0 * e.y)
	tecido.global_position = p
