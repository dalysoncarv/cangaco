extends Node
## Estado da partida, fluxo entre telas e transições.

signal marca_mudou(id: String)

const MUNDO := "res://scripts/mundo.tscn"
const TITULO := "res://interfaces/titulo/titulo.tscn"

var partida: Dictionary = {}
var mundo: Node = null           # Mundo ativo, se houver
var revisitando := 0             # fase aberta pela seleção (0 = campanha)
var sala_atual := "01A"          # onde Severino está agora
var entrada_atual := "inicio"
var em_conversa := false
var trocando := false
var pausar_sem_foco := true       # os testes desligam
var creditos_final := false       # créditos abertos pelo fim do capítulo
var _cortina: ColorRect
var _camada: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	partida = Salvar.partida_nova()
	_camada = CanvasLayer.new()
	_camada.layer = 90
	add_child(_camada)
	_cortina = ColorRect.new()
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/cortina.gdshader")
	_cortina.material = m
	_camada.add_child(_cortina)
	_definir_cortina(0.0)

func _definir_cortina(v: float) -> void:
	(_cortina.material as ShaderMaterial).set_shader_parameter("progresso", v)
	_cortina.visible = v > 0.001

func fechar_cortina(t := 0.22) -> void:
	var tw := create_tween()
	tw.tween_method(_definir_cortina, 0.0, 1.0, t)
	await tw.finished

func abrir_cortina(t := 0.25) -> void:
	var tw := create_tween()
	tw.tween_method(_definir_cortina, 1.0, 0.0, t)
	await tw.finished

func ir_para(cena: String) -> void:
	if trocando:
		return
	trocando = true
	await fechar_cortina()
	get_tree().paused = false
	em_conversa = false
	get_tree().change_scene_to_file(cena)
	await get_tree().process_frame
	await get_tree().process_frame
	trocando = false
	abrir_cortina()

# --- marcas do mundo --------------------------------------------------------
func tem(id: String) -> bool:
	return bool((partida.marcas as Dictionary).get(id, false))

func marcar(id: String, valor := true) -> void:
	if tem(id) == valor:
		return
	partida.marcas[id] = valor
	marca_mudou.emit(id)

## condição textual usada em falas e objetos: "agua & !matriz_entregue"
func condicao(expr: String) -> bool:
	if expr.strip_edges() == "":
		return true
	for termo in expr.split("&"):
		var t := termo.strip_edges()
		if t.begins_with("!"):
			if tem(t.substr(1)): return false
		elif not tem(t): return false
	return true

# --- partida ----------------------------------------------------------------
func novo_jogo() -> void:
	partida = Salvar.partida_nova()
	revisitando = 0
	sala_atual = str(partida.sala)
	entrada_atual = str(partida.entrada)
	Salvar.gravar(partida)
	ir_para(MUNDO)

func continuar() -> bool:
	var d := Salvar.ler()
	if d.is_empty():
		return false
	partida = d
	revisitando = 0
	sala_atual = str(partida.sala)
	entrada_atual = str(partida.entrada)
	ir_para(MUNDO)
	return true

## Revisita uma fase aberta. "Continuar" ainda volta ao ponto mais avançado da campanha.
func abrir_fase(numero: int) -> void:
	var d := Salvar.ler()
	if not d.is_empty():
		partida = d
	revisitando = numero
	partida["tempo_fase"][str(numero)] = 0.0
	partida["vida"] = 8
	sala_atual = "%02dA" % numero
	entrada_atual = "inicio"
	ir_para(MUNDO)

func salvar_sala(sala: String, entrada: String) -> void:
	sala_atual = sala
	entrada_atual = entrada
	if revisitando > 0 and sala > str(partida["sala_avancada"]):
		revisitando = 0           # passou do ponto mais avançado: volta a ser campanha
	if sala > str(partida["sala_avancada"]):
		partida["sala_avancada"] = sala
	if revisitando == 0:
		partida["sala"] = sala
		partida["entrada"] = entrada
	Salvar.gravar(partida)

func abrir_acesso(fase: int) -> void:
	if not fase in partida["fases_abertas"]:
		partida["fases_abertas"].append(fase)

func concluir_fase(fase: int) -> void:
	if not fase in partida["fases_concluidas"]:
		partida["fases_concluidas"].append(fase)
	var chave := str(fase)
	var t := float(partida["tempo_fase"].get(chave, 0.0))
	var melhor := float(partida["melhor_tempo"].get(chave, 0.0))
	if t > 1.0 and (melhor <= 0.0 or t < melhor):
		partida["melhor_tempo"][chave] = t

static func formatar_tempo(t: float) -> String:
	var c := int(t * 100.0)
	return "%02d:%02d.%02d" % [c / 6000, (c / 100) % 60, c % 100]

## Saída única: botão Sair e fechar da janela.
func sair() -> void:
	Som.silenciar()
	for i in 4: await get_tree().process_frame
	get_tree().quit()

func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_WM_CLOSE_REQUEST: sair()
