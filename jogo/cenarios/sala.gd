class_name Sala extends Node2D
## Sala do capítulo: camadas de tiles, decoração e entidades. Assada de cenarios/salas_fonte e editável no Godot.

@export var id := ""
@export var titulo := ""
@export var tamanho := Vector2i(40, 23)
@export var musica := ""
@export var ambiente := ""
@export var tom := Color.WHITE
@export var segura := false
@export var festa := false          # na festa, quem para dança
@export var fundo := 0             # paisagem de outra fase; 0 usa a da própria
@export var entradas: Dictionary = {}
@export var saidas: Array = []

var limites: Rect2

func _ready() -> void:
	limites = Rect2(Vector2.ZERO, Vector2(tamanho * 16))
	# paredes invisíveis nos lados sem passagem
	for lado: String in ["esquerda", "direita"]:
		var corpo := StaticBody2D.new()
		corpo.collision_layer = 1
		corpo.collision_mask = 0
		var f := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(16, limites.size.y + 800)
		f.shape = r
		corpo.add_child(f)
		corpo.position = Vector2(-8 if lado == "esquerda" else limites.size.x + 8, limites.size.y / 2.0)
		corpo.name = "Parede" + lado.capitalize()
		add_child(corpo)
	for s: Dictionary in saidas:
		if s.lado in ["esquerda", "direita"]:
			var p := get_node("Parede" + str(s.lado).capitalize()) as StaticBody2D
			p.position.x += -24 if s.lado == "esquerda" else 24

	_ocluir()

## 05 · sombras direcionais seletivas: só tábuas suspensas e coberturas projetam. Massa e perigos ficam de fora para não esconder os pés.
func _ocluir() -> void:
	var c := get_node_or_null("Pranchas") as TileMapLayer
	if c == null: return
	var celulas := c.get_used_cells()
	celulas.sort()
	for k in celulas:
		if (k - Vector2i(1, 0)) in celulas: continue
		var n := 1
		while (k + Vector2i(n, 0)) in celulas: n += 1
		oclusor(Rect2(k.x * 16 + 1, k.y * 16 + 1, n * 16 - 2, 4))
	for d in find_children("*", "Decoracao", true, false):
		var t: Texture2D = (d as Decoracao).texture
		if t == null: continue
		var nome := t.resource_path.get_file().get_basename()
		if nome in ["banca", "toldo", "cobertura"]:
			var r: Rect2 = (d as Decoracao).get_rect()
			oclusor(Rect2((d as Decoracao).position + r.position + Vector2(3, 6), Vector2(r.size.x - 6, 5)))

func oclusor(r: Rect2) -> void:
	var o := LightOccluder2D.new()
	var p := OccluderPolygon2D.new()
	p.polygon = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	o.occluder = p
	add_child(o)

func fase() -> int:
	return int(id.substr(0, 2))

func paisagem() -> int: return fundo if fundo > 0 else fase()

func entrada(nome: String) -> Array:
	if entradas.has(nome):
		return entradas[nome]
	return entradas.values()[0]

## Superfície sob um ponto, para sons de passo e poeira.
func superficie(pos: Vector2) -> String:
	for nome: String in ["Pranchas", "Construcao", "Massa"]:
		var c := get_node_or_null(nome) as TileMapLayer
		if c:
			var d := c.get_cell_tile_data(c.local_to_map(c.to_local(pos)))
			if d and str(d.get_custom_data("superficie")) != "":
				return d.get_custom_data("superficie")
	return "areia"

func perto_de_perigo(pos: Vector2, raio := 26.0) -> bool:
	for p: Node2D in get_tree().get_nodes_in_group("perigo_fixo"):
		if p.has_method("distancia") and p.distancia(pos) < raio:
			return true
	return false

func entidades(grupo: String) -> Array[Node]:
	return get_tree().get_nodes_in_group(grupo).filter(func(n: Node) -> bool: return is_ancestor_of(n))
