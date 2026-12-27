class_name Barra
extends Control
## Barra de progresso em blocos.

var valor := 0.0:
	set(v):
		if not is_equal_approx(v, valor):
			valor = v
			queue_redraw()
var cor := Color("5cb85a"):
	set(c):
		if c != cor:
			cor = c
			queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, size.y), Tema.TINTA)
	draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), Color("7a5566"))
	var w := roundf((size.x - 4) * clampf(valor, 0.0, 1.0) * 0.5) * 2.0
	draw_rect(Rect2(2, 2, w, size.y - 4), cor)
	draw_rect(Rect2(2, 2, w, 2), cor.lightened(0.35))
