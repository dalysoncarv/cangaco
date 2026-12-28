extends RefCounted
## Recursos, ligações entre salas, falas, sons, animações e fonte.
var t: SceneTree

func rodar(t_: SceneTree) -> void:
	t = t_
	_recursos()
	_salas()
	_falas()
	_sons()
	_anims()
	_fonte()
	_campanha()

func _recursos() -> void:
	var ruins: Array = []
	var total := 0
	var pilha := ["res://"]
	while not pilha.is_empty():
		var d: String = pilha.pop_back()
		for s in DirAccess.get_directories_at(d):
			if not s.begins_with("."): pilha.append(d.path_join(s))
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gd", "tscn", "tres", "gdshader", "fnt"]:
				total += 1
				var r := load(d.path_join(f))
				if r == null or (r is GDScript and not r.can_instantiate()): ruins.append(f)
	t.conferir("todos os scripts, cenas e recursos carregam", ruins.is_empty() and total > 90, "%d recursos %s" % [total, ruins])

const SALAS := ["01A", "01B", "01C", "01D", "02A", "02B", "02C", "02D", "03A", "03B", "03C", "03D", "04A", "04B", "05A", "05B", "06A", "06B", "07A", "07B", "08A", "08B", "09A", "09B", "10A", "11A", "11B", "12A", "12B", "13A", "13B", "14A", "14B", "15A", "15B", "16A", "16B", "17A", "17B", "18A", "18B", "19A", "19B", "20A", "20B", "20C"]
func _salas() -> void:
	var ruins: Array = []
	var nomes: Dictionary = {}
	var familias: Dictionary = {}
	var npcs: Dictionary = {}
	for id: String in SALAS:
		var s: Node = load(t.dados.caminho_sala(id)).instantiate()
		nomes[s.titulo] = true
		for x: Dictionary in s.saidas:
			if not str(x.sala) in SALAS: ruins.append("%s sai para %s" % [id, x.sala]); continue
			var alvo: Node = load(t.dados.caminho_sala(str(x.sala))).instantiate()
			if not alvo.entradas.has(str(x.entrada)): ruins.append("%s → %s sem entrada %s" % [id, x.sala, x.entrada])
			alvo.free()
		for n in s.find_children("*", "Node2D", true, false):
			if n is Mandacaru: familias["mandacaru"] = true
			elif n is Sentinela: familias["sentinela"] = true
			elif n is Corvo: familias["corvo"] = true
			elif n is Npc: npcs[n.quem] = true
		s.free()
	t.conferir("46 salas distintas com saídas e entradas válidas", ruins.is_empty() and nomes.size() == 46, ruins)
	t.conferir("três famílias de inimigos no mapa", familias.size() == 3, familias.keys())
	t.conferir("seis moradores no mapa", npcs.size() == 6, npcs.keys())

func _falas() -> void:
	var ruins: Array = []
	var f: Font = load("res://fontes/cordel.fnt")
	for q: String in t.dados.dialogos.npcs:
		var ids: Dictionary = {}
		for c: Dictionary in t.dados.dialogos.npcs[q]:
			if ids.has(c.id): ruins.append("id repetido " + str(c.id))
			ids[c.id] = true
			_ver_linhas(c.linhas, str(c.id), f, ruins)
	for c: String in t.dados.dialogos.cenas: _ver_linhas(t.dados.dialogos.cenas[c].linhas, c, f, ruins)
	t.conferir("falas com personagem, texto em três linhas e letras da fonte", ruins.is_empty(), ruins)

func _ver_linhas(ls: Array, id: String, f: Font, ruins: Array) -> void:
	for l: Array in ls:
		if str(l[0]) != "" and not ResourceLoader.exists("res://interfaces/retratos/%s.png" % l[0]): ruins.append("%s sem retrato %s" % [id, l[0]])
		for ch in str(l[1]):
			if not f.has_char(ch.unicode_at(0)): ruins.append("%s usa '%s'" % [id, ch])
		var alt := f.get_multiline_string_size(str(l[1]), HORIZONTAL_ALIGNMENT_LEFT, 444 if str(l[0]) != "" else 540, 14).y
		if alt > 14 * 4: ruins.append("%s não cabe (%d px)" % [id, alt])

