extends RefCounted
## Fases 4 a 16: cenário apoiado, inimigos fora da pedra, travessia automática, estamina, bala e vila do forró.
## A travessia corre sem dano de inimigo (só de perigos): prova que dá para passar, não que a dificuldade é justa.
const NOVAS := ["04A", "04B", "05A", "05B", "06A", "06B", "07A", "07B", "08A", "08B", "09A", "09B", "10A", "11A", "11B", "12A", "12B", "13A", "13B", "14A", "14B", "15A", "15B", "16A", "16B", "17A", "17B", "18A", "18B", "19A", "19B", "20A", "20B", "20C"]
const RAPTO := ["luger", "maria_raptada", "a11", "a12", "a13", "a14", "a15"]
const HORIZONTE := ["maria_salva", "ato4", "santa_luz", "matrizes_originais", "a19", "sinal_aceso", "arco1", "arco2", "arco3", "chefao_senhor", "verde_visto"]
const DE_PAREDE := ["lustre", "retrato_bigode", "pingente", "bandeirinhas", "balao", "escada", "corda", "arco", "varal", "cobertura", "janela_azul", "janela_rubra", "janela_verde", "janela_azul_f", "janela_rubra_f", "janela_verde_f"]
var t: SceneTree

func rodar(t_: SceneTree) -> void:
	t = t_
	match str(t.grupo):          # partes independentes, para rodar ao mesmo tempo
		"novas_cenario": await _cenario()
		"novas_inimigos_a": await _inimigos(NOVAS.slice(0, 6))
		"novas_inimigos_b": await _inimigos(NOVAS.slice(6, 13))
		"novas_ida_a": await _travessias(NOVAS.slice(0, 4))
		"novas_ida_b": await _travessias(NOVAS.slice(4, 8))
		"novas_ida_c": await _travessias(NOVAS.slice(8, 12))
		"novas_inimigos_c": await _inimigos(NOVAS.slice(13, 18))
		"novas_inimigos_d": await _inimigos(NOVAS.slice(18, 24))
		"novas_inimigos_e": await _inimigos(["17A", "18A"], 6)
		"novas_inimigos_f": await _inimigos(["18B", "20A"], 6)
		"novas_inimigos_g": await _inimigos(["19A"], 8)
		"novas_ida_g": await _travessias(["17A", "17B"])
		"novas_ida_h": await _travessias(["18A", "19B"])
		"novas_ida_i": await _travessias(["20A", "20B", "20C"])
		"novas_ida_d": await _travessias(NOVAS.slice(13, 17))
		"novas_ida_e": await _travessias(NOVAS.slice(17, 21))
		"novas_ida_f": await _travessias(NOVAS.slice(21, 24))
		"novas_arenas_a": await _arenas(["11B", "12B", "13B"])
		"novas_arenas_b": await _arenas(["14B", "15B"])
		"novas_arenas_c": await _arenas(["19B"])
		"novas_rapto": await _rapto()
		"novas_final": await _final()
		"novas_chefes": await _chefes()
		"novas_resto":
			await _estamina()
			await _balas()
			await _forro()

func _raio(de: Vector2, ate: Vector2, mascara := 17) -> Dictionary:
	return t.jogo.mundo.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(de, ate, mascara))

func _cheio(p: Vector2, mascara := 1) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = mascara
	return not t.jogo.mundo.get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()

func _cenario() -> void:
	var r: Array = []
	for id: String in NOVAS:
		await t.abrir(id, "inicio", RAPTO + (HORIZONTE if id > "17" else []))
		for d in t.jogo.mundo.sala.find_children("*", "Sprite2D", true, false):
			if not d is Decoracao: continue
			var nome: String = d.texture.resource_path.get_file().get_basename()
			var p: Vector2 = d.global_position
			var onde := "%s %s %.1f" % [id, nome, p.x / 16.0]
			if nome == "pingente":
				if not _cheio(p + Vector2(0, -6)): r.append(onde + " sem teto")
				continue
			if nome in DE_PAREDE: continue
			var meia := minf(d.texture.get_width() * 0.3, 40.0)
			for k: float in [-meia, meia]:
				if not _cheio(p + Vector2(k, 5), 17): r.append(onde + " sem apoio")
				if _cheio(p + Vector2(k, -6)): r.append(onde + " dentro da pedra")
	t.conferir("cenário novo apoiado no chão e fora da pedra", r.is_empty(), r)

