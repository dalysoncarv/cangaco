extends Node
## Gravação segura: escreve em temporário, valida relendo, guarda a última versão boa em .bak e só então troca.

const VERSAO := 1
const PASTA := "user://saves/"
## Os testes trocam a pasta para nunca tocar no progresso real.
var pasta := PASTA
var ultimo_erro := ""

func _caminho() -> String: return pasta + "partida.json"
func _copia() -> String: return pasta + "partida.bak.json"
func _temporario() -> String: return pasta + "partida.tmp.json"

func partida_nova() -> Dictionary:
	return {
		"versao": VERSAO, "criado": Time.get_datetime_string_from_system(), "atualizado": "",
		"sala": "01A", "entrada": "inicio", "sala_avancada": "01A", "vida": 8, "tempo": 0.0, "tempo_fase": {}, "melhor_tempo": {},
		"marcas": {}, "fases_abertas": [1], "fases_concluidas": [], "chapeu": "couro", "remendo_visivel": false,
		"quedas": 0, "conversas": {}, "levas": {},
	}

func existe() -> bool:
	return not ler().is_empty()

func gravar(d: Dictionary) -> bool:
	ultimo_erro = ""
	d["versao"] = VERSAO
	d["atualizado"] = Time.get_datetime_string_from_system()
	var erro := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
	if erro != OK and erro != ERR_ALREADY_EXISTS:
		return _falha("pasta: %s" % error_string(erro))
	var texto := JSON.stringify(d, "\t")
	var f := FileAccess.open(_temporario(), FileAccess.WRITE)
	if f == null:
		return _falha("abrir: %s" % error_string(FileAccess.get_open_error()))
	f.store_string(texto)
	f.close()
	if _ler_arquivo(_temporario()).is_empty():
		return _falha("a cópia temporária não passou na validação")
	var dir := DirAccess.open(pasta)
	if not _ler_arquivo(_caminho()).is_empty():
		if dir.file_exists(_copia().get_file()):
			dir.remove(_copia().get_file())
		dir.rename(_caminho().get_file(), _copia().get_file())
	elif dir.file_exists(_caminho().get_file()):
		dir.rename(_caminho().get_file(), "partida.danificada.json")
	erro = dir.rename(_temporario().get_file(), _caminho().get_file())
	if erro != OK:
		return _falha("trocar: %s" % error_string(erro))
	return true

func _falha(m: String) -> bool:
	ultimo_erro = m
	push_warning("Salvamento falhou (%s). O progresso anterior foi preservado." % m)
	return false

## Lê o arquivo principal; se estiver danificado, usa a última cópia boa. Nunca apaga nada.
func ler() -> Dictionary:
	var d := _ler_arquivo(_caminho())
	if d.is_empty():
		d = _ler_arquivo(_copia())
	return migrar(d) if not d.is_empty() else d

func _ler_arquivo(c: String) -> Dictionary:
	if not FileAccess.file_exists(c):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(c)) != OK or not j.data is Dictionary:
		return {}
	var d: Dictionary = j.data
	if not d.has("versao") or not d.get("marcas") is Dictionary or not d.has("sala") or int(d.versao) > VERSAO:
		return {}
	return d

## Completa campos que versões antigas não tinham, sem perder os existentes.
func migrar(d: Dictionary) -> Dictionary:
	var base := partida_nova()
	for k: String in base:
		if not d.has(k) or (typeof(d[k]) != typeof(base[k]) and not (d[k] is float and base[k] is int)):
			d[k] = base[k]
	d["vida"] = clampi(int(d["vida"]), 1, 8)
	for lista: String in ["fases_abertas", "fases_concluidas"]:
		d[lista] = (d[lista] as Array).map(func(v: Variant) -> int: return int(v))
	d["versao"] = VERSAO
	return d
