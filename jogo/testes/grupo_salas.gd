extends RefCounted
## Ligações entre salas nos dois sentidos, andando; pontos de entrada seguros; dispositivo trocado no meio da conversa.
var t: SceneTree
func rodar(t_: SceneTree) -> void:
	t = t_
	await _voltas()
	await _entradas()
	await _dispositivos()
	await _dois_moradores()

func _voltas() -> void:
	var r: Array = []
	for par: Array in [["01B", "01A"], ["01C", "01B"], ["01D", "01C"], ["02A", "01D"], ["02B", "02A"], ["02C", "02B"], ["02D", "02C"], ["03A", "02D"], ["03B", "03A"], ["03C", "03B"]]:
		await t.abrir(par[0], "inicio", ["sino", "matriz_encontrada"])
		t.apertar("esquerda")
		var foi: bool = await t.esperar(func() -> bool: return t.jogo.mundo.sala.id == par[1] and not t.jogo.mundo.ocupado, 200)
		t.apertar("esquerda", false)
		await t.fisica(20)
		var firme: bool = t.jogo.mundo.sev._no_chao
		t.apertar("direita")
		var voltou: bool = await t.esperar(func() -> bool: return t.jogo.mundo.sala.id == par[0] and not t.jogo.mundo.ocupado, 260)
		t.apertar("direita", false)
		if not (foi and firme and voltou): r.append("%s↔%s foi %s firme %s voltou %s" % [par[0], par[1], foi, firme, voltou])
	t.conferir("dez passagens andadas nos dois sentidos", r.is_empty(), r)

func _entradas() -> void:
	var r: Array = []
	for id: String in ["01A", "01B", "01C", "01D", "02A", "02B", "02C", "02D", "03A", "03B", "03C", "03D"]:
		var cena: Node = load(t.dados.caminho_sala(id)).instantiate()
		var entradas: Array = cena.entradas.keys()
		cena.free()
		for e: String in entradas:
			if id == "02A" and e == "retorno": continue
			await t.abrir(id, e, ["coronel_vencido", "coronel_apresentado"])
			var s: Severino = t.jogo.mundo.sev
			await t.fisica(150)
			if t.jogo.mundo.sala.id != id or s.vida < 8 or not s._no_chao: r.append("%s/%s vida %d chão %s" % [id, e, s.vida, s._no_chao])
	t.conferir("toda entrada é segura por 2,5 s parado", r.is_empty(), r)

func _botao(b: JoyButton) -> void:
	for v: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = v
		Input.parse_input_event(e)
		await t.process_frame
		await t.process_frame

func _dispositivos() -> void:
	await t.abrir("02A")
	var n: Node2D = t.morador("ronaldo")
	t.jogo.mundo.sev.global_position = n.global_position + Vector2(-14, -2)
	await t.fisica(12)
	await _botao(JOY_BUTTON_Y)
	var abriu: bool = await t.esperar(func() -> bool: return t.jogo.em_conversa, 30)
	var controle: bool = t.config.usando_controle and t.config.rotulo("interagir") == "Y"
	for i in 6: await t.fisica(4)
	await t.tecla(KEY_E)
	var teclado: bool = not t.config.usando_controle and t.config.rotulo("interagir") == "E"
	await _botao(JOY_BUTTON_A)
	# interrompe e retoma
	await t.tecla(KEY_ESCAPE)
	await t.esperar(func() -> bool: return not t.jogo.em_conversa, 60)
	await t.fisica(6)
	var saiu: bool = not t.paused and not t.jogo.mundo.pausa.aberta and t.jogo.mundo.sev.no_controle()
	var de_novo: bool = await t.falar("ronaldo")
	t.conferir("controle e teclado alternam na mesma conversa; pular e retomar funciona", abriu and controle and teclado and saiu and de_novo, "abriu %s, Y %s, E %s, saiu %s, retomou %s" % [abriu, controle, teclado, saiu, de_novo])

func _dois_moradores() -> void:
	await t.abrir("02A", "inicio", ["sino"])
	var a: Node2D = t.morador("ronaldo")
	var b: Node2D = t.morador("antonio")
	b.set_physics_process(false)
	b.global_position = a.global_position + Vector2(24, 0)
	t.jogo.mundo.sev.global_position = a.global_position + Vector2(8, -2)
	await t.fisica(12)
	var n0: int = t.jogo.partida["conversas"].size()
	t.apertar("interagir"); await t.fisica(2); t.apertar("interagir", false)
	var leu: bool = await t.ler_conversa()
	t.conferir("dois moradores próximos: só uma conversa abre", leu and t.jogo.partida["conversas"].size() == n0 + 1 and not t.jogo.em_conversa, t.jogo.partida["conversas"].keys())
