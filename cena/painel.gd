class_name Painel
extends PanelContainer
## Compras da banca escolhida. Fica embaixo da rua e nunca cobre a fila.

signal comprou(parte: String, quantos: int)
signal contratou(parte: String)
signal evoluir(parte: String)
signal abrir_espaco
signal escolheu(lote: int)

const NOMES := {"banca": "Banca", "repositor": "Repositor", "atendente": "Atendente", "caixa": "Caixa"}
const CONVITE := {"repositor": "Repõe sozinho", "atendente": "Atende sozinho", "caixa": "Cobra sozinho"}

var jogo: Jogo
var lote := 0
var quantos := 1
var _abas: Array[Button] = []
var _modos: Array[Button] = []
var _cartoes := {}
var _lista := VBoxContainer.new()
var _espaco := VBoxContainer.new()
var _espaco_texto: Label
var _espaco_titulo: Label
var _espaco_botao: Button
var _relogio := 0.0
var _compacto := false


class Cartao:
	extends PanelContainer
	const ALTURA := 66.0
	var retrato := TextureRect.new()
	var nome := Tema.rotulo("", 19)
	var estrelas := HBoxContainer.new()
	var nivel := Tema.rotulo("", 15, Tema.TINTA_CLARA)
	var barra := Barra.new()
	var ganho := Tema.rotulo("", 16, Tema.TINTA_CLARA)
	var botao := Tema.botao("", "verde", 50)
	var acao := Tema.rotulo("", 15, Tema.CREME, HORIZONTAL_ALIGNMENT_CENTER)
	var preco := Tema.rotulo("", 21, Tema.CREME, HORIZONTAL_ALIGNMENT_CENTER)
	var cor_do_botao := "verde"
	var imagem := ""

	func _init() -> void:
		add_theme_stylebox_override("panel", Tema.caixa("cartao", 5))
		custom_minimum_size.y = ALTURA
		var l := HBoxContainer.new()
		add_child(l)
		retrato.custom_minimum_size = Vector2(52, 50)
		retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_child(retrato)
		var m := VBoxContainer.new()
		m.size_flags_horizontal = SIZE_EXPAND_FILL
		m.size_flags_vertical = SIZE_SHRINK_CENTER
		m.add_theme_constant_override("separation", 1)
		l.add_child(m)
		var c := HBoxContainer.new()
		m.add_child(c)
		c.add_child(nome)
		estrelas.add_theme_constant_override("separation", 0)
		c.add_child(estrelas)
		for i in 5:
			var e := Tema.icone("ic_estrela_vazia", 0.85)
			e.size_flags_vertical = SIZE_SHRINK_CENTER
			estrelas.add_child(e)
		var n := HBoxContainer.new()
		m.add_child(n)
		barra.size_flags_horizontal = SIZE_EXPAND_FILL
		barra.size_flags_vertical = SIZE_SHRINK_CENTER
		barra.custom_minimum_size.y = 10
		n.add_child(barra)
		nivel.custom_minimum_size.x = 38
		n.add_child(nivel)
		ganho.clip_text = true
		m.add_child(ganho)
		botao.custom_minimum_size.x = 104
		botao.size_flags_vertical = SIZE_SHRINK_CENTER
		l.add_child(botao)
		var b := VBoxContainer.new()
		b.add_theme_constant_override("separation", -4)
		b.set_anchors_preset(PRESET_FULL_RECT)
		b.alignment = BoxContainer.ALIGNMENT_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		botao.add_child(b)
		b.add_child(acao)
		b.add_child(preco)

	## Em telas baixas (16:9) some a barra e o nível vai para o lado do nome.
	func compacto(sim: bool) -> void:
		custom_minimum_size.y = 52.0 if sim else ALTURA
		retrato.custom_minimum_size = Vector2(44, 38) if sim else Vector2(52, 50)
		botao.custom_minimum_size.y = 42 if sim else 50
		barra.visible = not sim
		var linha: Node = nome.get_parent() if sim else barra.get_parent()
		if nivel.get_parent() != linha:
			nivel.reparent(linha)

	func pinta(cor: String, letra: Color) -> void:
		if cor != cor_do_botao:
			cor_do_botao = cor
			Tema.cores_botao(botao, "Button", cor, cor + "_p", letra)

	func mostra(n: String) -> void:
		if n != imagem:
			imagem = n
			retrato.texture = Atlas.textura(n)


