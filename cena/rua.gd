class_name Rua
extends Control
## A rua inteira, desenhada a partir do que está em [Jogo]. Um pixel da arte
## vale dois da tela. Arrastar move a câmera; tocar em uma banca trabalha nela.

signal tocou(lote: int)
signal selecionou(lote: int)

const E := 2.0            ## pixels de tela por pixel de arte
const LOTE := 168.0
const MARGEM := 20.0
const ALTURA := 206.0
const BALCAO := 112.0     ## pés de quem trabalha atrás do balcão
const FRENTE := 135.0     ## pés de quem repõe
const VAGAS_FILA: Array[Vector2] = [Vector2(45, 167), Vector2(66, 167), Vector2(87, 167), Vector2(108, 167), Vector2(35, 193), Vector2(56, 193), Vector2(77, 193), Vector2(98, 193)]
const VAGAS_CAIXA: Array[Vector2] = [Vector2(131, 157), Vector2(150, 161), Vector2(133, 176), Vector2(152, 180), Vector2(121, 193), Vector2(140, 196), Vector2(157, 198)]

const CASAS: Array[int] = [1, 0, 5, 3, 2, 4, 5, 1]

var jogo: Jogo
var selecionado := 0
var parado := false
var _t := 0.0
var _cam := 0.0
var _cam_alvo := -1.0
var _inercia := 0.0
var _toque := Vector2.ZERO
var _apertado := false
var _arrastou := false
var _segura := 0.0
## id do freguês -> {f, pos, sai, humor, motivo, t}
var _gente := {}
var _feirante := Vector2(MARGEM + 100, BALCAO)
var _feirante_virado := false
var _anda := false
var _obra := {}           ## lote -> segundos desde a compra
var _brilho := {}         ## "lote/parte" -> segundos
var _falas: Array = []    ## {lote, pos, texto, t}
var _soltos: Array = []   ## moedas e faíscas
var _numeros: Array = []  ## {pos, texto, t, cor}
var _placa_virou := -1.0
var _tranco := 0.0


func _ready() -> void:
	clip_contents = true
	_cam = _centro(0)


func iniciar(j: Jogo) -> void:
	jogo = j
	_gente.clear()
	_soltos.clear()
	_falas.clear()
	_numeros.clear()
	_obra.clear()


func _largura() -> float:
	return MARGEM * 2.0 + LOTE * jogo.bancas.size() if jogo else 1.0


func _visivel() -> float:
	return size.x / E


func _limita(x: float) -> float:
	var sobra := _largura() - _visivel()
	return sobra * 0.5 if sobra <= 0.0 else clampf(x, 0.0, sobra)


func _centro(lote: int) -> float:
	return MARGEM + LOTE * (lote + 0.5) - _visivel() * 0.5


func ir_para(lote: int) -> void:
	selecionado = lote
	_cam_alvo = _limita(_centro(lote))
	_inercia = 0.0


## Quanto sobra acima (céu) quando a tela é mais alta que a rua.
func _topo() -> float:
	return size.y / E - ALTURA


func _origem_do_lote(i: int) -> Vector2:
	return Vector2(MARGEM + LOTE * i, 0)


## Posição na tela, para dicas e efeitos da interface.
func na_tela(lote: int, p: Vector2) -> Vector2:
	return (_origem_do_lote(lote) + p + Vector2(-_cam, _topo())) * E


# ------------------------------------------------------------------- toque

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_apertado = true
			_arrastou = false
			_toque = e.position
			_segura = 0.0
			_inercia = 0.0
			_cam_alvo = -1.0
		elif _apertado:
			_apertado = false
			if _arrastou:
				_selecionar_do_meio()
			elif _segura < 0.35:
				_tocar_em(e.position)
	elif e is InputEventMouseMotion and _apertado:
		if not _arrastou and absf(e.position.x - _toque.x) > 12.0:
			_arrastou = true
		if _arrastou:
			_cam = _limita(_cam - e.relative.x / E)
			_inercia = lerpf(_inercia, -e.relative.x / E * 60.0, 0.4)


func _lote_em(p: Vector2) -> int:
	return clampi(floori((p.x / E + _cam - MARGEM) / LOTE), 0, jogo.bancas.size() - 1)


func _tocar_em(p: Vector2) -> void:
	var l := _lote_em(p)
	if l != selecionado:
		selecionou.emit(l)
		ir_para(l)
	tocou.emit(l)


