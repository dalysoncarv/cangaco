class_name Mundo extends Node2D
## Fluxo de sala: carrega, posiciona, limita a câmera, troca de sala, devolve de quedas e coordena conversas.

const SEVERINO := preload("res://personagens/severino/severino.tscn")
const TEMPO_SEGURAR := 0.6

var sala: Sala
var sev: Severino
var hud: Hud
var dialogo: Dialogo
var pausa: CanvasLayer
var capitulo: Capitulo01
var espaco: Node2D
var fundo: Paralaxe
var camera: Camera2D
var tom: CanvasModulate
var sol: DirectionalLight2D
var tons: ColorRect
var nevoa: ColorRect
var ocupado := false          # transição ou retorno em andamento
var alvo_interacao: Node = null
var camera_fixa := Vector2.INF

var _cam := Vector2.ZERO
var _adiante := 0.0
var _piso := 0.0                # altura que a câmera calma guarda enquanto o pulo é curto
# por ritmo: quanto olha adiante, limite, pressa de virar, de seguir em x, em y e em y na queda
const RITMOS := [[0.34, 48.0, 1.7, 6.5, 3.0, 8.0], [0.42, 58.0, 2.6, 9.0, 4.2, 9.0], [0.5, 70.0, 3.8, 13.0, 7.0, 13.0]]
var _fixa := 0.0               # 0 segue Severino, 1 parada na arena; no meio, desliza
var _fixa_em := Vector2.ZERO
var _tremor := 0.0
var _tremor_t := 0.0
var _segura := 0.0
var _fim_conversa: Callable
var _t_ciclo := 0.0
var _tom_base := Color.WHITE

func _ready() -> void:
	Jogo.mundo = self
	var cf := CanvasLayer.new()
	cf.layer = -10
	add_child(cf)
	fundo = Paralaxe.new()
	cf.add_child(fundo)
	nevoa = ColorRect.new()
	nevoa.set_anchors_preset(Control.PRESET_FULL_RECT)
	nevoa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mn := ShaderMaterial.new()
	mn.shader = load("res://cenarios/shaders/nevoa.gdshader")
	nevoa.material = mn
	cf.add_child(nevoa)
	espaco = Node2D.new()
	espaco.name = "Espaco"
	add_child(espaco)
	tom = CanvasModulate.new()
	add_child(tom)
	sol = DirectionalLight2D.new()
	sol.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	sol.shadow_filter_smooth = 1.5
	sol.shadow_color = Color(0.06, 0.05, 0.14, 0.55)
	sol.max_distance = 900.0
	sol.height = 0.35
	add_child(sol)
	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE
	add_child(camera)
	camera.make_current()
	camera.zoom = Vector2.ONE * _zoom()
	RenderingServer.global_shader_parameter_set("vento_mundo", 0.0)
	add_child(load("res://cenarios/vida.gd").new())
	add_child(load("res://personagens/pistola.gd").new())
	var ct := CanvasLayer.new()
	ct.layer = 5
	add_child(ct)
	tons = ColorRect.new()
	tons.set_anchors_preset(Control.PRESET_FULL_RECT)
	tons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mt := ShaderMaterial.new()
	mt.shader = load("res://cenarios/shaders/tons.gdshader")
	tons.material = mt
	ct.add_child(tons)
	sev = SEVERINO.instantiate()
	espaco.add_child(sev)
	hud = Hud.new()
	add_child(hud)
	hud.ligar(sev)
	dialogo = Dialogo.new()
	add_child(dialogo)
	dialogo.terminou.connect(_conversa_terminou)
	pausa = load("res://interfaces/pausa.gd").new()
	add_child(pausa)
	capitulo = Capitulo01.new()
	capitulo.mundo = self
	add_child(capitulo)
	sev.morreu.connect(_morreu)
	sev.caiu.connect(_caiu)
	Config.mudou.connect(aplicar_config)
	aplicar_config()
	sev.vida = int(Jogo.partida.get("vida", 8))
	carregar(str(Jogo.sala_atual), str(Jogo.entrada_atual))

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if Jogo.mundo == self: Jogo.mundo = null

