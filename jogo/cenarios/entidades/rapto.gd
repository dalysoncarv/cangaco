class_name Rapto extends Figura
## A cena que abre a fase 11: Maria espera na festa, Sebastião chega de caminhão e a leva.

var _rodando := false
var _seba: Sprite2D
var _t := 0.0
var _anda := false

func _ready() -> void:
	montar_figura("res://personagens/npcs/maria.tres", Vector2(26, 56), 11)
	virar(-1)
	tocar("repouso")
	if Jogo.tem("maria_raptada"): queue_free()

func _physics_process(dt: float) -> void:
	_t += dt
	if _seba: _seba.frame = 4 + int(_t * 10.0) % 6 if _anda else int(_t * 5.0) % 4
	var s := severino()
	if _rodando or s == null or not s.no_controle() or not s._no_chao: return
	if absf(s.global_position.x - global_position.x) < 46.0:
		_rodando = true
		_cena(s)

func _espera(t: float) -> void: await get_tree().create_timer(t, false).timeout

func _falar(l: Array) -> void:
	var pronto := [false]
	Jogo.mundo.abrir_falas(l, func() -> void: pronto[0] = true)
	while not pronto[0]: await get_tree().process_frame

func _mover(no: Node2D, x: float, tempo: float, tr := Tween.TRANS_LINEAR) -> void:
	var tw := create_tween()
	tw.tween_property(no, "position:x", x, tempo).set_trans(tr).set_ease(Tween.EASE_OUT)
	await tw.finished

func _cena(s: Severino) -> void:
	var m: Mundo = Jogo.mundo
	s.entrar_cena(0.0)
	s.olhar = 1
	await _falar([["maria", "Severino! Achei que você ia ficar só olhando. Dança comigo?"], ["severino", "Com você eu danço até o galo cantar."]])
	m.camera_fixa = Vector2(position.x + 96.0, 184)
	Som.tocar("buzina", 0.0, 0.0, true)
	Som.musica("", 0.2)
	Jogo.marcar("festa_parou")
	virar(1)
	await _espera(0.7)
	var c := Caminhao.new()
	c.vazio = true
	c.calada = true
	c.position = Vector2(position.x + 470.0, position.y)
	get_parent().add_child(c)
	c._s.flip_h = true
	c._luz.position.x = -84
	Som.tocar("motor", 0.0, 0.0, true)
	await _mover(c, position.x + 235.0, 1.3, Tween.TRANS_CUBIC)
	m.tremer(2.0, 0.2)
	_seba = Sprite2D.new()
	_seba.texture = load("res://personagens/chefes/chefao_sebastiao.png")
	_seba.hframes = 8
	_seba.vframes = 6
	_seba.flip_h = true
	_seba.offset = Vector2(-4, -50)
	_seba.material = Mundo.material_personagem()
	(_seba.material as ShaderMaterial).set_shader_parameter("cor_luz", m.luz_atual())
	_seba.position = Vector2(c.position.x - 70.0, position.y)
	get_parent().add_child(_seba)
	Som.musica("sebastiao", 0.4)
	await _falar([["sanfoneiro", "Valei-me! É o bando do Bigode!"]])
	_anda = true
	await _mover(_seba, position.x + 58.0, 1.4)
	_anda = false
	await _falar([
		["sebastiao", "Boa noite. Sebastião do Bigode Grosso, ao seu desprazer."],
		["maria", "O homem mais temido da vila... O que o senhor quer aqui?"],
		["sebastiao", "Quero a noiva mais bonita do sertão. E quando eu quero, eu levo."],
		["severino", "Vai ter que passar por mim primeiro!"]])
	# ele atira no chão; Severino recua e Maria é levada
	Som.tocar("tiro_coronel")
	m.tremer(4.0, 0.25)
	Efeito.estilhacos(get_parent(), s.global_position + Vector2(14, -2), Color("#FFB050"), 14, 160.0)
	s.entrar_cena(-120.0)
	await _espera(0.35)
	s.entrar_cena(0.0)
	s.olhar = 1
	_seba.flip_h = false
	_seba.offset.x = 4
	_anda = true
	tocar("reacao")
	_mover(self, c.position.x - 40.0, 1.5)
	await _mover(_seba, c.position.x - 20.0, 1.5)
	_seba.visible = false
	sprite.visible = false
	c.vazio = false
	c._s.flip_h = false
	c._luz.position.x = 84
	Som.tocar("trava")
	await _falar([
		["maria", "Me solta, seu bigodudo! SEVERINO!"],
		["sebastiao", "Capangas! Ninguém chega perto dela. NINGUÉM!"]])
	c.fugir()
	await _espera(1.0)
	await _falar([["severino", "Aguenta firme, Maria. Eu vou te buscar nem que seja no fim do mundo."]])
	Jogo.marcar("maria_raptada")
	m.sala.festa = false
	Som.musica("fase11")
	m.camera_fixa = Vector2.INF
	Jogo.salvar_sala(m.sala.id, "praca")
	s.sair_cena()
	m.hud.avisar("Atrás do caminhão!  →")
	await _espera(2.0)
	if is_inside_tree():
		c.queue_free()
		_seba.queue_free()
		queue_free()
