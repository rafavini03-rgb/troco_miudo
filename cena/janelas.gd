class_name Janelas
extends RefCounted
## Monta o conteúdo de cada janela.


static func espaco(j: Jogo, i: int, confirmar: Callable) -> Janela:
	var info: Dictionary = j.dados.bancas[i]
	var custo := j.custo_espaco(i)
	var w := Janela.new(info.titulo)
	var p := Retrato.new(["b_%s_1_fundo" % info.id, "b_%s_1_frente" % info.id], Vector2(30, 46), Vector2(118, 92))
	w.corpo.add_child(p)
	w.texto(info.resumo)
	w.texto("Vem com exposição, fila e caixa próprios.", 17)
	w.linha("Custo total", custo.curto(true), 24)
	w.linha("Você tem", j.dinheiro.curto(), 19, Tema.VERDE if j.dinheiro.paga(custo) else Tema.VERMELHO)
	var b := w.botao("Alugar e abrir a banca", "verde", func() -> void:
		w.fechar()
		confirmar.call())
	b.disabled = not j.dinheiro.paga(custo)
	w.botao("Agora não", "azul", w.fechar, 46)
	return w


static func evoluir(j: Jogo, i: int, parte: String, confirmar: Callable) -> Janela:
	var g := j.bancas[i].grau(parte)
	var w := Janela.new("%s: grau %d" % [Painel.NOMES[parte], g + 1])
	var l := HBoxContainer.new()
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	l.add_child(retrato(j, i, parte, g, 0.55))
	l.add_child(Tema.rotulo("»", 34))
	l.add_child(retrato(j, i, parte, g + 1, 1.0))
	w.corpo.add_child(l)
	w.texto(Painel.atributo(j, i, parte, g, 100, g + 1, 0), 21, Tema.TINTA)
	w.texto("O nível volta para 0 e o grau novo já começa melhor que o antigo no 100.", 17)
	var custo := j.custo_evoluir(i, parte)
	w.linha("Custo", custo.curto(true), 24)
	w.linha("Você tem", j.dinheiro.curto(), 19, Tema.VERDE if j.dinheiro.paga(custo) else Tema.VERMELHO)
	var b := w.botao("Evoluir!", "amarelo", func() -> void:
		w.fechar()
		confirmar.call())
	b.disabled = not j.dinheiro.paga(custo)
	w.botao("Agora não", "azul", w.fechar, 46)
	return w


static func retrato(j: Jogo, i: int, parte: String, g: int, escala: float) -> Retrato:
	var id: String = j.dados.bancas[i].id
	match parte:
		"banca":
			return Retrato.new(["b_%s_%d_fundo" % [id, g], "b_%s_%d_frente" % [id, g]], Vector2(14, 0), Vector2(150, 138), 0.84 if escala < 1.0 else 0.92)
		"repositor":
			return Retrato.new(["rep_%d_%s" % [g, id]], Vector2(-2, -2), Vector2(58, 44), 2.0, "repositor", Vector2(15, 28) if g == 5 else Vector2(14, 36), 9)
		"atendente":
			return Retrato.new(["ate_%d_0" % g], Vector2(-18, -4), Vector2(50, 36), 2.0, "atendente", Vector2(-6, 30), 0)
	return Retrato.new(["cai_%d_0" % g], Vector2(-2, -10), Vector2(42, 54), 2.0, "caixa", Vector2(17, 20), 0)


static func ajustes(versao: String, recomecar: Callable) -> Janela:
	var w := Janela.new("Ajustes")
	for x: Array in [["Musica", "Música"], ["Efeitos", "Efeitos"]]:
		w.texto(x[1], 20, Tema.TINTA, HORIZONTAL_ALIGNMENT_LEFT)
		var s := HSlider.new()
		s.min_value = 0
		s.max_value = 1
		s.step = 0.05
		s.value = Sons.volumes[x[0]]
		s.custom_minimum_size.y = 40
		s.focus_mode = Control.FOCUS_NONE
		s.value_changed.connect(func(v: float) -> void:
			Sons.volume(x[0], v)
			if x[0] == "Efeitos":
				Sons.tocar("toque"))
		w.corpo.add_child(s)
	w.fechou.connect(Sons.guardar)
	w.botao("Pronto", "verde", w.fechar)
	w.botao("Recomeçar do zero", "vermelho", recomecar, 42)
	w.texto("Troco Miúdo %s · salva sozinho" % versao, 15)
	return w


