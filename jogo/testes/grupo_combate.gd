extends RefCounted
## Ataques reais acertando, morte e repetição em cada etapa, limpeza de projéteis e prêmios sem duplicar.
var t: SceneTree
func rodar(t_: SceneTree) -> void:
	t = t_
	await _inimigos()
	for marcas: int in [6, 4, 2]: await _morre_na_etapa(marcas)
	await _premios()

func _inimigos() -> void:
	for q: Array in [["Mandacaru", "01C", 60.0], ["Sentinela", "02C", 110.0], ["Corvo", "03A", 40.0]]:
		await t.abrir(q[1])
		var s: Severino = t.jogo.mundo.sev
		var i: Node2D = null
		for n in t.get_nodes_in_group("inimigo"):
			if n.get_script().get_global_name() == q[0] and (i == null or n.global_position.x < i.global_position.x): i = n
		var v := s.vida
		var levou := false
		for lado: float in [-1.0, 1.0, -0.6, 0.6]:      # se uma cobertura protege aquele ponto, tenta outro
			s.global_position = i.global_position + Vector2(q[2] * lado, -8)
			s.velocity = Vector2.ZERO
			levou = await t.esperar(func() -> bool: return s.vida < v, 420)
			if levou: break
		var perto := s.estado
		t.conferir("ataque de %s é real e tira um coração" % q[0], levou and s.vida == v - 2, "vida %d → %d" % [v, s.vida])

func _morre_na_etapa(marcas: int) -> void:
	await t.abrir("03D", "inicio", ["coronel_apresentado"])
	await t.fisica(8)
	var m: Mundo = t.jogo.mundo
	var c: Coronel = m.capitulo.coronel
	m.sev.protegido = 9999.0
	while c.marcas > marcas:
		await t.esperar(func() -> bool: return c._aberto, 1500)
		c.receber_golpe(c.global_position, Vector2.RIGHT)
		await t.fisica(2)
	var etapa := c.etapa
	# deixa cada padrão da etapa acontecer uma vez
	var vistos: Dictionary = {}
	for i in 1500:
		if c.estado == Coronel.E.MIRA: vistos[c._altura] = true
		elif c.estado == Coronel.E.INVESTIDA: vistos["investida"] = true
		if vistos.size() >= [1, 2, 4][etapa - 1]: break
		await t.physics_frame
	m.sev.vida = 2
	m.sev.protegido = 0.0
	m.sev.global_position.x = 320.0      # fora das coberturas: parado no centro, todo padrão precisa alcançar
	var t0 := 0
	var morreu: bool = await t.esperar(func() -> bool: return m.sev.estado == Severino.Estado.MORTO, 1500)
	while morreu and t0 < 300 and not (m.sev.no_controle() and not m.ocupado):
		t0 += 1
		await t.physics_frame
	await t.fisica(3)
	c = m.capitulo.coronel
	var novo := is_instance_valid(c) and c.marcas == 6 and c.etapa == 1 and m.sev.vida == 8 and t.get_nodes_in_group("projetil").is_empty()
	t.conferir("etapa %d: padrões %s, cair e recomeçar o duelo limpo" % [etapa, vistos.keys()], morreu and novo and vistos.size() >= [1, 2, 4][etapa - 1], "controle de volta em %.2f s" % (t0 / 60.0))

func _premios() -> void:
	var dup: Array = []
	for q: Array in [["01D", "moeda_feira"], ["01C", "moeda_feira"], ["01B", "moeda_feira"], ["02B", "matriz_encontrada"]]:
		await t.abrir(q[0], "inicio", [q[1]])
		for n in t.jogo.mundo.sala.find_children("*", "Area2D", true, false):
			if n.get_script() and n.get_script().get_global_name() == "Coletavel" and n.tipo in ["moeda", "matriz"] and n.is_visible_in_tree() and n.monitoring: dup.append(q[0] + " " + n.tipo)
	t.conferir("moeda e matriz recolhidas não reaparecem", dup.is_empty(), dup)
