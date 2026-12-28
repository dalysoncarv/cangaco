extends RefCounted
## Fases 17 a 20, escudo que quebra na teimosia, barricada que guarda a leva, câmera calma e falas grandes.
var t: SceneTree

func rodar(t_: SceneTree) -> void:
	t = t_
	match str(t.grupo):
		"fim_escudo":
			await _escudo()
			await _leva()
			await _camera()
			_falas()
		"fim_santa": await _santa()
		"fim_senhor": await _senhor()
		"fim_mina": await _mina()
		"fim_torre": await _torre()
		"fim_historia": await _historia()

const ATO4 := ["luger", "maria_raptada", "a11", "a12", "a13", "a14", "a15", "chefao_sebastiao", "maria_salva", "ato4"]

func _ler() -> void:
	if t.jogo.em_conversa: await t.ler_conversa()

func _soltar_andando(ate: String, quadros := 900) -> bool:
	t.apertar("direita")
	for q in quadros:
		await _ler()
		await t.physics_frame
		if t.jogo.mundo.sala.id == ate and not t.jogo.mundo.ocupado:
			t.apertar("direita", false)
			return true
	t.apertar("direita", false)
	return false

func _usar() -> void:
	t.apertar("interagir")
	await t.fisica(3)
	t.apertar("interagir", false)
	await t.fisica(3)

## a prova: sem proteção ela machuca; dois espelhos não bastam; três, três vezes, devolvem o sol
func _santa() -> void:
	await t.abrir("17B", "inicio", ATO4)
	var m: Node = t.jogo.mundo
	var c: Santa = t.get_first_node_in_group("chefe")
	var fechado: bool = not t.jogo.condicao(str(m.sala.saidas[1].se))
	t.apertar("direita")
	for q in 500:
		if t.jogo.em_conversa: break
		await t.physics_frame
	t.apertar("direita", false)
	await _ler()
	await t.fisica(10)
	t.conferir("Santa: conversa antes e a prova começa", fechado and t.jogo.tem("santa_apresentada") and c.estado == Santa.E.PROVA and t.som.musica_atual == "santa", "%s %s" % [c.estado, t.som.musica_atual])
	var vida: int = m.sev.vida
	for q in 1500:
		await t.physics_frame
		if m.sev.vida < vida: break
	t.conferir("Santa: parado no meio, a luz machuca", m.sev.vida < vida, "%d de %d" % [m.sev.vida, vida])
	m.sev.protegido = 5.0
	# dois acesos não contam, e apagam sozinhos
	for i in 2: c.espelhos[i].receber_golpe(Vector2.ZERO, Vector2.ZERO)
	await t.fisica(30)
	var dois: bool = c.marcas == 6 and c.estado == Santa.E.PROVA
	for q in 800:
		m.sev.protegido = 1.0
		await t.physics_frame
		if not c.espelhos[0].aceso() and not c.espelhos[1].aceso(): break
	t.conferir("Santa: dois espelhos não bastam e se apagam", dois and not c.espelhos[0].aceso() and c.marcas == 6)
	var voltas := 0
	for volta in 3:
		for q in 300:
			m.sev.protegido = 1.0
			await t.physics_frame
			if c.estado == Santa.E.PROVA and not c.espelhos[0].travado and c._t > 0.0: break
		for e in c.espelhos:
			# um pela mão, os outros por bala de verdade
			if e == c.espelhos[1]:
				m.sev.global_position = e.global_position + Vector2(-6, -1)
				m.sev.velocity = Vector2.ZERO
				await t.fisica(8)
				m.sev.protegido = 1.0
				await _usar()
			else:
				var b := BalaLuger.new()
				b.dir = Vector2.RIGHT
				b.position = e.position + Vector2(-40, -26)
				c.get_parent().add_child(b)
				await t.fisica(12)
		if c.estado == Santa.E.LUZ: voltas += 1
		for q in 200:
			m.sev.protegido = 1.0
			await t.physics_frame
			if c.estado != Santa.E.LUZ: break
	for q in 600:
		await _ler()
		await t.physics_frame
		if c.estado == Santa.E.PAZ and m.sev.no_controle() and q > 200: break
	t.conferir("Santa: três voltas devolvem o sol e a mina abre", voltas == 3 and t.jogo.tem("santa_luz") and 17 in t.jogo.partida.fases_concluidas and 18 in t.jogo.partida.fases_abertas, "%d voltas, %d marcas" % [voltas, c.marcas])
	m.sev.global_position = Vector2(30, 18) * 16.0
	t.conferir("Santa: a porta dá na mina", await _soltar_andando("18A"), t.jogo.mundo.sala.id)

