class_name Jogo
extends RefCounted
## A feira inteira, sem nada de tela: relógio, fregueses, trabalho, compras.
## Quem desenha chama [method avancar] e lê [member eventos].

const VERSAO_DO_SALVAMENTO := 1
const PASSO := 0.05
const FUNCOES: Array[String] = ["repositor", "atendente", "caixa"]

var dados: Dados
var eco: Economia
var sorte := RandomNumberGenerator.new()

var dinheiro: Grana
var bancas: Array[Banca] = []
var dia := 0            ## 0 = segunda, 6 = domingo
var semana := 1
var relogio := 0.0      ## segundos desde a abertura
var aberto := true      ## falso enquanto o resumo do dia está na tela
var xepa := false
var recorde := Grana.new()
var total_ganho := Grana.new()
var resumo := {}

## O feirante: {} ou {tipo, banca, total, resta, fregues, produto}
var tarefa := {}
var lugar := 0          ## banca em que o feirante está
var toques: Array[int] = []

## Acontecimentos desde a última leitura, para sons, efeitos e balões.
var eventos: Array[Dictionary] = []

var _proximo_id := 1
var _sobra := 0.0


func _init(d: Dados = null, semente := -1) -> void:
	dados = d if d else Dados.new()
	eco = Economia.new(dados)
	if semente >= 0:
		sorte.seed = semente
	else:
		sorte.randomize()
	dinheiro = Grana.de_int(int(dados.d.inicio.moedas))
	for i in dados.bancas.size():
		bancas.append(Banca.new(i, dados.bancas[i].produtos.size()))
	_abrir(bancas[0])


# ---------------------------------------------------------------- relógio

func info_dia() -> Dictionary:
	return dados.dias[dia]


func falta_para_fechar() -> float:
	return maxf(0.0, dados.tempo.duracao_dia - relogio)


func pode_xepa() -> bool:
	return aberto and dia == 6 and not xepa and falta_para_fechar() <= dados.tempo.xepa_segundos and falta_para_fechar() > 0.0


func comecar_xepa() -> bool:
	if not pode_xepa():
		return false
	xepa = true
	eventos.append({"tipo": "xepa"})
	return true


func avancar(delta: float) -> void:
	_sobra += delta
	while _sobra >= PASSO:
		_sobra -= PASSO
		if aberto:
			_passo(PASSO)


func _passo(dt: float) -> void:
	relogio += dt
	for b in bancas:
		if b.aberta:
			_chegadas(b, dt)
			_fregueses(b, dt)
			for f in FUNCOES:
				if b.contratado(f):
					_funcionario(b, f, dt)
	_feirante(dt)
	if relogio >= dados.tempo.duracao_dia - 0.0001:
		_fechar()


# --------------------------------------------------------------- fregueses

func _chegadas(b: Banca, dt: float) -> void:
	if falta_para_fechar() < dados.tempo.ultima_chegada:
		return
	b.proxima_chegada -= dt
	if b.proxima_chegada > 0.0:
		return
	var f: Dictionary = dados.fregueses
	b.proxima_chegada += f.intervalo / info_dia().fregueses * sorte.randf_range(1.0 - f.variacao, 1.0 + f.variacao)
	var novo := Fregues.new()
	novo.id = _proximo_id
	_proximo_id += 1
	novo.banca = b.indice
	novo.aparencia = sorte.randi() & 0xffff
	novo.produto = _sortear_produto(b.indice)
	var cabe := eco.exposicao(b.grau("banca"), b.nivel("banca"))
	var q := floorf(eco.pedido(b.grau("banca"), b.nivel("banca")) + sorte.randf())
	if xepa and dados.bancas[b.indice].alimento:
		q *= dados.tempo.xepa_unidades
	novo.quantidade = clampf(q, 1.0, cabe)
	b.chegando.append(novo)
	eventos.append({"tipo": "chegou", "fregues": novo})


