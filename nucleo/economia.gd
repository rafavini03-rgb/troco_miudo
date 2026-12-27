class_name Economia
extends RefCounted
## Custos e atributos de cada grau (1 a 5) e nível (0 a 100).

const NIVEL_MAXIMO := 100
const GRAU_MAXIMO := 5

var dados: Dados
## Força acumulada de cada passo: 505 valores, do grau 1 nível 0 ao grau 5 nível 100.
var _forca := PackedFloat64Array()
var _exposicao := PackedFloat64Array()
var _carga := PackedFloat64Array()


func _init(d: Dados) -> void:
	dados = d
	var f := 1.0
	for g: Dictionary in d.graus:
		f *= g.salto
		for n in NIVEL_MAXIMO + 1:
			_forca.append(f * pow(g.crescimento, n))
		f *= pow(g.crescimento, NIVEL_MAXIMO)
	_exposicao = _inteiros(d.atributos.exposicao)
	_carga = _inteiros(d.atributos.carga)


## Quantidades inteiras em que todo nível ganha pelo menos uma unidade.
func _inteiros(base: float) -> PackedFloat64Array:
	var r := PackedFloat64Array()
	var antes := 0.0
	for f in _forca:
		antes = maxf(antes + 1.0, floorf(base * f)) if not r.is_empty() else base
		r.append(antes)
	return r


static func passo(grau: int, nivel: int) -> int:
	return (grau - 1) * (NIVEL_MAXIMO + 1) + nivel


func forca(grau: int, nivel: int) -> float:
	return _forca[passo(grau, nivel)]


## Unidades de cada produto que cabem na exposição.
func exposicao(grau: int, nivel: int) -> float:
	return _exposicao[passo(grau, nivel)]


## Unidades que o repositor traz por viagem.
func carga(grau: int, nivel: int) -> float:
	return _carga[passo(grau, nivel)]


## Tamanho médio do pedido: banca mais farta atrai compras maiores.
func pedido(grau: int, nivel: int) -> float:
	return exposicao(grau, nivel) / float(dados.atributos.pedido_por_exposicao)


func tempo_atendimento(grau: int, nivel: int, quantidade: float) -> float:
	return maxf(dados.atributos.tempo_minimo, dados.atributos.atendimento * quantidade / forca(grau, nivel))


func tempo_cobranca(grau: int, nivel: int, quantidade: float) -> float:
	return maxf(dados.atributos.tempo_minimo, dados.atributos.cobranca * quantidade / forca(grau, nivel))


func _multiplicador(banca: int, parte: String) -> float:
	return float(dados.bancas[banca].custo) * float(dados.d.custo_por_parte[parte])


## Preço para sair deste nível e ir ao próximo, com três algarismos significativos.
func custo_nivel(banca: int, parte: String, grau: int, nivel: int) -> Grana:
	var g: Dictionary = dados.graus[grau - 1]
	return _preco(_multiplicador(banca, parte) * g.custo * pow(g.crescimento_custo, nivel))


func custo_evoluir(banca: int, parte: String, grau: int) -> Grana:
	return _preco(_multiplicador(banca, parte) * dados.graus[grau - 1].evoluir)


func _preco(v: float) -> Grana:
	v = maxf(1.0, roundf(v))
	var g := Grana.de_float(v)
	var t := g.texto()
	if t.length() <= 3:
		return g
	var topo := t.substr(0, 3).to_int() + (1 if t.unicode_at(3) >= 53 else 0)
	return Grana.de_texto(str(topo) + "0".repeat(t.length() - 3))


## Soma as compras individuais. Com [param quantos] = 0, vai até onde o saldo dá.
## Sempre para no nível 100. Devolve {niveis, custo}.
func lote(banca: int, parte: String, grau: int, nivel: int, quantos: int, saldo: Grana) -> Dictionary:
	var total := Grana.new()
	var n := 0
	var limite := NIVEL_MAXIMO - nivel
	if quantos > 0:
		limite = mini(limite, quantos)
	while n < limite:
		var soma := total.mais(custo_nivel(banca, parte, grau, nivel + n))
		if quantos == 0 and n > 0 and not saldo.paga(soma):
			break
		total = soma
		n += 1
	return {"niveis": n, "custo": total}
