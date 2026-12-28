class_name Espinhos extends Area2D
## Fileira de espinhos: custa um coração e devolve ao último apoio seguro.

@export var largura := 1
@export_enum("cima", "direita", "baixo", "esquerda") var direcao := 0

func _ready() -> void:
	add_to_group("perigo_fixo")
	collision_layer = 8
	collision_mask = 2
	var tema: String = ["sertao", "vila", "vale", "caverna", "gelo", "cemiterio", "fortaleza", "deserto", "ruina", "arraial", "arruado", "caatinga", "trem", "canion", "fazenda", "casarao", "serra", "mina", "torre", "horizonte"][clampi(_fase() - 1, 0, 19)]
	for i in largura:
		var s := Sprite2D.new()
		var a := AtlasTexture.new()
		a.atlas = load("res://cenarios/tilesets/%s.png" % tema)
		a.region = Rect2((8 + direcao) * 16, 6 * 16, 16, 16)
		s.texture = a
		s.centered = false
		s.position = Vector2(i * 16, -16)
		add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura * 16 - 6, 7)
	f.shape = r
	f.position = Vector2(largura * 8, -4)
	add_child(f)
	body_entered.connect(_tocou)

func _fase() -> int:
	var n := get_parent()
	while n and not n is Sala: n = n.get_parent()
	return (n as Sala).fase() if n else 1

func _tocou(c: Node2D) -> void:
	if c is Severino:
		c.cair_em_perigo()

func distancia(p: Vector2) -> float:
	var a := global_position.x
	var dx := maxf(maxf(a - p.x, 0.0), p.x - (a + largura * 16))
	return Vector2(dx, p.y - global_position.y).length()
