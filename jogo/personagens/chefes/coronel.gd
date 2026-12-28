class_name Coronel extends Figura
## Coronel de Ferro, O General do Cangaço. Seis marcas, três etapas, uma marca por abertura.

signal marca_perdida(restam: int)
signal vencido

enum E { ESPERA, ANDA, MIRA, TIRO, RECARGA, PREPARO, INVESTIDA, TONTO, DANO, DERROTA, RENDIDO }
const MARCAS := 6
@export var esquerda := 3.5       # limites da arena, em tiles
@export var direita := 36.5
var estado := E.ESPERA
var marcas := MARCAS
var etapa := 1
var _t := 0.0
var _fila: Array = []             # próximos padrões
var _alturas: Array = []          # tiros que faltam no padrão atual
var _altura := "media"
var _aberto := false
var _corpo: Area2D
var _alvo: Area2D
var _anda_ate := 0.0
var _rastro := 0.0
const TIROS := {
	"media": {"anim": "", "boca": Vector2(47, -22), "ang": 0.0, "cor": Color("#FFD154"), "som": "coronel_mira"},
	"alta": {"anim": "_alta", "boca": Vector2(46, -30), "ang": -0.16, "cor": Color("#C771F5"), "som": "coronel_mira_alta"},
	"baixa": {"anim": "_baixa", "boca": Vector2(46, -11), "ang": 0.0, "cor": Color("#E51F3A"), "som": "coronel_mira_baixa"},
}

func _ready() -> void:
	add_to_group("chefe")
	montar_figura("res://personagens/chefes/coronel.tres", Vector2(52, 70), 18)
	_alvo = area(4, 0, Vector2(30, 56), Vector2(0, -28))
	_corpo = area(8, 2, Vector2(26, 30), Vector2(0, -15))
	virar(-1)
	if Jogo.tem("coronel_vencido"):
		position.x = 27.0 * 16.0
		render_se()

func render_se() -> void:
	estado = E.RENDIDO
	marcas = 0
	tocar("rendido")
	_alvo.set_deferred("monitorable", false)

func levantar() -> void:
	_alvo.set_deferred("monitorable", true)
	_corpo.set_deferred("monitoring", true)
	comecar()

func comecar() -> void:
	marcas = MARCAS
	etapa = 1
	_fila = ["tiro"]
	_andar()

func _janela() -> float: return 1.4 if Config.obter("assistida") else 1.0

func _physics_process(dt: float) -> void:
	_t += dt
	var s := severino()
	if s == null: return
	match estado:
		E.ANDA:
			var d := _anda_ate - position.x
			if absf(d) < 3.0 or _t > 1.5:
				_virar_para(s)
				_decidir()
			else:
				virar(int(signf(d)))
				tocar("andar")
				position.x += signf(d) * 78.0 * dt
		E.MIRA:
			if _t >= _tempo_mira(): _atirar()
		E.TIRO:
			if _t >= 0.2:
				if _alturas.is_empty():
					_ir(E.RECARGA)
					_aberto = true
					sprite.play("recarga")
					Som.tocar("coronel_recarga", 0.0, 0.0, true)
				else:
					_mirar()
		E.RECARGA:
			if _t >= (1.1 if etapa < 3 else 1.75) * _janela(): _andar()
		E.PREPARO:
			if _t >= 0.72 * _janela():
				_ir(E.INVESTIDA)
				tocar("investida")
				Som.tocar("coronel_investe", 0.0, 0.0, true)
		E.INVESTIDA:
			position.x += olhar * 315.0 * dt
			_rastro -= dt
			if _rastro <= 0.0:
				_rastro = 0.05
				Efeito.poeira(get_parent(), global_position + Vector2(-olhar * 14, 0), olhar < 0)
			for c in _corpo.get_overlapping_bodies():
				if c is Severino: c.sofrer(global_position)
			var lim := (direita if olhar > 0 else esquerda) * 16.0
			if (position.x - lim) * olhar >= 0.0:
				position.x = lim
				_ir(E.TONTO)
				_aberto = true
				tocar("tonto")
				Som.tocar("coronel_bate", 0.0, 0.0, true)
				Jogo.mundo.tremer(5.0, 0.3)
				Efeito.estilhacos(get_parent(), global_position + Vector2(olhar * 18, -30), Color("#FFD154"), 12, 150.0)
		E.TONTO:
			if _t >= 1.7 * _janela(): _andar()
		E.DANO:
			if _t >= 0.55: _andar()
	queue_redraw()

func _tempo_mira() -> float:
	return (0.65 if etapa < 3 else 0.62) * _janela()

func _virar_para(s: Severino) -> void:
	virar(1 if s.global_position.x >= global_position.x else -1)

