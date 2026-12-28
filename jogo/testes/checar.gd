extends SceneTree
## Carrega todos os scripts, cenas e recursos do projeto e acusa os que falham.
func _initialize() -> void:
	await process_frame
	var ruins := 0
	var total := 0
	var pilha := ["res://"]
	while not pilha.is_empty():
		var d: String = pilha.pop_back()
		for s in DirAccess.get_directories_at(d):
			if not s.begins_with(".") : pilha.append(d.path_join(s))
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gd", "tscn", "tres", "gdshader", "fnt"]:
				total += 1
				var r := ResourceLoader.load(d.path_join(f))
				if r == null or (r is GDScript and not r.can_instantiate() and f != "executar.gd"):
					ruins += 1
					print("RUIM ", d.path_join(f))
	print("recursos %d, com falha %d" % [total, ruins])
	quit(1 if ruins else 0)
