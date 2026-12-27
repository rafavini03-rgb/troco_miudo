class_name Salvamento
extends RefCounted
## Grava em um arquivo temporário e só então troca, guardando a cópia anterior.

const ARQUIVO := "user://feira.json"


static func gravar(jogo: Jogo, caminho := ARQUIVO) -> bool:
	var novo := caminho + ".novo"
	var f := FileAccess.open(novo, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(jogo.para_dicionario()))
	f.flush()
	var bem := f.get_error() == OK
	f.close()
	if not bem:
		return false
	if FileAccess.file_exists(caminho):
		DirAccess.rename_absolute(caminho, caminho + ".antigo")
	return DirAccess.rename_absolute(novo, caminho) == OK


## Tenta o arquivo atual, o que estava sendo gravado e a cópia anterior.
static func carregar(jogo: Jogo, caminho := ARQUIVO) -> bool:
	for c: String in [caminho, caminho + ".novo", caminho + ".antigo"]:
		if not FileAccess.file_exists(c):
			continue
		var leitor := JSON.new()
		if leitor.parse(FileAccess.get_file_as_string(c)) != OK or not leitor.data is Dictionary:
			continue
		if jogo.de_dicionario(leitor.data):
			return true
	return false


static func apagar(caminho := ARQUIVO) -> void:
	for c: String in [caminho, caminho + ".novo", caminho + ".antigo"]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
