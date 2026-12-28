class_name Morador extends Figura
## Morador das fases 4 a 16. Conversa pelo mesmo botão e balão das outras fases.

@export var quem := "antonio"
@export var fala := ""        # conjunto de falas; vazio usa o do próprio morador
@export var vira := 1
@export var condicao := ""
const FALAS := {
	"rapto_sanfoneiro": ["Quebraram meu fole, mas o pé ainda bate.", "O caminhão desceu pela rua da igreja. Corre, homem!"],
	"rapto_celina": ["Aquele do Bigode é o homem mais temido da vila. Nem cachorro late para ele.", "Quem anda de tábua no peito não teme bala. Puxe a tábua com o lenço."],
	"rapto_ze": ["Dinamite que chega também volta! Bata nela com o lenço."],
	"padre": ["Estas almas não são más, meu filho. São gente que ninguém chorou.", "Olhe para cima também: pedra que treme é pedra que cai."],
	"maria": ["Você subiu até aqui? Então merece.", "Esta Luger foi de um volante que mudou de lado. Mire para cima ou na diagonal, e atire com juízo."],
	"celina": ["Cemitério antigo se atravessa sem pressa e sem assobiar.", "Aquele vulto joga espinho por cima. Chegue perto que ele erra."],
	"antonio": ["Essa fortaleza já guardou farinha. Hoje guarda só medo.", "Depois dela vem o deserto. E quem manda no deserto não divide água."],
	"ronaldo": ["Cuidado com as galinhas, são do meu compadre!", "O Chefe do Deserto cansa quando recarrega. É aí que você acerta."],
	"ze": ["Bora, Severino! A cidade sumiu do mapa, mas o mandacaru grandão lembra dela.", "Quando a terra rachar, saia de cima. Depois da raiz ele fica aberto."],
	"festa_padre": ["Até o sino da capela entrou no compasso, meu filho.", "Pecado é ficar parado. Pare um instante e veja o que acontece com seus pés."],
	"festa_maria": ["Guarde a Luger, Severino. Aqui só se dispara zabumba.", "Este forró começou no dia em que a água voltou. Ninguém teve coragem de parar."],
	"festa_celina": ["Dancei com seu avô nesta mesma praça.", "Quer outra música? Fale com a caixa de som ao lado do palco."],
	"festa_antonio": ["Consertei a bomba, consertei o palco. O joelho é que não tem conserto."],
	"festa_ronaldo": ["As galinhas se mudaram para cá sozinhas. Dizem que é pelo triângulo."],
	"serra_padre": ["A Santa da Serra segura o sol há três dias, meu filho. Se ela cansar, acaba o dia.", "Ela não é inimiga. Os degraus de luz piscam antes de sumir: espere, respire e pule."],
	"mina_ze": ["O Patrão escondeu aqui os nomes que raspou. Três matrizes, das originais!", "O carrinho anda sozinho quando você sobe. Nas estacas, pule. Eu contei: são sete."],
	"torre_ronaldo": ["Lá no alto tem um farol. Quando ele acendia, as vilas todas respondiam.", "Eu até subia com você, mas alguém precisa tomar conta do mel."],
	"horizonte_celina": ["Este é o tal lugar vermelho. A oficina do carimbo fica atrás dos três arcos.", "Solte as travas dos arcos, menino. E beba água antes, que lá dentro ele não oferece."],
	"verde_antonio": ["Meu mapa ficou pronto, Severino. Pela primeira vez, sobrou papel para desenhar mais."],
	"verde_ze": ["Imprimi as três placas! Zefa Canoeira, Rosa Poceira e Lia da Lata.", "E desta vez o nome saiu do lado certo!"],
	"verde_celina": ["Água limpa, sombra e folha de juazeiro. Receita de velha, remédio de todo mundo."],
	"verde_ronaldo": ["Mel, queijo e fiado! Recibo? Só assinado, com nome e sobrenome."],
	"verde_padre": ["Choveu bem no meio do sermão. Ninguém saiu do lugar, meu filho. Nem eu."],
	"festa_ze": ["Você atravessou serra, cemitério e deserto só para chegar no forró. Está certíssimo!"]}

func _ready() -> void:
	add_to_group("interagivel")
	montar_figura("res://personagens/npcs/%s.tres" % quem, Vector2(26, 56), 11)
	virar(vira)
	tocar("repouso")
	_atualizar("")
	Jogo.marca_mudou.connect(_atualizar)

func pode_interagir() -> bool: return visible
func _atualizar(_m: String) -> void: visible = Jogo.condicao(condicao)
func rotulo_interacao() -> String: return "CONVERSAR"
func ponto_interacao() -> Vector2: return global_position + Vector2(0, -60)

func interagir() -> void:
	var s := severino()
	if s:
		virar(1 if s.global_position.x >= global_position.x else -1)
		s.olhar = -olhar
	var linhas: Array = []
	for f: String in FALAS[fala if fala != "" else quem]: linhas.append([quem, f])
	Jogo.mundo.abrir_falas(linhas, func() -> void:
		if quem == "maria" and not Jogo.tem("luger"):
			Jogo.marcar("luger")
			Som.tocar("item")
			Salvar.gravar(Jogo.partida)
			Jogo.mundo.hud.avisar("Luger P08 · %s para atirar" % Config.rotulo("atirar")))