## as duas metades do duelo, a queda da máscara, a volta depois de cair e a água
func _senhor() -> void:
	await t.abrir("20B", "inicio", ATO4 + ["santa_luz", "matrizes_originais", "sinal_aceso"])
	var c: Senhor = t.get_first_node_in_group("chefe")
	var fora := 0
	var golpes := 0
	var golpeou := {}
	var caiu := false
	var voltou := false
	var ajuda := false
	t.jogo.mundo.sev.global_position = Vector2(12, 18) * 16.0
	for q in 24000:
		await _ler()
		await t.physics_frame
		if t.jogo.mundo.sala.id != "20B" : break
		c = t.get_first_node_in_group("chefe")
		var s: Severino = t.jogo.mundo.sev
		if c == null or s == null or t.jogo.mundo.ocupado: continue
		if c.homem and not caiu and c.marcas in range(1, 6):
			# derrota no meio da segunda metade: tem de voltar sem a máscara
			caiu = true
			s.protegido = 0.0
			s.vida = 1
			s.sofrer(s.global_position + Vector2(10, 0))
			await t.fisica(200)
			c = t.get_first_node_in_group("chefe")
			voltou = c.homem and c.marcas == 6 and t.jogo.mundo.sala.id == "20B"
			golpes -= 1
			t.jogo.mundo.sev.global_position = Vector2(12, 18) * 16.0
			continue
		s.protegido = 1.0
		golpeou[c._padrao] = true
		if c._maria and c._aberto and c.estado == Senhor.E.TONTO: ajuda = true
		if c.estado != Senhor.E.ESPERA and (c.position.x < c.esquerda * 16.0 - 2.0 or c.position.x > c.direita * 16.0 + 2.0): fora += 1
		if (ajuda or not caiu) and c._aberto and c._t > 0.25 and c.receber_golpe(c.global_position, Vector2.RIGHT): golpes += 1
		if t.jogo.tem("chefao_senhor"): break
	t.conferir("Senhor: máscara e homem, doze golpes, sempre dentro da arena", golpes == 12 and fora == 0 and t.jogo.tem("senhor_mascara"), "%d golpes, %d fora, golpes dele %s" % [golpes, fora, golpeou.keys()])
	t.conferir("Senhor: quem cai depois da máscara recomeça sem ela", caiu and voltou)
	t.conferir("Senhor: Maria cobre do alto", ajuda)
	for q in 3000:
		await _ler()
		await t.physics_frame
		if t.jogo.mundo.sala.id == "20C" and t.jogo.mundo.sev.no_controle() and t.jogo.tem("verde_visto"): break
	t.conferir("Senhor: a água leva o Chefe e o jogo segue no sertão verde", t.jogo.mundo.sala.id == "20C" and 20 in t.jogo.partida.fases_concluidas and t.som.musica_atual == "epilogo", "%s %s" % [t.jogo.mundo.sala.id, t.som.musica_atual])

