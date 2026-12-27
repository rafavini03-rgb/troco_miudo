extends Control
## Junta a simulação, a rua e a interface. As regras ficam em nucleo/.

const SALVAR_A_CADA := 10.0

var jogo := Jogo.new()
var pausado := false
var rua := Rua.new()
var topo := Topo.new()
var painel := Painel.new()
var _janela: Janela
var _festa: Festa
var _xepa := Tema.botao("Começar a xepa!", "vermelho", 58)
var _dica := Tema.destaque("", 21)
var _faixa := Tema.destaque("", 48, Color("ffe07a"))
var _salvar := 0.0
var _t := 0.0
var _vendas := 0
var _saida_em := -10.0


func _ready() -> void:
	theme = Tema.tema()
	set_anchors_preset(PRESET_FULL_RECT)
	Engine.max_fps = 60
	Salvamento.carregar(jogo)
	for n: Control in [rua, topo, painel, _xepa, _dica, _faixa]:
		add_child(n)
	_xepa.icon = Atlas.textura("ic_megafone")
	_xepa.add_theme_font_size_override("font_size", 26)
	_xepa.add_theme_constant_override("icon_max_width", 36)
	_xepa.expand_icon = true
	_xepa.pressed.connect(func() -> void: jogo.comecar_xepa())
	_faixa.modulate.a = 0.0
	_dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	topo.pausa.connect(pausar)
	topo.ajustes.connect(_abrir_ajustes)
	rua.tocou.connect(_tocou)
	rua.selecionou.connect(_selecionou)
	painel.escolheu.connect(func(i: int) -> void:
		Sons.tocar("toque")
		rua.ir_para(i)
		_selecionou(i))
	painel.comprou.connect(func(p: String, q: int) -> void: _resultado(jogo.comprar_nivel(painel.lote, p, q) > 0))
	painel.contratou.connect(func(p: String) -> void: _resultado(jogo.contratar(painel.lote, p)))
	painel.evoluir.connect(func(p: String) -> void:
		var i := painel.lote
		_abrir(Janelas.evoluir(jogo, i, p, func() -> void: _resultado(jogo.evoluir(i, p)))))
	painel.abrir_espaco.connect(_abrir_espaco)
	_ligar()
	resized.connect(_arrumar)
	_arrumar()
	await get_tree().process_frame
	for p in Dados.PARTES:
		_ponto(p, painel.botao_de(p))
	_ponto("rua", rua)
	print("[feira] pronto: dia %d, semana %d, saldo %s" % [jogo.dia, jogo.semana, jogo.dinheiro.texto()])


func _ligar() -> void:
	rua.iniciar(jogo)
	topo.jogo = jogo
	painel.jogo = jogo
	painel.atualizar()
	if not jogo.aberto:
		_mostrar_resumo()


## Topo e painel com altura fixa; a rua fica com o resto. Respeita o recorte da tela.
func _arrumar() -> void:
	var cima := 0.0
	var baixo := 0.0
	if OS.has_feature("mobile"):
		var escala := size.x / float(DisplayServer.window_get_size().x)
		var area := DisplayServer.get_display_safe_area()
		cima = maxf(0.0, area.position.y * escala)
		baixo = maxf(0.0, (DisplayServer.window_get_size().y - area.end.y) * escala)
	var larg := minf(size.x, 480.0)
	var x := (size.x - larg) * 0.5
	topo.position = Vector2(x, cima)
	topo.size = Vector2(larg, 0)
	painel.compacto(size.y - cima - baixo < 720.0)
	var alt := painel.get_combined_minimum_size().y
	painel.size = Vector2(larg, alt)
	painel.position = Vector2(x, size.y - alt - baixo)
	var t := cima + topo.get_combined_minimum_size().y
	rua.position = Vector2(0, t)
	rua.size = Vector2(size.x, painel.position.y - t)
	_xepa.size = Vector2(250, 58)
	_dica.size = Vector2(size.x - 24, 50)
	_faixa.size = Vector2(size.x, 60)
	_faixa.position = Vector2(0, t + 40)
	_faixa.pivot_offset = _faixa.size * 0.5
	rua.ir_para(rua.selecionado)


func _process(delta: float) -> void:
	_t += delta
	var para := pausado or _festa != null or (_janela != null and jogo.aberto)
	rua.parado = para
	if not para:
		# Uma travada do aparelho não vira um salto no relógio.
		jogo.avancar(minf(delta, 0.1))
	_ler_eventos()
	_salvar += delta
	if _salvar >= SALVAR_A_CADA:
		salvar()
	var antes := _xepa.visible
	_xepa.visible = jogo.pode_xepa() and _janela == null
	if _xepa.visible:
		_xepa.pivot_offset = _xepa.size * 0.5
		_xepa.scale = Vector2.ONE * (1.0 + 0.05 * sin(_t * 9.0))
		_xepa.position = Vector2((size.x - _xepa.size.x) * 0.5, rua.position.y + 10)
		if not antes:
			_ponto("xepa", _xepa)
	_atualizar_dica()


## Registra onde um botão está, em pixels reais, para o teste no aparelho.
func _ponto(nome: String, c: Control) -> void:
	var p := c.get_global_rect().get_center() * (DisplayServer.window_get_size().x / size.x)
	print("[feira] ponto %s %d %d" % [nome, p.x, p.y])


