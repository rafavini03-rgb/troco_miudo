extends SceneTree
## Testes das regras: godot --headless -s testes/rodar.gd

var falhas := 0
var certos := 0


func confere(v: bool, nome: String) -> void:
	if v:
		certos += 1
	else:
		falhas += 1
		printerr("FALHOU: ", nome)


func igual(a: Variant, b: Variant, nome: String) -> void:
	confere(a == b, "%s: veio %s, esperava %s" % [nome, a, b])


func _init() -> void:
	for m in get_method_list():
		if m.name.begins_with("teste_"):
			var antes := certos + falhas
			call(m.name)
			print("%s: %d conferências" % [m.name.trim_prefix("teste_").replace("_", " "), certos + falhas - antes])
	print("\n%d certos, %d falhas" % [certos, falhas])
	quit(1 if falhas else 0)


func n(t: String) -> Grana:
	return Grana.de_texto(t)


## Toca sempre que há trabalho e avança até a condição valer.
func jogar(j: Jogo, ate: Callable, limite := 70.0, tocar := true) -> bool:
	var t := 0.0
	while t < limite:
		if ate.call():
			return true
		if tocar and j.tarefa.is_empty() and j.toques.is_empty():
			for b in j.bancas:
				if b.aberta and j.pendente(b) != "":
					j.tocar(b.indice)
					break
		j.avancar(0.05)
		t += 0.05
	return ate.call()


func teste_numeros() -> void:
	for x: Array in [["0", "0"], ["999", "999"], ["1000", "1K"], ["1234", "1,23K"], ["12345", "12,3K"], ["999999", "999K"], ["1000000", "1M"], ["2500000000", "2,5B"],
			["1000000000000", "1T"], ["1000000000000000", "1aa"], ["1500000000000000000", "1,5ab"], ["1" + "0".repeat(21), "1ac"], ["1" + "0".repeat(15 + 26 * 3), "1ba"]]:
		igual(n(x[0]).curto(), x[1], "curto " + x[0])
	igual(n("1234").curto(true), "1,24K", "preço arredonda para cima")
	igual(n("999999").curto(true), "1M", "preço vira de sufixo")
	var grande := n("123456789012345678901234567890")
	igual(grande.mais(n("1")).texto(), "123456789012345678901234567891", "soma exata")
	igual(grande.mais(n("1")).menos(grande).texto(), "1", "subtração exata")
	igual(n("1000000000000000000").menos(n("1")).texto(), "999999999999999999", "empresta entre blocos")
	igual(n("000123").texto(), "123", "zeros à esquerda")
	igual(n("12x"), null, "texto inválido")
	igual(Grana.de_float(1e6).texto(), "1000000", "de decimal")
	confere(absf(Grana.de_float(3.7e40).aproximado() / 3.7e40 - 1.0) < 1e-12, "decimal enorme")


func teste_economia() -> void:
	var e := Economia.new(Dados.new())
	igual(e.custo_nivel(0, "banca", 1, 0).texto(), "1", "primeiro nível custa 1")
	igual(e.custo_nivel(0, "banca", 1, 99).texto(), "1000000", "nível 99 para 100 custa 1 milhão")
	for parte in Dados.PARTES:
		for g in range(1, 6):
			var sobe := true
			for k in 100:
				sobe = sobe and e.forca(g, k + 1) > e.forca(g, k) and e.exposicao(g, k + 1) > e.exposicao(g, k) and e.carga(g, k + 1) > e.carga(g, k)
				sobe = sobe and e.custo_nivel(0, parte, g, k + 1).comparar(e.custo_nivel(0, parte, g, k)) >= 0
			confere(sobe, "%s grau %d: todo nível melhora" % [parte, g])
			if g < 5:
				confere(e.forca(g + 1, 0) > e.forca(g, 100) and e.exposicao(g + 1, 0) > e.exposicao(g, 100) and e.carga(g + 1, 0) > e.carga(g, 100), "grau %d nível 0 vence o anterior" % (g + 1))
				confere(e.custo_evoluir(0, parte, g).comparar(e.custo_nivel(0, parte, g, 99)) > 0, "evoluir custa mais que o último nível")