func aplicar_config() -> void:
	var completo := int(Config.obter("efeitos")) == 1
	sol.shadow_enabled = completo
	var m := tons.material as ShaderMaterial
	m.set_shader_parameter("brilho", Config.obter("brilho"))
	m.set_shader_parameter("contraste", Config.obter("contraste"))
	get_tree().call_group("halo", "set_visible", true)
	nevoa.visible = sala != null and sala.fase() in [3, 4, 6]
	(nevoa.material as ShaderMaterial).set_shader_parameter("planos", 3 if completo else 1)

# ------------------------------------------------------------------ sala
func carregar(id: String, entrada: String, andar := false) -> void:
	var cena: PackedScene = load(Dados.caminho_sala(id))
	if cena == null:
		push_error("Sala ausente: %s" % id)
		return
	hud.ocultar_dica(null)
	hud.mostrar_chefe(false)
	if sala:
		for f in espaco.get_children():
			if f != sev:
				espaco.remove_child(f)
				f.queue_free()
	camera_fixa = Vector2.INF
	_fixa = 0.0
	sala = cena.instantiate()
	Jogo.sala_atual = id
	Jogo.entrada_atual = entrada
	espaco.add_child(sala)
	espaco.move_child(sala, 0)
	var e := sala.entrada(entrada)
	sev.global_position = Vector2(e[0], e[1])
	sev.velocity = Vector2.ZERO
	sev.vento = 0.0
	sev.olhar = int(e[2])
	sev.apoio_seguro = sev.global_position
	sev.estado = Severino.Estado.NORMAL
	sev.protegido = 0.0
	sev.tomar_folego()
	sev._pos_antes = sev.global_position
	sev._pos_agora = sev.global_position
	sev.esquecer_comandos()
	if id in ["08B", "09B", "16B", "17B", "20B"]: camera_fixa = Vector2(320, 184)
	_iluminar()
	fundo.montar(sala.paisagem())
	fundo.luzes = 0.0
	fundo.altura_max = sala.limites.size.y - 180.0
	_adiante = 0.0
	_piso = sev.pos_visual().y
	_cam = _alvo_camera()
	_posicionar_camera(1.0)
	aplicar_config()
	Som.musica("vento_na_lata_agua" if sala.musica == "vento_na_lata" and Jogo.tem("agua") else sala.musica)
	Som.ambiente(sala.ambiente)
	capitulo.ao_entrar(sala, entrada)
	if not andar: return

func _iluminar() -> void:
	_tom_base = sala.tom
	var f := sala.paisagem()
	var agua := Jogo.tem("agua")
	match f:
		1:
			sol.rotation = deg_to_rad(52)
			sol.color = Color("#FFBE78"); sol.energy = 0.25
			if agua: _tom_base = Color("#f4e6dc"); sol.color = Color("#FFF0CE")
		2:
			sol.rotation = deg_to_rad(46)
			sol.color = Color("#FFD9A0"); sol.energy = 0.24
			if agua: _tom_base = Color("#f6ecdf"); sol.energy = 0.30
		3:
			sol.rotation = deg_to_rad(60)
			sol.color = Color("#C7B8FF"); sol.energy = 0.27
		_:
			# fases 4 a 20 (21 é o sertão verde): [ângulo, cor, energia]. Sem isto o sol ficava em 1.0 e estourava os personagens.
			var l: Array = {4: [70, "#8CE0F0", 0.14], 5: [55, "#D0E8FF", 0.16], 6: [58, "#B8F0D0", 0.16], 7: [40, "#FFB070", 0.18], 8: [48, "#FFE0A0", 0.18], 9: [38, "#FFC8B0", 0.17], 10: [60, "#C0B0FF", 0.13], 11: [58, "#A8B0FF", 0.15], 12: [36, "#FFD8A0", 0.19], 13: [62, "#FFF6D8", 0.20], 14: [44, "#FFDCA0", 0.19], 15: [58, "#A8F0D0", 0.14], 16: [66, "#FFC890", 0.16], 17: [46, "#D8E8FF", 0.17], 18: [64, "#FFD8A0", 0.13], 19: [38, "#FFB090", 0.18], 20: [30, "#FFB880", 0.19], 21: [52, "#FFF8D8", 0.22]}.get(f, [50, "#FFFFFF", 0.2])
			sol.rotation = deg_to_rad(l[0])
			sol.color = Color(l[1]); sol.energy = l[2]
	tom.color = _tom_base
	fundo.dia(1.0 if f == 2 and agua else 0.0)
	RenderingServer.global_shader_parameter_set("vento_mundo", 0.35 if sala.entidades("vento").is_empty() else 0.0)
	var m := sev.sprite.material as ShaderMaterial
	m.set_shader_parameter("cor_luz", sol.color)
	for mat: ShaderMaterial in _materiais_personagens(): mat.set_shader_parameter("cor_luz", sol.color)

