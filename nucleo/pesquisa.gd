class_name Pesquisa
extends RefCounted
## Transforma o que os fregueses viveram no dia em satisfação e motivos.


## Quem levou vale de 60 a 100, conforme a espera. Quem desistiu vale pouco.
static func nota(registro: Array, regras: Dictionary) -> float:
	match registro[3]:
		"pagou":
			var folga := 4.0
			var limite: float = regras.paciencia_sacola + regras.paciencia_caixa
			return 100.0 - 40.0 * clampf((registro[2] - folga) / (limite - folga), 0.0, 1.0)
		"produto":
			return 0.0
		"fechou":
			return 30.0
	return 10.0


static func _gente(n: int, um: String, varios: String) -> String:
	return "%d %s" % [n, um if n == 1 else varios]


static func resumir(jogo: Jogo) -> Dictionary:
	var geral := {"clientes": 0, "atendidos": 0, "perdidos": 0, "satisfacao": 0, "bancas": [],
		"faturamento": jogo.faturamento_do_dia().texto(), "dia": jogo.dia, "semana": jogo.semana}
	var soma := 0.0
	for b in jogo.bancas:
		if not b.aberta:
			continue
		var r := da_banca(jogo.dados, b)
		geral.bancas.append(r)
		geral.clientes += r.clientes
		geral.atendidos += r.atendidos
		soma += r.soma
	geral.perdidos = geral.clientes - geral.atendidos
	if geral.clientes > 0:
		geral.satisfacao = roundi(soma / geral.clientes)
	return geral


static func da_banca(dados: Dados, b: Banca) -> Dictionary:
	var info: Dictionary = dados.bancas[b.indice]
	var total := b.registros.size()
	var r := {"banca": b.indice, "nome": info.nome, "clientes": total, "atendidos": 0, "soma": 0.0,
		"satisfacao": 0, "faturamento": b.faturamento.texto(), "motivos": []}
	var faltou := []
	for p in info.produtos.size():
		faltou.append(0)
	var contagem := {"sacola": 0, "caixa": 0, "fila": 0, "fechou": 0}
	for x: Array in b.registros:
		r.soma += nota(x, dados.fregueses)
		if x[3] == "pagou":
			r.atendidos += 1
		elif x[3] == "produto":
			faltou[x[0]] += 1
		else:
			contagem[x[3]] += 1
	if total > 0:
		r.satisfacao = roundi(r.soma / total)
	var motivos := []
	for p in faltou.size():
		if faltou[p] > 0:
			motivos.append([faltou[p], "%d de %s sem %s" % [faltou[p], _gente(total, "freguês foi embora", "fregueses foram embora"), info.produtos[p].nome], "produto", p])
	var frases := {
		"sacola": ["desistiu esperando a sacola", "desistiram esperando a sacola"],
		"caixa": ["desistiu na fila do caixa", "desistiram na fila do caixa"],
		"fila": ["viu a fila cheia e nem parou", "viram a fila cheia e nem pararam"],
		"fechou": ["ainda esperava no fechamento", "ainda esperavam no fechamento"],
	}
	for m: String in contagem:
		if contagem[m] > 0:
			motivos.append([contagem[m], _gente(contagem[m], frases[m][0], frases[m][1]), m, -1])
	motivos.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for m: Array in motivos.slice(0, 3):
		r.motivos.append({"texto": m[1], "tipo": m[2], "produto": m[3], "quantos": m[0]})
	return r