func _sortear_produto(banca: int) -> int:
	var produtos: Array = dados.bancas[banca].produtos
	var soma := 0.0
	for p: Dictionary in produtos:
		soma += p.peso
	var r := sorte.randf() * soma
	for i in produtos.size():
		r -= produtos[i].peso
		if r < 0.0:
			return i
	return produtos.size() - 1


func _fregueses(b: Banca, dt: float) -> void:
	var regras: Dictionary = dados.fregueses
	for f: Fregues in b.chegando.duplicate():
		f.tempo += dt
		if f.tempo >= regras.caminhada:
			b.chegando.erase(f)
			if b.fila.size() >= regras.fila_maxima:
				_ir_embora(b, f, "fila")
			else:
				_mudar(f, Fregues.ESPERANDO)
				b.fila.append(f)
	for f: Fregues in b.fila.duplicate():
		f.tempo += dt
		f.espera += dt
		if f.estado != Fregues.ESPERANDO:
			continue
		var falta := b.estoque[f.produto] < f.quantidade
		if falta:
			f.sem_produto += dt
			if f.sem_produto >= regras.paciencia_produto:
				_ir_embora(b, f, "produto")
				continue
		if f.espera >= regras.paciencia_sacola:
			_ir_embora(b, f, "produto" if falta else "sacola")
	for f: Fregues in b.caixa.duplicate():
		f.tempo += dt
		f.espera += dt
		if f.estado == Fregues.INDO_AO_CAIXA and f.tempo >= regras.ate_o_caixa:
			_mudar(f, Fregues.NO_CAIXA)
		elif f.estado == Fregues.NO_CAIXA and f.tempo >= regras.paciencia_caixa:
			# Desiste e devolve a mercadoria para a exposição.
			b.estoque[f.produto] = minf(_cabe(b), b.estoque[f.produto] + f.quantidade)
			_ir_embora(b, f, "caixa")


func _mudar(f: Fregues, estado: int) -> void:
	f.estado = estado
	f.tempo = 0.0


## Motivos: pagou, produto, sacola, caixa, fila, fechou.
func _ir_embora(b: Banca, f: Fregues, motivo: String) -> void:
	b.chegando.erase(f)
	b.fila.erase(f)
	b.caixa.erase(f)
	b.registros.append([f.produto, f.levou, snappedf(f.espera, 0.1), motivo])
	eventos.append({"tipo": "saiu", "fregues": f, "motivo": motivo})


# ---------------------------------------------------------------- trabalho

func _cabe(b: Banca) -> float:
	return eco.exposicao(b.grau("banca"), b.nivel("banca"))


## Primeiro da fila cujo pedido já está inteiro na exposição.
func _pronto_para_separar(b: Banca) -> Fregues:
	for f in b.fila:
		if f.estado == Fregues.ESPERANDO and b.estoque[f.produto] >= f.quantidade:
			return f
	return null


func _pronto_para_cobrar(b: Banca) -> Fregues:
	for f in b.caixa:
		if f.estado == Fregues.NO_CAIXA:
			return f
	return null


## Ordem dos produtos para repor: primeiro o que segura gente na fila.
func _ordem_de_reposicao(b: Banca) -> Array:
	var cabe := _cabe(b)
	var notas := []
	for p in b.estoque.size():
		if b.estoque[p] < cabe:
			var nota := 1.0 - b.estoque[p] / cabe
			for f in b.fila:
				if f.estado == Fregues.ESPERANDO and f.produto == p and b.estoque[p] < f.quantidade:
					nota += 10.0
			notas.append([nota, p])
	notas.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	return notas


func _repor(b: Banca, quantidade: float) -> void:
	var cabe := _cabe(b)
	for n: Array in _ordem_de_reposicao(b):
		var leva := minf(quantidade, cabe - b.estoque[n[1]])
		b.estoque[n[1]] += leva
		quantidade -= leva
		if quantidade <= 0.0:
			break
	eventos.append({"tipo": "repos", "banca": b.indice})