static var _mat_personagem: ShaderMaterial
static func material_personagem() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://cenarios/shaders/personagem.gdshader")
	return m

func _materiais_personagens() -> Array:
	var r: Array = []
	for n in get_tree().get_nodes_in_group("figura"):
		if n is CanvasItem and n.material is ShaderMaterial: r.append(n.material)
	return r

## zoom que deixa cada pixel do desenho com um número inteiro de pixels da tela: sem isto alguns saíam mais gordos
func _zoom() -> float:
	if int(Config.obter("camera")) != 0: return 1.0
	var e := Config.escala_efetiva()
	return roundf(e * 4.0 / 3.0) / e if e >= 2.0 else 4.0 / 3.0

## tamanho, em unidades do mundo, de um pixel físico da tela
func pixel() -> float:
	return 1.0 / maxf(1.0, Config.escala_efetiva() * camera.zoom.x)

## congela a cena por um instante: dá peso ao acerto
func impacto(seg := 0.05) -> void:
	if Config.obter("movimento_reduzido") or DisplayServer.get_name() == "headless" or Engine.time_scale < 1.0: return
	Engine.time_scale = 0.05
	await get_tree().create_timer(seg, true, false, true).timeout
	Engine.time_scale = 1.0

func luz_atual() -> Color:
	return sol.color

func na_tela(p: Vector2, margem := 0.0) -> bool:
	return Rect2(camera.position - Vector2(320, 180), Vector2(640, 360)).grow(-margem).has_point(p)

# ------------------------------------------------------------------ quadro
func _physics_process(dt: float) -> void:
	if sala == null or ocupado: return
	if not Jogo.em_conversa and sev.estado != Severino.Estado.CENA:
		Jogo.partida["tempo"] = float(Jogo.partida["tempo"]) + dt
		var k := str(sala.fase())
		Jogo.partida["tempo_fase"][k] = float(Jogo.partida["tempo_fase"].get(k, 0.0)) + dt
	_ver_saidas()
	_ver_interacao()
	_ver_reinicio(dt)

func _ver_saidas() -> void:
	if ocupado or sev.estado == Severino.Estado.MORTO: return
	var p := sev.global_position
	for s: Dictionary in sala.saidas:
		var cruzou := false
		match str(s.lado):
			"esquerda": cruzou = p.x < 2.0 and p.y >= s.de and p.y <= s.ate
			"direita": cruzou = p.x > sala.limites.size.x - 2.0 and p.y >= s.de and p.y <= s.ate
			"cima": cruzou = p.y < 6.0 and p.x >= s.de and p.x <= s.ate
			"baixo": cruzou = p.y > sala.limites.size.y + 20.0 and p.x >= s.de and p.x <= s.ate
		if cruzou:
			if not Jogo.condicao(str(s.se)): continue
			trocar_sala(str(s.sala), str(s.entrada))
			return
	if p.y > sala.limites.size.y + 26.0:
		sev.cair_em_perigo()

func trocar_sala(id: String, entrada: String) -> void:
	if ocupado: return
	ocupado = true
	var de := sala.id
	sev.entrar_cena(0.0)
	await Jogo.fechar_cortina(0.16)
	capitulo.ao_sair(de, id)
	carregar(id, entrada)
	Jogo.salvar_sala(id, entrada)
	await get_tree().physics_frame
	ocupado = false
	Jogo.abrir_cortina(0.18)

func _caiu() -> void:
	if ocupado: return
	ocupado = true
	await get_tree().create_timer(0.10).timeout
	await Jogo.fechar_cortina(0.10)
	sev.voltar_ao_apoio()
	_piso = sev.pos_visual().y
	_cam = _alvo_camera()
	_posicionar_camera(1.0)
	ocupado = false
	Jogo.abrir_cortina(0.12)

