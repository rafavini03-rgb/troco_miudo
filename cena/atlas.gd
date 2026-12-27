class_name Atlas
extends RefCounted
## Desenha sprites do atlas pelo nome. O mapa guarda o recorte e a posição
## original, então todo sprite usa as coordenadas do desenho inteiro.

const TEXTURA := preload("res://arte/atlas.png")

static var _mapa := {}


static func mapa() -> Dictionary:
	if _mapa.is_empty():
		_mapa = JSON.parse_string(FileAccess.get_file_as_string("res://arte/atlas.json"))
	return _mapa


static func tamanho(nome: String) -> Vector2:
	var m: Array = mapa()[nome]
	return Vector2(m[6], m[7])


static func desenha(ci: CanvasItem, nome: String, pos: Vector2, espelho := false, cor := Color.WHITE) -> void:
	var m: Array = mapa()[nome]
	var x: float = m[6] - m[4] - m[2] if espelho else m[4]
	var destino := Rect2(pos.round() + Vector2(x, m[5]), Vector2(m[2], m[3]))
	if espelho:
		destino.size.x *= -1.0
	ci.draw_texture_rect_region(TEXTURA, destino, Rect2(m[0], m[1], m[2], m[3]), cor)


## Um quadro da folha de uma pessoa, com os pés em [param pe].
static func pessoa(ci: CanvasItem, nome: String, quadro: int, pe: Vector2, espelho := false, cor := Color.WHITE) -> void:
	var m: Array = mapa()["p_" + nome]
	var destino := Rect2((pe - Vector2(12, 30)).round(), Vector2(24, 32))
	if espelho:
		destino.size.x *= -1.0
	ci.draw_texture_rect_region(TEXTURA, destino, Rect2(m[0] + quadro * 24, m[1], 24, 32), cor)


static func textura(nome: String) -> AtlasTexture:
	var m: Array = mapa()[nome]
	var t := AtlasTexture.new()
	t.atlas = TEXTURA
	t.region = Rect2(m[0], m[1], m[2], m[3])
	return t
