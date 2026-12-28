extends SceneTree
## Bateria oficial. Devolve código de saída 0 só se tudo passar.
## Uso: godot --headless --path jogo --fixed-fps 60 --script res://testes/executar.gd [-- estrutura fisica saves historia menus]
## Usa pasta de saves e arquivo de preferências próprios: nunca toca no progresso do jogador.

const GRUPOS := ["estrutura", "fisica", "saves", "historia", "salas", "combate", "menus", "novas_cenario", "novas_inimigos_a", "novas_inimigos_b", "novas_ida_a", "novas_ida_b", "novas_ida_c", "novas_resto", "novas_chefes", "novas_inimigos_c", "novas_inimigos_d", "novas_ida_d", "novas_ida_e", "novas_ida_f", "novas_arenas_a", "novas_arenas_b", "novas_rapto", "novas_final", "fim_escudo", "novas_inimigos_e", "novas_inimigos_f", "novas_inimigos_g", "novas_ida_g", "novas_ida_h", "novas_ida_i", "novas_arenas_c", "fim_santa", "fim_senhor", "fim_mina", "fim_torre", "fim_historia"]
var jogo: Node
var salvar: Node
var config: Node
var som: Node
var dados: Node
var ok := 0
var falhas: Array[String] = []
var grupo := ""

func _initialize() -> void:
	await process_frame
	jogo = root.get_node("Jogo")
	salvar = root.get_node("Salvar")
	config = root.get_node("Config")
	som = root.get_node("Som")
	dados = root.get_node("Dados")
	jogo.pausar_sem_foco = false
	var pedidos := OS.get_cmdline_user_args()
	for g: String in GRUPOS:
		if not pedidos.is_empty() and not g in pedidos: continue
		grupo = g
		salvar.pasta = "user://testes_%s/" % g
		config.arquivo = "user://testes_%s.cfg" % g
		_limpar()
		jogo.partida = salvar.partida_nova()
		var t := Time.get_ticks_msec()
		var roteiro: GDScript = load("res://testes/grupo_%s.gd" % g.get_slice("_", 0))
		if roteiro == null or not roteiro.can_instantiate():
			conferir("roteiro de teste compila", false)      # sem isto o processo ficava parado para sempre
			continue
		await roteiro.new().rodar(self)
		soltar_tudo()
		print("--- %s: %d ms" % [g, Time.get_ticks_msec() - t])
	print("RESULTADO: %d aprovados, %d falharam" % [ok, falhas.size()])
	for f in falhas: print("  FALHOU  ", f)
	quit(1 if falhas else 0)

func _limpar() -> void:
	var d := DirAccess.open(salvar.pasta)
	if d:
		for f in d.get_files(): d.remove(f)
	if FileAccess.file_exists(config.arquivo): DirAccess.remove_absolute(ProjectSettings.globalize_path(config.arquivo))

func conferir(nome: String, passou: bool, info: Variant = "") -> void:
	var detalhe := "" if info is Array and info.is_empty() else str(info)
	if passou: ok += 1
	else: falhas.append("%s · %s · %s" % [grupo, nome, detalhe])
	print("%s  %s · %s%s" % ["APROVADO" if passou else "FALHOU  ", grupo, nome, ("  (%s)" % detalhe) if detalhe != "" else ""])

# ------------------------------------------------------------------ comandos
func apertar(a: String, v := true) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = v
	Input.parse_input_event(e)

func soltar_tudo() -> void:
	for a: String in config.ACOES: apertar(a, false)

func tecla(k: Key) -> void:
	for v: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = v
		Input.parse_input_event(e)
		await process_frame
		await process_frame

func fisica(n := 1) -> void:
	for i in n: await physics_frame

func esperar(cond: Callable, limite := 600) -> bool:
	for i in limite:
		if cond.call(): return true
		await process_frame
	return false

# ------------------------------------------------------------------ mundo
func abrir(sala: String, entrada := "inicio", marcas: Array = []) -> Node:
	jogo.partida = salvar.partida_nova()
	for m: String in marcas: jogo.partida.marcas[m] = true
	return await abrir_atual(sala, entrada)

func abrir_atual(sala: String, entrada := "inicio") -> Node:
	jogo.sala_atual = sala
	jogo.entrada_atual = entrada
	jogo.em_conversa = false
	paused = false
	change_scene_to_file("res://scripts/mundo.tscn")
	await process_frame
	await esperar(func() -> bool: return jogo.mundo != null and jogo.mundo.sala != null and jogo.mundo.sala.id == sala and not jogo.trocando)
	await fisica(6)
	return jogo.mundo

func ler_conversa(limite := 4000) -> bool:
	if not await esperar(func() -> bool: return jogo.em_conversa, 300): return false
	for i in limite:
		if not jogo.em_conversa: return true
		apertar("interagir", true)
		await process_frame
		await process_frame
		apertar("interagir", false)
		await process_frame
		await process_frame
	return false

func morador(quem: String) -> Node2D:
	for n in jogo.mundo.sala.find_children("*", "Node2D", true, false):
		# sem citar a classe: este arquivo é compilado antes de os autoloads existirem
		if n.get_script() and n.get_script().get_global_name() == "Npc" and n.quem == quem and n.is_visible_in_tree() and n.pode_interagir(): return n
	return null

func falar(quem: String) -> bool:
	var n := morador(quem)
	if n == null: return false
	for tentativa in 40:
		jogo.mundo.sev.global_position = n.global_position + Vector2(-14, -2)
		jogo.mundo.sev.velocity = Vector2.ZERO
		await fisica(5)
		if jogo.mundo.alvo_interacao == n and jogo.mundo.sev._no_chao: break
	apertar("interagir", true)
	await fisica(2)
	apertar("interagir", false)
	return await ler_conversa()