func _selecionar_do_meio() -> void:
	var l := _lote_em(size * 0.5 + Vector2(_inercia * 0.15 * E, 0))
	if l != selecionado:
		selecionado = l
		selecionou.emit(l)


# ------------------------------------------------------------- acontecimentos

func evento(e: Dictionary) -> void:
	match e.tipo:
		"chegou":
			var f: Fregues = e.fregues
			var lado := -1.0 if f.aparencia % 2 else 1.0
			var alvo := _origem_do_lote(f.banca) + VAGAS_FILA[0]
			var de := alvo + Vector2(lado * (45.0 + f.aparencia % 30), ALTURA + 34.0 - alvo.y)
			_gente[f.id] = {"f": f, "pos": de, "de": de, "sai": false, "lado": lado, "t": 0.0, "motivo": "", "anda": true, "vira": lado > 0}
		"saiu":
			var g: Dictionary = _gente.get(e.fregues.id, {})
			if g.is_empty():
				return
			g.sai = true
			g.t = 0.0
			g.motivo = e.motivo
			if e.motivo not in ["pagou", "fechou"] and _na_vista(e.fregues.banca):
				Sons.tocar("reclama", 0.6)
		"pagou":
			var p := _origem_do_lote(e.banca) + Vector2(130, 100)
			_numeros.append({"pos": p + Vector2(0, -14), "texto": "+" + e.valor.curto(), "t": 0.0, "cor": Color("ffe07a")})
			for i in 4:
				_soltos.append({"pos": p, "vel": Vector2(randf_range(-28, 28), randf_range(-95, -60)), "t": randf() * 0.2, "vida": 0.75, "tipo": "moeda"})
			Sons.tocar("moeda", 1.0 if _na_vista(e.banca) else 0.35)
		"separando":
			if jogo.dados.bancas[e.banca].id == "pastel" and _na_vista(e.banca):
				Sons.tocar("fritadeira", 0.8)
		"entregou":
			Sons.tocar("atende", 0.9 if _na_vista(e.banca) else 0.25)
		"repos":
			Sons.tocar("repor", 0.8 if _na_vista(e.banca) else 0.2)
		"nivel", "contratou":
			_brilho["%d/%s" % [e.banca, e.parte]] = 0.0
			var c := _origem_do_lote(e.banca) + _lugar_da_parte(e.parte)
			for i in 10:
				_soltos.append({"pos": c + Vector2(randf_range(-14, 14), randf_range(-4, 14)), "vel": Vector2(randf_range(-10, 10), randf_range(-60, -25)), "t": 0.0, "vida": randf_range(0.4, 0.8), "tipo": "faisca", "cor": [Color("ffe07a"), Color("fff4d0"), Color("9ae07a")][i % 3]})
			if e.tipo == "nivel":
				_numeros.append({"pos": c + Vector2(0, -18), "texto": "+%d nv" % e.niveis, "t": 0.0, "cor": Color("b8f09a")})
		"evoluiu":
			_brilho["%d/%s" % [e.banca, e.parte]] = 0.0
			confete(_origem_do_lote(e.banca) + _lugar_da_parte(e.parte), 60)
		"abriu":
			_obra[e.banca] = 0.0
			ir_para(e.banca)
		"xepa":
			_placa_virou = 0.0
			_tranco = 0.35
			for b in jogo.bancas:
				if b.aberta and jogo.dados.bancas[b.indice].alimento:
					confete(_origem_do_lote(b.indice) + Vector2(80, 70), 40)
		"amanheceu":
			_placa_virou = -1.0


func confete(p: Vector2, n: int) -> void:
	var cores := [Color("e25a48"), Color("f7b93a"), Color("5cb85a"), Color("4f93d0"), Color("ff8ab8"), Color("fff4d0")]
	for i in n:
		_soltos.append({"pos": p, "vel": Vector2(randf_range(-90, 90), randf_range(-150, -30)), "t": 0.0, "vida": randf_range(0.9, 1.8), "tipo": "confete", "cor": cores[i % 6]})


func _lugar_da_parte(parte: String) -> Vector2:
	return {"banca": Vector2(76, 84), "repositor": Vector2(28, 118), "atendente": Vector2(60, 96), "caixa": Vector2(129, 96)}[parte]


