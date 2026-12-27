extends Node
## Música e efeitos, com volumes separados e guardados. Limita quantos sons
## de venda tocam juntos quando a feira inteira está automatizada.

const ARQUIVO := "user://ajustes.cfg"
const NOMES := ["moeda", "atende", "repor", "fritadeira", "compra", "evolui", "xepa", "abre", "contrata", "fecha", "recorde", "toque", "nega", "reclama"]
## Intervalo mínimo entre dois sons iguais, em segundos.
const INTERVALO := {"moeda": 0.14, "atende": 0.3, "repor": 0.35, "fritadeira": 1.1, "reclama": 1.2, "compra": 0.06}
## Sons do movimento da feira: no máximo três ao mesmo tempo.
const DE_VENDA := ["moeda", "atende", "repor", "fritadeira", "reclama"]
const MAXIMO_DE_VENDA := 3

var volumes := {"Musica": 0.6, "Efeitos": 0.8}
var _sons := {}
var _ultimo := {}
var _vozes: Array[AudioStreamPlayer] = []
var _musica := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nome: String in volumes:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
	var c := ConfigFile.new()
	if c.load(ARQUIVO) == OK:
		for nome: String in volumes:
			volumes[nome] = clampf(float(c.get_value("volume", nome, volumes[nome])), 0.0, 1.0)
	for nome: String in volumes:
		_aplicar(nome)
	for n: String in NOMES:
		_sons[n] = load("res://som/%s.ogg" % n)
	for i in 8:
		var v := AudioStreamPlayer.new()
		v.bus = "Efeitos"
		add_child(v)
		_vozes.append(v)
	var faixa: AudioStreamOggVorbis = load("res://som/musica.ogg")
	faixa.loop = true
	_musica.stream = faixa
	_musica.bus = "Musica"
	add_child(_musica)
	_musica.play()


func volume(nome: String, valor: float) -> void:
	volumes[nome] = clampf(valor, 0.0, 1.0)
	_aplicar(nome)


func guardar() -> void:
	var c := ConfigFile.new()
	for nome: String in volumes:
		c.set_value("volume", nome, volumes[nome])
	c.save(ARQUIVO)


func _aplicar(nome: String) -> void:
	var i := AudioServer.get_bus_index(nome)
	AudioServer.set_bus_mute(i, volumes[nome] <= 0.01)
	# A curva deixa o controle deslizante com passos parecidos ao ouvido.
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.001, pow(volumes[nome], 1.6))))


func tocar(nome: String, forca := 1.0) -> bool:
	var agora := Time.get_ticks_msec() / 1000.0
	if agora - _ultimo.get(nome, -10.0) < INTERVALO.get(nome, 0.0):
		return false
	var livre: AudioStreamPlayer
	var de_venda := 0
	for v in _vozes:
		if v.playing:
			de_venda += 1 if v.get_meta("venda", false) else 0
		elif livre == null:
			livre = v
	var venda := nome in DE_VENDA
	if livre == null or (venda and de_venda >= MAXIMO_DE_VENDA):
		return false
	_ultimo[nome] = agora
	livre.stream = _sons[nome]
	livre.volume_db = linear_to_db(clampf(forca, 0.01, 1.0)) - (7.0 if venda else 2.0)
	livre.pitch_scale = randf_range(0.96, 1.05) if venda else 1.0
	livre.set_meta("venda", venda)
	livre.play()
	return true


func pausar(sim: bool) -> void:
	_musica.stream_paused = sim
