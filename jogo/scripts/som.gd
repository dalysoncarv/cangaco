extends Node
## Música com transição, ambiente em loop, efeitos com variação e prioridade para avisos de perigo.

const DIR_MUSICA := "res://audio/musicas/%s.ogg"
const DIR_MUSICA_WAV := "res://audio/musicas/%s.wav"
## listas que nunca param: quando uma acaba, entra a próxima
var LISTAS := {"forro": ["forro_1", "forro_2", "forro_3"]}
var BPM := {"forro_1": 146.0, "forro_2": 122.0, "forro_3": 164.0, "epilogo": 118.0}
## Músicas do próprio jogador: arquivos postos nesta pasta, ao lado do executável, tomam o lugar do forró da vila.
const PASTA_VILA := "musicas_vila"
var _do_jogador: Dictionary = {}
signal faixa_mudou(nome: String)
var faixa := ""             # arquivo que está tocando de fato
var _na_lista := 0
const DIR_AMBIENTE := "res://audio/ambientes/%s.ogg"
const DIR_EFEITO := "res://audio/efeitos/%s.wav"
const CAMADAS := {"ferro_sem_dono": 3}
const DIR_VOZ := "res://audio/vozes/%s.wav"

var musica_atual := ""
var ambiente_atual := ""
var _musicas: Array[AudioStreamPlayer] = []
var _ativa := 0
var _ambiente: AudioStreamPlayer
var _efeitos: Array[AudioStreamPlayer] = []
var _avisos: Array[AudioStreamPlayer] = []
var _voz: AudioStreamPlayer
var _camadas: AudioStreamSynchronized
var _cache: Dictionary = {}
var _abaixar := 0.0        # 0 = normal, 1 = conversa
var _tween_musica: Tween
var _tween_ambiente: Tween
var tocados: Dictionary = {}   # contagem por efeito, usada nos testes

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ler_musicas_do_jogador(OS.get_executable_path().get_base_dir().path_join(PASTA_VILA))
	for i in 2:
		var p := _novo("Musica")
		_musicas.append(p)
		p.finished.connect(func() -> void: if LISTAS.has(musica_atual) and p == _musicas[_ativa]: proxima())
	_ambiente = _novo("Ambiente")
	_voz = _novo("Voz")
	for i in 14:
		_efeitos.append(_novo("Efeitos"))
	for i in 4:
		_avisos.append(_novo("Efeitos"))

