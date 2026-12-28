class_name Santa extends Figura
## Santa da Serra, A Luz da Montanha. Não se bate nela: é uma prova.
## Fachos, ondas e estrelas de sombra atrapalham; os três espelhos acesos ao mesmo tempo devolvem um pedaço do sol.

signal marca_perdida(restam: int)
signal vencido
enum E { ESPERA, PROVA, LUZ, PAZ }
const MARCAS := 6
# onde os espelhos ficam em cada volta, em tiles
const LUGARES := [[Vector2(5, 15), Vector2(20, 18), Vector2(35, 15)], [Vector2(11.5, 12), Vector2(20, 18), Vector2(28.5, 12)], [Vector2(5, 15), Vector2(28.5, 12), Vector2(36, 18)]]
const GOLPES := {1: ["fachos", "ondas", "estrelas"], 2: ["varre", "ondas", "fachos", "estrelas"], 3: ["fachos", "estrelas", "varre", "ondas"]}
@export var esquerda := 2.5
@export var direita := 37.5
var estado := E.ESPERA
var marcas := MARCAS
var etapa := 1
var espelhos: Array[Espelho] = []
var _t := 0.0
var _t2 := 0.0
var _fila: Array = []
var _varre: Array = []              # [quando, x] dos fachos que ainda vão cair em sequência
var _sol: Sprite2D
var _raios := 0.0                   # 0 a 1: quanto do caminho da luz já foi desenhado
var _pele: Node2D

func _ready() -> void:
	add_to_group("chefe")
	var f := SpriteFrames.new()
	var folha: Texture2D = load("res://personagens/chefes/santa.png")
	for q: Array in [["repouso", 0, 4, 4.0], ["ergue", 4, 2, 6.0], ["paz", 6, 2, 2.0]]:
		f.add_animation(q[0])
		f.set_animation_speed(q[0], q[3])
		for i: int in q[2]:
			var a := AtlasTexture.new()
			a.atlas = folha
			a.region = Rect2((q[1] + i) * 96, 0, 96, 120)
			f.add_frame(q[0], a)
	montar_figura(f, Vector2(48, 104), 0)
	tocar("repouso")
	var l := Luz.new()
	l.cor = Color("#CFE4FF")
	l.raio = 1.5
	l.position = Vector2(0, -56)
	add_child(l)
	_sol = Sprite2D.new()
	_sol.texture = load("res://cenarios/objetos/eclipse.png")
	_sol.hframes = 4
	_sol.top_level = true
	_sol.z_index = -3
	add_child(_sol)
	_sol.global_position = global_position + Vector2(0, -62)
	_pele = Node2D.new()
	_pele.top_level = true
	_pele.z_index = 9
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_pele.material = m
	_pele.draw.connect(_pintar_luz)
	add_child(_pele)
	for i in 3:
		var e := Espelho.new()
		e.position = LUGARES[0][i] * 16.0
		get_parent().add_child.call_deferred(e)
		e.travado = true
		e.acendeu.connect(_conferir)
		espelhos.append(e)
	if Jogo.tem("santa_luz"): _em_paz()

func _em_paz() -> void:
	estado = E.PAZ
	marcas = 0
	_sol.frame = 3
	tocar("paz")
	for e in espelhos:
		e._resta = 1.0
		e.travado = true

func _tempo() -> float: return 1.4 if Config.obter("assistida") else 1.0

func comecar() -> void:
	estado = E.PROVA
	marcas = MARCAS
	etapa = 1
	_fila = GOLPES[1].duplicate()
	_t = -0.6
	Som.musica("santa", 0.4)
	Jogo.mundo.hud.mostrar_chefe(true, marcas, MARCAS, "SANTA DA SERRA")
	Jogo.mundo.hud.avisar("Acenda os três espelhos ao mesmo tempo")
	_armar()

func _armar() -> void:
	for i in 3:
		var e := espelhos[i]
		e.apagar()
		e.duracao = [11.0, 9.5, 8.5][etapa - 1] * _tempo()
		create_tween().tween_property(e, "position", LUGARES[etapa - 1][i] * 16.0, 0.7).set_trans(Tween.TRANS_CUBIC)

func _apresentar() -> void:
	estado = E.LUZ              # segura a prova enquanto conversa
	Jogo.mundo.abrir_falas([
		["santa", "Você subiu muito, Severino. Ouça antes de sacar a arma."],
		["santa", "Uma sombra carimbada cobriu o meu sol. Se ele não voltar, as nuvens não chegam ao sertão."],
		["severino", "Dona Santa, eu não vim brigar. Vim ajudar."],
		["santa", "Então mostre. Acenda os três espelhos, juntos. A sombra vai usar a minha luz contra você."]], func() -> void:
			Jogo.marcar("santa_apresentada")
			comecar())

func _physics_process(dt: float) -> void:
	_t += dt
	_t2 += dt
	sprite.offset.y = -pes.y + roundf(sin(_t2 * 1.7) * 4.0)
	_pele.queue_redraw()
	var s := severino()
	if s == null: return
	if estado != E.PAZ: virar(1 if s.global_position.x > global_position.x else -1)
	match estado:
		E.ESPERA:
			if s.no_controle() and s._no_chao and _t > 0.7 and s.global_position.x > 5.0 * 16.0:
				if Jogo.tem("santa_apresentada"): comecar()
				else: _apresentar()
		E.PROVA:
			while not _varre.is_empty() and _varre[0][0] <= _t2:
				_facho(_varre.pop_front()[1], 0.62)
			if _t >= [2.5, 2.2, 1.9][etapa - 1] * _tempo():
				_t = 0.0
				_golpe(s)