func _na_vista(lote: int) -> bool:
	return absf(_centro(lote) - _cam) < LOTE * 0.75


# ---------------------------------------------------------------- movimento

func _process(delta: float) -> void:
	if jogo == null:
		return
	if _cam_alvo >= 0.0:
		_cam = lerpf(_cam, _cam_alvo, 1.0 - exp(-10.0 * delta))
		if absf(_cam - _cam_alvo) < 0.2:
			_cam_alvo = -1.0
	elif not _apertado and absf(_inercia) > 1.0:
		_cam = _limita(_cam + _inercia * delta)
		_inercia *= exp(-5.0 * delta)
	_cam = _limita(_cam)
	if _apertado and not _arrastou:
		# Segurar o dedo repete o toque.
		_segura += delta
		if _segura >= 0.35 and jogo.toques.is_empty() and not parado and jogo.bancas[_lote_em(_toque)].aberta:
			_tocar_em(_toque)
	var luz := jogo.relogio / float(jogo.dados.tempo.duracao_dia)
	self_modulate = Color(1.0, 1.0, 1.0).lerp(Color(1.0, 0.87, 0.74), smoothstep(0.25, 1.0, luz))
	if not parado:
		_t += delta
		_tranco = maxf(0.0, _tranco - delta)
		_mover_gente(delta)
		_mover_feirante(delta)
		_mover_efeitos(delta)
	queue_redraw()


func _mover_gente(delta: float) -> void:
	for b in jogo.bancas:
		for i in b.chegando.size():
			_ir(b.chegando[i], VAGAS_FILA[mini(b.fila.size() + i, 7)], delta)
		for i in b.fila.size():
			_ir(b.fila[i], VAGAS_FILA[mini(i, 7)], delta)
		for i in b.caixa.size():
			_ir(b.caixa[i], VAGAS_CAIXA[mini(i, 6)], delta)
	for id: int in _gente.keys():
		var g: Dictionary = _gente[id]
		g.t += delta
		if g.sai:
			var alvo := Vector2(g.pos.x - g.lado * 40.0, ALTURA + 40.0)
			g.pos = g.pos.move_toward(alvo, delta * 46.0)
			g.anda = true
			g.vira = alvo.x < g.pos.x
			if g.pos.y > ALTURA + 36.0:
				_gente.erase(id)
	# Falas ocasionais, no máximo uma por banca.
	for b in jogo.bancas:
		if _falas.any(func(x: Dictionary) -> bool: return x.lote == b.indice):
			continue
		var fala := ""
		var quem: Fregues = null
		for f in b.fila:
			if f.sem_produto > 2.5:
				fala = jogo.dados.bancas[b.indice].produtos[f.produto].pergunta
				quem = f
				break
			if f.estado == Fregues.ESPERANDO and f.espera > 8.5:
				fala = "Cadê minha sacola?"
				quem = f
		if quem == null:
			for f in b.caixa:
				if f.estado == Fregues.NO_CAIXA and f.tempo > 6.5:
					fala = "Esse caixa não anda!"
					quem = f
					break
		if quem and _gente.has(quem.id):
			_falas.append({"lote": b.indice, "id": quem.id, "pos": _gente[quem.id].pos, "texto": fala, "t": 0.0})


func _ir(f: Fregues, vaga: Vector2, delta: float) -> void:
	var g: Dictionary = _gente.get(f.id, {})
	if g.is_empty():
		# Jogo retomado do salvamento: ninguém estava desenhado ainda.
		_gente[f.id] = {"f": f, "pos": _origem_do_lote(f.banca) + vaga, "de": Vector2.ZERO, "sai": false, "lado": 1.0, "t": 0.0, "motivo": "", "anda": false, "vira": false}
		return
	var alvo := _origem_do_lote(f.banca) + vaga
	var antes: Vector2 = g.pos
	if f.estado == Fregues.CHEGANDO:
		var k := clampf(f.tempo / float(jogo.dados.fregueses.caminhada), 0.0, 1.0)
		g.pos = g.pos.lerp(g.de.lerp(alvo, k), 1.0 - exp(-12.0 * delta))
	else:
		g.pos = g.pos.move_toward(alvo, delta * (90.0 if f.estado == Fregues.INDO_AO_CAIXA else 55.0))
	var d: Vector2 = g.pos - antes
	g.anda = d.length() > 0.12
	if absf(d.x) > 0.05:
		g.vira = d.x < 0.0


