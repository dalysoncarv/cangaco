extends Node
## Preferências do jogador: vídeo, áudio, acessibilidade e comandos. Gravadas em user://settings.cfg.

signal mudou
signal dispositivo_mudou

const ARQUIVO := "user://settings.cfg"
const ACOES: Array[String] = ["esquerda", "direita", "cima", "baixo", "pular", "dash", "lenco", "atirar", "interagir", "pausar", "reiniciar"]
const NOMES_ACOES := {
	"esquerda": "Andar à esquerda", "direita": "Andar à direita", "cima": "Mirar para cima", "baixo": "Mirar para baixo",
	"pular": "Pular", "dash": "Dash", "lenco": "Usar o lenço", "atirar": "Atirar", "interagir": "Conversar / examinar", "pausar": "Pausar", "reiniciar": "Recomeçar sala",
}
const RESOLUCOES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(2880, 1800), Vector2i(3840, 2160)]
const PADRAO := {
	"resolucao": 0, "tela_cheia": false, "vsync": true, "brilho": 1.0, "contraste": 1.0, "escala": 0,
	"volume_geral": 1.0, "volume_musica": 0.8, "volume_ambiente": 0.8, "volume_efeitos": 0.9, "volume_voz": 1.0,
	"assistida": false, "cronometro": true, "movimento_reduzido": false, "flashes": true, "efeitos": 1, "idioma": "pt_BR", "camera": 0, "vida": 1,
	"camera_ritmo": 0, "tremor": 1, "texto": 0, "texto_rapido": false,
}

var valores: Dictionary = PADRAO.duplicate(true)
var usando_controle := false
var marca_controle := "xbox"
## Testes apontam para outro arquivo; o jogo nunca muda isto.
var arquivo := ARQUIVO
var _padrao_acoes: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_criar_atirar()
	for a in ACOES:
		_padrao_acoes[a] = InputMap.action_get_events(a).duplicate() if InputMap.has_action(a) else []
	if not OS.has_feature("movie") and DisplayServer.get_name() != "headless":
		carregar()
		aplicar_video()
	aplicar_audio()
	aplicar_imagem()
	# menus também respondem a W A S D; as setas, o Enter e o controle já vêm do motor
	for par: Array in [["ui_up", KEY_W], ["ui_down", KEY_S], ["ui_left", KEY_A], ["ui_right", KEY_D]]:
		var t := InputEventKey.new()
		t.physical_keycode = par[1]
		InputMap.action_add_event(par[0], t)

## K, botão esquerdo do mouse e RB
func _criar_atirar() -> void:
	if InputMap.has_action("atirar"): return
	InputMap.add_action("atirar", 0.4)
	var k := InputEventKey.new(); k.physical_keycode = KEY_K
	var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT
	var b := InputEventJoypadButton.new(); b.button_index = JOY_BUTTON_RIGHT_SHOULDER
	for e: InputEvent in [k, m, b]:
		e.device = -1
		InputMap.action_add_event("atirar", e)

func _input(e: InputEvent) -> void:
	var controle := usando_controle
	if e is InputEventKey or e is InputEventMouseButton:
		controle = false
	elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		controle = true
	if controle != usando_controle:
		usando_controle = controle
		dispositivo_mudou.emit()

func obter(chave: String) -> Variant:
	return valores.get(chave, PADRAO.get(chave))

func definir(chave: String, valor: Variant) -> void:
	valores[chave] = valor
	aplicar_audio()
	aplicar_imagem()
	mudou.emit()

func aplicar_imagem() -> void:
	RenderingServer.global_shader_parameter_set("previa_brilho", float(obter("brilho")))
	RenderingServer.global_shader_parameter_set("previa_contraste", float(obter("contraste")))

# --- janela -----------------------------------------------------------------
func aplicar_video() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if obter("vsync") else DisplayServer.VSYNC_DISABLED)
	var janela := get_window()
	if obter("tela_cheia"):
		janela.mode = Window.MODE_FULLSCREEN
	else:
		if janela.mode != Window.MODE_WINDOWED:
			janela.mode = Window.MODE_WINDOWED
		var tam: Vector2i = RESOLUCOES[clampi(int(obter("resolucao")), 0, RESOLUCOES.size() - 1)]
		var tela := DisplayServer.screen_get_usable_rect(janela.current_screen)
		tam = tam.min(tela.size)
		janela.size = tam
		janela.position = tela.position + (tela.size - tam) / 2
	aplicar_escala()
	mudou.emit()