func _inimigos(salas: Array, minimo := 13) -> void:
	var r: Array = []
	var n := 0
	for id: String in salas:
		await t.abrir(id, "inicio", RAPTO + (HORIZONTE if id > "17" else []))
		var m: Node = t.jogo.mundo
		var vs: Array = t.get_nodes_in_group("inimigo").filter(func(x: Node) -> bool: return x is Vilao)
		n += vs.size()
		m.sev.set_physics_process(false)
		for v: Node2D in vs:
			# provoca de dois lados e confere a cada quadro
			for lado: int in [-1, 1]:
				if not is_instance_valid(v): break
				m.sev.global_position = v.global_position + Vector2(lado * 90, -4)
				m._posicionar_camera(1.0)
				for q in 170:
					m.sev.protegido = 5.0
					await t.physics_frame
					if not is_instance_valid(v):
						r.append("%s caiu perto de %.1f" % [id, m.sev.global_position.x / 16.0]); break
					if _cheio(v.global_position + Vector2(0, -16)) or v.global_position.y > m.sala.limites.size.y:
						r.append("%s %s em %.1f %.1f" % [id, v.especie, v.global_position.x / 16.0, v.global_position.y / 16.0]); break
	t.conferir("vilões provocados nunca entram na parede nem caem", r.is_empty() and n >= minimo, "%d vilões %s" % [n, r])

## corre, pula vão e degrau, usa o dash no ar quando falta chão e pula em parede
func _travessias(salas: Array) -> void:
	var r: Array = []
	for id: String in salas:
		var marcas := ["chefao_deserto", "chefao_mandacaru"] + RAPTO + (HORIZONTE if id > "17" else [])
		await t.abrir(id, "inicio", marcas)
		var erro: String = await _atravessar(id)
		if erro != "": r.append(erro)
	t.conferir("%s atravessadas só com comandos" % ", ".join(salas), r.is_empty(), r)

