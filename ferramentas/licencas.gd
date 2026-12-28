extends SceneTree
## Extrai do próprio motor os avisos do Godot e de terceiros. Uso: --script <este arquivo> -- pasta
func _initialize() -> void:
	var pasta := OS.get_cmdline_user_args()[0]
	var f := FileAccess.open(pasta + "/GODOT_LICENSE.txt", FileAccess.WRITE)
	f.store_string("Este jogo usa Godot Engine %s, disponível sob a licença MIT abaixo.\nhttps://godotengine.org\n\n%s\n" % [Engine.get_version_info().string, Engine.get_license_text()])
	f.close()
	f = FileAccess.open(pasta + "/GODOT_TERCEIROS.txt", FileAccess.WRITE)
	f.store_string("Componentes de terceiros incluídos no Godot Engine %s\n\n" % Engine.get_version_info().string)
	for c: Dictionary in Engine.get_copyright_info():
		f.store_string("== %s\n" % c.name)
		for p: Dictionary in c.parts:
			for l: String in p.copyright: f.store_string("   (c) %s\n" % l)
			f.store_string("   Licença: %s\n" % p.license)
		f.store_string("\n")
	f.store_string("\n======================== TEXTOS DAS LICENÇAS ========================\n\n")
	var li := Engine.get_license_info()
	for k: String in li: f.store_string("---- %s ----\n\n%s\n\n" % [k, li[k]])
	f.close()
	quit()