func _morreu() -> void:
	if ocupado: return
	ocupado = true
	tremer(4.0, 0.2)
	await get_tree().create_timer(0.36).timeout
	await Jogo.fechar_cortina(0.12)
	_reerguer()
	await get_tree().physics_frame
	ocupado = false
	Jogo.abrir_cortina(0.14)

func _reerguer() -> void:
	sev.vida = Severino.VIDA_MAX
	Jogo.partida["vida"] = Severino.VIDA_MAX
	carregar(sala.id, Jogo.entrada_atual)
	sev.vida_mudou.emit()
	sev._tocar_anim("retorno", 0.3)
	Som.tocar("retorno", -4.0)

func recomecar_sala() -> void:
	if ocupado or Jogo.em_conversa or sev.estado in [Severino.Estado.CENA, Severino.Estado.MORTO]: return
	ocupado = true
	await Jogo.fechar_cortina(0.12)
	_reerguer()
	await get_tree().physics_frame
	ocupado = false
	Jogo.abrir_cortina(0.14)

func _ver_reinicio(dt: float) -> void:
	if not Input.is_action_pressed("reiniciar"):
		_segura = 0.0
		return
	if Config.usando_controle:
		_segura += dt
		if _segura >= TEMPO_SEGURAR and _segura - dt < TEMPO_SEGURAR: recomecar_sala()
	elif Input.is_action_just_pressed("reiniciar"):
		recomecar_sala()

# ------------------------------------------------------------------ interação
func _ver_interacao() -> void:
	var melhor: Node = null
	if sev.estado == Severino.Estado.NORMAL and not Jogo.em_conversa:
		var dmin := 1e9
		var espaco2d := get_world_2d().direct_space_state
		for n in get_tree().get_nodes_in_group("interagivel"):
			if not n.pode_interagir(): continue
			var d: Vector2 = (n as Node2D).global_position - sev.global_position
			if absf(d.x) > 34.0 or absf(d.y) > 30.0: continue
			var q := PhysicsRayQueryParameters2D.create(sev.global_position + Vector2(0, -16), (n as Node2D).global_position + Vector2(0, -16), 1)
			if not espaco2d.intersect_ray(q).is_empty(): continue
			var nota := absf(d.x) - (10.0 if signf(d.x) == sev.olhar else 0.0)
			if nota < dmin:
				dmin = nota
				melhor = n
	alvo_interacao = melhor
	hud.mostrar_interacao(melhor)
	if melhor and Input.is_action_just_pressed("interagir") and sev._no_chao:
		hud.mostrar_interacao(null)
		sev.esquecer_comandos()
		melhor.interagir()

func evento(id: String, no: Node = null) -> void:
	capitulo.evento(id, no)

# ------------------------------------------------------------------ conversas
func conversar(id: String, depois := Callable()) -> void:
	var c: Dictionary = Dados.dialogos.get("cenas", {}).get(id, {})
	if c.is_empty():
		push_error("Conversa ausente: %s" % id)
		return
	abrir_falas(c.linhas, func() -> void:
		for m: String in c.get("marcar", []): Jogo.marcar(m)
		if str(c.get("evento", "")) != "": evento(str(c.evento), null)
		if depois.is_valid(): depois.call())

func abrir_falas(linhas: Array, depois := Callable()) -> void:
	_fim_conversa = depois
	Jogo.em_conversa = true
	hud.mostrar_interacao(null)
	get_tree().paused = true
	Som.conversa(true)
	Som.tocar("fala_abre", -6.0)
	# a caixa nunca cobre quem conversa: se estão na metade de baixo, ela sobe e o painel de vida dá lugar
	var em_cima := sev.get_global_transform_with_canvas().origin.y > dialogo.topo() - 6.0
	dialogo.offset.y = 6.0 - dialogo.topo() if em_cima else 0.0
	hud.visible = not em_cima
	dialogo.abrir(linhas)

func _conversa_terminou() -> void:
	Som.conversa(false)
	sev.esquecer_comandos()
	var f := _fim_conversa
	_fim_conversa = Callable()
	# um quadro de folga: o botão que fechou não vira pulo nem golpe
	await get_tree().process_frame
	if dialogo.ativo: return
	hud.visible = true
	Jogo.em_conversa = false
	get_tree().paused = false
	sev.esquecer_comandos()
	if f.is_valid(): f.call()

