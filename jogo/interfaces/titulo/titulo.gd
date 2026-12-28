class_name Titulo extends Control
## Tela de título: poente, capela, mandacaru e Severino na laje com o lenço no vento.

const LAJE := Vector2(196, 272)
var _nuvens := 0.0
var _t := 0.0
var _botoes: Array[LinhaMenu] = []
var _filho: Node
var _cena: Node2D
var _sev: AnimatedSprite2D
var _logo: TextureRect

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = Ui.tema()
	_cena = Node2D.new()
	_cena.draw.connect(_pintar)
	add_child(_cena)
	_sev = AnimatedSprite2D.new()
	_sev.sprite_frames = load("res://personagens/severino/severino%s.tres" % ("_ouro" if str(Salvar.ler().get("chapeu", "couro")) == "ouro" else ""))
	_sev.play("repouso")
	_sev.offset = Vector2(0, -24)
	_sev.position = LAJE
	add_child(_sev)
	_logo = Ui.imagem("res://interfaces/titulo/logo.png")
	_logo.position = Vector2(272, 6)
	add_child(_logo)
	var tons := ColorRect.new()
	tons.set_anchors_preset(Control.PRESET_FULL_RECT)
	tons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/tons.gdshader")
	m.set_shader_parameter("curva", 0.0)
	tons.material = m
	add_child(tons)
	var ajusta := func() -> void:
		m.set_shader_parameter("brilho", Config.obter("brilho"))
		m.set_shader_parameter("contraste", Config.obter("contraste"))
	ajusta.call()
	Config.mudou.connect(ajusta)
	tree_exiting.connect(func() -> void: Config.mudou.disconnect(ajusta))
	var y := 192
	for q: Array in [["Novo jogo", _novo], ["Continuar", _continuar], ["Seleção de fases", _mapa], ["Configurações", _config], ["Créditos", _creditos], ["Sair", func() -> void: Jogo.sair()]]:
		var b := LinhaMenu.nova("botao", q[0], Vector2(168, 22))
		b.position = Vector2(428, y)
		b.acionado.connect(q[1])
		add_child(b)
		_botoes.append(b)
		y += 25
	var v := Ui.rotulo_mundo("Versão " + str(ProjectSettings.get_setting("application/config/version")).trim_suffix(".0"), Ui.CREME)
	v.position = Vector2(8, 342)
	add_child(v)
	var tem := Salvar.existe()
	_botoes[1].definir_ativo(tem)
	_encadear()
	_botoes[1 if tem else 0].grab_focus()
	Som.ambiente("vento_sertao", -8.0)
	Som.musica("titulo")
	RenderingServer.global_shader_parameter_set("vento_mundo", 0.5)

func _encadear() -> void:
	var a := _botoes.filter(func(b: LinhaMenu) -> bool: return b.ativo)
	for i in a.size():
		a[i].focus_neighbor_top = a[i].get_path_to(a[posmod(i - 1, a.size())])
		a[i].focus_neighbor_bottom = a[i].get_path_to(a[(i + 1) % a.size()])

func _novo() -> void:
	if not Salvar.existe():
		Jogo.novo_jogo()
		return
	var c := Confirma.abrir(self, "Já existe uma partida guardada. Começar de novo apaga esse progresso.", "Começar de novo", "Manter partida")
	c.respondeu.connect(func(sim: bool) -> void:
		if sim: Jogo.novo_jogo())

func _continuar() -> void:
	if not Jogo.continuar(): Som.tocar("menu_nega")

func _mapa() -> void:
	var t := Mapa.new()
	_abrir(t, t.fechou)

func _config() -> void:
	var t := Configuracoes.new()
	_abrir(t, t.fechou)

func _creditos() -> void:
	Jogo.creditos_final = false
	Jogo.ir_para("res://interfaces/titulo/creditos.tscn")

func _abrir(t: Control, sinal: Signal) -> void:
	_filho = t
	var antes := get_viewport().gui_get_focus_owner()
	for b in _botoes: b.focus_mode = Control.FOCUS_NONE
	add_child(t)
	sinal.connect(func() -> void:
		for b in _botoes: b.definir_ativo(b.ativo)
		if is_instance_valid(antes): antes.grab_focus())

func _process(dt: float) -> void:
	_t += dt
	_nuvens = fmod(_nuvens + dt * 4.0, 960.0)
	_cena.queue_redraw()

func _pintar() -> void:
	_cena.draw_texture(preload("res://interfaces/titulo/ceu.png"), Vector2.ZERO)
	var nx := -roundf(_nuvens)
	_cena.draw_texture(preload("res://interfaces/titulo/nuvens.png"), Vector2(nx, 0))
	_cena.draw_texture(preload("res://interfaces/titulo/nuvens.png"), Vector2(nx + 960, 0))
	_cena.draw_texture(preload("res://interfaces/titulo/serra.png"), Vector2(0, 0))
	_cena.draw_texture(preload("res://interfaces/titulo/capela.png"), Vector2(-225, 0))
	_cena.draw_texture(preload("res://interfaces/titulo/laje.png"), Vector2(0, 0))
	# poeira de poente, na direção do vento
	var parado: bool = Config.obter("movimento_reduzido")
	for i in 8 if parado else 26:
		var v := 14.0 + fmod(i * 7.3, 22.0)
		var x := fposmod(i * 83.7 + _t * v, 680.0) - 20.0
		var y := 150.0 + fmod(i * 47.9, 200.0) + sin(_t * 0.7 + i) * 6.0
		_cena.draw_rect(Rect2(roundf(x), roundf(y), 1 + i % 2, 1), Color("#FFE0A8") if i % 3 else Color("#ff9e8a"))
	_lenco()

## Fita longa presa ao pescoço, ondulando com amplitude crescente até a ponta.
func _lenco() -> void:
	var o := LAJE + Vector2(-4, -25)
	var pts: Array[Vector2] = []
	var amp := 0.35 if Config.obter("movimento_reduzido") else 1.0
	for i in 58:
		var u := i / 57.0
		pts.append((o + Vector2(-i * 0.96, -u * 7.0 + sin(u * 7.5 - _t * 5.2) * 6.0 * u * amp + sin(u * 3.1 - _t * 2.1) * 3.5 * u)).round())
	for k in pts.size():
		var h := 4 + int(k / 16.0)
		_cena.draw_rect(Rect2(pts[k] + Vector2(-1, -1), Vector2(3, h + 2)), Color("#100C24"))
	for k in pts.size():
		var h := 4 + int(k / 16.0)
		var dobra := sin(k * 0.24 - _t * 5.2)
		_cena.draw_rect(Rect2(pts[k], Vector2(1, h)), Color("#8c1434") if dobra < -0.45 else Color("#E51F3A"))
		_cena.draw_rect(Rect2(pts[k], Vector2(1, 1)), Color("#ff6a5e"))
		if k % 9 == 4: _cena.draw_rect(Rect2(pts[k] + Vector2(0, h / 2), Vector2(2, 1)), Color("#FFF0CE"))
