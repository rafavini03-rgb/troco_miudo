extends SceneTree
## Joga sozinho e mostra em que semana cada meta é alcançada. Para calibrar os preços:
##   godot --headless -s ferramentas/ritmo.gd -- [toques por segundo] [semanas]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var ritmo := float(args[0]) if args.size() > 0 else 1.0
	var semanas := int(args[1]) if args.size() > 1 else 12
	var j := Jogo.new(null, 7)
	var toque := 0.0
	var ativo := 0
	var t := 0.0
	while j.semana <= semanas:
		if not j.aberto:
			var r := j.resumo
			if j.dia in [0, 6] or j.semana == 1:
				var g := []
				for b in j.bancas:
					if b.aberta:
						g.append(Dados.PARTES.map(func(p: String) -> String: return "%d.%d" % [b.grau(p), b.nivel(p)] if b.contratado(p) else "-"))
				print("sem %d %s: %s, %d/%d, sat %d%% saldo %s %s" % [j.semana, j.info_dia().nome, Grana.de_texto(r.faturamento).curto(), r.atendidos, r.clientes, r.satisfacao, j.dinheiro.curto(), g])
			j.proximo_dia()
		j.avancar(0.1)
		t += 0.1
		if j.pode_xepa():
			j.comecar_xepa()
		toque += ritmo * 0.1
		if toque >= 1.0:
			toque -= 1.0
			for k in j.bancas.size():
				ativo = (ativo + 1) % j.bancas.size()
				if j.bancas[ativo].aberta and j.pendente(j.bancas[ativo]) != "":
					j.tocar(ativo)
					break
		for e in j.eventos:
			if e.tipo in ["abriu", "contratou", "evoluiu"]:
				print("  [%d min, sem %d %s] %s %s" % [t / 60, j.semana, j.info_dia().curto if j.info_dia().has("curto") else j.info_dia().nome, e.tipo, [j.dados.bancas[e.banca].id, e.get("parte", ""), e.get("grau", "")]])
		j.eventos.clear()
		if int(t * 10) % 10 == 0:
			_comprar(j)
	quit()


## Compra sempre o mais barato. Guarda dinheiro quando um espaço está perto.
func _comprar(j: Jogo) -> void:
	for i in j.bancas.size():
		if not j.bancas[i].aberta:
			if j.abrir_banca(i):
				return
			if j.dinheiro.aproximado() > j.custo_espaco(i).aproximado() * 0.4:
				return
			break
	for vez in 30:
		var melhor := []
		var menor := INF
		for b in j.bancas:
			if not b.aberta:
				continue
			for p in Dados.PARTES:
				var c := INF
				var acao := ""
				if not b.contratado(p):
					c = j.custo_contratar(b.indice, p).aproximado() * 0.5
					acao = "contratar"
				elif j.pode_evoluir(b.indice, p):
					c = j.custo_evoluir(b.indice, p).aproximado() * 0.5
					acao = "evoluir"
				elif b.nivel(p) < 100:
					c = j.cotar(b.indice, p, 1).custo.aproximado() / float(j.dados.bancas[b.indice].custo) * (1.0 if b.indice == 0 else 6.0)
					acao = "nivel"
				if c < menor:
					menor = c
					melhor = [acao, b.indice, p]
		if melhor.is_empty():
			return
		var ok := false
		match melhor[0]:
			"contratar": ok = j.contratar(melhor[1], melhor[2])
			"evoluir": ok = j.evoluir(melhor[1], melhor[2])
			"nivel": ok = j.comprar_nivel(melhor[1], melhor[2], 1) > 0
		if not ok:
			return