func _init() -> void:
	add_theme_stylebox_override("panel", Tema.caixa("madeira", 8))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	add_child(v)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 4)
	v.add_child(topo)
	for i in 3:
		var b := Tema.botao("", "amarelo", 44)
		b.custom_minimum_size.x = 50
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(func() -> void: escolheu.emit(i))
		topo.add_child(b)
		_abas.append(b)
	var meio := Control.new()
	meio.size_flags_horizontal = SIZE_EXPAND_FILL
	topo.add_child(meio)
	for x: Array in [["×1", 1], ["×10", 10], ["Máx.", 0]]:
		var b := Tema.botao(x[0], "azul", 44)
		b.custom_minimum_size.x = 50
		b.pressed.connect(func() -> void:
			quantos = x[1]
			Sons.tocar("toque")
			atualizar())
		topo.add_child(b)
		_modos.append(b)
	_lista.add_theme_constant_override("separation", 4)
	v.add_child(_lista)
	for p in Dados.PARTES:
		var c := Cartao.new()
		c.nome.text = NOMES[p]
		c.botao.pressed.connect(func() -> void: _apertou(p))
		_lista.add_child(c)
		_cartoes[p] = c
	var cartao := PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", Tema.caixa("cartao", 12))
	cartao.size_flags_vertical = SIZE_EXPAND_FILL
	_espaco.size_flags_vertical = SIZE_EXPAND_FILL
	_espaco.custom_minimum_size.y = Cartao.ALTURA * 4 + 12
	_espaco.add_child(cartao)
	v.add_child(_espaco)
	var e := VBoxContainer.new()
	e.alignment = BoxContainer.ALIGNMENT_CENTER
	e.add_theme_constant_override("separation", 10)
	cartao.add_child(e)
	_espaco_titulo = Tema.rotulo("", 26, Tema.TINTA, HORIZONTAL_ALIGNMENT_CENTER)
	_espaco_texto = Tema.rotulo("", 18, Tema.TINTA_CLARA, HORIZONTAL_ALIGNMENT_CENTER)
	_espaco_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_espaco_botao = Tema.botao("", "verde", 60)
	_espaco_botao.pressed.connect(abrir_espaco.emit)
	for n: Control in [_espaco_titulo, _espaco_texto, _espaco_botao]:
		e.add_child(n)


func compacto(sim: bool) -> void:
	if sim == _compacto:
		return
	_compacto = sim
	for p: String in _cartoes:
		_cartoes[p].compacto(sim)
	_espaco.custom_minimum_size.y = (52.0 if sim else Cartao.ALTURA) * 4 + 12
	atualizar()


func _apertou(p: String) -> void:
	var b := jogo.bancas[lote]
	if not b.contratado(p):
		contratou.emit(p)
	elif jogo.pode_evoluir(lote, p):
		evoluir.emit(p)
	else:
		comprou.emit(p, quantos)


func _process(delta: float) -> void:
	_relogio += delta
	if _relogio > 0.12:
		atualizar()


## O botão de uma parte, para a dica apontar.
func botao_de(p: String) -> Button:
	return _cartoes[p].botao


static func retrato_de(jogo_: Jogo, banca: int, parte: String, grau: int) -> String:
	var id: String = jogo_.dados.bancas[banca].id
	return {"banca": "b_%s_%d_frente" % [id, grau], "repositor": "rep_%d_%s" % [grau, id], "atendente": "ate_%d_0" % grau, "caixa": "cai_%d_0" % grau}[parte]


static func _s(t: float) -> String:
	return ("%.2fs" % t).replace(".", ",")


## Texto do atributo; com [param g2] e [param n2], mostra também o valor seguinte.
static func atributo(j: Jogo, banca: int, parte: String, g: int, n: int, g2 := 0, n2 := 0) -> String:
	var b := j.bancas[banca]
	var q := maxf(1.0, j.eco.pedido(b.grau("banca"), b.nivel("banca")))
	var a := ""
	var d := ""
	match parte:
		"banca":
			a = Grana.unidades(j.eco.exposicao(g, n))
			d = Grana.unidades(j.eco.exposicao(g2, n2)) if g2 else ""
			return "Expõe %s" % (a + (" » " + d if d and d != a else " de cada"))
		"repositor":
			a = Grana.unidades(j.eco.carga(g, n))
			d = Grana.unidades(j.eco.carga(g2, n2)) if g2 else ""
			return "Traz %s" % (a + (" » " + d if d and d != a else " por viagem"))
		"atendente":
			a = _s(j.eco.tempo_atendimento(g, n, q))
			d = _s(j.eco.tempo_atendimento(g2, n2, q)) if g2 else ""
			return "Atende em %s" % (a + (" » " + d if d and d != a else ""))
	a = _s(j.eco.tempo_cobranca(g, n, q))
	d = _s(j.eco.tempo_cobranca(g2, n2, q)) if g2 else ""
	return "Cobra em %s" % (a + (" » " + d if d and d != a else ""))


