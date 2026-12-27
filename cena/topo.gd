class_name Topo
extends PanelContainer
## Dinheiro, dia, relógio, pausa e ajustes.

signal pausa
signal ajustes

var jogo: Jogo
var _dinheiro := Tema.rotulo("", 32, Tema.CREME)
var _dia := Tema.rotulo("", 18, Tema.CREME)
var _resta := Tema.rotulo("", 18, Tema.CREME, HORIZONTAL_ALIGNMENT_RIGHT)
var _barra := Barra.new()
var _moeda := Tema.icone("moeda_0", 2.6)
var _botao_pausa := Button.new()
var _pulo := 0.0
var _antes := ""


func _init() -> void:
	var f := Tema.caixa("painel_escuro", 6)
	add_theme_stylebox_override("panel", f)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	var l := HBoxContainer.new()
	v.add_child(l)
	l.add_child(_moeda)
	_dinheiro.size_flags_horizontal = SIZE_EXPAND_FILL
	l.add_child(_dinheiro)
	for x: Array in [[_botao_pausa, "ic_pausa", pausa], [Button.new(), "ic_ajustes", ajustes]]:
		var b: Button = x[0]
		Tema.cores_botao(b, "Button", "azul", "azul_p", Tema.CREME)
		b.custom_minimum_size = Vector2(48, 44)
		b.icon = Atlas.textura(x[1])
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(x[2].emit)
		l.add_child(b)
	var r := HBoxContainer.new()
	v.add_child(r)
	r.add_child(_dia)
	_barra.size_flags_horizontal = SIZE_EXPAND_FILL
	_barra.size_flags_vertical = SIZE_SHRINK_CENTER
	_barra.custom_minimum_size.y = 12
	r.add_child(_barra)
	_resta.custom_minimum_size.x = 38
	r.add_child(_resta)


func _process(delta: float) -> void:
	if jogo == null:
		return
	var t := jogo.dinheiro.curto()
	if t != _antes:
		_antes = t
		_dinheiro.text = t
		_pulo = 1.0
	_pulo = maxf(0.0, _pulo - delta * 5.0)
	_moeda.pivot_offset = _moeda.size * 0.5
	_moeda.scale = Vector2.ONE * (1.0 + 0.22 * _pulo)
	_dia.text = "%s · semana %d" % [jogo.info_dia().nome, jogo.semana]
	_resta.text = "%ds" % (ceili(jogo.falta_para_fechar()) if jogo.aberto else 0)
	_barra.valor = jogo.relogio / float(jogo.dados.tempo.duracao_dia)
	_barra.cor = Color("ee7a5a") if jogo.falta_para_fechar() <= 15.0 else (Color("f7b93a") if jogo.info_dia().feira else Color("5cb85a"))


func pausado(sim: bool) -> void:
	_botao_pausa.icon = Atlas.textura("ic_segue" if sim else "ic_pausa")
