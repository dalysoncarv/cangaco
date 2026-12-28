class_name Sebastiao extends Chefao
## Sebastião do Bigode Grosso. Tiros, leque, dinamite que pode ser devolvida, investida e capangas chamados no assobio.

const GRITOS := {5: "Isso arranhou o bigode!", 4: "Capangas! Aqui!", 3: "Fio por fio você me paga!", 2: "Agora eu fiquei nervoso!", 1: "O bigode não! O BIGODE NÃO!"}
var _padrao := ""
var _chamados: Array = []
var _apresentando := false
var caminhao: Caminhao
var _balao: Label

func _init() -> void: tipo = "sebastiao"

func _ready() -> void:
	super._ready()
	var f := sprite.sprite_frames
	for q: Array in [["joga", 36, 2, 9, true], ["raspado", 38, 2, 2, true], ["foge", 40, 4, 12, true]]:
		f.add_animation(q[0])
		f.set_animation_speed(q[0], q[3])
		f.set_animation_loop(q[0], q[4])
		for i: int in q[2]:
			var a := AtlasTexture.new()
			a.atlas = load("res://personagens/chefes/chefao_sebastiao.png")
			var k: int = q[1] + i
			a.region = Rect2(k % 8 * 128, k / 8 * 112, 128, 112)
			f.add_frame(q[0], a)
	marca_perdida.connect(_perdeu)
	if Jogo.tem("chefao_sebastiao"): visible = false
	_achar_caminhao.call_deferred()

func _achar_caminhao() -> void:
	for c in get_parent().get_children(): if c is Caminhao: caminhao = c
	if caminhao and Jogo.tem("chefao_sebastiao"): caminhao.visible = false

func comecar() -> void:
	if _apresentando: return
	if Jogo.tem("sebastiao_apresentado"):
		_lutar()
		return
	_apresentando = true
	sprite.play("fala")
	Jogo.mundo.abrir_falas([
		["maria", "Severino! Você veio!"],
		["sebastiao", "Atravessou o meu bando inteiro por causa de uma moça?"],
		["severino", "Por ela eu atravesso até o seu bigode."],
		["sebastiao", "Ninguém fala do meu bigode. NINGUÉM!"]], func() -> void:
			Jogo.marcar("sebastiao_apresentado")
			_apresentando = false
			_lutar())

func _lutar() -> void:
	super.comecar()
	Som.musica("sebastiao", 0.2)
	_fila = ["tiro", "dinamite"]

func gritar(t: String) -> void:
	if is_instance_valid(_balao): _balao.queue_free()
	_balao = Ui.rotulo_mundo(t, Color("#FFD0A0"))
	add_child(_balao)
	_balao.z_index = 30
	_balao.position = Vector2(-_balao.get_minimum_size().x / 2.0, -128).round()
	Som.voz("sebastiao")
	var l := _balao
	var tw := l.create_tween()
	tw.tween_interval(1.5)
	tw.tween_callback(l.queue_free)

func _perdeu(n: int) -> void:
	if GRITOS.has(n): gritar(GRITOS[n])
	if n in [4, 2]:
		# mudança de etapa: um coração para o jogador, reforço para ele
		var h := Coletavel.new()
		h.tipo = "coracao"
		h.position = Vector2((esquerda + direita) * 8.0, position.y - 74.0)
		get_parent().add_child.call_deferred(h)
		_chamar.call_deferred(["pistoleiro", "pistoleiro"] if n == 4 else ["espingarda", "dinamite"])

func _chamar(quem: Array) -> void:
	_chamados = _chamados.filter(func(v: Variant) -> bool: return is_instance_valid(v) and v.estado != Vilao.E.MORTO)
	if _chamados.size() >= 2: return
	Som.tocar("assobio", 0.0, 0.03, true)
	var i := 0
	for e: String in quem:
		var v := Vilao.new()
		v.especie = e
		v.persegue = true
		v.vida = 1
		v.position = Vector2((esquerda + 3.0 + i * (direita - esquerda - 6.0)) * 16.0, position.y - 60.0)
		i += 1
		get_parent().add_child(v)
		v.vida = 1
		Efeito.poeira(get_parent(), v.position + Vector2(0, 50))
		_chamados.append(v)

func _decidir() -> void:
	if _fila.is_empty():
		_fila = {1: ["leque", "investida", "dinamite", "tiro"], 2: ["dinamite", "duplo", "investida", "leque"], 3: ["dinamite", "duplo_inverso", "investida", "chama", "leque", "duplo"]}[etapa].duplicate()
	_padrao = _fila.pop_front()
	match _padrao:
		"leque", "dinamite":
			_alturas = ["media"]
			_mirar()
			if _padrao == "dinamite":
				sprite.play("joga")
				Som.tocar("pavio", 0.0, 0.0, true)
		"chama":
			_chamar(["pistoleiro", "escudo"])
			gritar("Capangas!")
			_andar()
		_:
			_fila.push_front(_padrao)
			super._decidir()

