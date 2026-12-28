extends Node2D
## Laboratório interno: compara cada um dos doze recursos visuais desligado (esquerda) e ligado (direita).
## Abra testes/laboratorio/laboratorio.tscn no editor e rode a cena (F6). ← → troca o recurso, Esc sai. Fora do jogo exportado.

const NOMES := ["Ruído procedural", "Mapeamento de normais", "Mapa de rugosidade", "Oclusão ambiente", "Sombras direcionais suaves", "Espalhamento subsuperficial", "Reflexão planar", "Cáusticas da água", "Contorno de Fresnel", "Névoa volumétrica", "Brilho emissivo", "Mapeamento de tons ACES"]
const TIPO := ["Shader preso ao mundo + Bayer 4×4", "CanvasTexture + PointLight2D (nativo)", "Shader de luz: pedra 0,8 e metal 0,12 (aproximação)", "Desenhado nos tiles + sombra nos pés", "DirectionalLight2D + LightOccluder2D, PCF5 (nativo)", "Máscara de espessura pintada (aproximação)", "Cópia recortada da tela (aproximação)", "Dois padrões em dois níveis (aproximação)", "Borda de 1 px do lado da luz (aproximação)", "Planos em trama e feixes (aproximação)", "Núcleo nítido + halo aditivo curto", "Curva inspirada em ACES (aproximação)"]
const L := 304
const A := 248
var atual := 0
var _t := 0.0
var _luzes: Array = []
var _palco: Node2D

func _ready() -> void:
	mostrar(0)

func _input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_right"): mostrar((atual + 1) % 12)
	elif e.is_action_pressed("ui_left"): mostrar(posmod(atual - 1, 12))
	elif e.is_action_pressed("ui_cancel"): get_tree().quit()

func _process(dt: float) -> void:
	_t += dt
	for l: Array in _luzes: (l[0] as Node2D).position = l[1] + Vector2(cos(_t * 0.9) * l[2], sin(_t * 0.9) * l[2] * 0.5)

func mostrar(i: int) -> void:
	atual = i
	_luzes.clear()
	if _palco: _palco.free()
	_palco = Node2D.new()
	add_child(_palco)
	for lado in 2:
		var p := Node2D.new()
		p.position = Vector2(10 + lado * (L + 12), 62)
		_palco.add_child(p)
		var fundo := ColorRect.new()
		fundo.size = Vector2(L, A)
		fundo.color = Color("#3a2c5c")
		p.add_child(fundo)
		call("_e%02d" % (i + 1), p, lado == 1)
		var r := Ui.rotulo_mundo("Ligado" if lado else "Desligado", Ui.OURO if lado else Ui.CREME)
		r.position = Vector2(4, A + 4)
		r.z_index = 50
		p.add_child(r)
	var t := Ui.rotulo("%02d · %s" % [i + 1, NOMES[i]], Ui.CREME, true)
	t.position = Vector2(10, 10)
	t.scale = Vector2(2, 2)
	_palco.add_child(t)
	var s := Ui.rotulo(TIPO[i], Ui.APAGADO.lightened(0.3))
	s.position = Vector2(10, 40)
	_palco.add_child(s)

# ------------------------------------------------------------------ peças
func _parede(p: Node2D, tema: String, normais: bool, ruido := 0.5, rug := 0.8, r := Rect2i(0, 0, 19, 15), linha0 := 8) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(r.position * 16)
	var tex: Texture2D = load("res://cenarios/tilesets/%s.png" % tema)
	if normais:
		var ct := CanvasTexture.new()
		ct.diffuse_texture = tex
		ct.normal_texture = load("res://cenarios/tilesets/%s_n.png" % tema)
		ct.specular_texture = load("res://cenarios/tilesets/%s_s.png" % tema)
		tex = ct
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/terreno.gdshader")
	m.set_shader_parameter("forca_ruido", ruido)
	m.set_shader_parameter("rugosidade", rug)
	n.material = m
	n.draw.connect(func() -> void:
		for y in r.size.y:
			for x in r.size.x: n.draw_texture_rect_region(tex, Rect2(x * 16, y * 16, 16, 16), Rect2((x % 8) * 16, (linha0 + y % 8) * 16, 16, 16)))
	p.add_child(n)
	return n

func _luz(p: Node2D, em: Vector2, orbita := 60.0, energia := 1.4, cor := Color("#FFD9A0")) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = load("res://cenarios/efeitos/luz.png")
	l.energy = energia
	l.color = cor
	l.height = 22.0
	l.texture_scale = 2.0
	p.add_child(l)
	var lado := 1 if p.position.x < 100.0 else 2
	l.range_item_cull_mask = lado
	_mascara(p, lado)
	_luzes.append([l, em, orbita])
	return l

