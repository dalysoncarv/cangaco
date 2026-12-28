class_name Arena extends Node2D
## O bando fecha a estrada: a câmera trava, os homens vêm em ondas e o caminhão de Maria só sai quando o último cai.
## Quem cai no meio da briga volta na leva em que estava: as que já venceu ficam vencidas.

const LARGURA := 40                 # em tiles: a tela inteira
@export var ondas := "pistoleiro,pistoleiro"      # ondas separadas por |
@export var marca := ""
@export var zona := 27              # onde fica a barricada, em tiles
@export var salto := false          # no trem o caminhão pula do vagão
@export var com_caminhao := true    # na torre e na mina não há caminhão: vencer só abre o caminho
var ativa := false
var _fila: Array = []
var _vivos: Array = []
var _falta: Array = []
var _onda := 0                      # levas que já entraram, contando as vencidas antes de cair
var _total := 0
var _t := 0.0
var _paredes: Array[StaticBody2D] = []
var _caixas: StaticBody2D
var caminhao: Caminhao

func _ready() -> void:
	add_to_group("arena")
	if marca != "" and Jogo.tem(marca): return
	if com_caminhao:
		caminhao = Caminhao.new()
		caminhao.position = Vector2(zona * 16 + 116, 0)
		if salto: caminhao.salto = LARGURA * 16 - 40.0
		add_child(caminhao)
	_montar_barricada()
	_parede(zona * 16 + 8)
	for o in ondas.split("|", false): _fila.append(Array(o.split(",", false)))
	_total = _fila.size()
	_onda = clampi(int(Jogo.partida.get_or_add("levas", {}).get(marca, 0)), 0, _total - 1)
	for i in _onda: _fila.pop_front()

## parede que só segura gente: as balas passam por cima da barricada
func _parede(x: float) -> void:
	var p := StaticBody2D.new()
	p.collision_layer = 32
	p.collision_mask = 0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 900)
	f.shape = r
	p.add_child(f)
	p.position = Vector2(x, -300)
	add_child(p)
	_paredes.append(p)

func _montar_barricada() -> void:
	_caixas = StaticBody2D.new()
	_caixas.collision_layer = 1
	_caixas.collision_mask = 0
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 62)
	f.shape = r
	f.position = Vector2(0, -31)
	_caixas.add_child(f)
	_caixas.position = Vector2(zona * 16 + 10, 0)
	var y := 0.0
	for n: String in ["caixote", "barril", "fardo"]:
		var s := Sprite2D.new()
		s.texture = load("res://cenarios/objetos/%s.png" % n)
		var h := s.texture.get_height()
		s.position = Vector2(0, y - h / 2.0 + 1)
		y -= h - 4
		_caixas.add_child(s)
	add_child(_caixas)

func _physics_process(dt: float) -> void:
	if _caixas == null: return
	_t += dt
	var s := get_tree().get_first_node_in_group("severino") as Severino
	if s == null or Jogo.mundo == null: return
	if not ativa:
		if s.no_controle() and s._no_chao and s.global_position.x > global_position.x + 80.0 and s.global_position.x < global_position.x + zona * 16.0: _comecar()
		return
	_vivos = _vivos.filter(func(v: Variant) -> bool: return is_instance_valid(v) and v.estado != Vilao.E.MORTO)
	if not _falta.is_empty():
		if _t > 0.4 and not Jogo.em_conversa:
			_t = 0.0
			_chamar(_falta.pop_front(), s)
		return
	if _vivos.is_empty():
		if _t < 0.7: return
		_guardar_leva()
		if _fila.is_empty(): _vencer(s)
		else:
			_onda += 1
			_falta = _fila.pop_front()
			Som.tocar("assobio", -2.0, 0.04, true)
			Jogo.mundo.hud.avisar("O bando vem aí!  1 de %d" % _total if _onda == 1 else "Leva %d de %d" % [_onda, _total] if not _fila.is_empty() else "É a última leva!")
			_t = 0.0
	else: _t = 0.0

func _guardar_leva() -> void:
	if marca == "" or _onda <= int(Jogo.partida["levas"].get(marca, 0)) or _fila.is_empty(): return
	Jogo.partida["levas"][marca] = _onda
	Salvar.gravar(Jogo.partida)

func _comecar() -> void:
	ativa = true
	_t = 0.0
	_parede(4)
	Jogo.mundo.camera_fixa = Vector2(global_position.x + LARGURA * 8.0, 184)
	Jogo.mundo.evento("arena_" + marca, self)

func _chamar(especie: String, s: Severino) -> void:
	var v := Vilao.new()
	v.especie = especie
	v.persegue = true
	# cai do alto, do lado mais longe de Severino, nunca dentro de pedra
	var melhor := Vector2.ZERO
	var nota := -1e9
	for k: float in [3.5, 7.0, 11.0, 15.0, 19.0, zona - 3.0]:
		var p := Vector2(k * 16.0, -178)
		if _cheio(global_position + p): p.y = -40
		if _cheio(global_position + p): continue
		var n := minf(absf(global_position.x + p.x - s.global_position.x), 190.0) + randf() * 40.0
		for o: Vilao in _vivos: n -= maxf(0.0, 60.0 - absf(o.position.x - p.x))
		if n > nota:
			nota = n
			melhor = p
	v.position = melhor
	add_child(v)
	v.gritar()
	_vivos.append(v)

func _cheio(p: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p + Vector2(0, -12)
	q.collision_mask = 1
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()

func _vencer(s: Severino) -> void:
	ativa = false
	var c := _caixas
	_caixas = null
	Projetil.limpar(get_tree())
	if marca != "": Jogo.marcar(marca)
	Jogo.partida["levas"].erase(marca)
	Salvar.gravar(Jogo.partida)
	if caminhao:
		caminhao.fugir()
		Jogo.mundo.hud.avisar("Estão levando Maria!  →")
		Som.tocar("buzina", -4.0)
	else:
		Jogo.mundo.hud.avisar("Caminho aberto  →")
		Som.tocar("trava", 0.0)
		Jogo.mundo.evento("venceu_" + marca, self)
	if s.vida < s.VIDA_MAX:
		var h := Coletavel.new()
		h.tipo = "coracao"
		h.position = Vector2(clampf(s.global_position.x - global_position.x + 40.0, 40.0, zona * 16.0 - 40.0), -20)
		add_child(h)
	await get_tree().create_timer(1.1, false).timeout
	if not is_inside_tree(): return
	for i in 3: Efeito.estilhacos(self, c.position + Vector2(0, -12 - i * 20), Color("#B87444"), 9, 160.0)
	Som.tocar("telha_quebra")
	c.queue_free()
	for p in _paredes: p.queue_free()
	_paredes.clear()
	Jogo.mundo.camera_fixa = Vector2.INF