## três matrizes alcançadas só com pulo; só então a saída abre
func _mina() -> void:
	await t.abrir("18B", "inicio", ATO4 + ["santa_luz"])
	t.jogo.mundo.sev.vida = 8
	var fechado: bool = not t.jogo.condicao(str(t.jogo.mundo.sala.saidas[1].se))
	for v in t.get_nodes_in_group("inimigo"): v.queue_free()
	await t.fisica(20)
	var erro := ""
	var cedo := false
	for par: Array in [["mz1", 4.0, [[7.0, 15.0], [12.0, 12.0], [8.0, 9.0]], 7.0], ["mz2", 41.0, [[43.5, 15.0], [44.5, 12.0], [38.6, 10.0]], 32.6], ["mz3", 54.0, [[56.5, 15.0], [61.4, 12.0], [66.0, 9.0]], 67.0]]:
		if par[0] != "mz1": t.jogo.mundo.sev.global_position = Vector2(par[1], 18) * 16.0 + Vector2(0, -1)
		await _andar(par[1])
		for p: Array in par[2]:
			if erro == "" and not await _salto(Vector2(p[0], p[1])): erro = "%s %s em %s" % [par[0], p, t.jogo.mundo.sev.global_position / 16.0]
		await _andar(par[3])
		await t.fisica(20)
		await _ler()
		await t.fisica(10)
		if not t.jogo.tem(par[0]): erro += " sem " + str(par[0])
		if par[0] == "mz2": cedo = t.jogo.tem("matrizes_originais")
	t.conferir("mina: as três matrizes se alcançam só com pulo", erro == "", erro)
	await t.fisica(20)
	await _ler()
	t.conferir("mina: a saída só abre com as três matrizes", fechado and not cedo and t.jogo.tem("matrizes_originais"))
	t.jogo.mundo.sev.global_position = Vector2(66, 18) * 16.0
	t.conferir("mina: a porta dá na torre", await _soltar_andando("19A"), t.jogo.mundo.sala.id)
	t.soltar_tudo()

## sobe os sete andares só com comandos
func _torre() -> void:
	await t.abrir("19A", "inicio", ATO4 + ["santa_luz", "matrizes_originais"])
	var r := await _escalar()
	t.conferir("torre: sete andares só com comandos, até o farol", r == "", r)
	t.soltar_tudo()
	await t.abrir("19B", "vela", ATO4 + ["santa_luz", "matrizes_originais"])
	var f: Farol = t.jogo.mundo.sala.find_children("*", "Farol", true, false)[0]
	var cedo: bool = not f.pode_interagir() and not f.receber_golpe(Vector2.ZERO, Vector2.ZERO)
	t.jogo.marcar("a19")
	t.jogo.mundo.sev.global_position = f.global_position + Vector2(-8, -1)
	await t.fisica(10)
	await _usar()
	for q in 900:
		await _ler()
		await t.physics_frame
		if t.jogo.tem("sinal_aceso") and t.jogo.mundo.sev.no_controle() and t.jogo.mundo.fundo.luzes >= 1.0 and q > 60: break
	t.conferir("torre: farol só acende sem a guarda, e as vilas respondem", cedo and t.jogo.tem("sinal_aceso") and t.jogo.mundo.fundo.luzes >= 1.0 and t.jogo.mundo.sev.no_controle(), "%s %.1f" % [cedo, t.jogo.mundo.fundo.luzes])
	t.jogo.mundo.sev.global_position = Vector2(58, 18) * 16.0
	t.conferir("torre: a porta dá no horizonte", await _soltar_andando("20A"), t.jogo.mundo.sala.id)

## pula até uma superfície: segura a direção até ficar por cima do alvo (em tiles)
func _salto(alvo: Vector2, vezes := 5) -> bool:
	for vez in vezes:
		var s: Severino = t.jogo.mundo.sev
		var d := signf(alvo.x * 16.0 - s.global_position.x)
		# corre até a beira (ou até ficar perto do alvo) e só então pula
		for q in 200:
			var p := s.global_position
			if absf(alvo.x * 16.0 - p.x) < 26.0: break
			var r := PhysicsRayQueryParameters2D.create(p + Vector2(d * 6.0, -6), p + Vector2(d * 6.0, 14), 17)
			if s.get_world_2d().direct_space_state.intersect_ray(r).is_empty(): break
			t.apertar("direita", d > 0.0)
			t.apertar("esquerda", d < 0.0)
			await t.physics_frame
		t.apertar("pular")
		for q in 90:
			var falta: float = alvo.x * 16.0 - s.global_position.x
			t.apertar("direita", falta > 5.0)
			t.apertar("esquerda", falta < -5.0)
			await t.physics_frame
			if q == 22: t.apertar("pular", false)
			if q > 6 and s._no_chao: break
		t.apertar("pular", false)
		t.apertar("direita", false)
		t.apertar("esquerda", false)
		await t.fisica(8)
		await _ler()
		if absf(s.global_position.y - alvo.y * 16.0) < 5.0: return true
		if s.global_position.y > (alvo.y + 6.0) * 16.0: return false
		if vezes == 1 or not await _andar(alvo.x - d * 1.6): return false
	return false