## 0 = inteira (pixels nítidos, com barras discretas); 1 = preencher a tela (escala fracionária).
func aplicar_escala() -> void:
	var janela := get_window()
	janela.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL if int(obter("escala")) == 1 else Window.CONTENT_SCALE_STRETCH_INTEGER

func escala_efetiva() -> float:
	var s := get_window().size
	return minf(s.x / 640.0, s.y / 360.0) if int(obter("escala")) == 1 else float(escala_maxima())

func escala_maxima() -> int:
	var s := get_window().size
	return maxi(1, mini(s.x / 640, s.y / 360))

# --- áudio ------------------------------------------------------------------
func aplicar_audio() -> void:
	for par: Array in [["Master", "volume_geral"], ["Musica", "volume_musica"], ["Ambiente", "volume_ambiente"], ["Efeitos", "volume_efeitos"], ["Voz", "volume_voz"]]:
		var i := AudioServer.get_bus_index(par[0])
		if i >= 0:
			var v := float(obter(par[1]))
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
			AudioServer.set_bus_mute(i, v <= 0.001)

# --- comandos ---------------------------------------------------------------
func rotulo(acao: String, controle: Variant = null) -> String:
	var c: bool = usando_controle if controle == null else controle
	for e in InputMap.action_get_events(acao):
		var r := rotulo_evento(e)
		if c == (e is InputEventJoypadButton or e is InputEventJoypadMotion) and r != "":
			return r
	return "—"

func rotulo_evento(e: InputEvent) -> String:
	if e is InputEventKey:
		var k: Key = e.keycode if e.keycode != 0 else e.physical_keycode
		if e.keycode == 0 and DisplayServer.get_name() != "headless":
			k = DisplayServer.keyboard_get_keycode_from_physical(e.physical_keycode)
		match k:
			KEY_SPACE: return "Espaço"
			KEY_ESCAPE: return "Esc"
			KEY_SHIFT: return "Shift"
			KEY_CTRL: return "Ctrl"
			KEY_ENTER: return "Enter"
			KEY_LEFT: return "←"
			KEY_RIGHT: return "→"
			KEY_UP: return "↑"
			KEY_DOWN: return "↓"
			KEY_TAB: return "Tab"
			KEY_BACKSPACE: return "Backspace"
		return OS.get_keycode_string(k)
	if e is InputEventMouseButton: return "Clique" if e.button_index == MOUSE_BUTTON_LEFT else "Mouse %d" % e.button_index
	if e is InputEventJoypadButton:
		match e.button_index:
			JOY_BUTTON_A: return "A"
			JOY_BUTTON_B: return "B"
			JOY_BUTTON_X: return "X"
			JOY_BUTTON_Y: return "Y"
			JOY_BUTTON_START: return "Menu"
			JOY_BUTTON_BACK: return "Voltar"
			JOY_BUTTON_LEFT_SHOULDER: return "LB"
			JOY_BUTTON_RIGHT_SHOULDER: return "RB"
			JOY_BUTTON_LEFT_STICK: return "L3"
			JOY_BUTTON_RIGHT_STICK: return "R3"
			JOY_BUTTON_DPAD_LEFT: return "D←"
			JOY_BUTTON_DPAD_RIGHT: return "D→"
			JOY_BUTTON_DPAD_UP: return "D↑"
			JOY_BUTTON_DPAD_DOWN: return "D↓"
		return "Botão %d" % e.button_index
	if e is InputEventJoypadMotion:
		match e.axis:
			JOY_AXIS_TRIGGER_RIGHT: return "RT"
			JOY_AXIS_TRIGGER_LEFT: return "LT"
			JOY_AXIS_LEFT_X: return "Analóg. ←" if e.axis_value < 0 else "Analóg. →"
			JOY_AXIS_LEFT_Y: return "Analóg. ↑" if e.axis_value < 0 else "Analóg. ↓"
	return ""

