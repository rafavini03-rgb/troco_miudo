class_name Grana
extends RefCounted
## Dinheiro inteiro e exato, sem limite de tamanho. Guarda blocos de 9 dígitos,
## do menor para o maior. Nenhuma operação altera o objeto original.

const BASE := 1000000000
const SUFIXOS: Array[String] = ["", "K", "M", "B", "T"]

var _p := PackedInt64Array()


static func de_int(valor: int) -> Grana:
	assert(valor >= 0)
	var g := Grana.new()
	while valor > 0:
		g._p.append(valor % BASE)
		@warning_ignore("integer_division")
		valor = valor / BASE
	return g


## Converte um decimal arredondado para inteiro.
static func de_float(valor: float) -> Grana:
	valor = maxf(0.0, roundf(valor))
	assert(is_finite(valor))
	if valor < 9.0e15:
		return de_int(int(valor))
	var g := Grana.new()
	while valor >= 1.0:
		var resto := fmod(valor, float(BASE))
		g._p.append(int(resto))
		valor = roundf((valor - resto) / float(BASE))
	return g


## Lê o que [method texto] escreveu. Texto estranho vira nulo.
static func de_texto(t: String) -> Grana:
	if t.is_empty() or t.length() > 400:
		return null
	for c in t:
		if c < "0" or c > "9":
			return null
	var g := Grana.new()
	var fim := t.length()
	while fim > 0:
		var ini := maxi(0, fim - 9)
		g._p.append(t.substr(ini, fim - ini).to_int())
		fim = ini
	g._aparar()
	return g


func _aparar() -> void:
	while not _p.is_empty() and _p[_p.size() - 1] == 0:
		_p.remove_at(_p.size() - 1)


func texto() -> String:
	if _p.is_empty():
		return "0"
	var t := str(_p[_p.size() - 1])
	for i in range(_p.size() - 2, -1, -1):
		t += str(_p[i]).pad_zeros(9)
	return t


func zero() -> bool:
	return _p.is_empty()


func mais(o: Grana) -> Grana:
	var g := Grana.new()
	var sobe := 0
	for i in maxi(_p.size(), o._p.size()):
		var s := sobe
		if i < _p.size():
			s += _p[i]
		if i < o._p.size():
			s += o._p[i]
		g._p.append(s % BASE)
		sobe = 1 if s >= BASE else 0
	if sobe:
		g._p.append(1)
	return g


## Só vale quando este valor é maior ou igual ao outro.
func menos(o: Grana) -> Grana:
	assert(comparar(o) >= 0)
	var g := Grana.new()
	var desce := 0
	for i in _p.size():
		var s := _p[i] - desce - (o._p[i] if i < o._p.size() else 0)
		desce = 1 if s < 0 else 0
		g._p.append(s + BASE if s < 0 else s)
	g._aparar()
	return g


func comparar(o: Grana) -> int:
	if _p.size() != o._p.size():
		return 1 if _p.size() > o._p.size() else -1
	for i in range(_p.size() - 1, -1, -1):
		if _p[i] != o._p[i]:
			return 1 if _p[i] > o._p[i] else -1
	return 0


func paga(custo: Grana) -> bool:
	return comparar(custo) >= 0


func aproximado() -> float:
	var v := 0.0
	for i in range(_p.size() - 1, -1, -1):
		v = v * BASE + _p[i]
	return v


## 1234 vira 1,23K. Depois de T vêm aa, ab, ac... Saldos são cortados e preços
## (teto) arredondados para cima, para nunca prometer mais do que se tem.
func curto(teto := false) -> String:
	var t := texto()
	if t.length() <= 3:
		return t
	if teto:
		var corta := t.length() - 3
		if t.substr(3).strip_edges().replace("0", "") != "":
			t = str(t.substr(0, 3).to_int() + 1) + "0".repeat(corta)
	@warning_ignore("integer_division")
	var grupo := (t.length() - 1) / 3
	var inteiros := t.length() - grupo * 3
	var resto := t.substr(inteiros, 3 - inteiros).rstrip("0")
	return t.substr(0, inteiros) + ("," + resto if resto != "" else "") + sufixo(grupo)


static func sufixo(grupo: int) -> String:
	if grupo < SUFIXOS.size():
		return SUFIXOS[grupo]
	var n := grupo - SUFIXOS.size()
	@warning_ignore("integer_division")
	return String.chr(97 + (n / 26) % 26) + String.chr(97 + n % 26)


## Quantidade com no máximo três caracteres antes do sufixo, para os balões.
static func redondo(valor: float) -> String:
	var t := unidades(valor)
	var virgula := t.find(",")
	if virgula < 0:
		return t
	var fim := virgula + 1
	while t[fim] >= "0" and t[fim] <= "9":
		fim += 1
	return t.substr(0, virgula) + ("" if virgula > 1 else t.substr(virgula, 2)) + t.substr(fim)


## Atalho para quantidades de mercadoria.
static func unidades(valor: float) -> String:
	return de_float(floorf(valor)).curto()