func _mascara(n: Node, m: int) -> void:
	if n is CanvasItem: n.light_mask = m
	for f in n.get_children(): _mascara(f, m)

func _escuro(p: Node2D, c := Color(0.5, 0.45, 0.62)) -> void:
	for f in p.get_children():
		if f is CanvasItem and not f is Light2D: f.modulate = c

func _sprite(p: Node2D, tex: String, em: Vector2, esc := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/objetos/%s.png" % tex)
	s.position = em
	s.scale = Vector2(esc, esc)
	p.add_child(s)
	return s

func _sev(p: Node2D, em: Vector2, esc := 1.0, vira := false) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = load("res://personagens/severino/severino.tres")
	s.offset = Vector2(0, -24)
	s.position = em
	s.scale = Vector2(esc, esc)
	s.flip_h = vira
	s.play("repouso")
	p.add_child(s)
	return s

# ------------------------------------------------------------------ os doze
func _e01(p: Node2D, v: bool) -> void: _parede(p, "sertao", false, 1.0 if v else 0.0, 0.8, Rect2i(0, 0, 19, 15), 0)

func _e02(p: Node2D, v: bool) -> void:
	_parede(p, "vale", v)
	_escuro(p)
	_luz(p, Vector2(152, 120), 60.0, 2.4 if v else 1.2)

func _e03(p: Node2D, v: bool) -> void:
	_parede(p, "sertao", true, 0.5, 0.95 if v else 0.55)
	for k in 3:
		var a := _sprite(p, "comporta_folha", Vector2(60 + k * 92, 120))
		a.material = Luz.metal(0.12 if v else 0.95)
	_escuro(p, Color(0.62, 0.56, 0.72))
	_luz(p, Vector2(152, 110), 90.0)

func _e04(p: Node2D, v: bool) -> void:
	# mesmo piso dos dois lados; à direita entram a camada de frestas do TileSet (linha 10) e a sombra dos pés
	var solido := func(x: int, y: int) -> bool: return y >= 9 or (x >= 13 and y >= 6)
	var n := _parede(p, "sertao", false, 0.4, 0.8, Rect2i(0, 0, 19, 15), 0)
	n.hide()
	var tex: Texture2D = load("res://cenarios/tilesets/vila.png")
	var c := Node2D.new()
	c.draw.connect(func() -> void:
		for y in 15:
			for x in 19:
				if not solido.call(x, y): continue
				c.draw_texture_rect_region(tex, Rect2(x * 16, y * 16, 16, 16), Rect2((8 + x % 4) * 16, 9 * 16, 16, 16))
				var m := 0
				if y > 0 and not solido.call(x, y - 1): m |= 1
				if x < 18 and not solido.call(x + 1, y): m |= 2
				if x > 0 and not solido.call(x - 1, y): m |= 8
				if v and m: c.draw_texture_rect_region(tex, Rect2(x * 16, y * 16, 16, 16), Rect2((8 + m) * 16, 160, 16, 16))
		if v:
			for k in 6: c.draw_rect(Rect2(208 - 6 + k, 96, 1, 48), Color(0.063, 0.047, 0.141, 0.07 * (k + 1))))
	p.add_child(c)
	for k in 3:
		var alto := k * 24.0
		var x := 34.0 + k * 62.0
		if v:
			var s := Node2D.new()
			var q := clampf(1.0 - alto / 90.0, 0.2, 1.0)
			var r := int(11 * q)
			s.draw.connect(func() -> void:
				s.draw_rect(Rect2(x - r, 144, r * 2, 2), Color(0.063, 0.047, 0.141, 0.42 * q))
				s.draw_rect(Rect2(x - r + 3, 146, maxi(2, r * 2 - 6), 1), Color(0.063, 0.047, 0.141, 0.25 * q)))
			p.add_child(s)
		_sev(p, Vector2(x, 144.0 - alto))

func _e05(p: Node2D, v: bool) -> void:
	_parede(p, "vila", false, 0.5, 0.8, Rect2i(0, 0, 19, 15))
	var lado := 1 if not v else 2
	for q: Rect2 in [Rect2(70, 50, 80, 6), Rect2(190, 90, 80, 6)]:
		var t := ColorRect.new()
		t.position = q.position
		t.size = q.size
		t.color = Color("#a4573a")
		p.add_child(t)
		if v:
			var o := LightOccluder2D.new()
			o.occluder = OccluderPolygon2D.new()
			o.occluder.polygon = PackedVector2Array([q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)])
			o.occluder_light_mask = lado
			p.add_child(o)
	_sev(p, Vector2(90, 200))
	var d := DirectionalLight2D.new()
	d.rotation = deg_to_rad(46)
	d.color = Color("#FFD9A0")
	d.energy = 0.6
	d.height = 0.35
	d.shadow_enabled = v
	d.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	d.shadow_filter_smooth = 1.5
	d.shadow_color = Color(0.06, 0.05, 0.14, 0.7)
	d.range_item_cull_mask = lado
	d.shadow_item_cull_mask = lado
	p.add_child(d)
	_escuro(p, Color(0.8, 0.74, 0.86))
	_mascara(p, lado)