func _andar(x: float) -> bool:
	var s: Severino = t.jogo.mundo.sev
	for q in 600:
		var falta := x * 16.0 - s.global_position.x
		if absf(falta) < 5.0: break
		t.apertar("direita", falta > 0.0)
		t.apertar("esquerda", falta < 0.0)
		await t.physics_frame
	t.apertar("direita", false)
	t.apertar("esquerda", false)
	await t.fisica(10)
	return absf(x * 16.0 - s.global_position.x) < 24.0

## espera a tábua descer, sobe nela e fica até o alto
func _elevador(x: float, topo: float) -> bool:
	var s: Severino = t.jogo.mundo.sev
	var b: Balsa = null
	for e in t.jogo.mundo.sala.find_children("*", "AnimatableBody2D", true, false):
		if e is Balsa and absf(e._casa.x - x * 16.0) < 4.0 and (b == null or absf(e._casa.y - s.global_position.y) < absf(b._casa.y - s.global_position.y)): b = e
	for q in 1400:
		await t.physics_frame
		var falta := b.global_position.y - s.global_position.y
		if t.jogo.mundo.sala.id != "19A" or t.jogo.mundo.ocupado: return true
		if s._no_chao and absf(s.global_position.x - x * 16.0) > 30.0:
			# de uma tábua para outra: espera as duas se encontrarem
			if falta > -26.0 and falta < 40.0: await _salto(Vector2(x, b.global_position.y / 16.0), 1)
			continue
		if s._no_chao and absf(falta) < 4.0:
			if b.global_position.y <= topo * 16.0 + 10.0: return true
		elif s._no_chao and falta < -6.0 and falta > -34.0:
			t.apertar("pular")
			await t.fisica(14)
			t.apertar("pular", false)
			for k in 60:
				await t.physics_frame
				if s._no_chao: break
	return false

## a subida inteira, trecho a trecho; os guardas saem para medir só o caminho
func _escalar() -> String:
	await t.fisica(20)
	for v in t.get_nodes_in_group("inimigo"): v.queue_free()
	var trechos := [
		["anda", 34.0], ["elevador", 34.0, 77.0], ["salto", 28.4, 77.0],
		["anda", 6.0], ["salto", 5.0, 74.0], ["salto", 8.0, 71.0], ["salto", 6.0, 68.0], ["salto", 12.0, 66.0],
		["anda", 29.6], ["elevador", 31.2, 60.4], ["elevador", 35.4, 55.4], ["salto", 28.0, 55.0],
		["anda", 6.0], ["salto", 4.6, 52.0], ["salto", 8.4, 50.0], ["salto", 7.0, 47.0], ["salto", 12.0, 44.0],
		["anda", 34.0], ["elevador", 34.0, 33.0], ["salto", 28.4, 33.0],
		["anda", 6.6], ["mola", 4.6, 27.0], ["salto", 8.4, 24.0], ["salto", 12.0, 22.0],
		["anda", 35.0], ["elevador", 35.4, 11.0], ["salto", 28.4, 11.0], ["elevador", 31.2, -4.0]]
	for e: Array in trechos:
		var s: Severino = t.jogo.mundo.sev
		var deu := false
		match str(e[0]):
			"anda": deu = await _andar(e[1])
			"salto": deu = await _salto(Vector2(e[1], e[2]))
			"elevador": deu = await _elevador(e[1], e[2])
			"mola":
				t.apertar("esquerda")
				for q in 200:
					await t.physics_frame
					if s.global_position.x < e[1] * 16.0: t.apertar("esquerda", false)
					if q > 40 and s._no_chao and s.global_position.y < (e[2] + 0.5) * 16.0: break
				t.apertar("esquerda", false)
				deu = absf(s.global_position.y - e[2] * 16.0) < 6.0
		if not deu: return "%s parou em %.1f/%.1f na sala %s" % [e, s.global_position.x / 16.0, s.global_position.y / 16.0, t.jogo.mundo.sala.id]
	for q in 120: await t.physics_frame
	return "" if t.jogo.mundo.sala.id == "19B" else "terminou em %s" % t.jogo.mundo.sala.id