func _atravessar(id: String) -> String:
	var j: Node = t.jogo
	var tropecos: Array = []
	var onde := ""
	var segura := 0
	var longe := 0.0
	var parado := 0
	var recuo := 0
	var espera := 0
	t.apertar("direita")
	for q in 5400:
		await t.physics_frame
		if j.mundo.sala.id != id:
			t.soltar_tudo()
			await t.esperar(func() -> bool: return not j.mundo.ocupado, 100)
			return ""
		if j.mundo.ocupado:
			if onde != "": tropecos.append(onde)
			onde = ""
			continue
		var s: Severino = j.mundo.sev
		s.protegido = 1.0
		onde = "%.1f/%.1f" % [s.global_position.x / 16.0, s.global_position.y / 16.0]
		if OS.has_environment("RASTRO_IDA") and q < 900 and q % 5 == 0: print("%d %s v%s chao%s e%.0f d%s seg%d" % [q, onde, s.velocity.round(), s._no_chao, s.estamina, s.tem_dash, segura])
		if segura > 0:
			segura -= 1
			if segura == 0: t.apertar("pular", false)
		if s.global_position.x > longe + 4.0:
			longe = s.global_position.x
			parado = 0
		else: parado += 1
		if parado > 1500: return "%s travou em %s, quedas %s" % [id, onde, tropecos.slice(0, 8)]
		if recuo > 0:
			recuo -= 1
			if recuo == 0:
				t.apertar("esquerda", false); t.apertar("direita")
			continue
		var p := s.global_position
		var parede := not _raio(p + Vector2(0, -8), p + Vector2(22, -8), 1).is_empty()
		var chao := not _raio(p + Vector2(15, -6), p + Vector2(15, 40)).is_empty()
		var perigo: bool = j.mundo.sala.perto_de_perigo(p + Vector2(20, 0), 14.0)
		if s._no_chao:
			# balsa: espera ela chegar perto antes de pular
			var balsa: Node2D = null
			for b in j.mundo.sala.find_children("*", "AnimatableBody2D", true, false):
				if b.global_position.x > p.x - 40.0 and b.global_position.x < p.x + 230.0: balsa = b
			if not chao and balsa:
				var em_cima: bool = absf(balsa.global_position.x - p.x) < 36.0
				var fim: float = balsa._casa.x + balsa.dx * 16.0
				var pronto: bool = balsa.global_position.x > fim - 10.0 if em_cima else balsa.global_position.x - p.x < 74.0
				espera += 1
				if not pronto and espera < 900:
					# em cima do carrinho: fica no meio e pula as estacas correndo junto
					t.apertar("direita", em_cima and p.x < balsa.global_position.x - 6.0)
					if em_cima and segura == 0 and _estaca_perto(j.mundo.sala, balsa, p):
						t.apertar("direita"); t.apertar("pular"); segura = 20
					continue
			# degrau de luz: só pula se ele estiver aceso na hora de pousar
			var luz: PlataformaLuz = null
			for b in j.mundo.sala.find_children("*", "StaticBody2D", true, false):
				if b is PlataformaLuz and b.global_position.x > p.x + 30.0 and b.global_position.x < p.x + 140.0 and (luz == null or b.global_position.x < luz.global_position.x): luz = b
			if not chao and luz:
				espera += 1
				if not (luz.acesa_em(0.35) and luz.acesa_em(0.95)) and espera < 900:
					t.apertar("direita", false)
					continue
			espera = 0
			t.apertar("direita")
			var estala := false
			if (parede or not chao or perigo or estala) and segura == 0:
				t.apertar("pular"); segura = 20
		elif s.velocity.y > -30.0:
			var embaixo := false
			for b in j.mundo.sala.find_children("*", "Node2D", true, false):
				if b is PlataformaLuz or b is Carrinho or (b is Balsa and b.dx != 0.0):
					# no ar por cima do degrau: solta o direcional para não passar do ponto
					var d: float = p.x - b.global_position.x
					if absf(d) < 60.0 and b.global_position.y > p.y - 4.0 and b.global_position.y < p.y + 90.0:
						embaixo = true
						t.apertar("direita", d < (-6.0 if b is PlataformaLuz else 6.0))
			for k: float in [4.0, 20.0, 36.0]:
				var b := _raio(p + Vector2(k * 0.4, -2), p + Vector2(k, 130))
				if not b.is_empty() and not j.mundo.sala.perto_de_perigo(b.position, 12.0): embaixo = true
			if not embaixo and s.tem_dash and s.estamina >= s.custo_dash() and s.estado == Severino.Estado.NORMAL and s.velocity.y > 60.0:
				t.apertar("dash"); await t.physics_frame; await t.physics_frame; t.apertar("dash", false)
	return "%s sem tempo em %s, quedas %s" % [id, onde, tropecos.slice(0, 8)]

## estaca chegando enquanto o carrinho anda
func _estaca_perto(sala: Node, carro: Node2D, p: Vector2) -> bool:
	if not carro is Carrinho or carro._estado != 1: return false
	for e in sala.find_children("*", "Area2D", true, false):
		if e is Estaca and e.global_position.x - p.x > 8.0 and e.global_position.x - p.x < 34.0: return true
	return false

func _estamina() -> void:
	await t.abrir("10A")
	var s: Severino = t.jogo.mundo.sev
	var dashes := 0
	for i in 8:
		var antes := s.estamina
		s.tem_dash = true
		s.velocity = Vector2.ZERO
		t.apertar("dash"); await t.fisica(2); t.apertar("dash", false)
		if s.estamina < antes - 20.0: dashes += 1
		await t.fisica(11)
	var vazia := s.estamina < s.custo_dash()
	await t.fisica(150)
	t.conferir("dash gasta estamina, falha sem fôlego e recupera no chão", dashes >= 3 and dashes <= 4 and vazia and s.estamina >= 99.0, "%d dashes, voltou a %.0f" % [dashes, s.estamina])