func atualizar() -> void:
	_relogio = 0.0
	if jogo == null:
		return
	for i in 3:
		var aberta := jogo.bancas[i].aberta
		_abas[i].icon = Atlas.textura("i_" + jogo.dados.bancas[i].produtos[0].id if aberta else "ic_cadeado")
		_abas[i].modulate = Color.WHITE if i == lote else Color(0.72, 0.66, 0.7)
		_modos[i].modulate = Color.WHITE if [1, 10, 0][i] == quantos else Color(0.66, 0.62, 0.72)
	var b := jogo.bancas[lote]
	_lista.visible = b.aberta
	_espaco.visible = not b.aberta
	for m in _modos:
		m.visible = b.aberta
	if not b.aberta:
		var info: Dictionary = jogo.dados.bancas[lote]
		_espaco_titulo.text = info.titulo
		_espaco_texto.text = info.resumo
		var c := jogo.custo_espaco(lote)
		_espaco_botao.text = "Alugar por %s" % c.curto(true)
		_espaco_botao.disabled = not jogo.dinheiro.paga(c)
		return
	for p in Dados.PARTES:
		_cartao(b, p, _cartoes[p])


func _cartao(b: Banca, p: String, c: Cartao) -> void:
	var g := b.grau(p)
	var n := b.nivel(p)
	c.mostra(retrato_de(jogo, lote, p, g))
	var tem := b.contratado(p)
	c.retrato.modulate = Color.WHITE if tem else Color(1, 1, 1, 0.45)
	c.estrelas.visible = tem and not _compacto
	c.barra.get_parent().visible = tem and not _compacto
	c.nivel.visible = tem
	for i in 5:
		(c.estrelas.get_child(i) as TextureRect).texture = _estrela(i < g)
	if not tem:
		var custo := jogo.custo_contratar(lote, p)
		c.ganho.text = CONVITE[p]
		c.pinta("azul", Tema.CREME)
		_preco(c, "Contratar", custo, jogo.dinheiro.paga(custo))
		return
	c.barra.valor = n / 100.0
	c.barra.cor = Color("f7b93a") if n >= 100 else Color("5cb85a")
	c.nivel.text = "grau %d · nv %d" % [g, n] if _compacto else "nv %d" % n
	if n >= Economia.NIVEL_MAXIMO:
		if g >= Economia.GRAU_MAXIMO:
			c.ganho.text = atributo(jogo, lote, p, g, n)
			c.acao.visible = false
			c.preco.text = "Máximo"
			c.preco.add_theme_color_override("font_color", Tema.TINTA_CLARA)
			c.botao.disabled = true
			return
		c.ganho.text = atributo(jogo, lote, p, g, n, g + 1, 0)
		c.pinta("amarelo", Tema.TINTA)
		var custo := jogo.custo_evoluir(lote, p)
		_preco(c, "Evoluir", custo, jogo.dinheiro.paga(custo), Tema.TINTA)
		c.botao.disabled = false  # abre a prévia mesmo sem saldo
		return
	var lote_ := jogo.cotar(lote, p, quantos)
	c.ganho.text = atributo(jogo, lote, p, g, n, g, n + lote_.niveis)
	c.pinta("verde", Tema.CREME)
	_preco(c, "+%d %s" % [lote_.niveis, "nível" if lote_.niveis == 1 else "níveis"], lote_.custo, jogo.dinheiro.paga(lote_.custo))


func _preco(c: Cartao, acao: String, custo: Grana, pode: bool, letra := Tema.CREME) -> void:
	c.acao.visible = true
	c.acao.text = acao
	c.preco.text = "$ " + custo.curto(true)
	c.botao.disabled = not pode
	var cor := letra if pode or c.cor_do_botao == "amarelo" else Tema.TINTA_CLARA
	c.acao.add_theme_color_override("font_color", cor)
	c.preco.add_theme_color_override("font_color", cor)


static var _cheia: AtlasTexture
static var _vazia: AtlasTexture


static func _estrela(cheia: bool) -> AtlasTexture:
	if _cheia == null:
		_cheia = Atlas.textura("ic_estrela")
		_vazia = Atlas.textura("ic_estrela_vazia")
	return _cheia if cheia else _vazia
