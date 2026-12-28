extends SceneTree
## Converte as salas-fonte (texto) em cenas .tscn editáveis e monta os TileSets.
## Uso: godot --headless --path jogo --script res://scripts/autoria/assar.gd [-- 01A 02B]
## Depois de assadas, as cenas em res://cenarios/faseXX podem ser abertas e ajustadas no editor.

const FONTE := "res://cenarios/salas_fonte/"
const TEMAS := {1: "sertao", 2: "vila", 3: "vale", 4: "caverna", 5: "gelo", 6: "cemiterio", 7: "fortaleza", 8: "deserto", 9: "ruina", 10: "arraial", 11: "arruado", 12: "caatinga", 13: "trem", 14: "canion", 15: "fazenda", 16: "casarao", 17: "serra", 18: "mina", 19: "torre", 20: "horizonte", 21: "verde"}
const SUPERFICIE := {"sertao": "areia", "vila": "areia", "vale": "rocha", "deserto": "areia", "arraial": "areia", "arruado": "areia", "caatinga": "areia", "fazenda": "areia", "trem": "madeira", "casarao": "madeira", "horizonte": "areia", "verde": "areia"}
const T := 16
var tilesets: Dictionary = {}

func _initialize() -> void:
	await process_frame        # os autoloads só existem depois do primeiro quadro
	for tema: String in TEMAS.values():
		tilesets[tema] = montar_tileset(tema)
	var pedidos := OS.get_cmdline_user_args()
	var falhas := 0
	for arq in DirAccess.get_files_at(FONTE):
		if arq.ends_with(".sala") and (pedidos.is_empty() or arq.get_basename() in pedidos):
			if not assar(FONTE + arq):
				falhas += 1
	quit(1 if falhas else 0)

func montar_tileset(tema: String) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer(); ts.set_physics_layer_collision_layer(0, 1); ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer(); ts.set_physics_layer_collision_layer(1, 16); ts.set_physics_layer_collision_mask(1, 0)
	ts.add_custom_data_layer(); ts.set_custom_data_layer_name(0, "superficie"); ts.set_custom_data_layer_type(0, TYPE_STRING)
	var ct := CanvasTexture.new()
	ct.diffuse_texture = load("res://cenarios/tilesets/%s.png" % tema)
	ct.normal_texture = load("res://cenarios/tilesets/%s_n.png" % tema)
	ct.specular_texture = load("res://cenarios/tilesets/%s_s.png" % tema)
	ct.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var src := TileSetAtlasSource.new()
	src.texture = ct
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	var cheio := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])
	var criar := func(c: Vector2i, sup: String, solido: bool) -> void:
		src.create_tile(c)
		var td := src.get_tile_data(c, 0)
		td.set_custom_data("superficie", sup)
		if solido:
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, cheio)
	for y in 24:
		for x in 8:
			criar.call(Vector2i(x, y), SUPERFICIE.get(tema, "rocha"), true)
	for y in 5:
		for x in 16:
			if y < 4 or x < 6:
				criar.call(Vector2i(8 + x, y), "", false)
	for x in 5:
		var c := Vector2i(8 + x, 5)
		criar.call(c, "madeira", false)
		var td := src.get_tile_data(c, 0)
		td.add_collision_polygon(1)
		td.set_collision_polygon_points(1, 0, PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, -2), Vector2(-8, -2)]))
		td.set_collision_polygon_one_way(1, 0, true)
	for x in 4:
		criar.call(Vector2i(8 + x, 6), "", false)
	for k in 3:
		for x in 4:
			criar.call(Vector2i(8 + x, 7 + k), ["telha", "areia", "rocha"][k], true)
	for x in 16:
		criar.call(Vector2i(8 + x, 10), "", false)
	var destino := "res://cenarios/tilesets/%s.tres" % tema
	ResourceSaver.save(ts, destino)
	ts.take_over_path(destino)
	return ts

func valor(s: String) -> Variant:
	if s == "sim": return true
	if s == "nao": return false
	if s.is_valid_int(): return s.to_int()
	if s.is_valid_float(): return s.to_float()
	return s.replace("_", " ") if s.begins_with("~") else s

