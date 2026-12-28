class_name Visita extends Figura
## Quem já foi chefe e agora mora no sertão verde: o Coronel cuida da comporta, Sebastião abriu barbearia.

@export_enum("coronel", "sebastiao") var quem := "coronel"
@export var vira := -1
const FALAS := {
	"coronel": [["coronel", "Agora eu tomo conta da comporta. Aberta."], ["severino", "E se mandarem fechar?"], ["coronel", "Vão ter que trazer a ordem com nome e sobrenome."]],
	"sebastiao": [["sebastiao_raspado", "Barbearia do Sebastião! Cabelo, barba e conselho."], ["severino", "E bigode?"], ["sebastiao_raspado", "Bigode eu não mexo mais. Trauma."]]}

func _ready() -> void:
	add_to_group("interagivel")
	if quem == "coronel": montar_figura("res://personagens/chefes/coronel.tres", Vector2(52, 70), 18)
	else:
		var f := SpriteFrames.new()
		f.add_animation("repouso")
		f.set_animation_speed("repouso", 2.0)
		for k: int in [38, 39]:
			var a := AtlasTexture.new()
			a.atlas = load("res://personagens/chefes/chefao_sebastiao.png")
			a.region = Rect2(k % 8 * 128, k / 8 * 112, 128, 112)
			f.add_frame("repouso", a)
		montar_figura(f, Vector2(60, 106), 20)
	tocar("repouso")
	virar(vira)
	tocar("repouso")

func pode_interagir() -> bool: return visible
func rotulo_interacao() -> String: return "CONVERSAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -84)
func interagir() -> void: Jogo.mundo.abrir_falas(FALAS[quem])
