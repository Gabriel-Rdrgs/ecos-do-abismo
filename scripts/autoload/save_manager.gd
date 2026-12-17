extends Node

## Lê e grava o save em disco (JSON). Só faz entrada/saída de arquivo:
## o QUE vai no save é decidido pelo GameManager (_build_save_data / _apply_pending_save).
##
## O arquivo fica em user://saves/save_01.json. No Windows, user:// é
## %APPDATA%/Godot/app_userdata/Ecos do Abismo/ (no editor: Projeto > Abrir pasta de dados do usuário).

const SAVE_DIR: String = "user://saves"
const SAVE_PATH: String = "user://saves/save_01.json"
const TEMP_PATH: String = "user://saves/save_01.tmp"
## Mude quando o formato do save mudar.
## 2: "eco" passou a ser o eco carregado (antes era a mana).
## 3: consumíveis e Âmbar de Colosso saíram do player para "inventory" (autoload Inventory).
const SAVE_VERSION: int = 3
## Saves a partir desta versão ainda abrem (o GameManager converte: ver _load_save_state).
const OLDEST_LOADABLE_VERSION: int = 2

## Grava primeiro num arquivo temporário e só depois troca pelo definitivo:
## se o jogo fechar no meio da escrita, o save antigo continua inteiro.
func save_game(data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	data["version"] = SAVE_VERSION
	data["saved_at"] = int(Time.get_unix_time_from_system())

	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("[SaveManager] Não consegui gravar o save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	var error := DirAccess.rename_absolute(TEMP_PATH, SAVE_PATH)
	if error != OK:
		push_warning("[SaveManager] Não consegui trocar o save: %s" % error_string(error))
		return false
	return true

## Devolve o save, ou {} se não houver save ou se ele estiver estragado.
func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_warning("[SaveManager] Save corrompido, ignorando: %s" % SAVE_PATH)
		return {}
	var data := parsed as Dictionary
	var version := int(data.get("version", 0))
	if version < OLDEST_LOADABLE_VERSION or version > SAVE_VERSION:
		push_warning("[SaveManager] Save de outra versão (%s), ignorando." % str(data.get("version")))
		return {}
	if not ResourceLoader.exists(str(data.get("scene", ""))):
		push_warning("[SaveManager] A fase do save não existe mais: %s" % str(data.get("scene")))
		return {}
	return data

func has_save() -> bool:
	return not load_game().is_empty()

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
