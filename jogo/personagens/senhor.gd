class_name Senhor extends Chefao
## O último duelo. Primeiro a máscara: chifres, sol e vento a favor dele. Depois o homem, que é o Chefe do Deserto da fase 8.
## As três comportas do fundo abrem ao longo da luta; quem cai depois da máscara recomeça sem ela.

const GRITOS := {11: "Você de novo, retirante?", 10: "O sol trabalha para mim!", 9: "NÃO! Essa comporta não!", 8: "Vento! Enterre esse homem!", 7: "Meu rosto... não olhe!", 5: "Sem nome, sem dono! É a lei!", 4: "Eu carimbei este sertão inteiro!", 2: "Que sede... que sede é essa?", 1: "A água é MINHA!"}
var homem := false                 # sem a máscara
var _padrao := ""
var _balao: Label
var _apresentando := false
var _vento: Vento
var _lados: Array = []             # alturas dos tiros que vêm das bordas
var _comportas: Array[Comporta] = []
var _maria: Figura
var _maria_t := 0.0
var _dir_dela := Vector2.ZERO        # rumo do tiro dela: desequilibra, mas a marca quem tira é Severino
var _abertas := 0

func _init() -> void: tipo = "senhor"

func _nome() -> String: return "CHEFE DO DESERTO" if homem else "SENHOR DO DESERTO"

func _ready() -> void:
	super._ready()
	var f := sprite.sprite_frames
	f.add_animation("invoca")
	f.set_animation_speed("invoca", 8.0)
	for k: int in [36, 37]:
		var a := AtlasTexture.new()
		a.atlas = load("res://personagens/chefes/chefao_senhor.png")
		a.region = Rect2(k % 8 * 128, k / 8 * 112, 128, 112)
		f.add_frame("invoca", a)
	marca_perdida.connect(_perdeu)
	_achar.call_deferred()
	if Jogo.tem("senhor_mascara") and not Jogo.tem("chefao_senhor"): _tirar_mascara()

func _achar() -> void:
	for c in get_parent().get_children():
		if c is Comporta: _comportas.append(c)
		elif c is Vento: _vento = c
	_comportas.sort_custom(func(a: Comporta, b: Comporta) -> bool: return a.position.x < b.position.x)
	if homem and _comportas.size() > 0:
		_abertas = 1
		_comportas[0].abrir_ja()

func _tirar_mascara() -> void:
	homem = true
	var nova: Texture2D = load("res://personagens/chefes/chefao_senhor2.png")
	for n in sprite.sprite_frames.get_animation_names():
		for i in sprite.sprite_frames.get_frame_count(n): (sprite.sprite_frames.get_frame_texture(n, i) as AtlasTexture).atlas = nova

func gritar(t: String) -> void:
	if is_instance_valid(_balao): _balao.queue_free()
	_balao = Ui.rotulo_mundo(t, Color("#FFD0A0"))
	add_child(_balao)
	_balao.z_index = 30
	_balao.position = Vector2(-_balao.get_minimum_size().x / 2.0, -132).round()
	Som.voz("deserto" if homem else "senhor")
	var l := _balao
	var tw := l.create_tween()
	tw.tween_interval(1.7)
	tw.tween_callback(l.queue_free)

func comecar() -> void:
	if _apresentando: return
	if homem or Jogo.tem("senhor_apresentado"):
		_lutar()
		return
	_apresentando = true
	sprite.play("fala")
	Som.tocar("chifre", 0.0, 0.0, true)
	Jogo.mundo.abrir_falas([
		["senhor", "Então é você que anda devolvendo nome às coisas."],
		["severino", "E é o senhor que anda raspando."],
		["senhor", "Água sem nome não tem dono. O que não tem dono é meu. Está carimbado."],
		["severino", "Zefa Canoeira. Rosa Poceira. Lia da Lata. Essa água tem nome, sim senhor."],
		["senhor", "Então leve os três para debaixo da areia!"]], func() -> void:
			Jogo.marcar("senhor_apresentado")
			_apresentando = false
			_lutar())

func _lutar() -> void:
	super.comecar()
	Som.musica("senhor", 0.2)
	Som.tocar("chifre", -2.0)
	_fila = ["cruzado", "sol"] if homem else ["tiro", "sol"]
	if homem: _chamar_maria.call_deferred()

## restam: 6 a 0. Os gritos contam as doze marcas das duas metades.
func _perdeu(n: int) -> void:
	var total := n if homem else n + 6
	if GRITOS.has(total): gritar(GRITOS[total])
	if n == 3:
		_abrir_comporta()
		_coracao()