func _separar_comeca(f: Fregues, b: Banca) -> void:
	b.estoque[f.produto] -= f.quantidade
	_mudar(f, Fregues.ATENDIDO)
	eventos.append({"tipo": "separando", "banca": b.indice, "fregues": f})


func _separar_termina(f: Fregues, b: Banca) -> void:
	f.levou = true
	b.fila.erase(f)
	b.caixa.append(f)
	_mudar(f, Fregues.INDO_AO_CAIXA)
	eventos.append({"tipo": "entregou", "banca": b.indice, "fregues": f})


func _cobrar(f: Fregues, b: Banca) -> void:
	var preco: float = dados.bancas[b.indice].produtos[f.produto].preco
	var valor := Grana.de_float(f.quantidade * preco * info_dia().receita)
	dinheiro = dinheiro.mais(valor)
	total_ganho = total_ganho.mais(valor)
	b.faturamento = b.faturamento.mais(valor)
	eventos.append({"tipo": "pagou", "banca": b.indice, "fregues": f, "valor": valor})
	_ir_embora(b, f, "pagou")


func _funcionario(b: Banca, funcao: String, dt: float) -> void:
	var t: Dictionary = b.tarefas[funcao]
	if t.is_empty():
		var g := b.grau(funcao)
		var n := b.nivel(funcao)
		match funcao:
			"repositor":
				var ordem := _ordem_de_reposicao(b)
				if ordem.is_empty() or ordem[0][0] < 0.15:
					return
				t = {"tempo": float(dados.atributos.viagem)}
			"atendente":
				var f := _pronto_para_separar(b)
				if f == null:
					return
				_separar_comeca(f, b)
				t = {"tempo": eco.tempo_atendimento(g, n, f.quantidade), "fregues": f}
			"caixa":
				var f := _pronto_para_cobrar(b)
				if f == null:
					return
				_mudar(f, Fregues.PAGANDO)
				t = {"tempo": eco.tempo_cobranca(g, n, f.quantidade), "fregues": f}
		t.resta = t.tempo
		b.tarefas[funcao] = t
	t.resta -= dt
	if t.resta > 0.0:
		return
	b.tarefas[funcao] = {}
	match funcao:
		"repositor":
			_repor(b, eco.carga(b.grau(funcao), b.nivel(funcao)))
		"atendente":
			_separar_termina(t.fregues, b)
		"caixa":
			_cobrar(t.fregues, b)


## O jogador tocou em uma banca. Alguns toques ficam guardados.
func tocar(banca: int) -> void:
	if aberto and bancas[banca].aberta and toques.size() < int(dados.feirante.toques_guardados):
		toques.append(banca)


## O que o feirante faria agora nesta banca: "cobrar", "separar", "repor" ou "".
## Ele cobre primeiro as funções que ainda não têm funcionário.
func pendente(b: Banca) -> String:
	var cobrar := _pronto_para_cobrar(b) != null
	var separar := _pronto_para_separar(b) != null
	var ordem := _ordem_de_reposicao(b)
	var urgente: bool = not ordem.is_empty() and ordem[0][0] >= 0.5
	if cobrar and not b.contratado("caixa"):
		return "cobrar"
	if separar and not b.contratado("atendente"):
		return "separar"
	if urgente and not b.contratado("repositor"):
		return "repor"
	if cobrar:
		return "cobrar"
	if separar:
		return "separar"
	if not ordem.is_empty() and (urgente or not b.contratado("repositor")):
		return "repor"
	return ""


func _feirante(dt: float) -> void:
	if tarefa.is_empty():
		if toques.is_empty():
			return
		var b := bancas[toques.pop_front()]
		lugar = b.indice
		var tipo := pendente(b)
		if tipo == "":
			eventos.append({"tipo": "em_dia", "banca": b.indice})
			return
		tarefa = {"tipo": tipo, "banca": b.indice, "tempo": float(dados.feirante["tempo_" + tipo])}
		tarefa.resta = tarefa.tempo
		if tipo == "cobrar":
			tarefa.fregues = _pronto_para_cobrar(b)
			_mudar(tarefa.fregues, Fregues.PAGANDO)
		elif tipo == "separar":
			tarefa.fregues = _pronto_para_separar(b)
			_separar_comeca(tarefa.fregues, b)
	tarefa.resta -= dt
	if tarefa.resta > 0.0:
		return
	var t := tarefa
	tarefa = {}
	var onde := bancas[t.banca]
	match t.tipo:
		"cobrar":
			_cobrar(t.fregues, onde)
		"separar":
			_separar_termina(t.fregues, onde)
		"repor":
			_repor(onde, ceilf(_cabe(onde) * dados.feirante.reposicao))