func _golpe(s: Severino) -> void:
	if _fila.is_empty(): _fila = GOLPES[etapa].duplicate()
	var g: String = _fila.pop_front()
	sprite.play("ergue")
	get_tree().create_timer(0.8, false).timeout.connect(func() -> void: if estado == E.PROVA: tocar("repouso"))
	Som.tocar("feixe_aviso", -3.0, 0.02, true)
	var x := s.global_position.x + s.velocity.x * 0.3
	match g:
		"fachos":
			var n := etapa + 1
			for i in n: _facho(x + (i - (n - 1) / 2.0) * 78.0, 0.9)
		"varre":
			var d := 1 if x < global_position.x else -1
			for i in 9: _varre.append([_t2 + i * 0.17, (esquerda + 1.5) * 16.0 + i * 64.0 if d > 0 else (direita - 1.5) * 16.0 - i * 64.0])
		"ondas":
			for d: int in [-1, 1]:
				Onda.soltar(get_parent(), Vector2(position.x + d * 12, 288), d * (150.0 + etapa * 20.0), (direita if d > 0 else esquerda) * 16.0)
		"estrelas":
			var furo := randi() % 5
			for i in 10:
				if i % 5 == furo or i % 5 == (furo + 1) % 5 and etapa == 1: continue
				var p := Projetil.lancar(get_parent(), "estrela", Vector2((esquerda + 1.8 + i * 3.5) * 16.0, -10.0 - (i * 37) % 60), Vector2(0, 112.0 + etapa * 14.0))
				Som.tocar_em("estrela_cai", p.global_position, -14.0)

func _facho(x: float, espera: float) -> void:
	if x > esquerda * 16.0 and x < direita * 16.0: Feixe.lancar(get_parent(), Vector2(x, 288), espera)

func _conferir() -> void:
	if estado != E.PROVA: return
	for e in espelhos: if not e.aceso(): return
	_devolver_luz()

func _limpar() -> void:
	_varre.clear()
	Projetil.limpar(get_tree())
	Feixe.limpar(get_tree())

## a luz corre de espelho em espelho e sobe até o eclipse
func _devolver_luz() -> void:
	estado = E.LUZ
	_limpar()
	for e in espelhos: e.travado = true
	Jogo.mundo.sev.protegido = 3.0
	sprite.play("ergue")
	Som.tocar("sol_volta", 0.0, 0.0, true)
	var tw := create_tween()
	tw.tween_property(self, "_raios", 1.0, 0.9)
	await tw.finished
	if not is_inside_tree(): return
	marcas -= 2
	_sol.frame = 3 - marcas / 2
	Jogo.mundo.tremer(4.0, 0.3)
	Jogo.mundo.impacto(0.09)
	Efeito.estilhacos(get_parent(), _sol.global_position, Color("#FFD978"), 24, 200.0)
	clarao()
	Jogo.mundo.hud.mostrar_chefe(true, marcas, MARCAS, "SANTA DA SERRA")
	marca_perdida.emit(marcas)
	await get_tree().create_timer(0.8, false).timeout
	if not is_inside_tree(): return
	_raios = 0.0
	if marcas <= 0:
		_vencer()
		return
	etapa += 1
	_fila = GOLPES[etapa].duplicate()
	Som.tocar("etapa_%d" % etapa, 0.0, 0.0)
	var h := Coletavel.new()
	h.tipo = "coracao"
	h.position = Vector2(position.x, 230)
	get_parent().add_child(h)
	tocar("repouso")
	estado = E.PROVA
	_t = -1.2
	_armar()

func _vencer() -> void:
	vencido.emit()
	_em_paz()
	Jogo.marcar("santa_luz")
	Jogo.marcar("espelho_sol")
	Jogo.concluir_fase(17)
	Jogo.abrir_acesso(18)
	Jogo.partida["vida"] = Severino.VIDA_MAX
	Jogo.mundo.sev.curar(Severino.VIDA_MAX)
	Salvar.gravar(Jogo.partida)
	Jogo.mundo.hud.mostrar_chefe(false)
	Som.musica("resolucao", 0.5)
	var tw := create_tween()
	tw.tween_property(Jogo.mundo.tom, "color", Color("#FFF6E4"), 2.0)
	await get_tree().create_timer(1.8, false).timeout
	if not is_inside_tree() or Jogo.mundo.sev.estado == Severino.Estado.MORTO: return
	Jogo.mundo.abrir_falas([
		["santa", "Você não bateu em mim. Bateu na sombra. Poucos sabem a diferença."],
		["santa", "Leve o espelho do sol. Quem usa máscara não aguenta olhar para ele."],
		["severino", "E as comportas do horizonte?"],
		["santa", "Só abrem para quem sabe o nome delas. Procure as matrizes na mina, embaixo da serra."]], func() -> void:
			Som.tocar("item")
			Jogo.mundo.hud.avisar("Espelho do sol")
			Som.musica("fase17"))

func _pintar_luz() -> void:
	if _raios <= 0.0: return
	var pts: Array = espelhos.map(func(e: Espelho) -> Vector2: return e.centro())
	pts.append(_sol.global_position)
	var total := (pts.size() - 1) * _raios
	for i in pts.size() - 1:
		var u := clampf(total - i, 0.0, 1.0)
		if u <= 0.0: break
		var a: Vector2 = pts[i]
		var b: Vector2 = a.lerp(pts[i + 1], u)
		_pele.draw_line(a, b, Color(1.0, 0.85, 0.45, 0.45), 9.0)
		_pele.draw_line(a, b, Color(1.0, 0.95, 0.7, 0.8), 5.0)
		_pele.draw_line(a, b, Color.WHITE, 2.0)
