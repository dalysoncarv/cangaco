class_name Feixe extends Node2D
## Coluna de luz que desce do céu: um risco no chão avisa onde, depois ela queima por um instante.

var espera := 0.85
var duracao := 0.45
var meia := 13.0
var cor := Color("#FFE89A")
var _t := 0.0

static func lancar(pai: Node, pos: Vector2, espera_: float, cor_ := Color("#FFE89A"), meia_ := 13.0) -> Feixe:
	var f := Feixe.new()
	f.position = pos.round()
	f.espera = espera_ * (1.35 if Config.obter("assistida") else 1.0)
	f.cor = cor_
	f.meia = meia_
	pai.add_child(f)
	return f

func _ready() -> void:
	add_to_group("feixe")
	z_index = 7
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m

func _physics_process(dt: float) -> void:
	var antes := _t
	_t += dt
	if antes < espera and _t >= espera:
		Som.tocar_em("feixe", global_position, -4.0, true)
		if Jogo.mundo: Jogo.mundo.tremer(1.5, 0.1)
	if _t > espera and _t < espera + duracao:
		var s := get_tree().get_first_node_in_group("severino") as Severino
		if s and absf(s.global_position.x - global_position.x) < meia + 4.0 and s.global_position.y < global_position.y + 6.0: s.sofrer(global_position)
	if _t > espera + duracao + 0.2: queue_free()
	queue_redraw()

func _draw() -> void:
	if _t < espera:
		var u := clampf(_t / espera, 0.0, 1.0)
		var w := roundf(meia * (0.35 + 0.65 * u))
		draw_rect(Rect2(-w, -2, w * 2.0, 2), cor if int(_t * 16.0) % 2 == 0 else Color.WHITE)
		for y in range(-360, 0, 12): draw_rect(Rect2(-1, y + int(_t * 90.0) % 12, 1, 5), Color(cor, 0.25 + 0.5 * u))
		return
	var k := _t - espera
	var g := meia * (minf(1.0, k / 0.05) if k < duracao else maxf(0.0, 1.0 - (k - duracao) / 0.2))
	draw_rect(Rect2(roundf(-g), -400, roundf(g * 2.0), 400), Color(cor, 0.45))
	draw_rect(Rect2(roundf(-g * 0.66), -400, roundf(g * 1.32), 400), Color(cor.lightened(0.4), 0.7))
	draw_rect(Rect2(roundf(-g * 0.3), -400, roundf(g * 0.6), 400), Color(1, 1, 1, 0.95))
	for i in 6: draw_rect(Rect2(roundf(sin(i * 2.4 + _t * 30.0) * meia * 1.5), -3 - int(_t * 60.0 + i * 5) % 14, 2, 2), cor)

static func limpar(arvore: SceneTree) -> void:
	for f in arvore.get_nodes_in_group("feixe"): f.queue_free()