# ----------------------------------------------------------------- compras

func _abrir(b: Banca) -> void:
	b.aberta = true
	b.proxima_chegada = dados.fregueses.primeiro
	for i in b.estoque.size():
		b.estoque[i] = dados.d.inicio.estoque[mini(i, dados.d.inicio.estoque.size() - 1)]


func custo_espaco(i: int) -> Grana:
	return Grana.de_float(dados.bancas[i].espaco)


func abrir_banca(i: int) -> bool:
	if bancas[i].aberta or not _pagar(custo_espaco(i)):
		return false
	_abrir(bancas[i])
	# Tempo da montagem antes do primeiro freguês.
	bancas[i].proxima_chegada = 1.5
	eventos.append({"tipo": "abriu", "banca": i})
	return true


func custo_contratar(i: int, parte: String) -> Grana:
	return Grana.de_float(dados.bancas[i].contratar[parte])


func contratar(i: int, parte: String) -> bool:
	var b := bancas[i]
	if not b.aberta or b.contratado(parte) or not _pagar(custo_contratar(i, parte)):
		return false
	b.partes[parte].contratado = true
	eventos.append({"tipo": "contratou", "banca": i, "parte": parte})
	return true


## [param quantos]: 1, 10 ou 0 para o máximo que o saldo paga.
func cotar(i: int, parte: String, quantos: int) -> Dictionary:
	var b := bancas[i]
	return eco.lote(i, parte, b.grau(parte), b.nivel(parte), quantos, dinheiro)


func comprar_nivel(i: int, parte: String, quantos: int) -> int:
	var b := bancas[i]
	if not b.aberta or not b.contratado(parte):
		return 0
	var c := cotar(i, parte, quantos)
	if c.niveis == 0 or not _pagar(c.custo):
		return 0
	b.partes[parte].nivel += c.niveis
	eventos.append({"tipo": "nivel", "banca": i, "parte": parte, "niveis": c.niveis})
	return c.niveis


func pode_evoluir(i: int, parte: String) -> bool:
	var b := bancas[i]
	return b.aberta and b.contratado(parte) and b.nivel(parte) >= Economia.NIVEL_MAXIMO and b.grau(parte) < Economia.GRAU_MAXIMO


func custo_evoluir(i: int, parte: String) -> Grana:
	return eco.custo_evoluir(i, parte, bancas[i].grau(parte))


func evoluir(i: int, parte: String) -> bool:
	if not pode_evoluir(i, parte) or not _pagar(custo_evoluir(i, parte)):
		return false
	var p: Dictionary = bancas[i].partes[parte]
	p.grau += 1
	p.nivel = 0
	eventos.append({"tipo": "evoluiu", "banca": i, "parte": parte, "grau": p.grau})
	return true


func _pagar(custo: Grana) -> bool:
	if not dinheiro.paga(custo):
		return false
	dinheiro = dinheiro.menos(custo)
	return true


# -------------------------------------------------------------- fechamento

func faturamento_do_dia() -> Grana:
	var s := Grana.new()
	for b in bancas:
		s = s.mais(b.faturamento)
	return s