## da festa ao fim: carta, serra, epílogo, créditos e volta
func _historia() -> void:
	await t.abrir("10A", "volta", ATO4.slice(0, -1))
	var mf: MariaFesta = t.jogo.mundo.sala.find_children("*", "MariaFesta", true, false)[0]
	t.jogo.mundo.sev.global_position = mf.global_position + Vector2(-14, -1)
	await t.fisica(20)
	await _usar()
	for q in 900:
		await _ler()
		await t.physics_frame
		if t.jogo.mundo.sala.id == "17A" and not t.jogo.mundo.ocupado: break
	t.conferir("história: a carta de Maria abre a serra", t.jogo.mundo.sala.id == "17A" and t.jogo.tem("ato4") and 17 in t.jogo.partida.fases_abertas and t.som.musica_atual == "fase17", t.jogo.mundo.sala.id)
	await t.abrir("20C", "inicio", ATO4 + ["santa_luz", "matrizes_originais", "sinal_aceso", "chefao_senhor"])
	for q in 500:
		await _ler()
		await t.physics_frame
		if t.jogo.tem("verde_visto") and t.jogo.mundo.sev.no_controle() and q > 150: break
	t.apertar("direita")
	var falou := 0
	for q in 3000:
		await t.physics_frame
		var s: Severino = t.jogo.mundo.sev
		if s._no_chao and s.velocity.x < 5.0 and q > 20 and q % 30 == 0: t.apertar("pular")
		elif q % 30 == 20: t.apertar("pular", false)
		if s.global_position.x > 94.4 * 16.0: break
	t.soltar_tudo()
	await t.fisica(20)
	for n in t.jogo.mundo.sala.find_children("*", "Node2D", true, false):
		if n is Morador or n is Visita:
			t.jogo.mundo.sev.global_position = n.global_position + Vector2(10, -1)
			await t.fisica(12)
			await _usar()
			if t.jogo.em_conversa: falou += 1
			await _ler()
			await t.fisica(6)
	t.conferir("história: no sertão verde todos têm o que dizer", falou == 7, falou)
	mf = t.jogo.mundo.sala.find_children("*", "MariaFesta", true, false)[0]
	t.jogo.mundo.sev.global_position = mf.global_position + Vector2(-14, -1)
	await t.fisica(20)
	await _usar()
	for q in 900:
		if t.current_scene == null or t.current_scene.scene_file_path.contains("creditos"): break
		await _ler()
		await t.physics_frame
	await t.fisica(30)
	var nos: bool = t.current_scene != null and t.current_scene.scene_file_path.contains("creditos")
	t.conferir("história: a última dança leva aos créditos do sertão verde", nos and t.som.musica_atual == "epilogo", "%s %s" % [t.current_scene, t.som.musica_atual])
	if nos:
		t.current_scene.sair()
		for q in 300:
			await t.physics_frame
			if t.jogo.mundo and is_instance_valid(t.jogo.mundo) and t.jogo.mundo.sala and t.jogo.mundo.sala.id == "20C": break
	t.conferir("história: depois dos créditos o jogo volta para o sertão verde", t.jogo.mundo != null and is_instance_valid(t.jogo.mundo) and t.jogo.mundo.sala.id == "20C")

## só bala, só de frente: racha, muda de desenho e quebra; o homem segue vivo e aí a bala passa
func _escudo() -> void:
	await t.abrir("12A", "volta", ["luger", "maria_raptada", "a11", "a12"])
	var m: Node = t.jogo.mundo
	var v: Vilao = null
	for x in t.get_nodes_in_group("inimigo"): if x is Vilao and x.especie == "escudo": v = x
	v.set_physics_process(false)
	m.sev.set_physics_process(false)
	m.sev.global_position = v.global_position + Vector2(150, 0)
	m._posicionar_camera(1.0)
	v._lado = 1
	var paradas := 0
	var desenhos: Dictionary = {}
	for i in 40:
		if not v._escudo: break
		var b := BalaLuger.new()
		b.dir = Vector2.LEFT
		b.position = v.position + Vector2(38, -20)
		v.get_parent().add_child(b)
		await t.fisica(14)
		if v._escudo: paradas += 1
		desenhos[v.corpo.texture.resource_path.get_file()] = true
	t.conferir("escudo racha e quebra só com tiros de frente", paradas == Vilao.TEIMOSIA - 1 and not v._escudo and v.vida == 2 and desenhos.size() == 4, "%d balas seguras, %s" % [paradas, desenhos.keys()])
	v._t = 1.0
	v.receber_golpe(v.global_position, Vector2.LEFT)
	t.conferir("sem escudo a bala machuca", v.vida == 1, v.vida)