func _sons() -> void:
	var ruins: Array = []
	var n := 0
	for d: String in ["musicas", "ambientes", "efeitos", "vozes"]:
		for a in DirAccess.get_files_at("res://audio/" + d):
			if a.get_extension() == "import":
				n += 1
				var st: AudioStream = load("res://audio/%s/%s" % [d, a.trim_suffix(".import")])
				if st == null or st.get_length() < 0.03: ruins.append(a)
	# todo som citado no código existe
	var re := RegEx.create_from_string("Som\\.(?:tocar|tocar_em)\\(\"([a-z_0-9]+)\"")
	var pilha := ["res://scripts", "res://personagens", "res://cenarios", "res://interfaces"]
	while not pilha.is_empty():
		var d: String = pilha.pop_back()
		for s in DirAccess.get_directories_at(d): pilha.append(d.path_join(s))
		for a in DirAccess.get_files_at(d):
			if a.get_extension() != "gd": continue
			for m in re.search_all(FileAccess.get_file_as_string(d.path_join(a))):
				var q := m.get_string(1)
				if q.ends_with("_"): continue
				if not ResourceLoader.exists("res://audio/efeitos/%s.wav" % q) and not ResourceLoader.exists("res://audio/efeitos/%s_1.wav" % q): ruins.append("ausente " + q)
	t.conferir("sons presentes e com duração", ruins.is_empty() and n > 90, "%d arquivos %s" % [n, ruins])
	var curtas: Array = []
	for q: String in ["vento_na_lata", "peso_de_mel", "pena_sobre_pedra", "ferro_sem_dono_1"]:
		if load("res://audio/musicas/%s.ogg" % q).get_length() < 45.0: curtas.append(q)
	t.conferir("quatro faixas próprias com 45 s ou mais", curtas.is_empty(), curtas)

func _anims() -> void:
	var sf: SpriteFrames = load("res://personagens/severino/severino.tres")
	var ruins: Array = []
	for q: Array in [["repouso", 6], ["corrida", 8], ["freada", 3], ["decolagem", 3], ["subida", 2], ["queda", 3], ["pouso", 3], ["parede", 3], ["dash", 4], ["laco", 6], ["dano", 3], ["morte", 6], ["retorno", 5]]:
		if not sf.has_animation(q[0]) or sf.get_frame_count(q[0]) < q[1]: ruins.append(q[0])
	var ouro: SpriteFrames = load("res://personagens/severino/severino_ouro.tres")
	for a in sf.get_animation_names():
		if not ouro.has_animation(a) or ouro.get_frame_count(a) != sf.get_frame_count(a): ruins.append("ouro/" + a)
	t.conferir("animações de Severino com a contagem pedida, nos dois chapéus", ruins.is_empty(), ruins)

func _fonte() -> void:
	var faltam := ""
	for n: String in ["cordel", "cordel_negrito"]:
		var f: Font = load("res://fontes/%s.fnt" % n)
		for ch in "çãõêáéíóúâôàüÇÃÕÊÁÉÍÓÚÂÔÀ—–“”‘’…·×←→↑↓":
			if not f.has_char(ch.unicode_at(0)): faltam += ch
	t.conferir("fonte com ç ã õ ê á, travessão, aspas e setas", faltam == "", faltam)

func _campanha() -> void:
	var f: Array = t.dados.fases
	t.conferir("campanha descreve 20 fases, todas jogáveis", f.size() == 20 and f.filter(func(x: Dictionary) -> bool: return x.jogavel).size() == 20, f.size())
