class_name Confirma extends Control
## Pergunta com duas respostas. Com prazo, responde "não" sozinha quando o tempo acaba.

signal respondeu(sim: bool)
var _texto := ""
var _prazo := 0.0
var _l: Label
var _antes: Control

static func abrir(pai: Node, texto: String, sim: String, nao: String, prazo := 0.0) -> Confirma:
	var c := Confirma.new()
	c._texto = texto
	c._prazo = prazo
	c.set_meta("sim", sim)
	c.set_meta("nao", nao)
	pai.add_child(c)
	return c

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_antes = get_viewport().gui_get_focus_owner()
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.02, 0.08, 0.72)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var p := Ui.painel("painel_foco", 12, 16)
	add_child(p)
	var v := Ui.caixa(true, 12)
	p.add_child(v)
	_l = Ui.rotulo(_texto, Ui.CREME)
	_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l.custom_minimum_size = Vector2(300, 0)
	_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_l)
	var h := Ui.caixa(false, 12) as HBoxContainer
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	var a := LinhaMenu.nova("botao", get_meta("sim"), Vector2(130, 24))
	var b := LinhaMenu.nova("botao", get_meta("nao"), Vector2(130, 24))
	h.add_child(a)
	h.add_child(b)
	for q: Array in [[a, b], [b, a]]:
		for lado: String in ["left", "right", "top", "bottom", "next", "previous"]:
			q[0].set("focus_neighbor_" + lado if not lado in ["next", "previous"] else "focus_" + lado, q[0].get_path_to(q[1]))
	a.acionado.connect(_responder.bind(true))
	b.acionado.connect(_responder.bind(false))
	p.size = Vector2.ZERO
	await get_tree().process_frame
	if not is_inside_tree(): return
	p.position = ((Vector2(640, 360) - p.size) / 2.0).round()
	b.grab_focus()

func _process(dt: float) -> void:
	if _prazo > 0.0:
		_prazo -= dt
		_l.text = _texto + "\n%d s" % ceili(maxf(_prazo, 0.0))
		if _prazo <= 0.0: _responder(false)

func _input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_responder(false)

func _responder(v: bool) -> void:
	if is_queued_for_deletion(): return
	Som.tocar("menu_ok" if v else "menu_volta", -3.0)
	if is_instance_valid(_antes) and _antes.is_inside_tree(): _antes.grab_focus()
	respondeu.emit(v)
	queue_free()