func teste_compra_em_lote() -> void:
	for caso: Array in [[1, 0, 10], [1, 93, 10], [3, 40, 10], [5, 95, 10], [2, 0, 0], [4, 60, 0]]:
		var a := Jogo.new(null, 1)
		var b := Jogo.new(null, 1)
		for j: Jogo in [a, b]:
			j.dinheiro = Grana.de_float(7.77e34)
			j.bancas[0].partes.banca = {"contratado": true, "grau": caso[0], "nivel": caso[1]}
		var cotado: Dictionary = a.cotar(0, "banca", caso[2])
		var antes := a.dinheiro
		var levou := a.comprar_nivel(0, "banca", caso[2])
		for i in levou:
			b.comprar_nivel(0, "banca", 1)
		igual(a.dinheiro.texto(), b.dinheiro.texto(), "lote %s cobra igual às individuais" % [caso])
		igual(antes.menos(a.dinheiro).texto(), cotado.custo.texto(), "cobra o que mostrou")
		confere(a.bancas[0].nivel("banca") <= 100 and a.bancas[0].grau("banca") == caso[0], "para no 100 sem evoluir")
	var j := Jogo.new(null, 1)
	j.dinheiro = n("50")
	var c := j.cotar(0, "banca", 0)
	confere(j.dinheiro.paga(c.custo), "Máx. cabe no saldo")
	confere(not j.dinheiro.paga(j.cotar(0, "banca", c.niveis + 1).custo), "Máx. é mesmo o máximo")
	j.dinheiro = Grana.new()
	igual(j.comprar_nivel(0, "banca", 1), 0, "sem dinheiro não compra")


func teste_comeco_com_uma_moeda() -> void:
	var j := Jogo.new(null, 3)
	igual(j.dinheiro.texto(), "1", "começa com 1 moeda")
	confere(j.comprar_nivel(0, "banca", 1) == 1 and j.dinheiro.zero(), "gasta a última moeda")
	confere(jogar(j, func() -> bool: return not j.dinheiro.zero(), 15.0), "ainda assim vende em até 15 segundos")
	confere(j.eventos.any(func(e: Dictionary) -> bool: return e.tipo == "entregou"), "entregou antes de receber")
	confere(jogar(j, func() -> bool: return j.dinheiro.paga(n("25")), 60.0), "junta para o repositor no primeiro dia")
	confere(j.contratar(0, "repositor"), "contrata")
	# Sem estoque e sem dinheiro, os toques repõem de graça.
	var k := Jogo.new(null, 3)
	k.dinheiro = Grana.new()
	k.bancas[0].estoque.fill(0.0)
	confere(jogar(k, func() -> bool: return not k.dinheiro.zero(), 20.0), "recupera do zero absoluto")


func teste_receita_so_no_pagamento() -> void:
	var j := Jogo.new(null, 5)
	var entregou := false
	while j.eventos.all(func(e: Dictionary) -> bool: return e.tipo != "pagou"):
		if j.eventos.any(func(e: Dictionary) -> bool: return e.tipo == "entregou"):
			entregou = true
			confere(j.dinheiro.texto() == "1", "com a sacola na mão ainda não pagou")
		if j.pendente(j.bancas[0]) != "" and j.toques.is_empty() and j.tarefa.is_empty():
			j.tocar(0)
		j.avancar(0.05)
	confere(entregou, "passou pela entrega")
	var soma := n("1")
	for e in j.eventos:
		if e.tipo == "pagou":
			soma = soma.mais(e.valor)
	igual(j.dinheiro.texto(), soma.texto(), "saldo é a soma dos pagamentos")


func equipar(j: Jogo, i: int, grau := 1, nivel := 0) -> void:
	for p in Dados.PARTES:
		j.bancas[i].partes[p] = {"contratado": true, "grau": grau, "nivel": nivel}


func teste_funcoes_separadas() -> void:
	for f in Jogo.FUNCOES:
		var j := Jogo.new(null, 9)
		j.bancas[0].partes[f].contratado = true
		j.bancas[0].estoque.fill(2.0)
		for k in 200:
			j.avancar(0.05)
		var tipos := j.eventos.map(func(e: Dictionary) -> String: return e.tipo)
		igual("repos" in tipos, f == "repositor", f + " repõe?")
		igual("entregou" in tipos, f == "atendente", f + " entrega?")
		igual("pagou" in tipos, false, f + " sozinho não fecha venda")


