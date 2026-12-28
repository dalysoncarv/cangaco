extends Node
## Jogador automático: só usa comandos do InputMap, sem teleporte nem invulnerabilidade.
## Passos separados por espaço:
##   +acao / -acao   segura / solta            acao:n      aperta por n quadros e segue
##   x>N x<N y>N y<N espera posição em tiles   chao / ar   espera pousar / sair do chão
##   wN  espera N quadros                      sala=ID     espera chegar à sala
##   marca=ID espera marca                     conversa    avança a conversa até o fim
##   flor recarga cansado                      espera a abertura do inimigo mais próximo

var jogo: Node
var soltar: Dictionary = {}
var limite := 900               # quadros por passo
var quadros := 0
var perdas := 0
var registro: Array[String] = []

func sev() -> Node: return jogo.mundo.sev if jogo.mundo else null

func apertar(a: String, v: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = v
	Input.parse_input_event(e)

func soltar_tudo() -> void:
	for a: String in ["esquerda", "direita", "cima", "baixo", "pular", "dash", "lenco", "atirar", "interagir", "reiniciar"]: apertar(a, false)
	soltar.clear()

func quadro() -> void:
	await get_tree().physics_frame
	quadros += 1
	if OS.has_environment("RASTRO") and quadros % int(OS.get_environment("RASTRO")) == 0 and sev():
		var t := sev()
		print("%d (%.2f %.2f) v(%d %d) e%d mira%s alvo%s chao%s gp%.2f len%s" % [quadros, t.global_position.x / 16.0, t.global_position.y / 16.0, t.velocity.x, t.velocity.y, t.estado, t.mira, t.alvo != null, t._no_chao, t._golpe_pausa, Input.is_action_pressed("lenco")])
	for a: String in soltar.keys():
		soltar[a] -= 1
		if soltar[a] <= 0:
			apertar(a, false)
			soltar.erase(a)

func _perto(estado: int, classe: String) -> bool:
	var s := sev()
	for i in get_tree().get_nodes_in_group("inimigo"):
		if i.get_script().get_global_name() == classe and absf(i.global_position.x - s.global_position.x) < 200.0 and i.estado == estado: return true
	return false

func cumpre(p: String) -> bool:
	var s := sev()
	if p.begins_with("sala="): return jogo.mundo.sala.id == p.substr(5) and not jogo.mundo.ocupado
	if p.begins_with("marca="): return jogo.tem(p.substr(6))
	if s == null: return false
	if p.begins_with("x>"): return s.global_position.x >= float(p.substr(2)) * 16.0
	if p.begins_with("x<"): return s.global_position.x <= float(p.substr(2)) * 16.0
	if p.begins_with("y>"): return s.global_position.y >= float(p.substr(2)) * 16.0 - 0.5
	if p.begins_with("y<"): return s.global_position.y <= float(p.substr(2)) * 16.0 + 0.5
	match p:
		"chao": return s._no_chao
		"ar": return not s._no_chao
		"flor": return _perto(2, "Mandacaru")
		"recarga": return _perto(3, "Sentinela")
		"cansado": return _perto(3, "Corvo")
		"alvo": return s.alvo != null
		"parede": return s._coiote_parede > 0.05 and not s._no_chao and s.velocity.y > -60.0
		"livre": return s.no_controle() and not jogo.em_conversa and not jogo.mundo.ocupado
	return false

func rodar(passos: String) -> String:
	for p in passos.split(" ", false):
		if p[0] == "+": apertar(p.substr(1), true)
		elif p[0] == "-": apertar(p.substr(1), false)
		elif p == "conversa":
			var n := 0
			while not jogo.em_conversa and n < 240:
				await quadro(); n += 1
			if not jogo.em_conversa: return _falha(p)
			while jogo.em_conversa:
				apertar("interagir", true); await get_tree().process_frame; await get_tree().process_frame
				apertar("interagir", false); await get_tree().process_frame; await get_tree().process_frame
				n += 1
				if n > 3000: return _falha(p)
			await quadro()
		elif p[0] == "w" and p.substr(1).is_valid_int():
			for i in int(p.substr(1)): await quadro()
		elif p.begins_with("vence="):
			var erro: String = await _vencer(p.substr(6))
			if erro != "": return erro
		elif p == "trava":
			while absf(sev().global_position.x - 23.0 * 16.0) > 6.0:
				_andar(1 if sev().global_position.x < 23.0 * 16.0 else -1)
				if sev().is_on_wall() and sev()._no_chao: apertar("pular", true); soltar["pular"] = 16
				await quadro()
			_andar(0); await quadro()
			apertar("interagir", true); soltar["interagir"] = 3
		elif p == "duelo":
			var erro2: String = await _duelar()
			if erro2 != "": return erro2
		elif p.begins_with("escala="):
			# sobe por saltos de parede até a altura pedida, começando pela direita (+) ou esquerda (-)
			var q := p.substr(7).split("/")
			var dir := 1 if q[1] == "+" else -1
			var meta := float(q[0]) * 16.0
			apertar("pular", true); soltar["pular"] = 20
			var n := 0
			while sev().global_position.y > meta or (q.size() > 3 and dir != (1 if q[2] == "+" else -1)):
				apertar("direita", dir > 0); apertar("esquerda", dir < 0)
				var s := sev()
				if not s._no_chao and s.velocity.y > -40.0 and s._coiote_parede > 0.05 and s._lado_parede == dir and s._trava_ar <= 0.0:
					apertar("pular", false); soltar.erase("pular")
					await quadro()
					apertar("pular", true); soltar["pular"] = 20
					dir = -dir
				await quadro(); n += 1
				if n > limite: return _falha(p)
			var fim := 1 if q[2] == "+" else -1
			apertar("direita", fim > 0); apertar("esquerda", fim < 0)
		elif ":" in p:
			var c := p.split(":")
			apertar(c[0], true)
			soltar[c[0]] = int(c[1])
			await quadro()
		else:
			var n := 0
			while not cumpre(p):
				await quadro(); n += 1
				if n > limite: return _falha(p)
	return ""

func _andar(d: int) -> void:
	apertar("direita", d > 0)
	apertar("esquerda", d < 0)

func _desviar_de_balas() -> void:
	var s := sev()
	for b in get_tree().get_nodes_in_group("projetil"):
		var d: Vector2 = b.global_position - s.global_position
		var vindo: bool = signf(b.velocidade.x) != signf(d.x)
		if vindo and absf(d.x) < absf(b.velocidade.x) * 0.24 and absf(d.x) > 10.0 and d.y > -29.0 and s._no_chao and not soltar.has("pular"):
			apertar("pular", true); soltar["pular"] = 16

func _golpe_em(alvo: Node2D) -> void:
	var d: float = alvo.global_position.x - sev().global_position.x
	if absf(d) > 30.0: _andar(int(signf(d)))
	else:
		_andar(int(signf(d)) if signf(d) != sev().olhar else 0)
		if signf(d) == sev().olhar and not soltar.has("lenco") and sev()._golpe_pausa <= 0.0:
			apertar("lenco", true); soltar["lenco"] = 3

## enfrenta o inimigo mais próximo da classe usando só esquiva e janela aberta
func _vencer(classe: String) -> String:
	var alvo: Node2D = null
	for i in get_tree().get_nodes_in_group("inimigo"):
		if i.get_script().get_global_name() == classe and (alvo == null or absf(i.global_position.x - sev().global_position.x) < absf(alvo.global_position.x - sev().global_position.x)): alvo = i
	if alvo == null: return _falha("vence=" + classe)
	var n := 0
	while is_instance_valid(alvo) and alvo.estado != {"Mandacaru": 3, "Sentinela": 5, "Corvo": 5}[classe]:
		var aberto: bool = alvo.estado == {"Mandacaru": 2, "Sentinela": 3, "Corvo": 3}[classe]
		_desviar_de_balas()
		var d: float = alvo.global_position.x - sev().global_position.x
		if aberto: _golpe_em(alvo)
		elif absf(d) > (90.0 if classe != "Corvo" else 60.0): _andar(int(signf(d)))
		elif classe == "Corvo" and alvo.estado == 1: _andar(-1 if alvo._marca.x > sev().global_position.x else 1)
		else: _andar(0)
		await quadro(); n += 1
		if n > 1500: return _falha("vence=" + classe)
	_andar(0)
	return ""

func _duelar() -> String:
	var c: Node2D = jogo.mundo.capitulo.coronel
	var n := 0
	while is_instance_valid(c) and c.marcas > 0:
		if not is_instance_valid(sev()) or sev().estado == 4:
			perdas += 1
			return "Severino caiu com o Coronel em %d marcas" % c.marcas
		var d: float = c.global_position.x - sev().global_position.x
		_desviar_de_balas()
		if c._aberto: _golpe_em(c)
		elif c.estado == 6:          # investida: salto por cima
			_andar(0)
			if absf(d) < 84.0 and signf(d) == -c.olhar and sev()._no_chao and not soltar.has("pular"):
				apertar("pular", true); soltar["pular"] = 22
		elif absf(d) < 120.0: _andar(-int(signf(d)) if absf(sev().global_position.x - 320.0) < 200.0 else 0)
		else: _andar(0)
		await quadro(); n += 1
		if n > 9000: return _falha("duelo")
	_andar(0)
	return ""

func _falha(p: String) -> String:
	var s := sev()
	var onde := "sala %s, tile (%.1f, %.1f)" % [jogo.mundo.sala.id, s.global_position.x / 16.0, s.global_position.y / 16.0] if s else "sem mundo"
	soltar_tudo()
	return "parou esperando '%s' em %s" % [p, onde]