func _coracao() -> void:
	var h := Coletavel.new()
	h.tipo = "coracao"
	h.position = Vector2((esquerda + direita) * 8.0, position.y - 74.0)
	get_parent().add_child.call_deferred(h)

const NOMES_DAS_AGUAS := ["Zefa Canoeira", "Rosa Poceira", "Lia da Lata"]
func _abrir_comporta() -> void:
	if _abertas >= _comportas.size(): return
	_comportas[_abertas].abrir()
	Jogo.mundo.hud.avisar("Comporta %s aberta!" % NOMES_DAS_AGUAS[_abertas])
	_abertas += 1

func _decidir() -> void:
	if _fila.is_empty():
		_fila = (({1: ["leque", "sol", "investida", "tiro"], 2: ["cruzado", "vento", "sol", "investida", "duplo"], 3: ["sol", "cruzado", "investida", "vento", "leque", "duplo_inverso"]} if not homem
			else {1: ["cruzado", "dinamite", "investida", "sol"], 2: ["vento", "dinamite", "cruzado", "investida", "leque"], 3: ["sol", "cruzado", "dinamite", "investida", "vento", "duplo"]}) as Dictionary)[etapa].duplicate()
	_padrao = _fila.pop_front()
	match _padrao:
		"leque", "cruzado":
			_alturas = ["media"]
			_lados = [-12.0, -38.0] if _padrao == "cruzado" and etapa > 1 else [-12.0] if _padrao == "cruzado" else []
			_mirar()
		"dinamite":
			_alturas = ["media"]
			_mirar()
			sprite.play("invoca")
			Som.tocar("pavio", 0.0, 0.0, true)
		"sol", "vento":
			_alturas = ["media"]
			_mirar()
			sprite.play("invoca")
			Som.tocar("chifre", -4.0, 0.02, true)
			_marcar_sol()
		_:
			_fila.push_front(_padrao)
			_padrao = ""
			super._decidir()

func _marcar_sol() -> void:
	var s := severino()
	if _padrao == "sol":
		var n := 2 + etapa
		var x0 := s.global_position.x + s.velocity.x * 0.35
		for i in n: _facho(x0 + (i - (n - 1) / 2.0) * 72.0, 0.8 + i * 0.09)
	elif _vento:
		_vento.sentido = 1 if s.global_position.x > global_position.x else -1
		_vento._ir(Vento.Fase.AVISO)
		Som.tocar("areia_vento", 0.0, 0.0, true)

func _facho(x: float, espera: float) -> void:
	if x > esquerda * 16.0 + 6.0 and x < direita * 16.0 - 6.0: Feixe.lancar(get_parent(), Vector2(x, position.y), espera, Color("#FFB060"))

func _atirar() -> void:
	var ang: float = TIROS[_altura].ang
	var v := Vector2(cos(ang) * olhar, sin(ang)) * 335.0
	var de := position + Vector2(0, _boca().y)
	match _padrao:
		"sol":
			_ir(E.TIRO)
			if etapa == 3:
				for d: int in [-1, 1]: Onda.soltar(get_parent(), position + Vector2(d * 24, 0), d * 190.0, (direita if d > 0 else esquerda) * 16.0, Color("#FFB060"))
			return
		"vento":
			for k in 1 + etapa: _da_borda(-12.0 - (k % 2) * 26.0, k * 0.32)
			_ir(E.TIRO)
			return
		"dinamite":
			var s := severino()
			var n := 1 + etapa
			for i in n:
				var x := clampf(s.global_position.x + (i - (n - 1) / 2.0) * 82.0 + s.velocity.x * 0.25, esquerda * 16.0, direita * 16.0)
				Dinamite.arremessar(get_parent(), position + Vector2(-olhar * 20, -58), Vector2(x, position.y - 4.0))
			Som.tocar("laco_ar")
			sprite.play("tiro_alta")
			_ir(E.TIRO)
			return
	var giros: Array = [0.0]
	if _padrao == "leque": giros = [-0.5, -0.25, 0.0] if etapa < 3 else [-0.72, -0.48, -0.24, 0.0]
	for g: float in giros: Projetil.lancar(get_parent(), "bala", position + _boca(), v.rotated(g * olhar), de)
	for y: float in _lados: _da_borda(y, 0.25 + _lados.find(y) * 0.4)
	_lados = []
	sprite.play("tiro" + str(TIROS[_altura].anim))
	Som.tocar("espingarda" if giros.size() > 1 else "tiro_coronel")
	Jogo.mundo.tremer(2.0, 0.1)
	_ir(E.TIRO)