func teste_semana_automatica_e_xepa() -> void:
	var j := Jogo.new(null, 11)
	j.dinheiro = Grana.de_float(1e9)
	for i in [1, 2]:
		confere(j.abrir_banca(i), "abre a banca %d" % i)
	for i in 3:
		for f in Jogo.FUNCOES:
			confere(j.contratar(i, f), "contrata %s na %d" % [f, i])
	var por_dia := []
	var receitas := []
	for d in 7:
		igual(j.dia, d, "dia %d" % d)
		confere(not j.comecar_xepa(), "xepa só no fim de domingo")
		var pedidos := []
		while j.aberto:
			j.avancar(0.05)
			if j.pode_xepa():
				confere(j.dia == 6 and j.falta_para_fechar() <= 15.0, "botão da xepa nos últimos 15 s de domingo")
				j.eventos.clear()
				confere(j.comecar_xepa(), "começa a xepa")
			if j.xepa:
				for e in j.eventos:
					if e.tipo == "chegou":
						pedidos.append(e.fregues)
				j.eventos.clear()
		if d == 6:
			confere(pedidos.size() > 5, "chegou gente na xepa")
			for f: Fregues in pedidos:
				igual(f.quantidade, 1.0 if f.banca == 2 else 2.0, "xepa dobra só alimentos")
		por_dia.append(j.resumo.clientes)
		receitas.append(j.faturamento_do_dia().aproximado())
		for r: Dictionary in j.resumo.bancas:
			confere(r.atendidos > 0, "%s vendeu sozinha no dia %d" % [r.nome, d])
		igual(j.resumo.perdidos, j.resumo.clientes - j.resumo.atendidos, "conta fecha")
		if d == 6:
			confere(j.resumo.novo_recorde and j.recorde.comparar(j.faturamento_do_dia()) == 0, "recorde de domingo")
		j.eventos.clear()
		var saldo := j.dinheiro.texto()
		j.proximo_dia()
		igual(j.dinheiro.texto(), saldo, "dinheiro continua no dia seguinte")
	confere(por_dia[5] > por_dia[0] * 1.6 and por_dia[6] > por_dia[0] * 2.3, "sábado e domingo têm mais fregueses: %s" % [por_dia])
	confere(receitas[5] > receitas[0] * 1.8 and receitas[6] > receitas[5], "fim de semana fatura mais")
	igual([j.dia, j.semana, j.xepa], [0, 2, false], "volta para segunda da semana 2")
	confere(j.bancas.all(func(b: Banca) -> bool: return b.aberta and b.automatica()), "bancas e equipe continuam")


func teste_valor_da_venda() -> void:
	for x: Array in [[0, 4], [5, 6], [6, 8]]:
		var j := Jogo.new(null, 2)
		j.dia = x[0]
		var f := Fregues.new()
		f.produto = 1
		f.quantidade = 1
		j._cobrar(f, j.bancas[0])
		igual(j.dinheiro.texto(), str(1 + x[1]), "laranja no dia %d" % x[0])


func teste_falta_de_um_produto() -> void:
	var j := Jogo.new(null, 21)
	j.bancas[0].partes.atendente = {"contratado": true, "grau": 1, "nivel": 40}
	j.bancas[0].partes.caixa = {"contratado": true, "grau": 1, "nivel": 40}
	while j.aberto:
		j.bancas[0].estoque[0] = 6.0
		j.bancas[0].estoque[1] = 0.0
		j.avancar(0.05)
	var r: Dictionary = j.resumo.bancas[0]
	igual(r.motivos[0].tipo, "produto", "motivo principal é a falta")
	igual(r.motivos[0].produto, 1, "e o produto é a laranja")
	confere("sem laranja" in r.motivos[0].texto, r.motivos[0].texto)
	confere(not r.motivos.any(func(m: Dictionary) -> bool: return m.produto == 0), "banana não leva a culpa")
	print("   Frutas: ", r.motivos[0].texto)


func teste_caixa_lento_na_pesquisa() -> void:
	var j := Jogo.new(null, 22)
	j.bancas[0].partes.atendente = {"contratado": true, "grau": 1, "nivel": 60}
	j.bancas[0].partes.repositor = {"contratado": true, "grau": 1, "nivel": 60}
	while j.aberto:
		j.avancar(0.05)
	igual(j.resumo.bancas[0].motivos[0].tipo, "caixa", "sem caixa, a culpa é do caixa")
	igual(j.resumo.atendidos, 0, "ninguém pagou")
	igual(j.resumo.faturamento, "0", "nem faturou")