func _balas() -> void:
	await t.abrir("07B", "inicio", ["luger"])
	var m: Node = t.jogo.mundo
	m.sev.global_position = Vector2(43.6, 18) * 16.0
	await t.fisica(10)
	var alvo: Node2D = null
	for v in t.get_nodes_in_group("inimigo"): if v is Vilao and absf(v.global_position.x / 16.0 - 54) < 6: alvo = v
	alvo.set_physics_process(false)
	alvo.global_position = Vector2(49.4, 18) * 16.0
	m.sev.olhar = 1
	for i in 5:
		t.apertar("atirar"); await t.fisica(3); t.apertar("atirar", false); await t.fisica(18)
	var atras: bool = alvo.vida == 2
	m.sev.global_position = Vector2(56, 18) * 16.0
	t.apertar("esquerda"); await t.fisica(3); t.apertar("esquerda", false)
	await t.fisica(8)
	alvo.global_position = Vector2(51.5, 18) * 16.0
	await t.fisica(2)
	for i in 3:
		if is_instance_valid(alvo): alvo._t = 1.0      # o vilão está congelado; sem isto a pausa do golpe não acabaria
		t.apertar("atirar"); await t.fisica(3); t.apertar("atirar", false); await t.fisica(20)
	var vida: int = alvo.vida if is_instance_valid(alvo) else 0
	t.conferir("bala para na parede e derruba vilão no aberto", atras and vida <= 0, "atrás da parede %s, vida %d, Severino %.1f olhando %d" % [atras, vida, m.sev.global_position.x / 16.0, m.sev.olhar])

func _chefes() -> void:
	for par: Array in [["08B", "deserto"], ["09B", "mandacaru"]]:
		await t.abrir(par[0], "inicio")
		var m: Node = t.jogo.mundo
		var c: Chefao = t.get_first_node_in_group("chefe")
		m.sev.global_position = Vector2(18, 18) * 16.0
		var fora := 0
		var golpes := 0
		for q in 9000:
			m.sev.protegido = 1.0
			await t.physics_frame
			if c.position.x < c.esquerda * 16.0 - 2.0 or c.position.x > c.direita * 16.0 + 2.0 or c._dentro_de_parede(): fora += 1
			if c._aberto and c.receber_golpe(c.global_position, Vector2.RIGHT): golpes += 1
			if c.marcas <= 0: break
		await t.fisica(140)
		var abriu: bool = t.jogo.tem("chefao_" + par[1]) and (int(par[0].substr(0, 2)) + 1) in t.jogo.partida.fases_abertas
		t.conferir("chefe %s luta dentro da arena e abre o caminho" % par[1], golpes == 6 and fora == 0 and abriu, "%d golpes, %d quadros fora, abriu %s" % [golpes, fora, abriu])

func _forro() -> void:
	await t.abrir("10A")
	var s: Severino = t.jogo.mundo.sev
	await t.fisica(60)
	var dancou := s.dancando and s.sprite.animation == &"danca"
	t.apertar("direita"); await t.fisica(12)
	var parou := not s.dancando
	t.apertar("direita", false)
	var faixas: Dictionary = {}
	for i in 3:
		faixas[t.som.faixa] = true
		t.som.proxima()
	t.conferir("na vila Severino dança parado, volta a andar na hora e as três músicas giram", dancou and parou and faixas.size() == 3 and t.som.musica_atual == "forro", "%s %s %s" % [dancou, parou, faixas.keys()])
	await t.abrir("04A"); await t.fisica(60)
	t.conferir("fora da vila ele não dança", not t.jogo.mundo.sev.dancando)

