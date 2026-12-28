extends RefCounted
## Conversas, missão nas duas ordens e ignorada, compra única, chapéu, atalho, duelo e epílogo.
var t: SceneTree
func rodar(t_: SceneTree) -> void:
	t = t_
	await _conversas()
	await _missao("pedido antes da matriz", true)
	await _missao("matriz antes do pedido", false)
	await _compra()
	await _escada()
	await _duelo()
	await _epilogo(true)
	await _epilogo(false)

func conta(id: String) -> int: return int(t.jogo.partida["conversas"].get(id, 0))

func _conversas() -> void:
	var r: Array = []
	for q: Array in [["antonio", "01A", []], ["celina", "01D", []], ["maria", "02A", []], ["ze", "02A", []], ["ronaldo", "02A", []], ["maria", "02C", ["valvula_bica"]], ["padre", "02D", []], ["maria", "03C", []],
		["celina", "02A", ["agua"]], ["antonio", "02A", ["agua", "sino"]], ["maria", "02A", ["agua"]], ["ze", "02A", ["agua"]], ["ronaldo", "02A", ["agua"]], ["padre", "02A", ["agua"]]]:
		await t.abrir(q[1], "inicio", q[2])
		var n: int = t.jogo.partida["conversas"].size()
		var falou: bool = await t.falar(q[0])
		await t.fisica(4)
		if not falou or t.jogo.partida["conversas"].size() <= n or t.paused or not t.jogo.mundo.sev.no_controle(): r.append("%s em %s %s" % q)
	t.conferir("seis moradores conversam e devolvem o controle, antes e depois da água", r.is_empty(), r)

func _missao(nome: String, pede_antes: bool) -> void:
	await t.abrir("02A")
	if pede_antes: await t.falar("ze")
	t.jogo.marcar("matriz_encontrada")
	await t.falar("ze")
	await t.fisica(4)
	var p: Dictionary = t.jogo.partida
	var deu: bool = t.jogo.tem("matriz_entregue") and str(p.chapeu) == "ouro" and t.jogo.tem("missao_ze")
	# recarrega do disco, como em outro dia
	t.jogo.partida = t.salvar.ler()
	await t.abrir_atual("02A")
	var sf: String = t.jogo.mundo.sev.sprite.get_meta("chapeu")
	var veste := sf.contains("ouro")
	await t.falar("ze")
	var de_novo := conta("ze_entrega") + conta("ze_entrega_direta")
	t.conferir("missão com " + nome, deu and veste and de_novo == 1, "entregue %s, chapéu após recarga %s, entregas %d" % [deu, veste, de_novo])

func _compra() -> void:
	await t.abrir("02A")
	await t.falar("ronaldo")
	await t.falar("ronaldo")
	var sem: bool = not t.jogo.tem("remendo_comprado")
	t.jogo.marcar("moeda_feira")
	await t.falar("ronaldo")
	var comprou: bool = t.jogo.tem("remendo_comprado")
	await t.falar("ronaldo")
	await t.falar("ronaldo")
	t.conferir("remendo só com moeda e uma única vez", sem and comprou and conta("ronaldo_troca") == 1, "trocas %d" % conta("ronaldo_troca"))
	await t.abrir("02A", "inicio", ["agua", "moeda_feira"])
	await t.falar("ronaldo")
	t.conferir("remendo ainda à venda depois do duelo", t.jogo.tem("remendo_comprado"))

func _escada() -> void:
	await t.abrir("02B")
	t.jogo.mundo.evento("destravar_escada")
	await t.esperar(func() -> bool: return t.jogo.mundo.sala.id == "02A" and not t.jogo.mundo.ocupado)
	await t.fisica(10)
	var desceu: bool = t.jogo.mundo.sala.id == "02A"
	t.jogo.mundo.evento("subir_escada")
	await t.esperar(func() -> bool: return t.jogo.mundo.sala.id == "02B" and not t.jogo.mundo.ocupado)
	t.conferir("atalho da escada liga o telhado e a feira sem a missão", desceu and t.jogo.mundo.sala.id == "02B" and t.salvar.ler().marcas.get("escada_aberta", false) and not t.jogo.tem("matriz_entregue"))

func _duelo() -> void:
	await t.abrir("03D", "inicio", ["coronel_apresentado"])
	await t.fisica(10)
	var c: Coronel = t.jogo.mundo.capitulo.coronel
	c.receber_golpe(t.jogo.mundo.sev.centro(), Vector2.RIGHT)
	t.conferir("Coronel fechado não perde marca", c.marcas == 6, c.marcas)
	var etapas: Array = []
	var erros: Array = []
	t.jogo.mundo.sev.protegido = 9999.0
	for alvo in range(5, -1, -1):
		var abriu: bool = await t.esperar(func() -> bool: return c._aberto, 1500)
		if not abriu: erros.append("não abriu com %d" % c.marcas); break
		c.receber_golpe(c.global_position + Vector2(-20, -20), Vector2.RIGHT)
		var m := c.marcas
		c.receber_golpe(c.global_position + Vector2(-20, -20), Vector2.RIGHT)
		if c.marcas != m or m != alvo: erros.append("marcas %d, esperado %d" % [c.marcas, alvo])
		if not c.etapa in etapas: etapas.append(c.etapa)
		await t.fisica(4)
	t.conferir("três etapas, uma marca por abertura", erros.is_empty() and etapas == [1, 2, 3], "%s %s" % [etapas, erros])
	var salvou: bool = await t.esperar(func() -> bool: return bool(t.salvar.ler().get("marcas", {}).get("coronel_vencido", false)), 200)
	# sai antes da trava e volta
	t.jogo.partida = t.salvar.ler()
	await t.abrir_atual("03D")
	c = t.jogo.mundo.capitulo.coronel
	var rendido := c.estado == Coronel.E.RENDIDO
	var trava: Node = null
	for n in t.get_nodes_in_group("interagivel"):
		if n.pode_interagir() and not n is Npc and absf(n.global_position.x - 23.0 * 16.0) < 40.0: trava = n
	t.conferir("sair antes da trava e voltar: vitória guardada e trava livre", salvou and rendido and trava != null, "salvou %s, rendido %s, trava %s" % [salvou, rendido, trava != null])

func _epilogo(com_nome: bool) -> void:
	var marcas := ["agua", "coronel_vencido", "coronel_apresentado", "chapa_cobre"]
	if com_nome: marcas.append_array(["matriz_encontrada", "matriz_entregue"])
	await t.abrir("02A", "retorno", marcas)
	var leu: bool = await t.ler_conversa()
	var cred: bool = await t.esperar(func() -> bool: return t.current_scene is Creditos and not t.jogo.trocando, 600)
	await t.esperar(func() -> bool: return false, 40)
	await t.tecla(KEY_ESCAPE)
	var volta: bool = await t.esperar(func() -> bool: return t.jogo.mundo != null and t.jogo.mundo.sala != null and not t.jogo.trocando, 600)
	await t.fisica(200)
	var livre: bool = volta and t.jogo.mundo.sala.id == "02A" and t.jogo.mundo.sev.no_controle() and not t.jogo.em_conversa
	t.conferir("epílogo %s → créditos → feira com controle, sem repetir" % ("com o nome impresso" if com_nome else "com a missão ignorada"), leu and cred and livre, "leu %s, créditos %s, livre %s" % [leu, cred, livre])