## tiro que entra pela borda, do lado oposto ao dele; um brilho na borda avisa antes
func _da_borda(y: float, atraso: float) -> void:
	var lado := -olhar
	var x := (direita - 0.4 if olhar > 0 else esquerda + 0.4) * 16.0
	var p := Vector2(x, position.y + y)
	var b := Luz.halo(Color("#FF5038"), 2.4, 0.5)
	b.position = p
	get_parent().add_child(b)
	await get_tree().create_timer((0.55 + atraso) * _janela(), false).timeout
	if is_instance_valid(b): b.queue_free()
	if not is_inside_tree() or estado in [E.DERROTA, E.RENDIDO, E.ESPERA]: return
	Projetil.lancar(get_parent(), "bala", p, Vector2(lado * 300.0, 0))
	Som.tocar_em("tiro_coronel", to_global(p - position), -6.0)

func receber_golpe(o: Vector2, d: Vector2) -> bool:
	if _dir_dela != Vector2.ZERO and d.is_equal_approx(_dir_dela):
		_dir_dela = Vector2.ZERO
		return true
	return super.receber_golpe(o, d)

func atordoar() -> void:
	if estado in [E.DERROTA, E.RENDIDO, E.ESPERA, E.DANO] or _aberto: return
	Projetil.limpar(get_tree())
	_alturas.clear()
	_ir(E.TONTO)
	_aberto = true
	tocar("tonto")
	Som.tocar("coronel_bate", 0.0, 0.0, true)

func _physics_process(dt: float) -> void:
	super._physics_process(dt)
	if _maria == null or estado in [E.DERROTA, E.RENDIDO, E.ESPERA]: return
	# Maria cobre Severino do alto: de tempos em tempos um tiro dela desequilibra o Chefe
	_maria_t += dt
	_maria.virar(1 if global_position.x > _maria.global_position.x else -1)
	if _maria_t > 11.0 and estado in [E.ANDA, E.RECARGA] and not _aberto:
		_maria_t = 0.0
		var de := _maria.position + Vector2(_maria.olhar * 12, -28)
		var bala := BalaLuger.new()
		bala.dir = (global_position + Vector2(0, -44) - get_parent().to_global(de)).normalized()
		bala.position = de
		_dir_dela = bala.dir
		get_parent().add_child(bala)
		Som.tocar("luger_1", -3.0)
		atordoar()

func _chamar_maria() -> void:
	if _maria: return
	_maria = Figura.new()
	_maria.montar_figura("res://personagens/npcs/maria.tres", Vector2(26, 56), 11)
	_maria.position = Vector2(4.6, 13) * 16.0
	get_parent().add_child(_maria)
	_maria.tocar("repouso")
	Efeito.poeira(get_parent(), _maria.position)
	var l := Ui.rotulo_mundo("Ninguém luta sozinho, meu bem!", Color("#FFE0F0"))
	_maria.add_child(l)
	l.z_index = 30
	l.position = Vector2(-26, -78)
	Som.voz("maria")
	var tw := l.create_tween()
	tw.tween_interval(2.4)
	tw.tween_callback(l.queue_free)

func _draw() -> void:
	if estado == E.MIRA and _padrao in ["sol", "vento", "dinamite"]:
		var s := severino()
		if _padrao == "dinamite" and s:
			var n := 1 + etapa
			for i in n:
				var x := clampf(s.global_position.x + (i - (n - 1) / 2.0) * 82.0, esquerda * 16.0, direita * 16.0) - global_position.x
				var w := 8.0 + 14.0 * clampf(_t / _tempo_mira(), 0.0, 1.0)
				draw_rect(Rect2(roundf(x - w), -2, w * 2.0, 2), Color("#FF6040") if int(_t * 14.0) % 2 == 0 else Color("#FFD154"))
		return
	super._draw()

# ------------------------------------------------------------------ viradas
func _venceu() -> void:
	Jogo.mundo.hud.mostrar_chefe(false)
	Feixe.limpar(get_tree())
	Som.musica("", 0.3)
	Som.tocar("coronel_cai", 0.0, 0.0, true)
	Jogo.mundo.tremer(6.0, 0.6)
	Jogo.mundo.sev.protegido = 8.0
	if homem: _fim()
	else: _mascara_cai()

func _espera(t: float) -> void: await get_tree().create_timer(t, false).timeout

