extends RefCounted
## Sala de medidas construída em código: tolerâncias, paredes, tetos, quinas, dash, pranchas, telhas e laço.
var t: SceneTree
var sala: Node2D
var s: Severino

func montar(blocos: Array, em := Vector2(100, 200)) -> void:
	if sala: sala.free()
	t.soltar_tudo()
	sala = Node2D.new()
	t.root.add_child(sala)
	for b: Array in blocos:
		var c := StaticBody2D.new()
		c.collision_mask = 0
		c.collision_layer = 16 if b.size() > 1 else 1
		var f := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = (b[0] as Rect2).size
		f.shape = r
		f.one_way_collision = b.size() > 1
		c.position = (b[0] as Rect2).get_center()
		c.add_child(f)
		sala.add_child(c)
	s = load("res://personagens/severino/severino.tscn").instantiate()
	s.position = em
	sala.add_child(s)
	s.vida = 8
	await t.fisica(12)

func ate(cond: Callable, limite := 240) -> int:
	for i in limite:
		if cond.call(): return i
		await t.physics_frame
	return -1

func altura(segura: int) -> float:
	var y0 := s.global_position.y
	var topo := y0
	t.apertar("pular")
	for i in 70:
		if i == segura: t.apertar("pular", false)
		await t.physics_frame
		topo = minf(topo, s.global_position.y)
	t.apertar("pular", false)
	await ate(func() -> bool: return s._no_chao)
	return y0 - topo

const CHAO := Rect2(-400, 200, 1400, 40)
func rodar(t_: SceneTree) -> void:
	t = t_
	await montar([[CHAO]])
	var cheio := await altura(60)
	var curto := await altura(2)
	t.conferir("pulo variável", cheio > 44.0 and cheio < 60.0 and curto < cheio * 0.62, "cheio %.1f px, toque %.1f px" % [cheio, curto])
	# um comando, um salto
	t.apertar("pular")
	var saltos := 0
	for i in 160:
		await t.physics_frame
		if s.velocity.y < -290.0: saltos += 1
	t.apertar("pular", false)
	t.conferir("segurar pular não repete o salto", saltos <= 2, "quadros de impulso %d" % saltos)
	await _coiote()
	await _memoria()
	await _paredes()
	await _tetos()
	await _dash()
	await _pranchas()
	await _telhas()
	await _laco()
	await _dano()
	sala.free()

func _coiote() -> void:
	var r: Array = []
	for espera: int in [1, 3, 9]:
		await montar([[Rect2(0, 200, 120, 40)], [Rect2(-400, 420, 1400, 40)]], Vector2(80, 200))
		t.apertar("direita")
		await ate(func() -> bool: return not s._no_chao)
		await t.fisica(espera)
		t.apertar("pular")
		await t.fisica(3)
		r.append(s.velocity.y < -200.0)
		t.soltar_tudo()
	t.conferir("tolerância na borda (0,10 s)", r == [true, true, false], "1, 3 e 9 quadros depois da borda: %s" % [r])

func _memoria() -> void:
	var r: Array = []
	for antes: float in [14.0, 90.0]:
		await montar([[CHAO]], Vector2(100, 60))
		await ate(func() -> bool: return s.global_position.y > 200.0 - antes)
		t.apertar("pular")
		await t.fisica(2)
		t.apertar("pular", false)
		var subiu := await ate(func() -> bool: return s.velocity.y < -100.0, 30)
		r.append(subiu >= 0)
	t.conferir("memória do pulo (0,12 s)", r == [true, false], "apertado a 14 px e a 90 px do chão: %s" % [r])

func _paredes() -> void:
	await montar([[CHAO], [Rect2(200, -400, 40, 600)]], Vector2(180, 200))
	t.apertar("direita")
	t.apertar("pular"); await t.fisica(14); t.apertar("pular", false)
	await ate(func() -> bool: return s.velocity.y > 60.0)
	await t.fisica(20)
	var desliza := s.velocity.y
	var alturas: Array = []
	for k in 6:
		t.apertar("pular"); await t.fisica(16); t.apertar("pular", false)
		await ate(func() -> bool: return s._no_chao or (s.velocity.y > 0.0 and s._parede_perto() == 1), 90)
		alturas.append(200.0 - s.global_position.y)
	t.conferir("parede freia a queda", desliza <= Severino.DESLIZE_PAREDE + 1.0, "%.0f px/s" % desliza)
	t.conferir("uma parede sozinha não vira escada", alturas.max() < 110.0, "alturas %s" % [alturas.map(func(v: float) -> int: return int(v))])
	await montar([[CHAO], [Rect2(200, -600, 40, 800)], [Rect2(100, -600, 40, 740)]], Vector2(170, 200))
	var dir := 1
	t.apertar("direita"); t.apertar("pular"); await t.fisica(14); t.apertar("pular", false)
	for k in 6:
		await ate(func() -> bool: return s._coiote_parede > 0.05 and s._lado_parede == dir and s._trava_ar <= 0.0 and s.velocity.y > -60.0, 60)
		t.apertar("pular"); await t.fisica(2)
		dir = -dir
		t.apertar("direita", dir > 0); t.apertar("esquerda", dir < 0)
		await t.fisica(12); t.apertar("pular", false); await t.fisica(1)
	t.conferir("entre duas paredes dá para subir", s.global_position.y < 60.0, "subiu %.0f px" % (200.0 - s.global_position.y))

