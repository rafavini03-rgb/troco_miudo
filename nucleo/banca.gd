class_name Banca
extends RefCounted
## Estado de uma banca: equipe, exposição, filas e o que os fregueses viveram hoje.

var indice: int
var aberta := false
## parte -> {contratado: bool, grau: int, nivel: int}
var partes := {}
var estoque := PackedFloat64Array()
var chegando: Array[Fregues] = []
var fila: Array[Fregues] = []      ## esperando a sacola
var caixa: Array[Fregues] = []     ## com a sacola, para pagar
var proxima_chegada := 0.0
## função -> tarefa em andamento do funcionário, ou {}
var tarefas := {"repositor": {}, "atendente": {}, "caixa": {}}
## Um registro por freguês: [produto, entregue, espera, motivo]
var registros: Array = []
var faturamento := Grana.new()


func _init(i: int, produtos: int) -> void:
	indice = i
	estoque.resize(produtos)
	for p in Dados.PARTES:
		partes[p] = {"contratado": p == "banca", "grau": 1, "nivel": 0}


func contratado(parte: String) -> bool:
	return partes[parte].contratado


func grau(parte: String) -> int:
	return partes[parte].grau


func nivel(parte: String) -> int:
	return partes[parte].nivel


func automatica() -> bool:
	return contratado("repositor") and contratado("atendente") and contratado("caixa")
