extends Node
## Dados editáveis do capítulo: falas, fases, salas e textos. Tudo em JSON com identificadores estáveis.

const VERSAO := "1.0.0"
var dialogos: Dictionary = {}
var fases: Array = []
var npcs: Dictionary = {}
var creditos: Array = []
var chefes: Dictionary = {}

func _ready() -> void:
	dialogos = ler_json("res://dialogos/capitulo01.json", {})
	var campanha: Dictionary = ler_json("res://dados/campanha.json", {})
	fases = campanha.get("fases", [])
	chefes = campanha.get("chefes", {})
	npcs = ler_json("res://dados/npcs.json", {})
	creditos = ler_json("res://dados/creditos.json", [])

func ler_json(caminho: String, padrao: Variant) -> Variant:
	if not FileAccess.file_exists(caminho):
		push_error("Arquivo de dados ausente: %s" % caminho)
		return padrao
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if lido == null:
		push_error("JSON inválido: %s" % caminho)
		return padrao
	return lido

func fase(numero: int) -> Dictionary:
	for f: Dictionary in fases:
		if int(f.numero) == numero:
			return f
	return {}

func caminho_sala(id: String) -> String:
	return "res://cenarios/fase%s/%s.tscn" % [id.substr(0, 2), id]