func teste_terrenos() -> void:
	var j := Jogo.new(null, 4)
	confere(not j.abrir_banca(1), "sem dinheiro não abre")
	j.dinheiro = j.custo_espaco(1)
	confere(j.abrir_banca(1) and j.dinheiro.zero(), "cobra o preço anunciado")
	confere(not j.abrir_banca(1), "não compra duas vezes")
	confere(jogar(j, func() -> bool: return not j.bancas[1].faturamento.zero(), 40.0), "vende pastel à mão")


func teste_graus_ate_o_fim() -> void:
	var j := Jogo.new(null, 6)
	j.dinheiro = Grana.de_float(1e60)
	for i in 3:
		j.abrir_banca(i)
		for f in Jogo.FUNCOES:
			j.contratar(i, f)
		for p in Dados.PARTES:
			for g in range(1, 6):
				confere(not j.evoluir(i, p), "não evolui antes do 100")
				j.comprar_nivel(i, p, 0)
				igual([j.bancas[i].grau(p), j.bancas[i].nivel(p)], [g, 100], "chega ao 100")
				igual(j.evoluir(i, p), g < 5, "evolui até o grau 5")
			igual([j.bancas[i].grau(p), j.bancas[i].nivel(p)], [5, 100], "termina no máximo")
			igual(j.comprar_nivel(i, p, 1), 0, "nada além do máximo")
	while j.aberto:
		j.avancar(0.05)
	confere(j.faturamento_do_dia().texto().length() > 30, "fatura números absurdos: " + j.faturamento_do_dia().curto())


func teste_sprites_de_todos_os_graus() -> void:
	var d := Dados.new()
	var mapa := Atlas.mapa()
	for b: Dictionary in d.bancas:
		var vistos := {}
		for g in range(1, 6):
			for s: String in ["b_%s_%d_fundo" % [b.id, g], "b_%s_%d_frente" % [b.id, g], "rep_%d_%s" % [g, b.id], "ate_%d_1" % g, "cai_%d_1" % g]:
				confere(mapa.has(s), s)
			vistos[str(mapa["b_%s_%d_frente" % [b.id, g]])] = true
		igual(vistos.size(), 5, "cinco formas de " + b.id)
		for p: Dictionary in b.produtos:
			confere(mapa.has("i_" + p.id), p.id)


func teste_salvamento() -> void:
	var c := "user://teste.json"
	Salvamento.apagar(c)
	var j := Jogo.new(null, 8)
	j.dinheiro = n("987654321098765432109876543210")
	j.abrir_banca(2)
	equipar(j, 2, 4, 37)
	j.dia = 6
	j.semana = 9
	j.recorde = n("5" + "0".repeat(40))
	for k in 500:
		j.avancar(0.05)
	confere(Salvamento.gravar(j, c), "grava")
	var k := Jogo.new(null, 1)
	confere(Salvamento.carregar(k, c), "carrega")
	igual(JSON.stringify(k.para_dicionario()), JSON.stringify(j.para_dicionario()), "volta idêntico, com valores acima de T")
	igual(k.dinheiro.texto(), j.dinheiro.texto(), "dinheiro exato")
	# Fechado: o resumo também volta.
	while j.aberto:
		j.avancar(0.05)
	Salvamento.gravar(j, c)
	k = Jogo.new(null, 1)
	Salvamento.carregar(k, c)
	confere(not k.aberto and int(k.resumo.clientes) == j.resumo.clientes, "volta no resumo do dia")
	k.proximo_dia()
	igual([k.dia, k.semana], [0, 10], "e segue para segunda")
	# Arquivo estragado: usa a cópia anterior.
	var f := FileAccess.open(c, FileAccess.WRITE)
	f.store_string("{\"versao\":1,\"dinhe")
	f.close()
	k = Jogo.new(null, 1)
	confere(Salvamento.carregar(k, c), "recupera da cópia")
	igual(k.semana, 9, "com o progresso")
	Salvamento.apagar(c)
	confere(not Salvamento.carregar(Jogo.new(), c), "sem arquivo, começa do zero")