## Troca o comando principal da ação. Devolve "" se aceitou ou o motivo da recusa.
func remapear(acao: String, novo: InputEvent) -> String:
	var controle := novo is InputEventJoypadButton or novo is InputEventJoypadMotion
	if novo is InputEventKey and novo.physical_keycode in [KEY_ESCAPE] and acao != "pausar":
		return "Esc é reservado para pausar."
	if controle and novo is InputEventJoypadButton and novo.button_index == JOY_BUTTON_START and acao != "pausar":
		return "Menu é reservado para pausar."
	for outra in ACOES:
		if outra == acao:
			continue
		for e in InputMap.action_get_events(outra):
			if _mesmo(e, novo):
				return "%s já usa %s." % [NOMES_ACOES[outra], rotulo_evento(novo)]
	var eventos := InputMap.action_get_events(acao)
	InputMap.action_erase_events(acao)
	InputMap.action_add_event(acao, novo)
	var trocou := false
	for e in eventos:
		var ec := e is InputEventJoypadButton or e is InputEventJoypadMotion
		if ec == controle and not trocou:
			trocou = true
			continue
		if not _mesmo(e, novo):
			InputMap.action_add_event(acao, e)
	mudou.emit()
	return ""

func _mesmo(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return a.physical_keycode == b.physical_keycode and a.physical_keycode != 0
	if a is InputEventMouseButton and b is InputEventMouseButton: return a.button_index == b.button_index
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return a.button_index == b.button_index
	if a is InputEventJoypadMotion and b is InputEventJoypadMotion:
		return a.axis == b.axis and signf(a.axis_value) == signf(b.axis_value)
	return false

func restaurar_comandos() -> void:
	for a: String in _padrao_acoes:
		InputMap.action_erase_events(a)
		for e: InputEvent in _padrao_acoes[a]:
			InputMap.action_add_event(a, e)
	mudou.emit()

func restaurar_tudo() -> void:
	valores = PADRAO.duplicate(true)
	restaurar_comandos()
	aplicar_video()
	aplicar_audio()

# --- persistência -----------------------------------------------------------
func gravar() -> void:
	var c := ConfigFile.new()
	for k: String in valores:
		c.set_value("geral", k, valores[k])
	for a in ACOES:
		var lista: Array = []
		for e in InputMap.action_get_events(a):
			if e is InputEventKey: lista.append(["tecla", e.physical_keycode])
			elif e is InputEventMouseButton: lista.append(["mouse", e.button_index])
			elif e is InputEventJoypadButton: lista.append(["botao", e.button_index])
			elif e is InputEventJoypadMotion: lista.append(["eixo", e.axis, signf(e.axis_value)])
		c.set_value("comandos", a, lista)
	c.set_value("meta", "versao", 1)
	var erro := c.save(arquivo)
	if erro != OK:
		push_warning("Não foi possível gravar as preferências: %s" % error_string(erro))

func carregar() -> void:
	var c := ConfigFile.new()
	if c.load(arquivo) != OK:
		return
	for k: String in PADRAO:
		var v: Variant = c.get_value("geral", k, PADRAO[k])
		if typeof(v) == typeof(PADRAO[k]) or (v is float and PADRAO[k] is int) or (v is int and PADRAO[k] is float):
			valores[k] = v
	for a in ACOES:
		if not c.has_section_key("comandos", a): continue      # arquivo antigo ou incompleto: fica o padrão
		var lista: Variant = c.get_value("comandos", a)
		if not lista is Array or lista.is_empty():
			continue
		InputMap.action_erase_events(a)
		for item: Array in lista:
			var e: InputEvent
			match item[0]:
				"tecla": e = InputEventKey.new(); e.physical_keycode = item[1]
				"mouse": e = InputEventMouseButton.new(); e.button_index = item[1]
				"botao": e = InputEventJoypadButton.new(); e.button_index = item[1]
				"eixo": e = InputEventJoypadMotion.new(); e.axis = item[1]; e.axis_value = item[2]
			if e:
				e.device = -1
				InputMap.action_add_event(a, e)