func _novo(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p

func _carregar(caminho: String) -> AudioStream:
	if not _cache.has(caminho):
		if not ResourceLoader.exists(caminho):
			push_warning("Som ausente: %s" % caminho)
			_cache[caminho] = null
		else:
			_cache[caminho] = load(caminho)
	return _cache[caminho]

## Lê mp3, ogg e wav da pasta. "Nome da música 140bpm.mp3" diz o compasso da dança; sem isso, vale 130.
func ler_musicas_do_jogador(pasta: String) -> int:
	var dir := DirAccess.open(pasta)
	if dir == null: return 0
	var nomes: Array = []
	var arquivos := dir.get_files()
	arquivos.sort()
	for arq in arquivos:
		if arq.get_extension().to_lower() not in ["mp3", "ogg", "wav"]: continue
		var titulo := arq.get_basename()
		var re := RegEx.create_from_string("(?i)[\\s_\\-(\\[]*(\\d{2,3})\\s*bpm[)\\]]*")
		var m := re.search(titulo)
		if m: titulo = titulo.replace(m.get_string(), "").strip_edges()
		if titulo == "" or nomes.has(titulo): titulo = arq
		_do_jogador[titulo] = pasta.path_join(arq)
		BPM[titulo] = clampf(float(m.get_string(1)), 60.0, 220.0) if m else 130.0
		nomes.append(titulo)
	if nomes.size() > 0:
		LISTAS["forro"] = nomes
		print("musicas_vila: %d música(s) do jogador" % nomes.size())
	return nomes.size()

func musica_do_jogador(nome: String) -> bool: return _do_jogador.has(nome)

func _abrir_do_jogador(nome: String) -> AudioStream:
	if _cache.has(nome): return _cache[nome]
	var arq: String = _do_jogador[nome]
	var st: AudioStream = null
	match arq.get_extension().to_lower():
		"mp3": st = AudioStreamMP3.load_from_file(arq)
		"ogg": st = AudioStreamOggVorbis.load_from_file(arq)
		"wav": st = AudioStreamWAV.load_from_file(arq)
	if st == null or st.get_length() < 1.0:
		push_warning("Não consegui tocar: %s" % arq)
		st = _faixa("forro_1")      # arquivo estragado não pode deixar a vila muda
	_cache[nome] = st
	return st

func _sem_repetir(st: AudioStream) -> void:
	if st is AudioStreamWAV: (st as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
	elif st is AudioStreamMP3: (st as AudioStreamMP3).loop = false
	elif st is AudioStreamOggVorbis: (st as AudioStreamOggVorbis).loop = false

func _faixa(nome: String) -> AudioStream:
	if _do_jogador.has(nome): return _abrir_do_jogador(nome)
	var wav := DIR_MUSICA_WAV % nome
	return _carregar(wav if ResourceLoader.exists(wav) else DIR_MUSICA % nome)

## Pula para a próxima da lista (na vila do forró).
func proxima() -> void:
	if not LISTAS.has(musica_atual): return
	_na_lista = (_na_lista + 1) % (LISTAS[musica_atual] as Array).size()
	var p := _musicas[_ativa]
	faixa = LISTAS[musica_atual][_na_lista]
	p.stream = _faixa(faixa)
	_sem_repetir(p.stream)
	p.volume_db = _db_musica()
	p.play()
	faixa_mudou.emit(faixa)

## Batidas desde o começo da faixa, já descontado o atraso da placa de som. Serve para dançar no tempo.
func batida() -> float:
	var p := _musicas[_ativa]
	if not p.playing: return Time.get_ticks_msec() / 1000.0 * 2.2
	return maxf(0.0, p.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()) * float(BPM.get(faixa, 120.0)) / 60.0

func musica(nome: String, fusao := 0.8) -> void:
	if nome == musica_atual:
		return
	musica_atual = nome
	var antiga := _musicas[_ativa]
	_ativa = 1 - _ativa
	var nova := _musicas[_ativa]
	if _tween_musica:
		_tween_musica.kill()
	_tween_musica = create_tween().set_parallel()
	_tween_musica.tween_property(antiga, "volume_db", -60.0, fusao)
	_tween_musica.chain().tween_callback(antiga.stop)
	if nome == "":
		return
	faixa = nome
	if LISTAS.has(nome): faixa = LISTAS[nome][_na_lista]
	var st := _musica_em_camadas(nome) if CAMADAS.has(nome) else _faixa(faixa)
	if st == null:
		return
	if LISTAS.has(nome):
		_sem_repetir(st)
	elif st is AudioStreamOggVorbis:
		st.loop = not nome.begins_with("resolucao")
	elif st is AudioStreamWAV:
		var w := st as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = roundi(w.get_length() * w.mix_rate)
	nova.stream = st
	nova.volume_db = -30.0
	nova.play()
	var t2 := create_tween()
	t2.tween_property(nova, "volume_db", _db_musica(), fusao * 0.6)
	faixa_mudou.emit(faixa)

## Faixa em camadas do mesmo comprimento, sempre no mesmo compasso. A etapa do duelo só abre volumes.
func _musica_em_camadas(nome: String) -> AudioStream:
	var n: int = CAMADAS[nome]
	var s := AudioStreamSynchronized.new()
	s.stream_count = n
	for i in n:
		var st := _carregar(DIR_MUSICA % ("%s_%d" % [nome, i + 1]))
		if st is AudioStreamOggVorbis: st.loop = true
		s.set_sync_stream(i, st)
		s.set_sync_stream_volume(i, 0.0 if i == 0 else -60.0)
	_camadas = s
	return s

func camada(quantas: int) -> void:
	if _camadas == null: return
	for i in _camadas.stream_count:
		var alvo := 0.0 if i < quantas else -60.0
		var de := _camadas.get_sync_stream_volume(i)
		if is_equal_approx(de, alvo): continue
		var s := _camadas
		create_tween().tween_method(func(v: float) -> void: s.set_sync_stream_volume(i, v), maxf(de, -24.0) if alvo > de else de, alvo, 0.9)

func _db_musica() -> float:
	return lerpf(0.0, -9.0, _abaixar)

## Baixa a música durante conversas.
func conversa(ligada: bool) -> void:
	_abaixar = 1.0 if ligada else 0.0
	create_tween().tween_property(_musicas[_ativa], "volume_db", _db_musica(), 0.35)

func ambiente(nome: String, db := 0.0) -> void:
	if nome == ambiente_atual:
		return
	ambiente_atual = nome
	if _tween_ambiente:
		_tween_ambiente.kill()
	_tween_ambiente = create_tween()
	_tween_ambiente.tween_property(_ambiente, "volume_db", -50.0, 0.4)
	_tween_ambiente.tween_callback(func() -> void:
		_ambiente.stop()
		if nome == "":
			return
		var st := _carregar(DIR_AMBIENTE % nome)
		if st == null:
			return
		if st is AudioStreamOggVorbis:
			st.loop = true
		_ambiente.stream = st
		_ambiente.play())
	_tween_ambiente.tween_property(_ambiente, "volume_db", db, 0.8)

## variações: nome_1, nome_2… são sorteadas quando existem.
func tocar(nome: String, db := 0.0, variacao := 0.06, aviso := false) -> void:
	tocados[nome] = int(tocados.get(nome, 0)) + 1
	var caminho := DIR_EFEITO % nome
	if not ResourceLoader.exists(caminho):
		caminho = DIR_EFEITO % ("%s_%d" % [nome, randi_range(1, 3)])
	var st := _carregar(caminho)
	if st == null:
		return
	var grupo := _avisos if aviso else _efeitos
	var livre: AudioStreamPlayer = null
	for p in grupo:
		if not p.playing:
			livre = p
			break
	if livre == null:
		livre = grupo[0]
		grupo.push_back(grupo.pop_front())
	livre.stream = st
	livre.volume_db = db
	livre.pitch_scale = 1.0 + randf_range(-variacao, variacao)
	livre.play()

## Efeito situado no mundo: perde volume com a distância até a câmera.
func tocar_em(nome: String, pos: Vector2, db := 0.0, aviso := false) -> void:
	var cam := get_viewport().get_camera_2d()
	var d := cam.get_screen_center_position().distance_to(pos) if cam else 0.0
	if d > 620.0:
		return
	tocar(nome, db - clampf((d - 200.0) / 28.0, 0.0, 18.0), 0.05, aviso)

func voz(quem: String, tom := 1.0) -> void:
	var st := _carregar(DIR_VOZ % quem)
	if st == null:
		return
	_voz.stream = st
	_voz.pitch_scale = tom * randf_range(0.94, 1.07)
	_voz.play()

## Encerra as fontes antes de fechar o jogo, para o motor liberar os arquivos de som.
func silenciar() -> void:
	for p in find_children("*", "AudioStreamPlayer", true, false): p.stop()

func parar_tudo() -> void:
	for p in _efeitos + _avisos:
		p.stop()
