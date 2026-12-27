extends SceneTree
## Abre o jogo de verdade, monta situações e grava as telas:
##   xvfb-run godot --fixed-fps 60 --rendering-method gl_compatibility -s testes/fotos.gd -- pasta
## Precisa do --fixed-fps: entre as fotos nada é desenhado, só simulado.

var pasta := "/tmp/fotos"
var p: Control


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		pasta = a[0]
	DirAccess.make_dir_recursive_absolute(pasta)
	_rodar.call_deferred()


func _foto(nome: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	RenderingServer.render_loop_enabled = false


func _espera(s: float) -> void:
	var t := 0.0
	while t < s:
		await process_frame
		t += root.get_process_delta_time()


func _rodar() -> void:
	Salvamento.apagar()
	p = load("res://cena/principal.tscn").instantiate()
	root.add_child(p)
	p.jogo.sorte.seed = 5
	await _espera(3.2)
	await _foto("01-primeiro-fregues")
	p.jogo.tocar(0)
	await _espera(1.8)
	p.jogo.tocar(0)
	await _espera(0.65)
	await _foto("02-primeira-venda")
	await _espera(6.0)
	await _foto("03-manual")
	var j: Jogo = p.jogo
	j.dinheiro = Grana.de_float(1e45)
	for f in Jogo.FUNCOES:
		j.contratar(0, f)
	for x in Dados.PARTES:
		j.comprar_nivel(0, x, 10)
	await _espera(5.0)
	await _foto("04-automatica")
	p.rua.ir_para(1)
	p._selecionou(1)
	await _espera(1.0)
	await _foto("05-lote")
	p._abrir_espaco()
	await _espera(0.4)
	await _foto("06-comprar-espaco")
	p._janela.fechar()
	j.abrir_banca(1)
	await _espera(1.0)
	await _foto("07-montagem")
	for f in Jogo.FUNCOES:
		j.contratar(1, f)
	j.dia = 6
	j.relogio = 30.0
	for i in 2:
		for x in Dados.PARTES:
			for g in i + 1:
				j.comprar_nivel(i, x, 0)
				j.evoluir(i, x)
	await _espera(0.9)
	await _foto("08-evolucao")
	while p._festa:
		p._festa._fim()
		await process_frame
	await _espera(7.0)
	await _foto("09-domingo")
	j.relogio = 46.0
	await _espera(0.5)
	await _foto("10-botao-xepa")
	j.comecar_xepa()
	await _espera(4.0)
	await _foto("11-xepa")
	j.abrir_banca(2)
	for f in Jogo.FUNCOES:
		j.contratar(2, f)
	for x in Dados.PARTES:
		for g in 4:
			j.comprar_nivel(2, x, 0)
			j.evoluir(2, x)
		j.comprar_nivel(2, x, 0)
	while true:
		await _espera(0.1)
		if p._festa:
			p._festa._fim()
		else:
			break
	await _espera(3.0)
	await _foto("12-roupas-grau5")
	j.relogio = 59.5
	await _espera(1.2)
	await _foto("13-resumo-domingo")
	p._janela.voltar()
	await _espera(1.0)
	await _foto("14-segunda")
	p._abrir_ajustes()
	await _espera(0.3)
	await _foto("15-ajustes")
	p._janela.fechar()
	for x in Dados.PARTES:
		j.bancas[0].partes[x].nivel = 100
	p.rua.ir_para(0)
	p._selecionou(0)
	await _espera(0.5)
	p.painel.evoluir.emit("banca")
	await _espera(0.4)
	await _foto("16-previa-evoluir")
	p._janela.fechar()
	p.painel.evoluir.emit("repositor")
	await _espera(0.4)
	await _foto("17-previa-repositor")
	quit()
