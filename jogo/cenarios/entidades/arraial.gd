class_name Arraial extends Node2D
## A vila onde o forró não para: palco, trio, casais e luzes, tudo no compasso da faixa que está tocando.

const NOMES := {"forro_1": "Coração de Neon", "forro_2": "Saudade de Lata", "forro_3": "Poeira no Salão"}
const CORES := ["#FF4878", "#FFC840", "#40D8C0", "#A868FF"]
@export var pares := "-11,-7,8,12,16,-15"      # posição de cada casal, em tiles, a partir do palco
@export var para := ""               # marca que manda todo mundo embora
var _parou := false
var _banda: Array[Sprite2D] = []
var _casais: Array[Sprite2D] = []
var _luzes: Array[PointLight2D] = []
var _caixas: Array[Sprite2D] = []
var _notas: Array = []
var _ultima := -1

func _ready() -> void:
	add_to_group("interagivel")
	_figura("cenarios/objetos/palco", 1, Vector2(0, 1), -2)
	for lado: int in [-1, 1]: _caixas.append(_figura("cenarios/objetos/caixa_som", 1, Vector2(lado * 96, 0), -1))
	for q: Array in [["sanfona", 0], ["zabumba", -38], ["triangulo", 38]]:
		var s := _figura("personagens/npcs/banda_%s" % q[0], 4, Vector2(q[1], -23), 0)
		_material(s)
		_banda.append(s)
	var i := 0
	for x in pares.split(",", false):
		var s := _figura("personagens/npcs/par_%d" % (i % 4 + 1), 8, Vector2(float(x) * 16.0, 0), 0)
		_material(s)
		_casais.append(s)
		i += 1
	for k in 4:
		var l := PointLight2D.new()
		l.texture = load("res://cenarios/efeitos/luz.png")
		l.color = Color(CORES[k])
		l.texture_scale = 2.6
		l.position = Vector2(-150 + k * 100, -60)
		add_child(l)
		_luzes.append(l)
	Som.faixa_mudou.connect(_anunciar)
	_anunciar.call_deferred(Som.faixa)
	_ver_parada("")
	Jogo.marca_mudou.connect(_ver_parada)

func _ver_parada(_m: String) -> void:
	if para == "" or not Jogo.tem(para): return
	_parou = true
	_notas.clear()
	for s in _banda + _casais: s.visible = false
	for l in _luzes: l.visible = false
	queue_redraw()

func _anunciar(f: String) -> void:
	if is_inside_tree() and Jogo.mundo and (NOMES.has(f) or Som.musica_do_jogador(f)): Jogo.mundo.hud.avisar("Tocando: %s" % str(NOMES.get(f, f)).left(40))

func _figura(arq: String, quadros: int, pes: Vector2, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://%s.png" % arq)
	s.hframes = quadros
	s.offset = Vector2(0, -s.texture.get_height() / 2.0 + 1.0)
	s.position = pes
	s.z_index = z
	add_child(s)
	return s

func _material(s: Sprite2D) -> void:
	s.material = Mundo.material_personagem()
	s.add_to_group("figura")

func _process(dt: float) -> void:
	if _parou: return
	var b := Som.batida()
	var n := int(b)
	var u := b - n
	var calmo: bool = bool(Config.obter("movimento_reduzido")) or not Config.obter("flashes")
	for i in _banda.size():
		_banda[i].frame = int(b * 2.0 + i) % 4
		_banda[i].position.y = -23.0 - (1.0 if u < 0.25 and i != 1 else 0.0)
	for i in _casais.size(): _casais[i].frame = int(b * 2.0 + i * 2) % 8
	for i in _caixas.size(): _caixas[i].scale = Vector2.ONE * (1.0 + (0.0 if calmo else 0.05 * maxf(0.0, 1.0 - u * 3.0)))
	for i in _luzes.size():
		_luzes[i].energy = 0.38 if calmo else 0.22 + 0.5 * (1.0 - u) * (1.0 if (n + i) % 2 == 0 else 0.25)
	if n != _ultima:
		_ultima = n
		if _notas.size() < 14: _notas.append([Vector2(randf_range(-60, 60), -62), randf_range(-14, 14), 0.0, CORES[n % 4]])
	for q: Array in _notas:
		q[2] += dt
		q[0] += Vector2(q[1] + sin(q[2] * 4.0) * 12.0, -26.0) * dt
	_notas = _notas.filter(func(q: Array) -> bool: return q[2] < 2.4)
	queue_redraw()

## notas musicais em pixel
func _draw() -> void:
	for q: Array in _notas:
		var p: Vector2 = q[0].round()
		var c := Color(Color(q[3]), clampf(2.4 - q[2], 0.0, 1.0))
		draw_rect(Rect2(p + Vector2(-3, 3), Vector2(4, 3)), c)
		draw_rect(Rect2(p + Vector2(0, -5), Vector2(1, 9)), c)
		draw_rect(Rect2(p + Vector2(1, -5), Vector2(3, 2)), c)

func pode_interagir() -> bool: return not _parou
func rotulo_interacao() -> String: return "PEDIR OUTRA"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -66)
func interagir() -> void:
	Som.tocar("menu_ok")
	Som.proxima()