static func confirmar_recomeco(sim: Callable) -> Janela:
	var w := Janela.new("Recomeçar?")
	w.texto("Você perde dinheiro, bancas, equipe e recordes. Não dá para desfazer.", 19)
	w.botao("Apagar tudo", "vermelho", func() -> void:
		w.fechar()
		sim.call())
	w.botao("Voltar", "verde", w.fechar)
	return w


static func pausa(continuar: Callable) -> Janela:
	var w := Janela.new("Pausado", 260)
	w.fecha_fora = false
	var seguir := func() -> void:
		w.fechar()
		continuar.call()
	w.ao_voltar = seguir
	w.botao("Continuar", "verde", seguir, 60)
	return w


static func resumo(j: Jogo, continuar: Callable) -> Janela:
	var r := j.resumo
	var domingo := int(r.dia) == 6
	var w := Janela.new("Fim da feira de domingo" if domingo else "%s: fechamos!" % j.dados.dias[int(r.dia)].nome, 336)
	w.fecha_fora = false
	if domingo:
		var faixa := PanelContainer.new()
		faixa.add_theme_stylebox_override("panel", Tema.caixa("amarelo" if r.get("novo_recorde", false) else "cartao", 10))
		var f := VBoxContainer.new()
		f.add_theme_constant_override("separation", 0)
		faixa.add_child(f)
		w.corpo.add_child(faixa)
		f.add_child(Tema.rotulo("Novo recorde de domingo!" if r.get("novo_recorde", false) else "Recorde de domingo", 20, Tema.TINTA, HORIZONTAL_ALIGNMENT_CENTER))
		f.add_child(Tema.rotulo("$ " + j.recorde.curto(), 34, Tema.TINTA, HORIZONTAL_ALIGNMENT_CENTER))
		if r.get("novo_recorde", false) and str(r.get("recorde_anterior", "0")) != "0":
			f.add_child(Tema.rotulo("Antes: $ " + Grana.de_texto(r.recorde_anterior).curto(), 17, Tema.TINTA_CLARA, HORIZONTAL_ALIGNMENT_CENTER))
	w.linha("Faturamento", "$ " + Grana.de_texto(r.faturamento).curto(), 26)
	w.linha("Pedidos atendidos", str(int(r.atendidos)))
	w.linha("Vendas perdidas", str(int(r.perdidos)), 19, Tema.VERMELHO if r.perdidos > 0 else Tema.TINTA)
	var cartao := PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", Tema.caixa("cartao", 10))
	w.corpo.add_child(cartao)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	cartao.add_child(v)
	var l := HBoxContainer.new()
	v.add_child(l)
	var s := int(r.satisfacao)
	l.add_child(Tema.icone("ic_feliz" if s >= 75 else "ic_neutro" if s >= 45 else "ic_triste", 2.4))
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", -2)
	l.add_child(t)
	t.add_child(Tema.rotulo("Satisfação: %d%%" % s, 23))
	t.add_child(Tema.rotulo("Pesquisa com %d %s" % [int(r.clientes), "freguês" if int(r.clientes) == 1 else "fregueses"], 16, Tema.TINTA_CLARA))
	for b: Dictionary in r.bancas:
		if b.motivos.is_empty():
			v.add_child(_frase("%s: ninguém foi embora de mãos vazias" % b.nome if b.clientes > 0 else "%s: nenhum freguês ainda" % b.nome, Tema.VERDE))
		for k in b.motivos.size():
			v.add_child(_frase("%s: %s" % [b.nome, b.motivos[k].texto], Tema.TINTA if k == 0 else Tema.TINTA_CLARA))
	var amanha: Dictionary = j.dados.dias[(int(r.dia) + 1) % 7]
	var seguir := func() -> void:
		w.fechar()
		continuar.call()
	w.ao_voltar = seguir
	var chamada: String = {4: "Ir para a feira de sábado", 5: "Ir para a feira de domingo"}.get(int(r.dia), "Abrir na %s" % amanha.nome.to_lower())
	w.botao(chamada, "verde", seguir, 58)
	return w


static func _frase(t: String, cor: Color) -> Label:
	var l := Tema.rotulo(t, 18, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 270
	return l
