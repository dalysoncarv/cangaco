class_name MariaFesta extends Node2D
## Depois do resgate, Maria dança na vila no compasso da música. É ela quem mostra a carta que abre o último ato
## e, no fim de tudo, quem chama para a dança que leva aos créditos.

@export var condicao := "maria_salva"
var _s: Sprite2D

func _ready() -> void:
	add_to_group("interagivel")
	add_child(SombraPes.new())
	_s = Sprite2D.new()
	_s.texture = load("res://personagens/npcs/maria_danca.png")
	_s.hframes = 8
	_s.offset = Vector2(2, -27)
	_s.material = Mundo.material_personagem()
	_s.add_to_group("figura")
	add_child(_s)
	visible = Jogo.condicao(condicao)

func _process(_dt: float) -> void:
	if visible: _s.frame = int(Som.batida() * 2.0) % 8

func pode_interagir() -> bool: return visible
func rotulo_interacao() -> String: return "CONVERSAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -60)

func interagir() -> void:
	var m: Mundo = Jogo.mundo
	if m.sala.id == "20C":
		m.abrir_falas([
			["maria", "Escuta só. Água correndo e sanfona tocando ao mesmo tempo."],
			["severino", "A gente começou isso procurando uma lata d'água."],
			["maria", "E achou três nomes, uma serra, uma mina e um horizonte inteiro."],
			["severino", "E achei você."],
			["maria", "Então vem. Essa música é a nossa."]], func() -> void: m.evento("ver_creditos", self))
	elif Jogo.tem("chefao_senhor"):
		m.abrir_falas([
			["maria", "Voltou para o forró? O sertão está verde e você ainda quer dançar?"],
			["severino", "Agora é que eu quero."]], func() -> void: m.evento("ver_creditos", self))
	elif Jogo.tem("ato4"):
		m.abrir_falas([["maria", "A Santa da Serra está esperando. Eu junto o povo e encontro você no horizonte. Vamos?"]], func() -> void: m.evento("ir_para_a_serra", self))
	else:
		m.abrir_falas([
			["maria", "Olha só quem aprendeu a dançar!"],
			["severino", "Foi o caminho. Quem desvia de bala aprende o passo."],
			["maria", "Antes da próxima música, leia isto. Achei na gaveta do Bigode."],
			["", "Uma carta carimbada. O mesmo ferro dos recibos da feira. No lugar do nome, um raspão."],
			["maria", "O Bigode era só empregado. Quem manda mora no horizonte vermelho e vai fechar as três comportas."],
			["severino", "Sem elas, o sertão inteiro seca de vez."],
			["maria", "Primeiro a serra, depois a mina e a torre. Eu junto o povo e encontro você lá."]], func() -> void: m.evento("ir_para_a_serra", self))