func _fechar() -> void:
	aberto = false
	for b in bancas:
		for f: Fregues in b.fila + b.caixa:
			_ir_embora(b, f, "fechou")
		b.chegando.clear()
		for f in FUNCOES:
			b.tarefas[f] = {}
	tarefa = {}
	toques.clear()
	resumo = Pesquisa.resumir(self)
	if dia == 6:
		var hoje := faturamento_do_dia()
		resumo.novo_recorde = hoje.comparar(recorde) > 0
		resumo.recorde_anterior = recorde.texto()
		if resumo.novo_recorde:
			recorde = hoje
	xepa = false
	eventos.append({"tipo": "fechou"})


## Sai do resumo e abre o próximo dia.
func proximo_dia() -> void:
	if aberto:
		return
	dia += 1
	if dia >= dados.dias.size():
		dia = 0
		semana += 1
	relogio = 0.0
	_sobra = 0.0
	aberto = true
	resumo = {}
	for b in bancas:
		b.registros.clear()
		b.faturamento = Grana.new()
		b.proxima_chegada = dados.fregueses.primeiro * (1.0 + 0.6 * b.indice)
	eventos.append({"tipo": "amanheceu"})


# ------------------------------------------------------------- salvamento

func para_dicionario() -> Dictionary:
	var lista := []
	for b in bancas:
		lista.append({
			"id": dados.bancas[b.indice].id, "aberta": b.aberta, "partes": b.partes.duplicate(true),
			"estoque": Array(b.estoque), "registros": b.registros.duplicate(true), "faturamento": b.faturamento.texto(),
		})
	return {
		"versao": VERSAO_DO_SALVAMENTO, "dinheiro": dinheiro.texto(), "total": total_ganho.texto(),
		"recorde": recorde.texto(), "dia": dia, "semana": semana, "relogio": relogio, "aberto": aberto,
		"xepa": xepa, "resumo": resumo, "bancas": lista,
	}


## Carrega por cima de um jogo novo. Devolve falso se o conteúdo não servir.
func de_dicionario(d: Dictionary) -> bool:
	if int(d.get("versao", 0)) != VERSAO_DO_SALVAMENTO or not d.get("bancas") is Array:
		return false
	var valores := {}
	for c in ["dinheiro", "total", "recorde"]:
		valores[c] = Grana.de_texto(str(d.get(c, "")))
		if valores[c] == null:
			return false
	dinheiro = valores.dinheiro
	total_ganho = valores.total
	recorde = valores.recorde
	dia = clampi(int(d.get("dia", 0)), 0, dados.dias.size() - 1)
	semana = maxi(1, int(d.get("semana", 1)))
	relogio = clampf(float(d.get("relogio", 0.0)), 0.0, dados.tempo.duracao_dia - PASSO)
	aberto = bool(d.get("aberto", true))
	xepa = bool(d.get("xepa", false)) and dia == 6
	resumo = d.get("resumo", {}) if not aberto else {}
	if not aberto and resumo.is_empty():
		aberto = true
		relogio = 0.0
	# Pelo id, para que bancas novas em versões futuras não embaralhem as antigas.
	for s: Dictionary in d.bancas:
		for b in bancas:
			if dados.bancas[b.indice].id != s.get("id", ""):
				continue
			b.aberta = bool(s.get("aberta", false)) or b.indice == 0
			for p in Dados.PARTES:
				var x: Dictionary = s.get("partes", {}).get(p, {})
				b.partes[p] = {
					"contratado": bool(x.get("contratado", false)) or p == "banca",
					"grau": clampi(int(x.get("grau", 1)), 1, Economia.GRAU_MAXIMO),
					"nivel": clampi(int(x.get("nivel", 0)), 0, Economia.NIVEL_MAXIMO),
				}
			var e: Array = s.get("estoque", [])
			for i in b.estoque.size():
				b.estoque[i] = clampf(float(e[i]) if i < e.size() else 0.0, 0.0, _cabe(b))
			b.registros = []
			for r: Array in s.get("registros", []):
				if r.size() == 4 and int(r[0]) < b.estoque.size():
					b.registros.append([int(r[0]), bool(r[1]), float(r[2]), str(r[3])])
			var fat := Grana.de_texto(str(s.get("faturamento", "0")))
			b.faturamento = fat if fat else Grana.new()
	return true
