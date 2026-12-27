class_name Janela
extends Control
## Fundo escuro com um cartão no meio. Uma janela por vez.

signal fechou

var _cartao := PanelContainer.new()
var _rolagem := ScrollContainer.new()
var corpo := VBoxContainer.new()
var fecha_fora := true
var ao_voltar := Callable()


func _init(titulo := "", largura := 324.0) -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.14, 0.06, 0.14, 0.66)
	fundo.set_anchors_preset(PRESET_FULL_RECT)
	fundo.gui_input.connect(func(e: InputEvent) -> void:
		if fecha_fora and e is InputEventMouseButton and not e.pressed:
			fechar())
	add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(PRESET_FULL_RECT)
	centro.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(centro)
	_cartao.custom_minimum_size.x = largura
	_cartao.add_theme_stylebox_override("panel", Tema.caixa("painel", 14))
	centro.add_child(_cartao)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cartao.add_child(_rolagem)
	corpo.size_flags_horizontal = SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 8)
	_rolagem.add_child(corpo)
	if titulo != "":
		corpo.add_child(Tema.rotulo(titulo, 28, Tema.TINTA, HORIZONTAL_ALIGNMENT_CENTER))


func _ready() -> void:
	_cartao.pivot_offset = _cartao.size * 0.5
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)


func _process(_d: float) -> void:
	# Cresce com o conteúdo até quase a tela toda; depois disso, rola.
	_rolagem.custom_minimum_size.y = minf(corpo.get_combined_minimum_size().y, size.y - 90.0)


func fechar() -> void:
	fechou.emit()
	queue_free()


func voltar() -> void:
	if ao_voltar.is_valid():
		ao_voltar.call()
	elif fecha_fora:
		fechar()


func texto(t: String, tam := 18, cor := Tema.TINTA_CLARA, alinha := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Tema.rotulo(t, tam, cor, alinha)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	corpo.add_child(l)
	return l


func botao(t: String, cor: String, acao: Callable, altura := 54.0) -> Button:
	var b := Tema.botao(t, cor, altura)
	b.pressed.connect(acao)
	corpo.add_child(b)
	return b


func linha(a: String, b: String, tam := 19, cor := Tema.TINTA) -> void:
	var l := HBoxContainer.new()
	var x := Tema.rotulo(a, tam, Tema.TINTA_CLARA)
	x.size_flags_horizontal = SIZE_EXPAND_FILL
	l.add_child(x)
	l.add_child(Tema.rotulo(b, tam, cor))
	corpo.add_child(l)
