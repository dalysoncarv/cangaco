class_name Capitulo01 extends Node
## Acontecimentos de “A água que perdeu o nome”. O mundo só sabe disparar eventos; a história mora aqui.

var mundo: Mundo
var coronel: Coronel
var _marcos: Dictionary = {}      # apresentações já vistas nesta sessão

func ao_entrar(sala: Sala, entrada: String) -> void:
	coronel = null
	var f: Dictionary = Dados.fase(sala.fase())
	if not _marcos.has("sala" + sala.id):
		_marcos["sala" + sala.id] = true
		mundo.hud.mostrar_titulo("%d · %s" % [sala.fase(), str(f.get("nome", "")).to_upper()], sala.titulo)
	if sala.fase() >= 11: Jogo.marcar("luger")      # quem abre a fase pelo mapa também chega armado
	match sala.id:
		"10A":
			if Jogo.tem("maria_salva"): _festa_final.call_deferred(entrada)
		"11A":
			if Jogo.tem("maria_raptada"):
				Jogo.marcar("festa_parou")
				sala.festa = false
				Som.musica("fase11")
		"18B":
			_contar_matrizes()
		"19B":
			if Jogo.tem("sinal_aceso"): mundo.fundo.luzes = 1.0
		"20C":
			_verde.call_deferred(entrada)
		"02B":
			for t: Telha in sala.entidades("telha"):
				if t.silenciosa: t.pisada.connect(_telha_silenciosa)
		"03D":
			_arena()
		"02A":
			if entrada == "retorno" and Jogo.tem("agua") and not Jogo.tem("epilogo_visto"): _epilogo.call_deferred()

func ao_sair(de: String, para: String) -> void:
	var f1 := int(de.substr(0, 2))
	var f2 := int(para.substr(0, 2))
	if f2 == f1 + 1:
		Jogo.concluir_fase(f1)
		Jogo.abrir_acesso(f2)
		mundo.hud.avisar("Fase %d concluída · %s" % [f1, Jogo.formatar_tempo(float(Jogo.partida["tempo_fase"].get(str(f1), 0.0)))])

func falar_com(quem: String, depois: Callable) -> void:
	var f := Falas.escolher(quem, mundo.sala.id)
	if f.is_empty():
		depois.call()
		return
	mundo.abrir_falas(f.linhas, func() -> void:
		Jogo.partida["conversas"][f.id] = int(Jogo.partida["conversas"].get(f.id, 0)) + 1
		for m: String in f.get("marcar", []): Jogo.marcar(m)
		if str(f.get("evento", "")) != "": evento(str(f.evento), null)
		depois.call())