func _atirar() -> void:
	if _padrao == "dinamite":
		var s := severino()
		var n := etapa
		for i in n:
			var x := s.global_position.x + (i - (n - 1) / 2.0) * 74.0 + s.velocity.x * 0.25
			x = clampf(x, esquerda * 16.0, direita * 16.0)
			Dinamite.arremessar(get_parent(), position + Vector2(-olhar * 20, -58), Vector2(x, position.y - 4.0))
		Som.tocar("laco_ar")
		sprite.play("tiro_alta")
		_ir(E.TIRO)
		return
	var ang: float = TIROS[_altura].ang
	var v := Vector2(cos(ang) * olhar, sin(ang)) * 340.0
	var de := position + Vector2(0, _boca().y)
	var giros: Array = [0.0]
	if _padrao == "leque": giros = [-0.5, -0.25, 0.0] if etapa < 3 else [-0.72, -0.48, -0.24, 0.0]
	for g: float in giros: Projetil.lancar(get_parent(), "bala", position + _boca(), v.rotated(g * olhar), de)
	sprite.play("tiro" + str(TIROS[_altura].anim))
	Som.tocar("espingarda" if giros.size() > 1 else "tiro_coronel")
	Jogo.mundo.tremer(2.0, 0.1)
	_ir(E.TIRO)

## a própria dinamite na cara: fica aberto na hora
func atordoar() -> void:
	if estado in [E.DERROTA, E.RENDIDO, E.ESPERA, E.DANO] or _aberto: return
	Projetil.limpar(get_tree())
	_alturas.clear()
	_ir(E.TONTO)
	_aberto = true
	tocar("tonto")
	gritar("Quem devolveu isso?!")
	Som.tocar("coronel_bate", 0.0, 0.0, true)

func _draw() -> void:
	if estado == E.MIRA and _padrao == "dinamite":
		var s := severino()
		if s == null: return
		var n := etapa
		for i in n:
			var x := clampf(s.global_position.x + (i - (n - 1) / 2.0) * 74.0, esquerda * 16.0, direita * 16.0) - global_position.x
			var w := 8.0 + 14.0 * clampf(_t / _tempo_mira(), 0.0, 1.0)
			draw_rect(Rect2(roundf(x - w), -2, w * 2.0, 2), Color("#FF6040") if int(_t * 14.0) % 2 == 0 else Color("#FFD154"))
		return
	super._draw()

func _venceu() -> void:
	Jogo.marcar("chefao_sebastiao")
	Jogo.mundo.hud.mostrar_chefe(false)
	Som.musica("", 0.4)
	Som.tocar("coronel_cai", 0.0, 0.0, true)
	Jogo.mundo.tremer(6.0, 0.6)
	Jogo.mundo.sev.protegido = 6.0
	for v in _chamados: if is_instance_valid(v): v.explodir(Vector2(1, 0))
	Jogo.concluir_fase(16)
	Jogo.marcar("maria_salva")
	Salvar.gravar(Jogo.partida)
	_fim()

func _espera(t: float) -> void: await get_tree().create_timer(t, false).timeout

func _falar(l: Array) -> void:
	var pronto := [false]
	Jogo.mundo.abrir_falas(l, func() -> void: pronto[0] = true)
	while not pronto[0]: await get_tree().process_frame

func _fim() -> void:
	var m: Mundo = Jogo.mundo
	await _espera(1.7)
	if not is_inside_tree() or m.sev.estado == Severino.Estado.MORTO: return
	m.sev.entrar_cena(0.0)
	for i in 3:
		Som.tocar("tesoura")
		Efeito.estilhacos(get_parent(), position + Vector2(0, -40), Color("#1C1828"), 8, 90.0)
		await _espera(0.22)
	estado = E.RENDIDO
	virar(1 if m.sev.global_position.x > global_position.x else -1)
	sprite.play("raspado")
	await _espera(0.5)
	await _falar([["sebastiao_raspado", "Meu bigode... Meu lindo bigode..."], ["severino", "Sem bigode você é só o Sebastião. Vá embora daqui."]])
	# sai correndo, sem olhar para trás
	virar(1)
	sprite.play("foge")
	var tw := create_tween()
	tw.tween_property(self, "position:x", 41.0 * 16.0, maxf(0.6, (656.0 - position.x) / 210.0))
	await tw.finished
	visible = false
	m.sev.olhar = 1
	if caminhao: caminhao.soltar_maria()
	await _espera(0.5)
	var maria := Figura.new()
	maria.montar_figura("res://personagens/npcs/maria.tres", Vector2(26, 56), 11)
	maria.position = Vector2(caminhao.position.x - 40.0 if caminhao else 500.0, position.y)
	get_parent().add_child(maria)
	var lado := 1.0 if maria.position.x > m.sev.global_position.x else -1.0
	maria.virar(int(-lado))
	m.sev.olhar = int(lado)
	maria.tocar("caminhada")
	tw = create_tween()
	tw.tween_property(maria, "position:x", m.sev.global_position.x + lado * 22.0, clampf(absf(maria.position.x - m.sev.global_position.x) / 110.0, 0.3, 3.0))
	await tw.finished
	maria.tocar("repouso")
	Som.musica("resolucao", 0.2)
	await _falar([["maria", "Eu sabia que você vinha."], ["severino", "Vim do forró até aqui sem parar para respirar."], ["maria", "Então vamos voltar. A gente ainda tem uma dança para terminar."]])
	m.sev.sair_cena()
	m.trocar_sala("10A", "festa")
