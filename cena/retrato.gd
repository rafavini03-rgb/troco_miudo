class_name Retrato
extends Control
## Mostra sprites do atlas empilhados, com ou sem o funcionário junto.

var _nomes: Array
var _de: Vector2
var _escala: float
var _pessoa: String
var _pe: Vector2
var _quadro: int


func _init(nomes: Array, de: Vector2, tam: Vector2, escala := 2.0, pessoa := "", pe := Vector2.ZERO, quadro := 0) -> void:
	_nomes = nomes
	_de = de
	_escala = escala
	_pessoa = pessoa
	_pe = pe
	_quadro = quadro
	custom_minimum_size = tam * escala
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_END
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_set_transform(-_de * _escala, 0.0, Vector2(_escala, _escala))
	if _pessoa != "":
		Atlas.pessoa(self, _pessoa, _quadro, _pe)
	for n: String in _nomes:
		Atlas.desenha(self, n, Vector2.ZERO)