func _falar(l: Array) -> void:
	var pronto := [false]
	Jogo.mundo.abrir_falas(l, func() -> void: pronto[0] = true)
	while not pronto[0]: await get_tree().process_frame

func _mascara_cai() -> void:
	Jogo.marcar("senhor_mascara")
	Jogo.partida["vida"] = Severino.VIDA_MAX
	Salvar.gravar(Jogo.partida)
	var m: Mundo = Jogo.mundo
	await _espera(1.3)
	if not is_inside_tree() or m.sev.estado == Severino.Estado.MORTO: return
	m.sev.entrar_cena(0.0)
	m.sev.olhar = 1 if global_position.x > m.sev.global_position.x else -1
	tocar("tonto")
	estado = E.ESPERA
	_t = -99.0
	# o espelho da Santa devolve o sol na cara dele
	var raio := Line2D.new()
	raio.width = 7.0
	raio.default_color = Color("#FFF0B0")
	raio.z_index = 9
	raio.points = [m.sev.position + Vector2(m.sev.olhar * 10, -22), position + Vector2(0, -78)]
	get_parent().add_child(raio)
	Som.tocar("sol_volta", 0.0, 0.0, true)
	await _espera(0.7)
	raio.queue_free()
	Som.tocar("mascara_racha", 0.0, 0.0, true)
	m.tremer(5.0, 0.4)
	for c: String in ["#F4ECD0", "#D0C0A0", "#FCD868"]: Efeito.estilhacos(get_parent(), position + Vector2(0, -78), Color(c), 12, 190.0)
	_tirar_mascara()
	clarao()
	await _espera(0.9)
	await _falar([
		["severino", "Eu conheço você. É o Chefe do Deserto!"],
		["deserto", "Chefe, Senhor, Patrão... Nome é coisa que eu troco. Você é que não aprende."],
		["maria", "Severino! O povo está comigo. Segura mais um pouco!"]])
	if not is_inside_tree(): return
	m.sev.curar(4)
	m.sev.sair_cena()
	_alvo.set_deferred("monitorable", true)
	_corpo.set_deferred("monitoring", true)
	_lutar()

func _fim() -> void:
	Jogo.marcar("chefao_senhor")
	Jogo.concluir_fase(20)
	Salvar.gravar(Jogo.partida)
	var m: Mundo = Jogo.mundo
	await _espera(1.6)
	if not is_inside_tree(): return
	m.sev.entrar_cena(0.0)
	m.sev.olhar = 1 if global_position.x > m.sev.global_position.x else -1
	estado = E.RENDIDO
	tocar("tonto")
	await _espera(0.5)
	await _falar([
		["deserto", "Raspei os nomes um por um... Achei que assim a sede era só dos outros."],
		["severino", "E o seu nome, qual é?"],
		["deserto", "Foi o primeiro que eu raspei. Nem eu me lembro mais."],
		["maria", "Então beba, homem. Quem sabe a água lembra."]])
	while _abertas < _comportas.size():
		_abrir_comporta()
		await _espera(0.7)
	Som.tocar("enchente", 0.0, 0.0, true)
	m.tremer(3.0, 2.6)
	var agua := Enchente.new()
	get_parent().add_child(agua)
	await _espera(1.5)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "position:x", position.x + 520.0, 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "rotation", 0.5, 2.0)
	gritar("Ela... está... doce!")
	await _espera(2.4)
	Som.musica("", 0.6)
	m.trocar_sala("20C", "inicio")

## a água que toma a arena: sobe devagar, com espuma e reflexo
class Enchente extends Node2D:
	var _t := 0.0
	func _ready() -> void: z_index = 14
	func _process(dt: float) -> void:
		_t += dt
		queue_redraw()
	func _draw() -> void:
		var y0 := 300.0 - 74.0 * smoothstep(0.0, 3.0, _t)
		for i in 160:
			var x := i * 4.0
			var y := roundf(y0 + sin(x * 0.035 + _t * 5.0) * 4.0 + sin(x * 0.11 - _t * 7.0) * 2.0)
			draw_rect(Rect2(x, y, 4, 380.0 - y), Color(0.20, 0.58, 0.84, 0.62))
			draw_rect(Rect2(x, y, 4, 3), Color(0.92, 0.99, 1.0, 0.95))
			if (i * 7 + int(_t * 9.0)) % 11 < 3: draw_rect(Rect2(x, y + 9 + i % 5 * 9, 7, 1), Color(0.75, 0.95, 1.0, 0.7))
