class_name Festa
extends Control
## A comemoração da evolução de grau: raios, clarão, confete e o sprite novo.

signal acabou

const DURACAO := 3.2
var _t := 0.0
var _base := 1.35
var _antes: Retrato
var _depois: Retrato
var _titulo := Tema.destaque("", 44, Color("ffe07a"))
var _sub := Tema.destaque("", 24)
var _papel: Array = []


func _init(j: Jogo, banca: int, parte: String, grau: int) -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_antes = Janelas.retrato(j, banca, parte, grau - 1, 1.0)
	_depois = Janelas.retrato(j, banca, parte, grau, 1.0)
	_base = 2.0 if parte == "banca" else 1.35
	_titulo.text = "Grau %d!" % grau
	_sub.text = "%s · %s" % [Painel.NOMES[parte], j.dados.bancas[banca].nome]
	for n: Control in [_antes, _depois, _titulo, _sub]:
		add_child(n)
	var cores := [Color("e25a48"), Color("f7b93a"), Color("5cb85a"), Color("4f93d0"), Color("ff8ab8"), Color("fff4d0")]
	for i in 90:
		_papel.append({"x": randf(), "y": randf_range(-0.9, -0.05), "v": randf_range(0.35, 0.7), "g": randf() * TAU, "cor": cores[i % 6]})


func _ready() -> void:
	Sons.tocar("evolui")


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed and _t > 1.0:
		_fim()


func _fim() -> void:
	set_process(false)
	acabou.emit()
	queue_free()


func _process(delta: float) -> void:
	_t += delta
	var c := size * 0.5
	# O antigo treme e encolhe; no clarão entra o novo, com um salto.
	var troca := 0.42
	for r: Retrato in [_antes, _depois]:
		r.size = r.custom_minimum_size
		r.pivot_offset = r.size * 0.5
		r.position = c - r.size * 0.5
	_antes.visible = _t < troca
	_depois.visible = _t >= troca
	_antes.position.x += sin(_t * 70.0) * 5.0
	_antes.scale = Vector2.ONE * (1.0 + _t * 0.4)
	var k := clampf((_t - troca) / 0.45, 0.0, 1.0)
	_depois.scale = Vector2.ONE * (_base + 0.75 * sin(k * PI) * (1.0 - k * 0.4))
	_titulo.size.x = size.x
	_titulo.position = Vector2(0, c.y - 235 - 14 * absf(sin(_t * 4.0)))
	_titulo.visible = _t >= troca
	_sub.size.x = size.x
	_sub.position = Vector2(0, c.y + 175)
	_sub.visible = _t >= troca
	modulate.a = clampf((DURACAO - _t) * 4.0, 0.0, 1.0)
	queue_redraw()
	if _t >= DURACAO:
		_fim()


func _draw() -> void:
	var c := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.07, 0.2, 0.82))
	var abre := clampf((_t - 0.35) * 3.0, 0.0, 1.0)
	for i in 12:
		var a := i * TAU / 12.0 + _t * 0.5
		var r := size.y * abre
		draw_colored_polygon([c, c + Vector2.from_angle(a) * r, c + Vector2.from_angle(a + 0.24) * r] if abre > 0.01 else [c, c + Vector2(1, 0), c + Vector2(0, 1)], Color(1.0, 0.85, 0.4, 0.28))
	for p: Dictionary in _papel:
		var y: float = p.y + maxf(0.0, _t - 0.35) * p.v
		if y < 0.0:
			continue
		var pos := Vector2((p.x + sin(_t * 3.0 + p.g) * 0.03) * size.x, y * size.y).snapped(Vector2(2, 2))
		draw_rect(Rect2(pos, Vector2(8, 4) if int(_t * 8.0 + p.g) % 2 else Vector2(4, 8)), p.cor)
	var clarao := 1.0 - clampf(absf(_t - 0.42) / 0.16, 0.0, 1.0)
	if clarao > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 0.9, clarao))
