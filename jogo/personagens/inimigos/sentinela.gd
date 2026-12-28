class_name Sentinela extends Figura
## Patrulha entre bordas, mira na última posição visível, atira e baixa o rifle para recarregar.
## Vulnerável na recarga ou pelas costas.

enum E { PATRULHA, OLHA, MIRA, RECARGA, DANO, DERROTA }
@export var de := 0
@export var ate := 0
@export var vida := 2
var estado := E.PATRULHA
var _t := 0.0
var _dir_tiro := Vector2.RIGHT
var _visto := Vector2.ZERO
var _alvo_area: Area2D
var _volta := E.PATRULHA
const PASSO := 34.0

func _ready() -> void:
	add_to_group("inimigo")
	montar_figura("res://personagens/inimigos/sentinela.tres", Vector2(26, 50), 11)
	_alvo_area = area(4, 0, Vector2(18, 38), Vector2(0, -19))

func _physics_process(dt: float) -> void:
	_t += dt
	var s := severino()
	if s == null: return
	match estado:
		E.PATRULHA:
			tocar("patrulha")
			position.x += olhar * PASSO * dt
			if position.x > ate * 16.0 and olhar > 0 or position.x < de * 16.0 and olhar < 0:
				position.x = clampf(position.x, de * 16.0, ate * 16.0)
				_ir(E.OLHA)
			_procurar(s)
		E.OLHA:
			tocar("repouso")
			if _t > 1.1:
				virar(-olhar)
				_ir(E.PATRULHA)
			_procurar(s)
		E.MIRA:
			if ve(s.centro()): _visto = s.centro()        # acompanha só enquanto enxerga
			var espera := 0.75 * (1.4 if Config.obter("assistida") else 1.0)
			if _t < espera - 0.22: _fixar()
			if _t >= espera: _atirar()
		E.RECARGA:
			if _t > 1.55: _ir(E.PATRULHA)
		E.DANO:
			if _t > 0.35: _ir(E.RECARGA if _volta == E.RECARGA else E.PATRULHA)
	queue_redraw()

func _procurar(s: Severino) -> void:
	var d := s.global_position - global_position
	if signf(d.x) == olhar and absf(d.x) < 235.0 and absf(d.y) < 46.0 and s.no_controle() and na_tela(24.0) and ve(s.centro()):
		_visto = s.centro()
		_ir(E.MIRA)
		sprite.play("mira")
		Som.tocar_em("sentinela_mira", global_position, 0.0, true)
		_fixar()

func _fixar() -> void:
	var boca := global_position + Vector2(olhar * 26, -15)
	var a := clampf((_visto - boca).angle() if olhar > 0 else PI - (_visto - boca).angle(), -0.24, 0.24)
	if absf(a) > PI: a = 0.0
	_dir_tiro = Vector2(cos(a) * olhar, sin(a))

func _atirar() -> void:
	sprite.play("tiro")
	Projetil.lancar(get_parent(), "bala", global_position + Vector2(olhar * 29, -15), _dir_tiro * 290.0, global_position + Vector2(0, -15))
	Som.tocar_em("tiro", global_position, -1.0)
	_ir(E.RECARGA)
	get_tree().create_timer(0.18, false).timeout.connect(func() -> void:
		if is_instance_valid(self) and estado == E.RECARGA:
			tocar("recarga")
			Som.tocar_em("recarga", global_position))

func _draw() -> void:
	# linha de mira pontilhada: aviso visual equivalente ao som
	if estado != E.MIRA: return
	var o := Vector2(olhar * 29, -15)
	for i in range(0, 200, 6):
		if (i / 6 + int(_t * 20.0)) % 2 == 0: draw_rect(Rect2((o + _dir_tiro * i).round(), Vector2(3, 1)), Color("#FFD154") if _t < 0.5 else Color("#E51F3A"))
	draw_rect(Rect2(o.round() - Vector2(2, 2), Vector2(4, 4)), Color("#FFF9ED"))

func _ir(e: E) -> void:
	estado = e
	_t = 0.0

func receber_golpe(origem: Vector2, _d: Vector2) -> bool:
	if estado == E.DERROTA or estado == E.DANO: return true
	var pelas_costas := signf(origem.x - global_position.x) != olhar
	if estado != E.RECARGA and not pelas_costas: return false
	vida -= 1
	clarao()
	Efeito.impacto(get_parent(), global_position + Vector2(0, -22))
	if vida <= 0:
		_ir(E.DERROTA)
		_alvo_area.set_deferred("monitorable", false)
		sprite.play("derrota")
		Som.tocar_em("sentinela_cai", global_position)
		var t := create_tween()
		t.tween_interval(1.6)
		t.tween_property(sprite, "modulate:a", 0.0, 0.3)
		t.tween_callback(queue_free)
		return true
	_volta = estado
	_ir(E.DANO)
	sprite.play("dano")
	Som.tocar_em("sentinela_dano", global_position)
	if pelas_costas: virar(-olhar)
	return true
