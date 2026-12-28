class_name Falas extends RefCounted
## Escolhe a conversa certa para cada morador: a primeira cuja sala e condição combinam e que ainda não se esgotou.

static func escolher(quem: String, sala: String) -> Dictionary:
	for f: Dictionary in Dados.dialogos.get("npcs", {}).get(quem, []):
		if f.has("salas") and not sala in f.salas: continue
		if not Jogo.condicao(str(f.get("se", ""))): continue
		if bool(f.get("uma_vez", false)) and int(Jogo.partida["conversas"].get(f.id, 0)) > 0: continue
		return f
	return {}
