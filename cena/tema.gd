class_name Tema
extends RefCounted
## Fonte, cores e molduras da interface.

const FONTE := preload("res://fontes/Jersey15-Regular.ttf")
const TINTA := Color("3b2138")
const TINTA_CLARA := Color("7a5566")
const CREME := Color("fff4d0")
const VERDE := Color("2f8f4a")
const VERMELHO := Color("c23a30")

static var _tema: Theme


static func caixa(nome: String, margem := 8.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://arte/ui_%s.png" % nome)
	s.set_texture_margin_all(8)
	s.set_content_margin_all(margem)
	return s


static func tema() -> Theme:
	if _tema:
		return _tema
	var t := Theme.new()
	t.default_font = FONTE
	t.default_font_size = 17
	t.set_color("font_color", "Label", TINTA)
	t.set_constant("line_spacing", "Label", -1)
	t.set_stylebox("panel", "PanelContainer", caixa("painel", 10))
	cores_botao(t, "Button", "verde", "verde_p", CREME)
	for tipo in ["VBoxContainer", "HBoxContainer"]:
		t.set_constant("separation", tipo, 6)
	var trilho := caixa("trilho", 0)
	trilho.content_margin_top = 8
	trilho.content_margin_bottom = 8
	t.set_stylebox("slider", "HSlider", trilho)
	var cheio := caixa("amarelo_p", 0)
	t.set_stylebox("grabber_area", "HSlider", cheio)
	t.set_stylebox("grabber_area_highlight", "HSlider", cheio)
	var pino := ImageTexture.create_from_image(_pino())
	for n in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(n, "HSlider", pino)
	_tema = t
	return t


static func _pino() -> Image:
	var i := Image.create(28, 36, false, Image.FORMAT_RGBA8)
	i.fill_rect(Rect2i(2, 0, 24, 36), TINTA)
	i.fill_rect(Rect2i(0, 2, 28, 32), TINTA)
	i.fill_rect(Rect2i(2, 2, 24, 32), CREME)
	i.fill_rect(Rect2i(2, 28, 24, 6), Color("d9bd84"))
	return i


static func cores_botao(alvo: Variant, tipo: String, normal: String, apertado: String, letra: Color) -> void:
	var estilos := {"normal": normal, "hover": normal, "pressed": apertado, "hover_pressed": apertado, "disabled": "cinza"}
	for e: String in estilos:
		var c := caixa(estilos[e], 6)
		if e in ["pressed", "hover_pressed"]:
			c.content_margin_top = 9
			c.content_margin_bottom = 3
		if alvo is Theme:
			alvo.set_stylebox(e, tipo, c)
		else:
			alvo.add_theme_stylebox_override(e, c)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		if alvo is Theme:
			alvo.set_color(n, tipo, letra)
		else:
			alvo.add_theme_color_override(n, letra)
	if alvo is Theme:
		alvo.set_color("font_disabled_color", tipo, TINTA_CLARA)
		alvo.set_stylebox("focus", tipo, StyleBoxEmpty.new())


static func rotulo(texto: String, tam := 17, cor := TINTA, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = alinha
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Rótulo claro com contorno, para ficar por cima da rua.
static func destaque(texto: String, tam := 22, cor := CREME) -> Label:
	var l := rotulo(texto, tam, cor, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", TINTA)
	l.add_theme_constant_override("outline_size", 8)
	return l


static func botao(texto: String, cor := "verde", altura := 48.0) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size.y = altura
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	if cor != "verde":
		cores_botao(b, "Button", cor, cor + "_p", TINTA if cor == "amarelo" else CREME)
	return b


static func icone(nome: String, escala := 2.0) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Atlas.textura(nome)
	r.custom_minimum_size = r.texture.get_size() * escala
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
