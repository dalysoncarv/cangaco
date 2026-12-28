class_name Decoracao extends Sprite2D
## Peça de cenário. Pode depender de marcas do mundo e balançar com o vento.

@export var condicao := ""
@export var balanco := 0.0

func _ready() -> void:
	atualizar()
	Jogo.marca_mudou.connect(func(_m: String) -> void: atualizar())
	if balanco > 0.0:
		var m := ShaderMaterial.new()
		m.shader = load("res://cenarios/shaders/folhagem.gdshader")
		m.set_shader_parameter("amplitude", balanco)
		m.set_shader_parameter("fase", position.x * 0.05)
		var esp := texture.resource_path.replace(".png", "_espessura.png")
		if ResourceLoader.exists(esp):
			m.set_shader_parameter("espessura", load(esp))
			m.set_shader_parameter("transmissao", 0.55)
		material = m

func atualizar() -> void:
	visible = Jogo.condicao(condicao)