func evento(id: String, no: Node) -> void:
	match id:
		"folheto":
			mundo.conversar("folheto")
			_guardar()
		"pegou_moeda":
			mundo.hud.avisar("Moeda de feira")
			_guardar()
		"pegou_matriz" when mundo.sala.id == "18B":
			_guardar()
			_achou_matriz(no)
		"pegou_matriz":
			mundo.hud.avisar("Matriz de cordel")
			mundo.conversar("matriz_achada")
			_guardar()
		"pegou_coracao":
			mundo.hud.avisar("Fôlego recuperado")
		"bomba":
			mundo.tremer(1.5, 0.3)
			_guardar()
		"entregar_matriz":
			Jogo.partida["chapeu"] = "ouro"
			mundo.sev.atualizar_chapeu()
			mundo.hud.atualizar()
			Som.tocar("chapeu", 0.0, 0.0)
			mundo.hud.avisar("Chapéu de pesponto dourado")
			Efeito.estilhacos(mundo.sala, mundo.sev.centro() + Vector2(0, -16), Color("#FFD154"), 10, 80.0)
			_guardar()
		"comprar_remendo":
			Som.tocar("moeda")
			mundo.hud.avisar("Remendo de chita no lenço")
			_guardar()
		"cura":
			mundo.sev.curar(8)
			Som.tocar("descanso", -4.0)
			_guardar()
		"destravar_escada":
			Jogo.marcar("escada_aberta")
			Som.tocar("trava")
			mundo.hud.avisar("Escada da feira destravada")
			_guardar()
			mundo.trocar_sala("02A", "escada")
		"subir_escada":
			mundo.trocar_sala("02B", "escada")
		"descer_escada":
			mundo.trocar_sala("02A", "escada")
		"revanche":
			_revanche()
		"valvula":
			_guardar()
			await get_tree().create_timer(1.4, false).timeout
			if mundo.sev.no_controle(): mundo.conversar("gota")
		"sino":
			for s in mundo.sala.find_children("*", "Node2D", true, false):
				if s is Sino: s.tocar()
			mundo.tremer(1.5, 0.5)
			_guardar()
			await get_tree().create_timer(1.6, false).timeout
			if mundo.sev.no_controle(): mundo.conversar("eco")
		"abrir_comporta":
			_abrir_comporta()
		"ver_creditos":
			Jogo.concluir_fase(20 if Jogo.tem("chefao_senhor") else 16 if Jogo.tem("maria_salva") else 10)
			_guardar()
			Jogo.creditos_final = true
			Jogo.ir_para("res://interfaces/titulo/creditos.tscn")
		"ir_para_a_serra":
			Jogo.marcar("ato4")
			Jogo.abrir_acesso(17)
			_guardar()
			# quem já andou no último ato volta para onde parou
			var ate := str(Jogo.partida["sala_avancada"])
			mundo.trocar_sala(ate if ate > "17A" else "17A", "inicio")
		"arco":
			Som.tocar("trava")
			mundo.tremer(2.5, 0.4)
			mundo.hud.avisar({"arco1": "Arco de Zefa Canoeira aberto", "arco2": "Arco de Rosa Poceira aberto", "arco3": "Arco de Lia da Lata aberto"}.get(str(no.marca), "Arco aberto"))
			_guardar()
		"sinal":
			_sinal()
		"venceu_a19": _fala_depois([["severino", "Guarda nenhum mais. Agora é só acender o fogo."]])
		"arena_a19": _fala_de_arena([["capanga", "A torre é do Patrão! Aqui em cima só sobe quem tem carimbo!"], ["severino", "Carimbo eu não tenho. Tenho pressa."]])
		"arena_a11": _fala_de_arena([["capanga", "Alto lá! Daqui ninguém passa. Ordem do Bigode."], ["severino", "Então sai da frente, que eu estou com pressa."]])
		"arena_a12": _fala_de_arena([["maria", "Severino, cuidado! Eles estão em cima das pedras!"], ["capanga", "Moça bonita fica na jaula. Cabra teimoso fica na poeira."]])
		"arena_a13": _fala_de_arena([["capanga", "Você pulou em cima do TREM?"], ["severino", "Eu pularia em cima da lua."]])
		"arena_a14": _fala_de_arena([["capanga", "O patrão mandou fechar a garganta. A sua também."], ["maria", "Joga a dinamite de volta neles!"]])
		"arena_a15": _fala_de_arena([["capanga", "Ninguém entra no casarão sem convite!"], ["severino", "Meu convite está preso naquela jaula."]])
		"duelo":
			_apresentar_duelo()
		_:
			if id != "": push_warning("Evento sem tratamento: %s" % id)

func _fala_de_arena(linhas: Array) -> void:
	var chave := "arena_" + mundo.sala.id
	if _marcos.has(chave): return              # quem tenta de novo não relê a conversa
	_marcos[chave] = true
	await get_tree().create_timer(0.7, false).timeout      # a câmera chega antes da conversa
	if mundo.sev.no_controle() and mundo.sala.id == chave.right(3): mundo.abrir_falas(linhas)

func _fala_depois(linhas: Array) -> void:
	await get_tree().create_timer(1.3, false).timeout
	if mundo.sev.no_controle() and not Jogo.em_conversa: mundo.abrir_falas(linhas)

