class_name Dados
extends RefCounted
## Lê dados/jogo.json: preços, produtos, tempos e multiplicadores.

const CAMINHO := "res://dados/jogo.json"
const PARTES: Array[String] = ["banca", "repositor", "atendente", "caixa"]

var d: Dictionary
var bancas: Array
var graus: Array
var dias: Array
var fregueses: Dictionary
var feirante: Dictionary
var atributos: Dictionary
var tempo: Dictionary


func _init(texto := "") -> void:
	if texto.is_empty():
		texto = FileAccess.get_file_as_string(CAMINHO)
	d = JSON.parse_string(texto)
	bancas = d.bancas
	graus = d.graus
	dias = d.tempo.dias
	tempo = d.tempo
	fregueses = d.fregueses
	feirante = d.feirante
	atributos = d.atributos