## cai na segunda leva: volta nela, não na primeira; vencer apaga a anotação
func _leva() -> void:
	await t.abrir("12B", "vela", ["luger", "maria_raptada"])
	var chamadas: Array = []
	for volta in 2:
		var m: Node = t.jogo.mundo
		var a: Arena = t.get_first_node_in_group("arena")
		m.sev.global_position = a.global_position + Vector2(112, -2)
		for q in 2600:
			if t.jogo.em_conversa: await t.ler_conversa()
			m.sev.protegido = 1.0
			await t.physics_frame
			if a._onda >= 2 and volta == 0: break
			if a._vivos.size() > 0 and chamadas.size() == volta: chamadas.append(a._onda)
			for v: Variant in a._vivos:
				if is_instance_valid(v) and v.estado != Vilao.E.MORTO and v._t > 0.3: v.explodir(Vector2.RIGHT)
			if a._caixas == null: break
		if volta == 0:
			m.sev.protegido = 0.0
			m.sev.vida = 1
			m.sev.sofrer(m.sev.global_position + Vector2(10, 0))
			await t.fisica(150)
	t.conferir("quem cai na barricada volta na mesma leva", chamadas == [1, 2] and t.jogo.tem("a12") and t.jogo.partida["levas"].is_empty(), "%s %s" % [chamadas, t.jogo.partida["levas"]])

## no ritmo calmo um pulo parado não balança a tela; nos outros ela acompanha
func _camera() -> void:
	var sobe: Array = []
	for ritmo in 2:
		t.config.valores["camera_ritmo"] = ritmo
		await t.abrir("12A", "inicio", ["luger", "maria_raptada", "a11"])
		var m: Node = t.jogo.mundo
		m.sala.limites.position.y -= 400
		m.sala.limites.size.y += 800
		await t.fisica(90)
		var y0: float = m._cam.y
		var alto := 0.0
		t.apertar("pular")
		for q in 12:
			await t.physics_frame
			await t.process_frame
		t.apertar("pular", false)
		for q in 30:
			await t.physics_frame
			await t.process_frame
			alto = maxf(alto, y0 - m._cam.y)
		sobe.append(alto)
	t.config.valores["camera_ritmo"] = 0
	t.conferir("câmera calma não sobe em pulo curto", sobe[0] < 1.0 and sobe[1] > 3.0, sobe)

## com letra grande, toda fala do jogo tem de caber na caixa
func _falas() -> void:
	var f := Ui.fonte()
	var pior := 0.0
	var qual := ""
	var linhas: Array = []
	for quem: String in t.dados.dialogos.npcs:
		for c: Dictionary in t.dados.dialogos.npcs[quem]: linhas.append_array(c.linhas)
	for id: String in t.dados.dialogos.cenas: linhas.append_array(t.dados.dialogos.cenas[id].linhas)
	var re := RegEx.create_from_string("\\[\"(\\w*)\", \"([^\"]+)\"\\]")
	for arq: String in ["res://scripts/capitulo01.gd", "res://personagens/sebastiao.gd", "res://personagens/morador.gd", "res://cenarios/entidades/rapto.gd", "res://cenarios/entidades/maria_festa.gd", "res://personagens/santa.gd", "res://personagens/senhor.gd", "res://personagens/visita.gd"]:
		for a in re.search_all(FileAccess.get_file_as_string(arq)): linhas.append([a.get_string(1), a.get_string(2)])
	for quem: String in Morador.FALAS:
		for l: Variant in Morador.FALAS[quem]: if l is String: linhas.append(["npc", l])
	for l: Array in linhas:
		var h := f.get_multiline_string_size(str(l[1]), HORIZONTAL_ALIGNMENT_LEFT, 222.0 if l[0] != "" else 270.0, 14).y
		if h > pior:
			pior = h
			qual = l[1]
	t.conferir("falas grandes cabem na caixa", linhas.size() > 100 and pior <= 60.0, "%d falas, maior %.0f: %s" % [linhas.size(), pior, qual])
