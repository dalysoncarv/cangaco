class_name Mandacaru extends Figura
## Encolhe por 0,6 s, solta três espinhos em leque e abre a flor. Só a flor aberta sente o lenço.

enum E { REPOUSO, ENCOLHE, FLOR, DERROTA }
@export var alcance := 170.0
@export var pausa := 0.9
var estado := E.REPOUSO
var _t := 0.0
var _contato: Area2D

func _ready() -> void:
	add_to_group("inimigo")
	montar_figura("res://personagens/inimigos/mandacaru.tres", Vector2(24, 46), 14)
	area(4, 0, Vector2(26, 38), Vector2(0, -19))
	_contato = area(8, 2, Vector2(14, 30), Vector2(0, -15))
	_t = pausa * 0.4

func _physics_process(dt: float) -> void:
	_t += dt
	var s := severino()
	if s == null or estado == E.DERROTA: return
	match estado:
		E.REPOUSO:
			tocar("repouso")
			var d := s.global_position - global_position
			if absf(d.x) > 6.0: virar(int(signf(d.x)))
			if _t > pausa and d.length() < alcance and na_tela() and s.no_controle():
				_ir(E.ENCOLHE)
				tocar("encolhe")
				Som.tocar_em("mandacaru_encolhe", global_position, 0.0, true)
		E.ENCOLHE:
			if _t >= 0.6 * (1.35 if Config.obter("assistida") else 1.0):
				for a: float in [-0.12, -0.55, -1.0]:
					var v := Vector2(cos(a) * olhar, sin(a)) * 185.0
					Projetil.lancar(get_parent(), "espinho", global_position + Vector2(olhar * 12, -22), v)
				Som.tocar_em("espinhos", global_position)
				_ir(E.FLOR)
				sprite.play("disparo")
				sprite.animation_finished.connect(func() -> void:
					if estado == E.FLOR: tocar("flor"), CONNECT_ONE_SHOT)
		E.FLOR:
			if _t > 1.9: _ir(E.REPOUSO)
	for c in _contato.get_overlapping_bodies():
		if c is Severino: c.sofrer(global_position)

func _ir(e: E) -> void:
	estado = e
	_t = 0.0

func receber_golpe(_o: Vector2, _d: Vector2) -> bool:
	if estado != E.FLOR: return false
	_ir(E.DERROTA)
	_contato.monitoring = false
	(get_child(2) as Area2D).set_deferred("monitorable", false)
	sprite.play("derrota")
	clarao()
	Som.tocar_em("mandacaru_cai", global_position)
	Efeito.estilhacos(get_parent(), global_position + Vector2(0, -34), Color("#C771F5"), 8)
	return true
