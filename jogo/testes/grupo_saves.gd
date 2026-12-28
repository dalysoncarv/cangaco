extends RefCounted
## Gravação segura, corrupção, cópia boa, versões e preferências.
func rodar(t: SceneTree) -> void:
	var sv: Node = t.salvar
	var d: Dictionary = sv.partida_nova()
	t.conferir("sem arquivo, Continuar fica indisponível", not sv.existe())
	d.sala = "02B"; d.vida = 5; d.marcas["moeda_feira"] = true
	t.conferir("grava e relê", sv.gravar(d) and sv.ler().sala == "02B" and int(sv.ler().vida) == 5 and sv.ler().marcas.moeda_feira == true)
	d.sala = "02C"; sv.gravar(d)
	t.conferir("guarda a última cópia boa", sv._ler_arquivo(sv._copia()).sala == "02B")
	var f := FileAccess.open(sv._caminho(), FileAccess.WRITE); f.store_string('{"versao": 1, "sala": "03'); f.close()
	t.conferir("arquivo interrompido: usa a cópia boa", sv.ler().get("sala", "") == "02B")
	d.sala = "02D"; sv.gravar(d)
	t.conferir("gravar por cima do danificado preserva a cópia e o arquivo ruim", sv.ler().sala == "02D" and sv._ler_arquivo(sv._copia()).sala == "02B" and FileAccess.file_exists(sv.pasta + "partida.danificada.json"))
	f = FileAccess.open(sv._temporario(), FileAccess.WRITE); f.store_string("lixo"); f.close()
	t.conferir("temporário largado no meio não atrapalha", sv.ler().sala == "02D")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sv._caminho()))
	t.conferir("principal sumiu: usa a cópia boa", sv.ler().get("sala", "") == "02B")
	f = FileAccess.open(sv._caminho(), FileAccess.WRITE); f.store_string(JSON.stringify({"versao": 1, "sala": "01C", "marcas": {"x": true}})); f.close()
	var m: Dictionary = sv.ler()
	t.conferir("save antigo ganha os campos que faltam", m.sala == "01C" and m.has("melhor_tempo") and m.marcas.x == true and int(m.vida) == 8)
	f = FileAccess.open(sv._caminho(), FileAccess.WRITE); f.store_string(JSON.stringify({"versao": 99, "sala": "09A", "marcas": {}})); f.close()
	t.conferir("versão futura não é aberta nem apagada", sv.ler().get("sala", "") == "02B" and FileAccess.file_exists(sv._caminho()))
	# preferências
	var c: Node = t.config
	c.valores["brilho"] = 1.14; c.valores["resolucao"] = 2; c.valores["movimento_reduzido"] = true
	var k := InputEventKey.new(); k.physical_keycode = KEY_L
	var aceitou: String = c.remapear("dash", k)
	c.gravar()
	c.valores = c.PADRAO.duplicate(true); c.restaurar_comandos()
	c.carregar()
	t.conferir("preferências e comando remapeado voltam do disco", aceitou == "" and is_equal_approx(c.valores.brilho, 1.14) and int(c.valores.resolucao) == 2 and c.valores.movimento_reduzido and c.rotulo("dash", false) == "L")
	f = FileAccess.open(c.arquivo, FileAccess.WRITE); f.store_string('[geral]\nbrilho=0.9\nvolume_musica="alto"\n'); f.close()
	c.valores = c.PADRAO.duplicate(true)
	c.carregar()
	t.conferir("preferências incompletas ou com tipo errado usam o padrão", is_equal_approx(c.valores.brilho, 0.9) and is_equal_approx(c.valores.volume_musica, 0.8) and c.rotulo("dash", false) == "L")
	k = InputEventKey.new(); k.physical_keycode = KEY_SPACE
	t.conferir("comando repetido é recusado", c.remapear("dash", k) != "" and c.rotulo("dash", false) == "L")
	k = InputEventKey.new(); k.physical_keycode = KEY_ESCAPE
	t.conferir("Esc continua reservado", c.remapear("dash", k) != "")
	var b := InputEventJoypadButton.new(); b.button_index = JOY_BUTTON_A
	t.conferir("botão de controle repetido é recusado", c.remapear("dash", b) != "")
	c.restaurar_comandos(); c.valores = c.PADRAO.duplicate(true)
	t.conferir("restaurar padrões", c.rotulo("dash", false) == "Shift")