# ------------------------------------------------------------------ último ato
const MATRIZES := {"mz1": "Zefa Canoeira", "mz2": "Rosa Poceira", "mz3": "Lia da Lata"}
func _contar_matrizes() -> int:
	var n := 0
	for k: String in MATRIZES: if Jogo.tem(k): n += 1
	if n == 3: Jogo.marcar("matrizes_originais")
	return n

func _achou_matriz(no: Node) -> void:
	var nome: String = MATRIZES.get(str(no.marca), "")
	var n := _contar_matrizes()
	mundo.hud.avisar("Matriz original  %d de 3" % n)
	var linhas: Array = [["", "Uma matriz de madeira, com o nome ao contrário: %s." % nome]]
	if no.marca == "mz3": linhas.append(["severino", "Lia da Lata... É a minha mãe. Ela derramava a metade da água pra ver se nascia rio."])
	elif no.marca == "mz1": linhas.append(["severino", "Zefa Canoeira. Essa atravessava gente quando aqui ainda tinha rio."])
	else: linhas.append(["severino", "Rosa Poceira. Dizem que ela achava água só de escutar o chão."])
	if n == 3: linhas.append(["severino", "Três nomes, três comportas. Agora eu sei como chamar cada uma."])
	mundo.abrir_falas(linhas, func() -> void:
		if n == 3:
			Som.tocar("trava")
			mundo.hud.avisar("A saída da mina abriu  →"))

## o farol acende e as vilas respondem, uma por uma
func _sinal() -> void:
	mundo.sev.entrar_cena(0.0)
	_guardar()
	Som.musica("", 0.6)
	await get_tree().create_timer(1.2, false).timeout
	var tw := create_tween()
	tw.tween_property(mundo.fundo, "luzes", 1.0, 3.6)
	for i in 5:
		Som.tocar("vila_responde", -2.0 - i, 0.12)
		await get_tree().create_timer(0.72, false).timeout
	Som.musica("resolucao", 0.4)
	mundo.abrir_falas([
		["severino", "Uma luz na Feira... outra no Arraial... olha lá, até a serra respondeu!"],
		["", "No horizonte, uma por uma, as vilas acendem suas fogueiras. O sertão inteiro viu o sinal."],
		["severino", "Agora ele sabe que eu vou. E sabe que eu não vou sozinho."]], func() -> void:
			Som.musica("fase19")
			mundo.sev.sair_cena()
			mundo.hud.avisar("Para o horizonte  →"))

func _verde(entrada: String) -> void:
	if entrada != "inicio" or Jogo.tem("verde_visto"): return
	Jogo.marcar("verde_visto")
	_guardar()
	mundo.sev.entrar_cena(0.0)
	await get_tree().create_timer(1.6, false).timeout
	mundo.abrir_falas([
		["", "Três dias depois. A água desceu os três canais e ninguém dormiu, de tanto escutar."],
		["severino", "Então era assim que ela via, quando derramava a metade."]], func() -> void:
			mundo.sev.sair_cena()
			mundo.hud.avisar("Dê uma volta. Maria está te esperando  →"))

func _festa_final(entrada: String) -> void:
	if entrada != "festa" or Jogo.tem("final_visto"): return
	Jogo.marcar("final_visto")
	_guardar()
	await get_tree().create_timer(2.2, false).timeout
	if mundo.sala and mundo.sala.id == "10A": mundo.hud.avisar("A festa voltou! Fale com Maria.")

func _guardar() -> void:
	Salvar.gravar(Jogo.partida)

func _telha_silenciosa() -> void:
	for c in mundo.sala.find_children("*", "Area2D", true, false):
		if c is Coletavel and c.tipo == "matriz": c.revelar()

# ------------------------------------------------------------------ duelo
func _arena() -> void:
	mundo.camera_fixa = Vector2(320, 184)
	for c in mundo.sala.find_children("*", "Node2D", true, false):
		if c is Coronel: coronel = c
	if Jogo.tem("coronel_vencido"):
		Som.musica("pena_sobre_pedra" if Jogo.tem("agua") else "")
		return
	coronel.marca_perdida.connect(func(n: int) -> void: mundo.hud.mostrar_chefe(true, n, Coronel.MARCAS))
	coronel.vencido.connect(_coronel_vencido)
	if Jogo.tem("coronel_apresentado"): _iniciar_duelo.call_deferred()

