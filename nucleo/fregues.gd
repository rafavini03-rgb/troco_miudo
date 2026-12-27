class_name Fregues
extends RefCounted
## Um freguês com um pedido real. A cena só desenha o que está aqui.

enum { CHEGANDO, ESPERANDO, ATENDIDO, INDO_AO_CAIXA, NO_CAIXA, PAGANDO }

var id: int
var banca: int
var produto: int
var quantidade: float
var aparencia: int
var estado := CHEGANDO
var tempo := 0.0      ## no estado atual
var espera := 0.0     ## desde que entrou na fila
var sem_produto := 0.0
var levou := false    ## já está com a sacola
