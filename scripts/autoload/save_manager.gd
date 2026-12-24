extends Node

## Lê e grava saves em disco (JSON) com suporte a múltiplos slots (1..MAX_SLOTS).
## Só faz entrada/saída de arquivo: o QUE vai no save é decidido pelo GameManager.
##
## Os arquivos ficam em user://saves/save_01.json .. save_03.json (compatível com o save_01.json antigo).
## No Windows, user:// é %APPDATA%/Godot/app_userdata/Ecos do Abismo/.

const SAVE_DIR: String = "user://saves"
const SAVE_PATH: String = "user://saves/save_01.json" # compatibilidade com testes antigos (slot 1)
const MAX_SLOTS: int = 3
const LAST_SLOT_PATH: String = "user://saves/last_slot.txt"
## Mude quando o formato do save mudar.
## 2: "eco" passou a ser o eco carregado (antes era a mana).
## 3: consumíveis e Âmbar de Colosso saíram do player para "inventory" (autoload Inventory).
const SAVE_VERSION: int = 3
## Saves a partir desta versão ainda abrem (o GameManager converte: ver _load_save_state).
const OLDEST_LOADABLE_VERSION: int = 2

## Slot ativo (1..MAX_SLOTS). Padrão 1 para compatibilidade total com save_01.json e testes.
var current_slot: int = 1
## Sala aberta sozinha no editor (AreaTestStart): descansar ou morrer grava num arquivo à parte, nunca num save de verdade.
var sandbox: bool = false

func _ready() -> void:
	Lang.load_and_apply() # o 1º autoload: antes de qualquer texto aparecer
	_load_last_slot()

func set_slot(slot: int) -> void:
	current_slot = clampi(slot, 1, MAX_SLOTS)
	_save_last_slot()

func save_path(slot: int = -1) -> String:
	if sandbox:
		return SAVE_DIR + "/teste_de_sala.json"
	var s := current_slot if slot < 1 else clampi(slot, 1, MAX_SLOTS)
	return "%s/save_%02d.json" % [SAVE_DIR, s]

## Registro de jogo em texto (PlayLog.report), ao lado do save: é o arquivo que o testador manda para o dev.
func report_path(slot: int = -1) -> String:
	if sandbox:
		return SAVE_DIR + "/teste_de_sala.txt"
	var s := current_slot if slot < 1 else clampi(slot, 1, MAX_SLOTS)
	return "%s/relatorio_%02d.txt" % [SAVE_DIR, s]

func save_report(text: String, slot: int = -1) -> void:
	var file := FileAccess.open(report_path(slot), FileAccess.WRITE)
	if file == null:
		push_warning("[SaveManager] Não consegui gravar o relatório: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(text)
	file.close()

func _temp_path(slot: int) -> String:
	var s := clampi(slot, 1, MAX_SLOTS)
	return "%s/save_%02d.tmp" % [SAVE_DIR, s]

## Grava primeiro num arquivo temporário e só depois troca pelo definitivo:
## se o jogo fechar no meio da escrita, o save antigo continua inteiro.
func save_game(data: Dictionary, slot: int = -1) -> bool:
	var s := current_slot if slot < 1 else clampi(slot, 1, MAX_SLOTS)
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	data["version"] = SAVE_VERSION
	data["saved_at"] = int(Time.get_unix_time_from_system())

	var tmp := _temp_path(s)
	var dst := save_path(s)
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("[SaveManager] Não consegui gravar o save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	var error := DirAccess.rename_absolute(tmp, dst)
	if error != OK:
		push_warning("[SaveManager] Não consegui trocar o save: %s" % error_string(error))
		return false
	_save_last_slot()
	return true

## Devolve o save do slot ativo (ou do `slot` pedido), ou {} se não houver save ou estiver estragado.
func load_game(slot: int = -1) -> Dictionary:
	var path := save_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_warning("[SaveManager] Save corrompido, ignorando: %s" % path)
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

func has_save(slot: int = -1) -> bool:
	if slot >= 1:
		return not load_game(slot).is_empty()
	if not load_game(current_slot).is_empty():
		return true
	return has_any_save()

func has_any_save() -> bool:
	for s in range(1, MAX_SLOTS + 1):
		if not load_game(s).is_empty():
			return true
	return false

## Retorna o primeiro slot existente (preferindo current_slot se válido), ou 0 se nenhum existir.
func best_continue_slot() -> int:
	if not load_game(current_slot).is_empty():
		return current_slot
	for s in range(1, MAX_SLOTS + 1):
		if not load_game(s).is_empty():
			return s
	return 0

## Primeiro slot livre para Novo Jogo (ou 1 se todos estiverem ocupados).
func first_empty_slot() -> int:
	for s in range(1, MAX_SLOTS + 1):
		if load_game(s).is_empty():
			return s
	return 1

func delete_save(slot: int = -1) -> void:
	for path: String in [save_path(slot), report_path(slot)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

## Resumo leve de um slot para a tela de seleção (área, nível, eco, data).
func slot_summary(slot: int) -> Dictionary:
	var data := load_game(slot)
	if data.is_empty():
		return {"slot": slot, "exists": false}
	var scene := str(data.get("scene", ""))
	var area := LoadingScreen.area_label_for_scene(scene)
	if area.is_empty():
		area = "Ruínas Cinzentas"
	var pdata: Dictionary = data.get("player", {}) if data.get("player") is Dictionary else {}
	var eco := int(pdata.get("eco", 0))
	var level := 1
	if pdata.get("stats") is Dictionary:
		var st: Dictionary = pdata["stats"]
		var total_pts := int(st.get("vitality", 1)) + int(st.get("endurance", 1)) \
			+ int(st.get("strength", 1)) + int(st.get("attunement", 1))
		level = maxi(1, total_pts - 3)
	var saved_at := int(data.get("saved_at", 0))
	var log_data: Dictionary = data["play_log"] if data.get("play_log") is Dictionary else {}
	return {
		"slot": slot,
		"exists": true,
		"area": area,
		"level": level,
		"eco": eco,
		"saved_at": saved_at,
		"play_time": float(log_data.get("total", 0.0)), # 0 = save de antes do registro
	}

func _save_last_slot() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var f := FileAccess.open(LAST_SLOT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(str(current_slot))
		f.close()

func _load_last_slot() -> void:
	if not FileAccess.file_exists(LAST_SLOT_PATH):
		return
	var val := int(FileAccess.get_file_as_string(LAST_SLOT_PATH).strip_edges())
	if val >= 1 and val <= MAX_SLOTS:
		current_slot = val