func _andar() -> void:
	_aberto = false
	var s := severino()
	# procura distância de tiro do lado mais livre, sem encurralar
	var lado := 1.0 if global_position.x > s.global_position.x else -1.0
	var x := s.global_position.x + lado * 165.0
	if x < esquerda * 16.0 + 20.0 or x > direita * 16.0 - 20.0: x = s.global_position.x - lado * 165.0
	_anda_ate = clampf(x, esquerda * 16.0 + 24.0, direita * 16.0 - 24.0)
	_ir(E.ANDA)

func _decidir() -> void:
	if _fila.is_empty():
		_fila = {1: ["tiro"], 2: ["investida", "tiro"], 3: ["duplo", "investida", "duplo_inverso", "tiro"]}[etapa].duplicate()
	match _fila.pop_front():
		"tiro": _alturas = ["media"]; _mirar()
		"duplo": _alturas = ["alta", "baixa"]; _mirar()
		"duplo_inverso": _alturas = ["baixa", "alta"]; _mirar()
		"investida":
			_ir(E.PREPARO)
			sprite.play("preparo")
			Som.tocar("coronel_preparo", 0.0, 0.0, true)

func _mirar() -> void:
	_altura = _alturas.pop_front()
	# a direção fica travada aqui, bem antes do disparo
	_ir(E.MIRA)
	sprite.play("mira" + str(TIROS[_altura].anim))
	Som.tocar(TIROS[_altura].som, 0.0, 0.0, true)

func _boca() -> Vector2:
	var b: Vector2 = TIROS[_altura].boca
	return Vector2(b.x * olhar, b.y)

func _atirar() -> void:
	var ang: float = TIROS[_altura].ang
	Projetil.lancar(get_parent(), "bala", position + _boca(), Vector2(cos(ang) * olhar, sin(ang)) * 330.0, position + Vector2(0, _boca().y))
	sprite.play("tiro" + str(TIROS[_altura].anim))
	Som.tocar("tiro_coronel")
	Jogo.mundo.tremer(2.0, 0.1)
	_ir(E.TIRO)

func _draw() -> void:
	if estado == E.MIRA:
		var c: Color = TIROS[_altura].cor
		var b := _boca().round()
		var u := clampf(_t / _tempo_mira(), 0.0, 1.0)
		var r := 2 + int(u * 5.0)
		# estrela no cano: cresce até o disparo; forma e altura mudam em cada aviso
		draw_rect(Rect2(b - Vector2(r, 1), Vector2(r * 2, 2)), c)
		draw_rect(Rect2(b - Vector2(1, r), Vector2(2, r * 2)), c)
		draw_rect(Rect2(b - Vector2(1, 1), Vector2(3, 3)), Color("#FFF9ED"))
		var dir := Vector2(cos(float(TIROS[_altura].ang)) * olhar, sin(float(TIROS[_altura].ang)))
		var passo := 8 if _altura == "media" else 5 if _altura == "alta" else 11
		for i in range(10, 230, passo):
			draw_rect(Rect2((b + dir * i).round(), Vector2(passo / 2, 1)), Color(c, 0.85 if u > 0.5 else 0.5))
	elif estado == E.PREPARO:
		for i in 3:
			var x := olhar * (30 + i * 14 + int(_t * 40.0) % 14)
			for k in 4: draw_rect(Rect2(Vector2(x + olhar * k, -20 - k * 2), Vector2(2, 2)), Color("#E51F3A"))
			for k in 4: draw_rect(Rect2(Vector2(x + olhar * k, -20 + k * 2), Vector2(2, 2)), Color("#E51F3A"))
	elif _aberto:
		# abertura: estrelas claras sobre o chapéu
		for i in 3:
			var a := _t * 5.0 + i * TAU / 3.0
			draw_rect(Rect2(Vector2(cos(a) * 14.0, -72 + sin(a) * 4.0).round(), Vector2(2, 2)), Color("#FFD154"))

func _ir(e: E) -> void:
	estado = e
	_t = 0.0

func receber_golpe(_o: Vector2, _d: Vector2) -> bool:
	if estado in [E.DANO, E.DERROTA, E.RENDIDO, E.ESPERA]: return estado != E.ESPERA
	if not _aberto: return false
	_aberto = false                 # uma única marca por abertura
	marcas -= 1
	clarao()
	Efeito.impacto(get_parent(), global_position + Vector2(0, -34))
	Som.tocar("coronel_dano", 0.0, 0.0, true)
	marca_perdida.emit(marcas)
	if marcas <= 0:
		_ir(E.DERROTA)
		Projetil.limpar(get_tree())
		_alvo.set_deferred("monitorable", false)
		_corpo.set_deferred("monitoring", false)
		sprite.play("derrota")
		vencido.emit()
		return true
	var nova := 1 if marcas > 4 else 2 if marcas > 2 else 3
	if nova != etapa:
		etapa = nova
		_fila.clear()
		Projetil.limpar(get_tree())
		Som.tocar("etapa_%d" % etapa, 0.0, 0.0)
		Som.camada(etapa)
	_ir(E.DANO)
	sprite.play("dano")
	return true