func _tetos() -> void:
	await montar([[CHAO], [Rect2(0, 130, 300, 40)]])
	var topo := 999.0
	t.apertar("pular")
	for i in 40:
		await t.physics_frame
		topo = minf(topo, s.global_position.y)
	t.conferir("teto baixo segura a cabeça", topo >= 170.0 + 26.0 - 0.5, "pés a %.1f, teto a 170" % topo)
	var r: Array = []
	for fora: float in [3.0, 9.0]:
		await montar([[CHAO], [Rect2(100.0 + 6.0 - fora, 120, 200, 30)]])
		t.apertar("pular")
		var y := 999.0
		for i in 26:
			await t.physics_frame
			y = minf(y, s.global_position.y)
		r.append(y < 176.0 - 6.0)
	t.conferir("quina de teto desvia até 4 px e bloqueia acima disso", r == [true, false], "3 px e 9 px: %s" % [r])

func _dash() -> void:
	var d: Array = []
	for m: Array in [["direita"], ["direita", "cima"], ["cima"]]:
		await montar([[Rect2(-400, 900, 1400, 40)]], Vector2(100, 200))
		s.velocity = Vector2.ZERO
		s.tem_dash = true
		for a: String in m: t.apertar(a)
		await t.fisica(1)
		t.apertar("dash")
		await ate(func() -> bool: return s.estado == Severino.Estado.DASH, 10)
		var de := s.global_position
		await ate(func() -> bool: return s.estado != Severino.Estado.DASH, 30)
		d.append(s.global_position.distance_to(de))
	t.conferir("dash percorre a mesma distância nas diagonais", absf(d[0] - d[1]) < 8.0 and absf(d[0] - d[2]) < 8.0, "%.1f, %.1f e %.1f px" % d)
	var usado := not s.tem_dash
	t.apertar("dash", false); await t.fisica(2); t.apertar("dash"); await t.fisica(3)
	t.conferir("um dash por voo", usado and s.estado != Severino.Estado.DASH)
	await montar([[CHAO], [Rect2(150, 100, 4, 100)]], Vector2(110, 200))
	t.apertar("direita"); t.apertar("dash")
	await t.fisica(24)
	t.conferir("dash não atravessa parede de 4 px", s.global_position.x < 150.0, "x %.1f" % s.global_position.x)
	t.soltar_tudo(); await t.fisica(20)
	t.conferir("dash recarrega no chão", s.tem_dash)

func _pranchas() -> void:
	await montar([[CHAO], [Rect2(40, 160, 120, 6), true]])
	t.apertar("pular"); await t.fisica(16); t.apertar("pular", false)
	await ate(func() -> bool: return s._no_chao, 90)
	var em_cima := absf(s.global_position.y - 160.0) < 1.0
	t.apertar("baixo"); await t.fisica(2); t.apertar("pular"); await t.fisica(3); t.apertar("pular", false); t.apertar("baixo", false)
	await ate(func() -> bool: return s._no_chao and s.global_position.y > 190.0, 90)
	t.conferir("prancha: sobe por baixo e desce com baixo + pular", em_cima and absf(s.global_position.y - 200.0) < 1.0, "topo %s, fim %.1f" % [em_cima, s.global_position.y])

func _telhas() -> void:
	await montar([[Rect2(-400, 300, 1400, 40)]], Vector2(100, 150))
	for q: Array in [[100.0, false], [300.0, true]]:
		var te := Telha.new()
		te.position = Vector2(q[0], 200)
		te.silenciosa = q[1]
		sala.add_child(te)
	await ate(func() -> bool: return s._no_chao)
	var pisou := Engine.get_physics_frames()
	await ate(func() -> bool: return s.global_position.y > 210.0)
	var quadros := Engine.get_physics_frames() - pisou
	t.conferir("telha avisa antes de cair", quadros >= 28 and quadros <= 44, "%d quadros" % quadros)
	s.global_position = Vector2(300, 199)
	await t.fisica(90)
	t.conferir("telha silenciosa segura", absf(s.global_position.y - 200.0) < 1.5, s.global_position.y)
	await t.fisica(80)
	s.global_position = Vector2(100, 170)
	await t.fisica(4)
	await ate(func() -> bool: return s._no_chao, 40)
	t.conferir("telha caída volta ao lugar", absf(s.global_position.y - 200.0) < 1.5, s.global_position.y)

func _laco() -> void:
	var r: Array = []
	for muro: bool in [false, true]:
		var b: Array = [[CHAO]]
		if muro: b.append([Rect2(128, 60, 8, 100)])
		await montar(b)
		var a := Argola.new()
		a.position = Vector2(162, 130)
		sala.add_child(a)
		t.apertar("direita"); t.apertar("cima")
		await t.fisica(1)
		s.velocity.x = 0.0
		r.append(s.argola_disponivel() == a)
		if not muro:
			t.apertar("direita", false); t.apertar("cima", false)
			t.apertar("lenco"); await t.fisica(2)
			var puxou := s.estado == Severino.Estado.LACO
			await ate(func() -> bool: return s.estado == Severino.Estado.NORMAL, 30)
			r.append(puxou and s.global_position.y < 175.0)
	t.conferir("laço alcança argola livre e recusa a que está atrás da parede", r == [true, true, false], r)

func _dano() -> void:
	await montar([[CHAO]])
	var v0 := s.vida
	s.sofrer(Vector2(0, 200)); var v1 := s.vida
	s.sofrer(Vector2(0, 200)); var v2 := s.vida
	t.conferir("dano tira um coração e protege por 0,9 s", v0 - v1 == 2 and v1 == v2, "%d → %d → %d meios" % [v0, v1, v2])
	t.config.valores["assistida"] = true
	await montar([[CHAO]])
	s.sofrer(Vector2(0, 200))
	t.conferir("assistida reduz o dano à metade", s.vida == 7, s.vida)
	t.config.valores["assistida"] = false