func _mover_feirante(delta: float) -> void:
	var o := _origem_do_lote(jogo.lugar)
	var alvo := o + Vector2(101, BALCAO)
	var t := jogo.tarefa
	if not t.is_empty():
		var b := jogo.bancas[t.banca]
		match t.tipo:
			"cobrar":
				alvo = o + Vector2(146 if b.contratado("caixa") else 129, BALCAO)
			"separar":
				alvo = o + Vector2(82 if b.contratado("atendente") else _x_atendente(b.indice), BALCAO)
			"repor":
				var k: float = 1.0 - t.resta / t.tempo
				alvo = o + Vector2(lerpf(12, 40, clampf(k * 1.4 - 0.4, 0, 1)), FRENTE + (5 if b.contratado("repositor") else 0))
	var antes := _feirante
	_feirante = _feirante.move_toward(alvo, delta * maxf(190.0, _feirante.distance_to(alvo) * 7.0))
	_anda = _feirante.distance_to(antes) > 0.3
	if absf(_feirante.x - antes.x) > 0.1:
		_feirante_virado = _feirante.x < antes.x


func _mover_efeitos(delta: float) -> void:
	for l: Array in [_soltos, _numeros, _falas]:
		for i in range(l.size() - 1, -1, -1):
			l[i].t += delta
	for s: Dictionary in _soltos:
		s.vel.y += (240.0 if s.tipo == "moeda" else 130.0 if s.tipo == "confete" else 0.0) * delta
		if s.tipo == "confete":
			s.vel *= exp(-1.6 * delta)
		s.pos += s.vel * delta
	_soltos = _soltos.filter(func(x: Dictionary) -> bool: return x.t < x.vida)
	_numeros = _numeros.filter(func(x: Dictionary) -> bool: return x.t < 1.1)
	_falas = _falas.filter(func(x: Dictionary) -> bool: return x.t < 5.0)
	for k: String in _brilho.keys():
		_brilho[k] += delta
		if _brilho[k] > 0.5:
			_brilho.erase(k)
	for l: int in _obra.keys():
		var antes: float = _obra[l]
		_obra[l] += delta
		if _obra[l] > 1.9:
			_obra.erase(l)
			confete(_origem_do_lote(l) + Vector2(80, 70), 50)
		elif int(antes * 8.0) != int(_obra[l] * 8.0):
			for i in 3:
				_soltos.append({"pos": _origem_do_lote(l) + Vector2(randf_range(36, 146), randf_range(118, 134)), "vel": Vector2(randf_range(-22, 22), randf_range(-26, -6)), "t": 0.0, "vida": 0.6, "tipo": "poeira"})
	if _placa_virou >= 0.0:
		_placa_virou += delta


# ------------------------------------------------------------------ desenho

func _draw() -> void:
	if jogo == null:
		return
	var tranco := Vector2(0, sin(_t * 70.0) * _tranco * 4.0)
	var base := Vector2(-_cam, _topo()) + tranco
	draw_set_transform((base * E).round(), 0.0, Vector2(E, E))
	_cenario()
	for i in jogo.bancas.size():
		if absf(_centro(i) - _cam) > _visivel() * 0.5 + LOTE * 0.6:
			continue
		if jogo.bancas[i].aberta:
			_banca(i)
		else:
			_lote_vazio(i)
	_bichos()
	var fila := _gente.values()
	fila.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.y < b.pos.y)
	for g: Dictionary in fila:
		_fregues(g)
	for g: Dictionary in fila:
		_balao(g)
	_efeitos()