func _apresentar_duelo() -> void:
	if Jogo.tem("coronel_vencido") or coronel == null or coronel.estado != Coronel.E.ESPERA or Jogo.tem("coronel_apresentado"): return
	coronel.sprite.play("fala")
	mundo.conversar("coronel_entrada", _iniciar_duelo)

func _iniciar_duelo() -> void:
	Jogo.marcar("coronel_apresentado")
	if coronel == null or not is_instance_valid(coronel): return
	mundo.hud.mostrar_chefe(true, coronel.marcas, Coronel.MARCAS)
	coronel.comecar()

func _coronel_vencido() -> void:
	Jogo.marcar("coronel_vencido")
	Jogo.partida["vida"] = mundo.sev.vida
	_guardar()                      # daqui em diante, sair e voltar retoma na trava
	mundo.hud.mostrar_chefe(false)
	Som.musica("", 0.25)
	Som.tocar("coronel_cai", 0.0, 0.0, true)
	mundo.tremer(4.0, 0.4)
	mundo.sev.protegido = 2.0
	var c := coronel
	await get_tree().create_timer(1.5, false).timeout
	if not is_instance_valid(c): return
	c.render_se()
	if mundo.sev.estado != Severino.Estado.MORTO: mundo.conversar("coronel_fim")

## Depois da história, o duelo pode ser repetido como treino, sem prêmio e sem mexer no progresso.
func _revanche() -> void:
	if coronel == null or coronel.estado != Coronel.E.RENDIDO: return
	if not coronel.marca_perdida.has_connections():
		coronel.marca_perdida.connect(func(n: int) -> void: mundo.hud.mostrar_chefe(true, n, Coronel.MARCAS))
		coronel.vencido.connect(func() -> void:
			mundo.hud.mostrar_chefe(false)
			Som.musica("")
			await get_tree().create_timer(1.4, false).timeout
			if is_instance_valid(coronel): coronel.render_se()
			mundo.hud.avisar("Treino vencido"))
	Som.musica("ferro_sem_dono")
	coronel.levantar()
	mundo.hud.mostrar_chefe(true, Coronel.MARCAS, Coronel.MARCAS)

func _abrir_comporta() -> void:
	mundo.sev.entrar_cena(0.0)
	_guardar()
	for c in mundo.sala.find_children("*", "Node2D", true, false):
		if c is Comporta: c.abrir()
	Som.musica("resolucao", 0.2)
	await get_tree().create_timer(4.2, false).timeout
	Jogo.marcar("chapa_cobre")
	Som.tocar("item")
	mundo.hud.avisar("Chapa de cobre raspada")
	_guardar()
	await get_tree().create_timer(1.2, false).timeout
	mundo.sev.sair_cena()
	mundo.conversar("chapa", func() -> void:
		Jogo.concluir_fase(3)
		_guardar()
		mundo.trocar_sala("02A", "retorno"))

func _epilogo() -> void:
	mundo.sev.entrar_cena(0.0)
	await get_tree().create_timer(1.6, false).timeout
	mundo.sev.entrar_cena(70.0)
	await get_tree().create_timer(1.5, false).timeout
	mundo.sev.entrar_cena(0.0)
	await get_tree().create_timer(0.5, false).timeout
	mundo.sev.sair_cena()
	mundo.conversar("epilogo_com_nome" if Jogo.tem("matriz_entregue") else "epilogo", func() -> void:
		Jogo.marcar("epilogo_visto")
		Jogo.partida["sala"] = "02A"
		Jogo.partida["entrada"] = "retorno"
		_guardar()
		Jogo.creditos_final = true
		Jogo.ir_para("res://interfaces/titulo/creditos.tscn"))