func _e06(p: Node2D, v: bool) -> void:
	var c := TextureRect.new()
	c.texture = load("res://cenarios/fase01/fundo/ceu.png")
	c.size = Vector2(L, A)
	c.stretch_mode = TextureRect.STRETCH_KEEP
	c.clip_contents = true
	c.texture = _recorte("res://cenarios/fase01/fundo/ceu.png", Rect2(250, 60, L, A))
	p.add_child(c)
	var s := _sprite(p, "juazeiro", Vector2(152, 130), 2.0)
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/folhagem.gdshader")
	m.set_shader_parameter("espessura", load("res://cenarios/objetos/juazeiro_espessura.png"))
	m.set_shader_parameter("transmissao", 0.9)
	m.set_shader_parameter("ligado", 1.0 if v else 0.0)
	s.material = m

func _recorte(caminho: String, r: Rect2) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = load(caminho)
	t.region = r
	return t

func _acude(p: Node2D) -> Agua:
	var c := TextureRect.new()
	c.texture = _recorte("res://cenarios/fase02/fundo/ceu_agua.png", Rect2(200, 60, L, 150))
	p.add_child(c)
	_sprite(p, "igreja", Vector2(210, 80))
	_sprite(p, "juazeiro", Vector2(60, 110))
	_sev(p, Vector2(130, 150))
	var a := Agua.new()
	a.largura = 19
	a.fundo = 6
	a.condicao = ""
	a.position = Vector2(0, 150)
	p.add_child(a)
	return a

func _e07(p: Node2D, v: bool) -> void:
	_acude(p)._mat.set_shader_parameter("reflexo", 1.0 if v else 0.0)

func _e08(p: Node2D, v: bool) -> void:
	var a := _acude(p)
	a._mat.set_shader_parameter("reflexo", 0.0)
	a._mat.set_shader_parameter("forca_caustica", 1.6 if v else 0.0)

func _e09(p: Node2D, v: bool) -> void:
	for k in 2:
		var s := _sev(p, Vector2(84 + k * 136, 200), 3.0, k == 1)
		var m := ShaderMaterial.new()
		m.shader = load("res://cenarios/shaders/personagem.gdshader")
		m.set_shader_parameter("forca", 0.95 if v else 0.0)
		m.set_shader_parameter("cor_luz", Color("#FFF0CE"))
		s.material = m

func _e10(p: Node2D, v: bool) -> void:
	var c := Control.new()
	c.size = Vector2(L, A)
	c.clip_contents = true
	p.add_child(c)
	for n: String in ["ceu", "serra_longe", "casario", "ruinas"]:
		var t := TextureRect.new()
		t.texture = load("res://cenarios/fase03/fundo/%s.png" % n)
		t.position = Vector2(-170, -112)
		c.add_child(t)
	if v:
		var r := ColorRect.new()
		r.size = Vector2(640, 360)
		r.position = Vector2(-170, -112)
		var m := ShaderMaterial.new()
		m.shader = load("res://cenarios/shaders/nevoa.gdshader")
		r.material = m
		c.add_child(r)
	var k := AnimatedSprite2D.new()
	k.sprite_frames = load("res://personagens/inimigos/corvo.tres")
	k.play(k.sprite_frames.get_animation_names()[0])
	k.position = Vector2(150, 130)
	p.add_child(k)

func _e11(p: Node2D, v: bool) -> void:
	_parede(p, "vale", true)
	_escuro(p, Color(0.45, 0.42, 0.6))
	for q: Array in [["cristal", Vector2(70, 130), Color("#C771F5")], ["lampiao", Vector2(152, 130), Color("#FFBE78")], ["velas", Vector2(234, 130), Color("#FFD154")]]:
		if v:
			var h := Luz.halo(q[2], 1.0, 2.0)
			h.position = q[1]
			p.add_child(h)
		_sprite(p, q[0], q[1], 2.0)

func _e12(p: Node2D, v: bool) -> void:
	var c := TextureRect.new()
	c.texture = _recorte("res://cenarios/fase01/fundo/ceu.png", Rect2(250, 60, L, A))
	p.add_child(c)
	_sprite(p, "mandacaru_a", Vector2(60, 200))
	_sev(p, Vector2(190, 232))
	var b := BackBufferCopy.new()
	b.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	p.add_child(b)
	var r := ColorRect.new()
	r.size = Vector2(L, A)
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/tons.gdshader")
	m.set_shader_parameter("curva", 1.0 if v else 0.0)
	r.material = m
	p.add_child(r)