func assar(caminho: String) -> bool:
	var linhas := FileAccess.get_file_as_string(caminho).split("\n")
	var sala: Node2D = load("res://cenarios/sala.gd").new()
	var g: Dictionary = {}          # Vector2i -> letra
	var pranchas: Array = []
	var decos := Node2D.new(); decos.name = "Decoracao"
	var frente := Node2D.new(); frente.name = "Frente"; frente.z_index = 20
	var ents := Node2D.new(); ents.name = "Entidades"
	var n := 0
	var cont: Dictionary = {}
	for bruta in linhas:
		n += 1
		var l := bruta.strip_edges()
		if l == "" or l.begins_with("#"): continue
		var p := l.split(" ", false)
		match p[0]:
			"id": sala.id = p[1]; sala.name = "Sala" + p[1]
			"nome": sala.titulo = l.substr(5)
			"tam": sala.tamanho = Vector2i(p[1].to_int(), p[2].to_int())
			"musica": sala.musica = p[1]
			"ambiente": sala.ambiente = p[1]
			"tom": sala.tom = Color(p[1])
			"segura": sala.segura = true
			"festa": sala.festa = true
			"fundo": sala.fundo = p[1].to_int()
			"entrada": sala.entradas[p[1]] = [p[2].to_float() * T, p[3].to_float() * T, p[4].to_int()]
			"saida": sala.saidas.append({"lado": p[1], "sala": p[2], "entrada": p[3], "de": p[4].to_float() * T if p.size() > 4 else 0.0, "ate": p[5].to_float() * T if p.size() > 5 else 9999.0, "se": p[6] if p.size() > 6 else ""})
			"b", "c", "t", "r", "v":
				for y in range(p[2].to_int(), p[2].to_int() + p[4].to_int()):
					for x in range(p[1].to_int(), p[1].to_int() + p[3].to_int()):
						if p[0] == "v": g.erase(Vector2i(x, y))
						else: g[Vector2i(x, y)] = p[0]
			"p": pranchas.append([p[1].to_int(), p[2].to_int(), p[3].to_int()])
			"deco", "frente":
				var s: Sprite2D = load("res://cenarios/entidades/decoracao.gd").new()
				s.texture = load("res://cenarios/objetos/%s.png" % p[1])
				if s.texture == null:
					push_error("%s:%d textura %s" % [caminho, n, p[1]]); return false
				s.centered = false
				s.offset = Vector2(-roundf(s.texture.get_width() / 2.0), -s.texture.get_height() + 1)
				s.position = Vector2(p[2].to_float() * T, p[3].to_float() * T)
				for i in range(4, p.size()):
					var kv := p[i].split("=")
					match kv[0]:
						"se": s.condicao = kv[1]
						"flip": s.flip_h = true
						"z": s.z_index = kv[1].to_int()
						"vento": s.balanco = kv[1].to_float()
						"cor": s.modulate = Color(kv[1])
						"pendura": s.offset.y = 0
				cont[p[1]] = int(cont.get(p[1], 0)) + 1
				s.name = "%s%d" % [p[1].to_pascal_case(), cont[p[1]]]
				(decos if p[0] == "deco" else frente).add_child(s)
			"e":
				var cam := "res://cenarios/entidades/%s.gd" % p[1]
				if not ResourceLoader.exists(cam): cam = "res://personagens/%s.gd" % {"npc": "npcs/npc", "mandacaru": "inimigos/mandacaru", "sentinela": "inimigos/sentinela", "corvo": "inimigos/corvo", "bicho": "animais/bicho", "vilao": "vilao", "morador": "morador", "chefao": "chefao", "sebastiao": "sebastiao", "coronel": "chefes/coronel", "santa": "santa", "senhor": "senhor", "visita": "visita"}.get(p[1], p[1])
				var sc: GDScript = load(cam)
				if sc == null:
					push_error("%s:%d entidade %s" % [caminho, n, p[1]]); return false
				var e: Node2D = sc.new()
				e.position = Vector2(p[2].to_float() * T, p[3].to_float() * T)
				for i in range(4, p.size()):
					var corte := p[i].find("=")
					var k := p[i].substr(0, corte)
					var v: Variant = valor(p[i].substr(corte + 1))
					if not k in e:
						push_error("%s:%d propriedade %s em %s" % [caminho, n, k, p[1]]); return false
					if v is String and (v as String).begins_with("~"): v = (v as String).substr(1)
					e.set(k, v)
				cont[p[1]] = int(cont.get(p[1], 0)) + 1
				e.name = "%s%d" % [p[1].to_pascal_case(), cont[p[1]]]
				ents.add_child(e)
			_:
				push_error("%s:%d comando desconhecido %s" % [caminho, n, p[0]]); return false
	var fase: int = sala.paisagem()
	var ts: TileSet = tilesets[TEMAS[fase]]
	var camadas: Dictionary = {}
	for nome: String in ["Massa", "Construcao", "Bordas", "Pranchas", "Mato"]:
		var c := TileMapLayer.new()
		c.name = nome
		c.tile_set = ts
		if nome in ["Bordas", "Mato"]: c.collision_enabled = false
		camadas[nome] = c
	var W: int = sala.tamanho.x
	var H: int = sala.tamanho.y
	var solido := func(x: int, y: int) -> bool: return g.has(Vector2i(clampi(x, 0, W - 1), clampi(y, 0, H - 1)))
	for pos: Vector2i in g:
		if pos.x < 0 or pos.y < 0 or pos.x >= W or pos.y >= H: continue
		var x := pos.x; var y := pos.y
		var m := 0
		if not solido.call(x, y - 1): m |= 1
		if not solido.call(x + 1, y): m |= 2
		if not solido.call(x, y + 1): m |= 4
		if not solido.call(x - 1, y): m |= 8
		var tipo: String = g[pos]
		if tipo == "b":
			var d := 3
			for k in range(1, 4):
				var livre := false
				for j in range(-k, k + 1):
					for i in range(-k, k + 1):
						if not solido.call(x + i, y + j): livre = true
				if livre:
					d = k; break
			(camadas.Massa as TileMapLayer).set_cell(pos, 0, Vector2i(posmod(x, 8), (d - 1) * 8 + posmod(y, 8)))
			if m: (camadas.Bordas as TileMapLayer).set_cell(pos, 0, Vector2i(8 + m, (x * 7 + y * 3) % 4))
			if m & 1 and y > 0 and (x * 13 + y * 5) % 7 > 2 and not g.has(Vector2i(x, y - 1)):
				(camadas.Mato as TileMapLayer).set_cell(Vector2i(x, y - 1), 0, Vector2i(8 + (x * 5 + y) % 6, 4))
		else:
			(camadas.Construcao as TileMapLayer).set_cell(pos, 0, Vector2i(8 + (x * 3 + y * 7 + x * y) % 4, {"r": 7, "t": 8, "c": 9}[tipo]))
			if m: (camadas.Bordas as TileMapLayer).set_cell(pos, 0, Vector2i(8 + m, 10))
	for pr: Array in pranchas:
		for i in int(pr[2]):
			var k := 4 if pr[2] == 1 else 0 if i == 0 else 3 if i == pr[2] - 1 else 1 + i % 2
			(camadas.Pranchas as TileMapLayer).set_cell(Vector2i(pr[0] + i, pr[1]), 0, Vector2i(8 + k, 5))
	(camadas.Massa as TileMapLayer).material = load("res://cenarios/shaders/terreno.tres")
	sala.add_child(decos)
	for nome: String in ["Pranchas", "Massa", "Construcao", "Bordas", "Mato"]:
		sala.add_child(camadas[nome])
	sala.add_child(ents)
	sala.add_child(frente)
	for f in sala.get_children():
		f.owner = sala
		for q in f.get_children(): q.owner = sala
	var cena := PackedScene.new()
	cena.pack(sala)
	var destino := "res://cenarios/fase%s/%s.tscn" % [str(sala.id).substr(0, 2), sala.id]
	var erro := ResourceSaver.save(cena, destino)
	print("%s  %s  %dx%d  %d entidades  %s" % [sala.id, sala.titulo, W, H, ents.get_child_count(), error_string(erro)])
	sala.free()
	return erro == OK