func _ler_eventos() -> void:
	var lista := jogo.eventos
	if lista.is_empty():
		return
	jogo.eventos = []
	for e in lista:
		rua.evento(e)
		match e.tipo:
			"nivel":
				Sons.tocar("compra")
			"contratou":
				Sons.tocar("contrata")
			"abriu":
				Sons.tocar("abre")
				_selecionou(e.banca)
				_anunciar("Banca nova!")
			"evoluiu":
				_festa = Festa.new(jogo, e.banca, e.parte, e.grau)
				add_child(_festa)
				_festa.acabou.connect(func() -> void: _festa = null)
			"xepa":
				Sons.tocar("xepa")
				_anunciar("Olha a xepa!")
			"em_dia":
				Sons.tocar("toque", 0.5)
			"pagou":
				_vendas += 1
				if _vendas <= 3:
					print("[feira] venda %d de %s, saldo %s" % [_vendas, e.valor.texto(), jogo.dinheiro.texto()])
			"fechou":
				Sons.tocar("recorde" if jogo.resumo.get("novo_recorde", false) else "fecha")
				salvar()
				_mostrar_resumo()
				print("[feira] fechou %s: %s" % [jogo.info_dia().nome, jogo.resumo.faturamento])
			"amanheceu":
				salvar()
				if jogo.dia == 5:
					_anunciar("Dia de feira!")
				elif jogo.dia == 6:
					_anunciar("Feira de domingo!")
				else:
					_anunciar(jogo.info_dia().nome)
		if e.tipo in ["nivel", "contratou", "abriu", "evoluiu", "xepa"]:
			painel.atualizar()
			salvar()
			print("[feira] %s %s, saldo %s" % [e.tipo, e.get("parte", ""), jogo.dinheiro.texto()])


func _anunciar(t: String) -> void:
	_faixa.text = t
	_faixa.scale = Vector2(0.4, 0.4)
	_faixa.modulate.a = 1.0
	var w := create_tween()
	w.tween_property(_faixa, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(1.1)
	w.tween_property(_faixa, "modulate:a", 0.0, 0.3)


func _tocou(i: int) -> void:
	if jogo.bancas[i].aberta:
		jogo.tocar(i)
	else:
		_abrir_espaco()


func _selecionou(i: int) -> void:
	painel.lote = i
	painel.atualizar()


func _resultado(bem: bool) -> void:
	if not bem:
		Sons.tocar("nega")


func _atualizar_dica() -> void:
	var t := ""
	var y := rua.position.y + rua.size.y - 34.0
	var b := jogo.bancas[0]
	if jogo.semana == 1 and jogo.dia == 0 and _janela == null and not pausado:
		if jogo.total_ganho.zero():
			match jogo.pendente(b) if jogo.tarefa.is_empty() else "":
				"separar":
					t = "Toque na banca para separar o pedido"
				"cobrar":
					t = "Toque de novo para cobrar"
				"repor":
					t = "Toque para repor a mercadoria" if not b.fila.is_empty() else ""
		elif b.nivel("banca") == 0:
			t = "Faça sua primeira melhoria aqui embaixo"
		elif b.nivel("banca") < 3 and jogo.pendente(b) == "repor":
			t = "Toque também para repor a mercadoria"
	_dica.visible = t != ""
	_dica.text = t
	_dica.position = Vector2(12, y + sin(_t * 5.0) * 3.0)
	var alvo := painel.botao_de("banca")
	var chama := t.begins_with("Faça") and jogo.dinheiro.paga(Grana.de_int(1))
	alvo.modulate = Color.WHITE.lerp(Color(1.35, 1.35, 1.1), 0.5 + 0.5 * sin(_t * 7.0)) if chama else Color.WHITE


# ----------------------------------------------------------------- janelas

func _abrir(w: Janela) -> void:
	if _janela:
		_janela.queue_free()
	_janela = w
	add_child(w)
	w.fechou.connect(func() -> void:
		if _janela == w:
			_janela = null)


func _abrir_espaco() -> void:
	var i := painel.lote
	if not jogo.bancas[i].aberta:
		Sons.tocar("toque")
		_abrir(Janelas.espaco(jogo, i, func() -> void: _resultado(jogo.abrir_banca(i))))


func _abrir_ajustes() -> void:
	Sons.tocar("toque")
	if not jogo.aberto:
		return
	_abrir(Janelas.ajustes(ProjectSettings.get_setting("application/config/version"), func() -> void:
		_abrir(Janelas.confirmar_recomeco(recomecar))))


func recomecar() -> void:
	Salvamento.apagar()
	jogo = Jogo.new()
	_ligar()
	rua.ir_para(0)
	_selecionou(0)
	salvar()


func pausar() -> void:
	if pausado or not jogo.aberto or _festa:
		return
	pausado = true
	topo.pausado(true)
	salvar()
	_abrir(Janelas.pausa(func() -> void:
		pausado = false
		topo.pausado(false)))


func _mostrar_resumo() -> void:
	var w := Janelas.resumo(jogo, func() -> void: jogo.proximo_dia())
	_abrir(w)
	for i in 4:
		await get_tree().process_frame
	if is_instance_valid(w):
		_ponto("continuar", w.corpo.get_child(-1))


func salvar() -> void:
	_salvar = 0.0
	if not Salvamento.gravar(jogo):
		push_warning("Não consegui salvar")


func _notification(o_que: int) -> void:
	match o_que:
		NOTIFICATION_APPLICATION_PAUSED:
			if is_node_ready():
				salvar()
				Sons.pausar(true)
				if _janela == null:
					pausar()
		NOTIFICATION_APPLICATION_RESUMED:
			if is_node_ready():
				Sons.pausar(false)
		NOTIFICATION_WM_CLOSE_REQUEST:
			salvar()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_voltar()


## Botão voltar do Android: fecha a janela, senão pausa; duas vezes seguidas sai.
func _voltar() -> void:
	if _t - _saida_em < 2.0:
		salvar()
		get_tree().quit()
		return
	_saida_em = _t
	if _janela and not pausado:
		_janela.voltar()
	elif not pausado:
		pausar()
