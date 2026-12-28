class_name Creditos extends Control
## Créditos do capítulo. Abertos pelo epílogo, devolvem o controle na feira; abertos pelo menu, voltam ao título.

const VEL := 26.0
var _y := 372.0
var _altura := 0.0
var _fundo: Paralaxe
var _saindo := false
var _texto: Control
var _t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo = Paralaxe.new()
	add_child(_fundo)
	_fundo.montar(21 if _fim() else 10 if _forro() else 2 if Jogo.creditos_final else 1)
	_fundo.dia(1.0 if Jogo.creditos_final else 0.0)
	var veu := ColorRect.new()
	veu.color = Color(0.063, 0.047, 0.141, 0.72)
	veu.position = Vector2(150, 0)
	veu.size = Vector2(340, 360)
	add_child(veu)
	_texto = Control.new()
	_texto.set_anchors_preset(Control.PRESET_FULL_RECT)
	_texto.draw.connect(_pintar)
	add_child(_texto)
	var d := Ui.rotulo_mundo("", Ui.CREME)
	d.name = "Dica"
	add_child(d)
	for l: Array in Dados.creditos: _altura += _passo(l[0])
	Som.musica("epilogo" if _fim() else "forro" if _forro() else "peso_de_mel" if Jogo.creditos_final else "vento_na_lata")
	Som.ambiente("")
	_dizer()
	Config.dispositivo_mudou.connect(_dizer)

## depois do resgate os créditos correm sobre a vila, com o forró ligado
func _forro() -> bool: return Jogo.creditos_final and Jogo.tem("maria_salva")

## história toda vencida: correm sobre o sertão verde
func _fim() -> bool: return Jogo.creditos_final and Jogo.tem("chefao_senhor")

func _dizer() -> void:
	var d: Label = get_node("Dica")
	d.text = "%s: %s" % ["B" if Config.usando_controle else "Esc", "voltar ao jogo" if Jogo.creditos_final else "voltar"]
	d.position = Vector2(500, 340)

func _passo(tipo: String) -> float:
	return {"titulo": 26.0, "sub": 22.0, "linha": 17.0, "nota": 17.0}.get(tipo, 20.0)

func _process(dt: float) -> void:
	_t += dt
	_fundo.camera = Vector2(320.0 + _t * (4.0 if Config.obter("movimento_reduzido") else 14.0), 180.0)
	var rapido := Input.is_action_pressed("ui_down") or Input.is_action_pressed("ui_accept")
	_y -= dt * VEL * (4.0 if rapido and _t > 0.4 else 1.0)
	_texto.queue_redraw()
	if _y < -_altura - 20.0: sair()

func _pintar() -> void:
	var y := roundf(_y)
	for l: Array in Dados.creditos:
		y += _passo(l[0])
		if y < -20.0 or y > 380.0 or str(l[1]) == "": continue
		var neg: bool = l[0] in ["titulo", "sub"]
		var f := Ui.fonte(neg)
		var w := f.get_string_size(l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var cor: Color = {"titulo": Ui.OURO, "sub": Ui.CREME, "linha": Ui.BRANCO}.get(l[0], Ui.APAGADO.lightened(0.3))
		_texto.draw_string(f, Vector2(roundf(320.0 - w / 2.0), y), l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cor)

func _input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") and not e.is_echo():
		get_viewport().set_input_as_handled()
		sair()

func sair() -> void:
	if _saindo or Jogo.trocando: return
	_saindo = true
	if Jogo.creditos_final:
		Jogo.creditos_final = false
		Jogo.revisitando = 0
		Jogo.sala_atual = "20C" if Jogo.tem("chefao_senhor") else "10A" if Jogo.tem("maria_salva") else "02A"
		Jogo.entrada_atual = "volta" if Jogo.tem("maria_salva") else "retorno"
		Jogo.ir_para(Jogo.MUNDO)
	else: Jogo.ir_para(Jogo.TITULO)