# ------------------------------------------------------------------ câmera
func _alvo_camera() -> Vector2:
	return Vector2(sev.pos_visual().x + _adiante, (_piso if int(Config.obter("camera_ritmo")) == 0 else sev.pos_visual().y) - 34.0)

func tremer(forca: float, tempo: float) -> void:
	if Config.obter("movimento_reduzido"): return
	forca *= [0.0, 0.55, 1.0][clampi(int(Config.obter("tremor")), 0, 2)]
	if forca <= 0.0: return
	if forca >= _tremor:
		_tremor = forca
	_tremor_t = maxf(_tremor_t, tempo)

func _process(dt: float) -> void:
	if sala == null: return
	_posicionar_camera(dt)
	if sala.fase() == 2: _ciclo(dt)
	# espessura da névoa acompanha a câmera
	(nevoa.material as ShaderMaterial).set_shader_parameter("camera", camera.position)

func _posicionar_camera(dt: float) -> void:
	var rit: Array = RITMOS[clampi(int(Config.obter("camera_ritmo")), 0, 2)]
	var olha := clampf(sev.velocity.x * rit[0], -rit[1], rit[1]) if absf(sev.velocity.x) > 40.0 else sev.olhar * 18.0
	_adiante = lerpf(_adiante, olha, 1.0 - exp(-rit[2] * dt))
	# pulo no mesmo lugar não sacode a tela: ela só sobe quando ele pousa mais alto ou passa da folga
	var y_sev := sev.pos_visual().y
	_piso = y_sev if sev._no_chao or dt >= 1.0 else clampf(_piso, y_sev - 40.0, y_sev + 46.0)
	var alvo := _alvo_camera()
	var ky: float = rit[5] if sev.velocity.y > 220.0 or absf(alvo.y - _cam.y) > 70.0 else rit[4]
	_cam.x = lerpf(_cam.x, alvo.x, 1.0 - exp(-rit[3] * dt)) if dt < 1.0 else alvo.x
	_cam.y = lerpf(_cam.y, alvo.y, 1.0 - exp(-ky * dt)) if dt < 1.0 else alvo.y
	var p := _cam
	var lim := sala.limites
	# meia tela de verdade, já com o zoom: sem isto a borda da sala nunca aparecia e o chefe saía do quadro
	var meia := Vector2(320, 180) / camera.zoom
	p.x = clampf(p.x, meia.x, maxf(meia.x, lim.size.x - meia.x))
	p.y = clampf(p.y, meia.y, maxf(meia.y, lim.size.y - meia.y))
	_fixa = move_toward(_fixa, 1.0 if camera_fixa != Vector2.INF else 0.0, dt * 1.7)
	if camera_fixa != Vector2.INF: _fixa_em = camera_fixa
	if _fixa > 0.0:
		var u := smoothstep(0.0, 1.0, _fixa)
		camera.zoom = Vector2.ONE * lerpf(_zoom(), 1.0, u)
		p = p.lerp(_fixa_em, u)
		meia = Vector2(320, 180) / camera.zoom
		p.x = clampf(p.x, meia.x, maxf(meia.x, lim.size.x - meia.x))
	elif sala: camera.zoom = Vector2.ONE * _zoom()
	if lim.size.x > meia.x * 2.0: _cam.x = clampf(_cam.x, meia.x - 1.0, lim.size.x - meia.x + 1.0)
	if lim.size.y > meia.y * 2.0: _cam.y = clampf(_cam.y, meia.y - 1.0, lim.size.y - meia.y + 1.0)
	p = p.snapped(Vector2.ONE * pixel())
	var treme := Vector2.ZERO
	if _tremor_t > 0.0 and not get_tree().paused:
		_tremor_t -= dt
		treme = Vector2(randf_range(-_tremor, _tremor), randf_range(-_tremor, _tremor)).round()
		if _tremor_t <= 0.0: _tremor = 0.0
	camera.position = p + treme
	camera.force_update_scroll()
	fundo.camera = camera.position

## Vila: a luz oscila devagar entre fim de tarde e penumbra. Só cor; nada na jogabilidade depende dela.
func _ciclo(dt: float) -> void:
	_t_ciclo += dt
	var u := 0.5 - 0.5 * cos(_t_ciclo * TAU / 210.0)
	tom.color = _tom_base.lerp(_tom_base * Color(0.80, 0.78, 0.98), u)
