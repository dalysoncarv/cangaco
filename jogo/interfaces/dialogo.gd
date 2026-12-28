class_name Dialogo extends CanvasLayer
## Caixa de conversa: retrato, nome, escrita por letras e indicação de avanço.
## Um toque termina a escrita, o seguinte avança. "Pausar" pula a conversa inteira.

signal terminou

var ativo := false
var _linhas: Array = []
var _i := 0
var _mostradas := 0.0
var _caixa: PanelContainer
var _retrato: TextureRect
var _moldura_retrato: PanelContainer
var _nome: Label
var _texto: Label
var _seta: TextureRect
var _raiz: Control
var _t := 0.0
var _ultima_voz := -99
var _espera := 0.0
const VELOCIDADE := 46.0
const NOMES := {"severino": "SEVERINO", "antonio": "SEU ANTÔNIO", "maria": "MARIA BONITA", "ze": "ZÉ PEQUENO", "padre": "PADRE CÍCERO", "celina": "DONA CELINA", "ronaldo": "RONALDO DO MEL", "coronel": "CORONEL DE FERRO", "sebastiao": "SEBASTIÃO DO BIGODE GROSSO", "sebastiao_raspado": "SEBASTIÃO", "capanga": "CAPANGA", "sanfoneiro": "SANFONEIRO", "santa": "SANTA DA SERRA", "senhor": "SENHOR DO DESERTO", "deserto": "CHEFE DO DESERTO", "": ""}

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	_caixa = Ui.painel("painel", 12, 12)
	_caixa.position = Vector2(24, 250)
	_caixa.custom_minimum_size = Vector2(592, 100)
	_raiz.add_child(_caixa)
	_moldura_retrato = Ui.painel("painel_foco", 8, 6)
	_moldura_retrato.position = Vector2(32, 238)
	_raiz.add_child(_moldura_retrato)
	_retrato = Ui.imagem("res://interfaces/retratos/severino.png")
	_moldura_retrato.add_child(_retrato)
	_nome = Ui.rotulo("", Ui.OURO, true)
	_nome.position = Vector2(154, 260)
	_raiz.add_child(_nome)
	_texto = Ui.rotulo("", Ui.BRANCO)
	_texto.position = Vector2(154, 278)
	_texto.custom_minimum_size = Vector2(444, 48)
	_texto.size = Vector2(444, 48)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_raiz.add_child(_texto)
	_seta = Ui.imagem("res://interfaces/tema/avanca.png")
	_seta.position = Vector2(594, 330)
	_raiz.add_child(_seta)
	_raiz.visible = false

## fala grande: letras no dobro do tamanho e caixa mais alta, sem borrar os pixels
func _medir() -> void:
	var g := int(Config.obter("texto")) == 1
	_caixa.position.y = 196 if g else 250
	_caixa.custom_minimum_size.y = 154 if g else 100
	_caixa.size.y = 0
	_moldura_retrato.position.y = 208 if g else 238
	_nome.position.y = 203 if g else 260
	_texto.position.y = 222 if g else 278
	_texto.scale = Vector2.ONE * (2.0 if g else 1.0)

func topo() -> float: return 190.0 if int(Config.obter("texto")) == 1 else 238.0

func abrir(linhas: Array) -> void:
	_medir()
	_linhas = linhas
	_i = 0
	ativo = true
	_raiz.visible = true
	_mostrar()

func _mostrar() -> void:
	var l: Array = _linhas[_i]
	var quem := str(l[0])
	_nome.text = NOMES.get(quem, quem.to_upper())
	var arq := quem
	if quem == "severino" and str(Jogo.partida.get("chapeu", "couro")) == "ouro": arq = "severino_ouro"
	_moldura_retrato.visible = quem != ""
	if quem != "": _retrato.texture = load("res://interfaces/retratos/%s.png" % arq)
	_texto.position.x = 154 if quem != "" else 48
	_texto.custom_minimum_size.x = (444 if quem != "" else 540) / _texto.scale.x
	_texto.size.x = _texto.custom_minimum_size.x
	_texto.text = str(l[1])
	_mostradas = _texto.text.length() if Config.obter("texto_rapido") else 0.0
	_texto.visible_characters = int(_mostradas)
	_ultima_voz = -99
	_espera = 0.06

func escrevendo() -> bool:
	return ativo and _texto.visible_characters >= 0 and _texto.visible_characters < _texto.text.length()

func _process(dt: float) -> void:
	if not ativo: return
	_t += dt
	_espera = maxf(0.0, _espera - dt)
	if escrevendo():
		var antes := int(_mostradas)
		_mostradas += VELOCIDADE * dt
		_texto.visible_characters = mini(int(_mostradas), _texto.text.length())
		if int(_mostradas) - _ultima_voz >= 4 and int(_mostradas) != antes and _texto.text.substr(antes, 1) not in [" ", ".", ",", "“", "”"]:
			_ultima_voz = int(_mostradas)
			var q := str(_linhas[_i][0])
			if q != "": Som.voz(q.get_slice("_", 0))
	_seta.visible = not escrevendo()
	_seta.position.y = 330 + (1 if fmod(_t, 0.6) < 0.3 else 0)

func _unhandled_input(e: InputEvent) -> void:
	if not ativo or e.is_echo(): return
	if e.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		fechar()
	elif e.is_action_pressed("interagir") or e.is_action_pressed("pular") or e.is_action_pressed("ui_accept") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		avancar()

func avancar() -> void:
	if _espera > 0.0: return
	if escrevendo():
		_texto.visible_characters = _texto.text.length()
		_mostradas = _texto.text.length()
		return
	Som.tocar("fala_avanca", -8.0)
	_i += 1
	if _i >= _linhas.size(): fechar()
	else: _mostrar()

func fechar() -> void:
	ativo = false
	_raiz.visible = false
	terminou.emit()