## cada barricada: câmera trava, ondas vêm e acabam, o caminhão foge, a passagem abre
func _arenas(salas: Array) -> void:
	for id: String in salas:
		await t.abrir(id, "vela", ["luger", "maria_raptada", "sinal_aceso"])
		var m: Node = t.jogo.mundo
		var a: Node2D = t.get_first_node_in_group("arena")
		m.sev.global_position = a.global_position + Vector2(112, -2)
		var homens := 0
		var mal: Array = []
		var idade: Dictionary = {}
		var travou := false
		for q in 5000:
			if t.jogo.em_conversa: await t.ler_conversa()
			m.sev.protegido = 1.0
			await t.physics_frame
			if m.camera_fixa != Vector2.INF: travou = true
			# tenta fugir para os dois lados: as paredes têm de segurar
			if q % 400 == 60: t.apertar("direita")
			if q % 400 == 200: t.apertar("direita", false); t.apertar("esquerda")
			if q % 400 == 380: t.apertar("esquerda", false)
			if a.ativa and (m.sev.global_position.x < a.global_position.x - 4.0 or m.sev.global_position.x > a.global_position.x + a.zona * 16.0 + 8.0): mal.append("Severino saiu em %.1f" % (m.sev.global_position.x / 16.0)); break
			for v: Variant in a._vivos:
				if not is_instance_valid(v) or v.estado == Vilao.E.MORTO: continue
				if not idade.has(v):
					idade[v] = 0
					homens += 1
				idade[v] += 1
				if _cheio(v.global_position + Vector2(0, -16)): mal.append("%s na pedra em %.1f %.1f" % [v.especie, v.global_position.x / 16.0, v.global_position.y / 16.0])
				if idade[v] == 150 and not v.is_on_floor() and absf(v.velocity.y) > 60.0: mal.append("%s não pousou" % v.especie)
				if idade[v] > 170: v.explodir(Vector2.RIGHT)
			if a._caixas == null or not mal.is_empty(): break
		t.soltar_tudo()
		await t.fisica(110)
		var longe: bool = a.caminhao == null or a.caminhao.global_position.x > a.global_position.x + 640.0
		if t.jogo.em_conversa: await t.ler_conversa()
		m.sev.global_position.x = a.global_position.x + 32.0 * 16.0
		var saiu := false
		t.apertar("direita")
		for q in 500:
			await t.physics_frame
			if t.jogo.em_conversa: await t.ler_conversa()
			if q % 40 == 5: t.apertar("pular")
			if q % 40 == 25: t.apertar("pular", false)
			if not a or not is_instance_valid(m.sala) or m.sala.id != id: saiu = true; break
		t.soltar_tudo()
		await t.fisica(30)
		t.conferir("barricada %s: trava, briga, caminhão foge e estrada abre" % id, travou and mal.is_empty() and homens >= 6 and longe and saiu, "%d homens, travou %s, fugiu %s, saiu %s %s" % [homens, travou, longe, saiu, mal.slice(0, 4)])