func _texto(p: Vector2, texto: String, tam: int, cor: Color, contorno := Color.TRANSPARENT, meio := true) -> void:
	# Em escala 1, para a letra sair nítida.
	var tranco := Vector2(0, sin(_t * 70.0) * _tranco * 4.0)
	draw_set_transform(((Vector2(-_cam, _topo()) + tranco) * E).round())
	var larg := Tema.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var q := p * E - Vector2(larg * 0.5 if meio else 0.0, 0)
	if contorno.a > 0.0:
		draw_string_outline(Tema.FONTE, q, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, contorno)
	draw_string(Tema.FONTE, q, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	draw_set_transform(((Vector2(-_cam, _topo()) + tranco) * E).round(), 0.0, Vector2(E, E))


func _cenario() -> void:
	var larg := _largura()
	var luz := jogo.relogio / float(jogo.dados.tempo.duracao_dia)
	var feira: bool = jogo.info_dia().feira
	draw_rect(Rect2(-60, -300, larg + 120, 380), Color("9fdcec").lerp(Color("ffc58a"), luz))
	# Nuvens de blocos, só em telas altas.
	for i in 5:
		var x := fposmod(i * 131.0 + _t * 2.0, larg + 100.0) - 50.0
		draw_rect(Rect2(x, -14 - (i % 3) * 12, 30, 5), Color(1, 1, 1, 0.7))
		draw_rect(Rect2(x + 6, -18 - (i % 3) * 12, 16, 5), Color(1, 1, 1, 0.7))
	draw_rect(Rect2(-60, 26, larg + 120, 42), Color("b98d68"))
	var n := ceili(larg / 84.0) + 1
	for i in n:
		Atlas.desenha(self, "casa_%d" % CASAS[i % CASAS.size()], Vector2(i * 84 - 20, -4))
	var x := -44.0
	while x < larg + 42.0:
		Atlas.desenha(self, "calcada", Vector2(x, 66))
		x += 42.0
	var y := 82.0
	while y < ALTURA + 10.0:
		x = -64.0
		while x < larg + 64.0:
			Atlas.desenha(self, "rua", Vector2(x, y))
			x += 64.0
		y += 64.0
	if feira:
		for i in n:
			Atlas.desenha(self, "fundo_feira_%d" % (i % 4), Vector2(i * 84 - 20, 42))
		for i in n:
			Atlas.desenha(self, "bandeirinhas", Vector2(i * 84 - 8, 18 + sin(_t * 1.6 + i) * 0.8))
	for i in jogo.bancas.size() + 1:
		Atlas.desenha(self, "poste", Vector2(MARGEM + LOTE * i - 9, 4))


func _bichos() -> void:
	# O caramelo dorme de dia e se anima na feira.
	var o := _origem_do_lote(0)
	var feira: bool = jogo.info_dia().feira
	var q := (2 + int(_t * 5.0) % 2) if feira else int(_t * 1.2) % 2
	Atlas.desenha(self, "sombra", o + Vector2(-13, 163))
	Atlas.desenha(self, "caramelo_%d" % q, o + Vector2(-18, 148))
	for i in 2:
		var bica := 1 if fposmod(_t * 0.9 + i * 0.37, 1.0) > 0.7 else 0
		Atlas.desenha(self, "pombo_%d" % bica, Vector2(MARGEM + LOTE * (i + 1) - 14 + i * 9, 90 + i * 4), i == 1)


func _lote_vazio(i: int) -> void:
	var o := _origem_do_lote(i)
	var info: Dictionary = jogo.dados.bancas[i]
	Atlas.desenha(self, "lote", o + Vector2(9, 92))
	# Prévia do que será aberto.
	var a := 0.42 + 0.1 * sin(_t * 2.0)
	Atlas.desenha(self, "b_%s_1_fundo" % info.id, o, false, Color(1, 1, 1, a))
	Atlas.desenha(self, "b_%s_1_frente" % info.id, o, false, Color(1, 1, 1, a))
	Atlas.desenha(self, "placa_preco", o + Vector2(46, 136))
	var custo := jogo.custo_espaco(i)
	_texto(o + Vector2(84, 149), "Aluga-se", 17, Color("5a2f28"))
	_texto(o + Vector2(84, 162), custo.curto(true), 26, Color("2f7a3f") if jogo.dinheiro.paga(custo) else Color("a33a2c"))


func _x_atendente(i: int) -> float:
	return 70.0 if jogo.dados.bancas[i].id == "pastel" else 58.0


func _clarao(i: int, parte: String) -> Color:
	var k: float = _brilho.get("%d/%s" % [i, parte], 1.0)
	var f := 1.0 + 0.9 * maxf(0.0, 1.0 - k / 0.5)
	return Color(f, f, f)


func _banca(i: int) -> void:
	var b := jogo.bancas[i]
	var o := _origem_do_lote(i)
	var info: Dictionary = jogo.dados.bancas[i]
	var pastel: bool = info.id == "pastel"
	var quadro := int(_t * 7.0) % 2
	var respira := int(_t * 1.8 + i) % 2
	if _obra.has(i):
		_montagem(i, o, info)
		return
	Atlas.desenha(self, "dep_" + info.id, o + Vector2(0, 92))
	var cor := _clarao(i, "banca")
	Atlas.desenha(self, "b_%s_%d_fundo" % [info.id, b.grau("banca")], o, false, cor)
	var xa := _x_atendente(i)
	var atendendo: bool = not b.tarefas.atendente.is_empty()
	var cobrando: bool = not b.tarefas.caixa.is_empty()
	var eu: String = jogo.tarefa.tipo if not jogo.tarefa.is_empty() and jogo.tarefa.banca == i else ""
	if b.contratado("atendente"):
		Atlas.pessoa(self, "atendente", 2 + quadro if atendendo else respira, o + Vector2(xa, BALCAO), false, _clarao(i, "atendente"))
	if b.contratado("caixa"):
		Atlas.pessoa(self, "caixa", 2 + quadro if cobrando else respira, o + Vector2(129, BALCAO), false, _clarao(i, "caixa"))
	if jogo.lugar == i and _feirante.y < BALCAO + 10.0:
		_desenhar_feirante(eu, quadro, respira)
	Atlas.desenha(self, "b_%s_%d_frente" % [info.id, b.grau("banca")], o, false, cor)
	_exposicao(b, o, info)
	if pastel:
		var frita := atendendo or eu == "separar"
		Atlas.desenha(self, "frita_%d" % (int(_t * 8.0) % 3 if frita else 0), o + Vector2(39, 89))
	# A estação cresce com o grau do atendente e a do caixa com o grau do caixa.
	Atlas.desenha(self, "ate_%d_%d" % [b.grau("atendente"), quadro if atendendo else 0], o + Vector2(xa + 8, 76), false, _clarao(i, "atendente"))
	Atlas.desenha(self, "cai_%d_%d" % [b.grau("caixa"), quadro if cobrando or eu == "cobrar" else 0], o + Vector2(112, 92), false, _clarao(i, "caixa"))
	if b.contratado("repositor"):
		_repositor(b, o, info)
	if jogo.lugar == i and _feirante.y >= BALCAO + 10.0:
		_desenhar_feirante(eu, quadro, respira)
	if jogo.xepa and info.alimento:
		var gira := absf(cos(clampf(_placa_virou / 0.5, 0, 1) * PI))
		draw_set_transform(((Vector2(-_cam, _topo()) + o + Vector2(158, 122 + sin(_t * 8.0))) * E).round(), 0.0, Vector2(E * maxf(gira, 0.1), E))
		Atlas.desenha(self, "placa_xepa", Vector2(-19, 0))
		draw_set_transform((Vector2(-_cam, _topo()) * E).round(), 0.0, Vector2(E, E))
	# Mãozinha quando há trabalho esperando pelo jogador.
	if not b.automatica() and eu == "" and jogo.aberto:
		var p := jogo.pendente(b)
		if p != "" and not (p == "repor" and b.contratado("repositor")):
			var onde: Vector2 = {"cobrar": Vector2(121, 66), "separar": Vector2(xa - 8, 62), "repor": Vector2(18, 80)}[p]
			Atlas.desenha(self, "ic_mao", o + onde + Vector2(0, sin(_t * 6.0) * 2.0))


func _exposicao(b: Banca, o: Vector2, info: Dictionary) -> void:
	var cabe := jogo.eco.exposicao(b.grau("banca"), b.nivel("banca"))
	var roupa: bool = info.id == "roupas"
	for p in b.estoque.size():
		var cheios := ceili(8.0 * b.estoque[p] / cabe) if b.estoque[p] >= 1.0 else 0
		for k in cheios:
			var linha := k / 4
			var pos := Vector2(41 + p * 36 + (k % 4) * 7 + linha * 2, (102 if roupa else 105) + linha * (13 if roupa else 8))
			Atlas.desenha(self, "i_" + info.produtos[p].id, o + pos)
		if cheios == 0 and int(_t * 2.5) % 2 == 0:
			Atlas.desenha(self, "ic_pare", o + Vector2(50 + p * 36, 109))


func _repositor(b: Banca, o: Vector2, info: Dictionary) -> void:
	var g := b.grau("repositor")
	var t: Dictionary = b.tarefas.repositor
	var x := 36.0
	var vira := false
	var cheio := false
	var anda := false
	if not t.is_empty():
		var k: float = 1.0 - t.resta / t.tempo
		if k < 0.42:
			x = lerpf(36, 10, k / 0.42)
			vira = true
			anda = true
		elif k < 0.55:
			x = 10
			cheio = k > 0.5
		else:
			x = lerpf(10, 36, (k - 0.55) / 0.45)
			cheio = true
			anda = true
	var pe := o + Vector2(x, FRENTE)
	var cor := _clarao(b.indice, "repositor")
	var passo := 8 + (int(_t * 9.0) % 4 if anda else 1)
	Atlas.desenha(self, "sombra_g" if g > 1 else "sombra", pe + Vector2((-24 if vira else -10) if g > 1 else -8, -3))
	var folga := Vector2(-52 + 14 if vira else -14, -36)
	if g == 5:
		Atlas.pessoa(self, "repositor", 9, pe + Vector2(-1 if vira else 1, -8), vira, cor)
	else:
		Atlas.pessoa(self, "repositor", passo if cheio or g > 1 else passo - 4, pe, vira, cor)
	if cheio or g > 1:
		Atlas.desenha(self, "rep_%d_%s" % [g, info.id if cheio else "vazio"], pe + folga, vira, cor)


func _desenhar_feirante(acao: String, quadro: int, respira: int) -> void:
	var q := respira
	if acao == "repor":
		q = 8 + int(_t * 14.0) % 4
	elif _anda:
		q = 4 + int(_t * 12.0) % 4
	elif acao != "":
		q = 2 + int(_t * 12.0) % 2
	elif jogo.xepa:
		q = 14 + quadro
	Atlas.pessoa(self, "feirante", q, _feirante, _feirante_virado and q >= 4 and q < 12)
	if acao == "repor":
		Atlas.desenha(self, "rep_1_" + jogo.dados.bancas[jogo.lugar].id, _feirante + Vector2(-38 if _feirante_virado else -14, -36), _feirante_virado)


func _montagem(i: int, o: Vector2, info: Dictionary) -> void:
	var k: float = _obra[i] / 1.9
	# As partes caem no lugar, uma depois da outra.
	var pecas := [["b_%s_1_fundo" % info.id, o, 0.05], ["b_%s_1_frente" % info.id, o, 0.3], ["dep_" + info.id, o + Vector2(0, 92), 0.55], ["ate_1_0", o + Vector2(_x_atendente(i) + 8, 76), 0.65], ["cai_1_0", o + Vector2(112, 92), 0.75]]
	for p: Array in pecas:
		var s := clampf((k - p[2]) / 0.16, 0.0, 1.0)
		if s > 0.0:
			var cai := (1.0 - s * s) * -70.0
			Atlas.desenha(self, p[0], p[1] + Vector2(0, cai), false, Color(1, 1, 1, s))


func _fregues(g: Dictionary) -> void:
	var f: Fregues = g.f
	var q := 12 + int(_t * 2.0 + f.id) % 2
	if g.anda:
		q = (8 if f.levou else 4) + int(_t * 8.0 + f.id) % 4
	Atlas.desenha(self, "sombra", g.pos + Vector2(-8, -3))
	Atlas.pessoa(self, "c%d" % (f.aparencia % 10), q, g.pos, g.vira and g.anda)
	if f.levou and g.motivo != "caixa":
		var id: String = jogo.dados.bancas[f.banca].id
		Atlas.desenha(self, "sac_" + id, g.pos + (Vector2(-14 if g.vira else 2, -16) if g.anda else Vector2(3, -14)))


func _balao(g: Dictionary) -> void:
	var f: Fregues = g.f
	var topo: Vector2 = g.pos + Vector2(0, -27)
	if g.sai:
		if g.t > 2.2:
			return
		topo.y -= minf(g.t * 20.0, 4.0)
		if g.motivo == "pagou":
			Atlas.desenha(self, "ic_feliz", topo + Vector2(-8, -14))
		else:
			Atlas.desenha(self, "ic_triste", topo + Vector2(-15 if g.motivo == "produto" else -8, -14))
			if g.motivo == "produto":
				Atlas.desenha(self, "i_" + jogo.dados.bancas[f.banca].produtos[f.produto].id, topo + Vector2(2, -12))
				draw_line(topo + Vector2(2, -1), topo + Vector2(13, -12), Color("c23a30"), 2.0)
		return
	if f.estado == Fregues.CHEGANDO and f.tempo < 0.8:
		return
	var regras: Dictionary = jogo.dados.fregueses
	if f.levou:
		# Com a sacola na mão, só mostra impaciência no caixa.
		if f.estado == Fregues.NO_CAIXA and f.tempo > regras.paciencia_caixa * 0.45:
			Atlas.desenha(self, "ic_relogio", topo + Vector2(-8, -14 + sin(_t * 9.0)))
		return
	var produto: Dictionary = jogo.dados.bancas[f.banca].produtos[f.produto]
	var qtd := "" if f.quantidade <= 1.0 else Grana.redondo(f.quantidade)
	var larg := maxf(15.0, Tema.FONTE.get_string_size(qtd, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x / E + 4.0)
	var alt := 14.0 if qtd == "" else 21.0
	var raiva := clampf(maxf(f.espera / regras.paciencia_sacola, f.sem_produto / regras.paciencia_produto), 0.0, 1.0)
	var fundo := Color("ffffff").lerp(Color("ff9a86"), smoothstep(0.35, 1.0, raiva))
	if f.estado == Fregues.ATENDIDO:
		fundo = Color("d4f5b8")
	var treme := Vector2(sin(_t * 40.0) * 0.6 if raiva > 0.75 else 0.0, 0)
	var r := Rect2((topo + Vector2(-larg * 0.5, -1.0 - alt) + treme).round(), Vector2(roundf(larg), alt))
	draw_rect(r.grow_individual(0, 1, 0, 1), Tema.TINTA)
	draw_rect(r.grow_individual(1, 0, 1, 0), Tema.TINTA)
	draw_rect(r, fundo)
	draw_rect(Rect2(r.get_center().x - 2, r.end.y, 4, 2), Tema.TINTA)
	draw_rect(Rect2(r.get_center().x - 1, r.end.y - 1, 2, 2), fundo)
	Atlas.desenha(self, "i_" + produto.id, Vector2(roundf(r.get_center().x) - 6, r.position.y + 1))
	if qtd != "":
		_texto(Vector2(r.get_center().x, r.end.y - 1.5), qtd, 16, Tema.TINTA)


func _efeitos() -> void:
	for s: Dictionary in _soltos:
		var a := clampf((s.vida - s.t) * 4.0, 0.0, 1.0)
		match s.tipo:
			"moeda":
				Atlas.desenha(self, "moeda_%d" % (int(s.t * 14.0) % 4), s.pos - Vector2(6, 6), false, Color(1, 1, 1, a))
			"faisca":
				draw_rect(Rect2(s.pos.round(), Vector2(2, 2)), Color(s.cor, a))
			"confete":
				draw_rect(Rect2(s.pos.round(), Vector2(3, 2) if int(s.t * 10.0) % 2 else Vector2(2, 3)), Color(s.cor, a))
			"poeira":
				var r: float = 3.0 + s.t * 8.0
				draw_rect(Rect2((s.pos - Vector2(r, r) * 0.5).round(), Vector2(r, r).round()), Color(0.93, 0.85, 0.74, a * 0.8))
	for n: Dictionary in _numeros:
		var a := clampf((1.1 - n.t) * 3.0, 0.0, 1.0)
		_texto(n.pos + Vector2(0, -n.t * 22.0), n.texto, 22, Color(n.cor, a), Color(Tema.TINTA, a))
	for f: Dictionary in _falas:
		if f.t > 2.4:
			continue
		if _gente.has(f.id):
			f.pos = _gente[f.id].pos
		var larg := Tema.FONTE.get_string_size(f.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x / E + 8.0
		var o := _origem_do_lote(f.lote)
		var x: float = clampf(f.pos.x - larg * 0.5, _cam + 3.0, _cam + _visivel() - larg - 3.0) if _na_vista(f.lote) else f.pos.x - larg * 0.5
		var r := Rect2(Vector2(x, minf(f.pos.y - 66.0, o.y + 112.0)).round(), Vector2(larg, 14).round())
		draw_rect(r.grow(1.0), Tema.TINTA)
		draw_rect(r, Color("fff4d0"))
		draw_rect(Rect2(clampf(f.pos.x, r.position.x + 3, r.end.x - 5), r.end.y, 3, 4), Color("fff4d0"))
		_texto(r.position + Vector2(4, 10.5), f.texto, 17, Color("a3302a"), Color.TRANSPARENT, false)
