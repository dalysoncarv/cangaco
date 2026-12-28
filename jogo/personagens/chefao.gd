class_name Chefao extends Coronel
## Chefes das fases 8, 9 e 16. Usam as aberturas do Coronel, mas com corpo, golpes e barra próprios.

@export var tipo := "deserto"
const NOMES := {"deserto": "CHEFE DO DESERTO", "mandacaru": "MANDACARU-REI", "sebastiao": "SEBASTIÃO DO BIGODE GROSSO", "senhor": "SENHOR DO DESERTO"}
const PES := Vector2(60, 106)
# nome: [primeiro quadro, quantos, quadros por segundo, repete]
const QUADROS := {"repouso": [0, 4, 5, true], "fala": [0, 4, 7, true], "andar": [4, 6, 10, true], "mira": [10, 1, 5, false], "mira_alta": [11, 1, 5, false], "mira_baixa": [12, 1, 5, false], "tiro": [13, 1, 5, false], "tiro_alta": [14, 1, 5, false], "tiro_baixa": [15, 1, 5, false], "recarga": [16, 4, 7, true], "preparo": [20, 2, 9, true], "investida": [22, 4, 14, true], "tonto": [26, 3, 6, true], "dano": [29, 1, 5, false], "derrota": [30, 5, 7, false], "rendido": [35, 1, 5, false]}
var _raizes := false

func _ready() -> void:
	add_to_group("chefe")
	var f := SpriteFrames.new()
	var folha: Texture2D = load("res://personagens/chefes/chefao_%s.png" % tipo)
	for nome: String in QUADROS:
		var q: Array = QUADROS[nome]
		f.add_animation(nome)
		f.set_animation_speed(nome, q[2])
		f.set_animation_loop(nome, q[3])
		for i: int in q[1]:
			var a := AtlasTexture.new()
			a.atlas = folha
			var k: int = q[0] + i
			a.region = Rect2(k % 8 * 128, k / 8 * 112, 128, 112)
			f.add_frame(nome, a)
	montar_figura(f, PES, 24)
	sprite.play("repouso")
	_alvo = area(4, 0, Vector2(42, 74), Vector2(0, -38))
	_corpo = area(8, 2, Vector2(30, 52), Vector2(0, -27))
	virar(-1)
	marca_perdida.connect(func(n: int) -> void:
		Jogo.mundo.hud.mostrar_chefe(true, n, MARCAS, _nome())
		Jogo.mundo.impacto(0.09)
		Jogo.mundo.tremer(4.0, 0.2))
	vencido.connect(_venceu)
	if Jogo.tem("chefao_" + tipo): render_se()

func _nome() -> String: return NOMES[tipo]

func comecar() -> void:
	super.comecar()
	Som.tocar("chefe_ruge")
	Som.musica("chefe_final", 0.3)
	Jogo.mundo.hud.mostrar_chefe(true, marcas, MARCAS, _nome())

func _venceu() -> void:
	Jogo.marcar("chefao_" + tipo)
	Jogo.mundo.hud.mostrar_chefe(false)
	Som.musica("", 0.4)
	Som.tocar("chefe_ruge", -2.0)
	Som.tocar("coronel_cai", 0.0, 0.0, true)
	Jogo.mundo.tremer(6.0, 0.6)
	Jogo.mundo.sev.protegido = 2.0
	var f := int(Jogo.sala_atual.substr(0, 2))
	Jogo.concluir_fase(f)
	Jogo.abrir_acesso(f + 1)
	Salvar.gravar(Jogo.partida)
	await get_tree().create_timer(1.6, false).timeout
	if not is_inside_tree(): return
	render_se()
	Som.musica(Jogo.mundo.sala.musica)
	Jogo.mundo.hud.avisar("Caminho aberto  →")

func _physics_process(dt: float) -> void:
	var s := severino()
	if s == null: return
	if estado == E.ESPERA and s.no_controle() and absf(s.global_position.x - global_position.x) < 300.0 and _t > 0.7: comecar()
	if estado == E.INVESTIDA and tipo == "mandacaru":
		_erguer_raizes(s, dt)
		return
	var x := position.x
	super._physics_process(dt)
	# o chefe também respeita parede: volta ao último lugar livre
	if x != position.x and _dentro_de_parede():
		position.x = x
		if estado == E.INVESTIDA:
			_ir(E.TONTO)
			_aberto = true
			tocar("tonto")
			Som.tocar("coronel_bate", 0.0, 0.0, true)
		elif estado == E.ANDA: _anda_ate = x
	if estado in [E.ANDA, E.MIRA, E.RECARGA]:
		for c in _corpo.get_overlapping_bodies():
			if c is Severino: c.sofrer(global_position)

func _dentro_de_parede() -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(34, 60)
	q.shape = r
	q.transform = Transform2D(0.0, global_position + Vector2(0, -36))
	q.collision_mask = 1
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()

## O cacto não corre: crava os braços e raízes brotam em fila até o jogador. Depois fica aberto.
func _erguer_raizes(s: Severino, dt: float) -> void:
	_t += dt
	if not _raizes:
		_raizes = true
		var lado := signf(s.global_position.x - global_position.x)
		var n := 5 + etapa
		for i in n:
			var x := position.x + lado * (46.0 + i * 38.0)
			if x > esquerda * 16.0 + 4.0 and x < direita * 16.0 - 4.0: Raiz.brotar(get_parent(), Vector2(x, position.y), 0.35 + i * 0.13)
		if etapa == 3: Raiz.brotar(get_parent(), Vector2(clampf(s.global_position.x, esquerda * 16.0, direita * 16.0), position.y), 1.3)
		Jogo.mundo.tremer(3.0, 0.8)
	if _t > 1.35:
		_raizes = false
		_ir(E.TONTO)
		_aberto = true
		tocar("tonto")
	queue_redraw()

func _atirar() -> void:
	var ang: float = TIROS[_altura].ang
	var v := Vector2(cos(ang) * olhar, sin(ang))
	var de := position + Vector2(0, _boca().y)
	if tipo == "deserto":
		Projetil.lancar(get_parent(), "bala", position + _boca(), v * 340.0, de)
		if etapa >= 2: Projetil.lancar(get_parent(), "bala", position + _boca(), v.rotated(-0.42 * olhar) * 320.0, de)
		if etapa == 3: Projetil.lancar(get_parent(), "bala", position + Vector2(-_boca().x, -26), Vector2(-olhar, 0) * 320.0, position + Vector2(0, -26))
	else:
		Projetil.lancar(get_parent(), "ferrao", position + _boca(), v * 320.0, de)
		for k in etapa + 1:
			Projetil.lancar(get_parent(), "espinho", position + Vector2(olhar * 20, -66), Vector2(olhar * (70.0 + k * 62.0), -250.0 + k * 34.0), position + Vector2(0, -66))
	sprite.play("tiro" + str(TIROS[_altura].anim))
	Som.tocar("tiro_coronel" if tipo == "deserto" else "espinhos")
	Jogo.mundo.tremer(2.0, 0.1)
	_ir(E.TIRO)