func _rapto() -> void:
	await t.abrir("11A", "inicio", ["luger"])
	var m: Node = t.jogo.mundo
	var fechado: bool = not t.jogo.condicao(str(m.sala.saidas[1].se))
	m.sev.global_position = Vector2(33, 18) * 16.0
	for q in 2400:
		if t.jogo.em_conversa: await t.ler_conversa()
		await t.physics_frame
		if t.jogo.tem("maria_raptada") and m.sev.no_controle(): break
	await t.fisica(20)
	var acordados := t.get_nodes_in_group("inimigo").filter(func(v: Node) -> bool: return v is Vilao and v.is_physics_processing()).size()
	t.conferir("rapto: a cena corre até o fim, Maria vai na jaula e o bando acorda", fechado and t.jogo.tem("maria_raptada") and m.sev.no_controle() and m.camera_fixa == Vector2.INF and acordados == 4 and not m.sala.festa and t.som.musica_atual == "fase11", "%d capangas" % acordados)
	await t.fisica(150)
	# escudo segura bala de frente; lenço quebra; dinamite devolvida derruba
	await t.abrir("12A", "volta", RAPTO)
	m = t.jogo.mundo
	var v: Vilao = null
	for x in t.get_nodes_in_group("inimigo"): if x is Vilao and x.especie == "escudo": v = x
	v.set_physics_process(false)
	v._lado = 1
	var bala: bool = not v.receber_golpe(v.global_position, Vector2.LEFT) and v.vida == 2
	m.sev.global_position = v.global_position + Vector2(40, 0)
	m.sev._golpe_t = 0.2
	v.receber_golpe(v.global_position, Vector2.LEFT)
	var quebrou: bool = not v._escudo and v.vida == 2
	m.sev.global_position = v.global_position + Vector2(200, 0)
	var d := Dinamite.arremessar(m.sala, v.global_position + Vector2(70, -20), v.global_position + Vector2(90, -20))
	d.receber_golpe(Vector2.ZERO, Vector2.LEFT)
	await t.fisica(60)
	t.conferir("escudo segura bala, lenço quebra a tábua e dinamite devolvida derruba", bala and quebrou and (not is_instance_valid(v) or v.estado == Vilao.E.MORTO), "%s %s" % [bala, quebrou])
	# holofote vê e chama reforço
	await t.abrir("15A", "inicio", RAPTO)
	m = t.jogo.mundo
	var h: Holofote = t.get_first_node_in_group("holofote")
	var antes := t.get_nodes_in_group("inimigo").size()
	for q in 700:
		m.sev.global_position = Vector2(h.global_position.x, 18 * 16.0 - 1)
		m.sev.velocity = Vector2.ZERO
		m.sev.protegido = 1.0
		await t.physics_frame
		if t.get_nodes_in_group("inimigo").size() > antes: break
	t.conferir("holofote dá o alarme para quem fica na luz", t.get_nodes_in_group("inimigo").size() > antes)

func _final() -> void:
	await t.abrir("16B", "inicio", RAPTO)
	var m: Node = t.jogo.mundo
	var c: Sebastiao = t.get_first_node_in_group("chefe")
	m.sev.global_position = Vector2(12, 18) * 16.0
	var fora := 0
	var golpes := 0
	var tontos := 0
	for q in 11000:
		if t.jogo.em_conversa: await t.ler_conversa()
		m.sev.protegido = 1.0
		await t.physics_frame
		if c.position.x < c.esquerda * 16.0 - 2.0 or c.position.x > c.direita * 16.0 + 2.0 or c._dentro_de_parede(): fora += 1
		for x in t.get_nodes_in_group("projetil"):
			if x is Dinamite and tontos == 0 and not x.devolvida and x._chao > 0.1:
				x.global_position = c.global_position + Vector2(0, -20)
				x.devolvida = true
				x.explodir()
				if c.estado == Sebastiao.E.TONTO: tontos += 1
		if c._aberto and c._t > 0.3 and c.receber_golpe(c.global_position, Vector2.RIGHT): golpes += 1
		if c.marcas <= 0: break
	t.conferir("Sebastião luta dentro do salão e a dinamite devolvida o deixa tonto", golpes == 6 and fora == 0 and tontos == 1, "%d golpes, %d fora, %d tonto" % [golpes, fora, tontos])
	for q in 2400:
		if t.jogo.em_conversa: await t.ler_conversa()
		await t.physics_frame
		if t.jogo.mundo.sala.id == "10A" and not t.jogo.mundo.ocupado: break
	await t.fisica(200)
	var s: Severino = t.jogo.mundo.sev
	t.conferir("resgate: Maria volta para a vila, a festa segue e a campanha guarda", t.jogo.mundo.sala.id == "10A" and t.jogo.tem("maria_salva") and 16 in t.jogo.partida.fases_concluidas and s.dancando and t.som.musica_atual == "forro", "%s %s" % [t.jogo.mundo.sala.id, s.dancando])
