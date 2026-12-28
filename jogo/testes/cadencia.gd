extends SceneTree
## Mesmo roteiro de comandos em cadências diferentes de desenho. Uso: --fixed-fps 30|60|120 --script res://testes/cadencia.gd
## Imprime a trajetória amostrada a cada 10 passos de física; as três saídas devem ser idênticas.
const PASSOS := {1: ["+direita"], 24: ["+pular"], 40: ["-pular"], 78: ["+pular"], 92: ["+dash"], 96: ["-dash", "-pular"], 150: ["-direita"], 170: ["+direita", "+pular"], 186: ["-pular"], 240: ["-direita"]}
var n := 0
func _initialize() -> void:
	await process_frame
	var jogo: Node = root.get_node("Jogo")
	root.get_node("Salvar").pasta = "user://testes_cadencia_%d/" % OS.get_process_id()
	root.get_node("Config").arquivo = "user://testes_cadencia.cfg"
	jogo.pausar_sem_foco = false
	jogo.partida = root.get_node("Salvar").partida_nova()
	jogo.sala_atual = "01A"
	change_scene_to_file("res://scripts/mundo.tscn")
	for i in 8: await physics_frame
	while jogo.mundo == null or not jogo.mundo.sev._no_chao: await physics_frame
	for i in 10: await physics_frame
	var s: Node2D = jogo.mundo.sev
	s.global_position.x = 40.0
	await physics_frame
	var saida: Array[String] = []
	while n < 260:
		n += 1
		for c: String in PASSOS.get(n, []):
			var e := InputEventAction.new()
			e.action = c.substr(1)
			e.pressed = c[0] == "+"
			Input.parse_input_event(e)
			Input.flush_buffered_events()
		await physics_frame
		if n % 10 == 0: saida.append("%.2f/%.2f" % [s.global_position.x, s.global_position.y])
	print("TRAJETO ", " ".join(saida))
	quit()
