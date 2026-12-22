extends "res://tests/boss_run_check.gd"

## Teste automático da Âncora escondida da Vila (diretrizes HK, 1.25; dev, 22/12). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/hidden_anchor_check.gd
## Um robô entra na Capela (V3), sobe a torre, quebra a parede rachada, descansa no refúgio e sai para a Ponte; a
## parede continua aberta depois; a corrida dela até o Carrasco fica na faixa das diretrizes, seção 7.

const CLIMB := [
	["walk", 2],
	["hop", "", 17, 0, 3, "beiral 1"],
	["hop", "", 14, 0, 3, "beiral 2"],
	["hop", "", 11, 0, 3, "beiral 3"],
	["hop", "", 8, 0, 3, "beiral 4"],
	["edge", 3],
	["hop", "move_right", 5, 6, 17, "câmara do sino"],
	["walk", 14],
	["got", "FragmentoDeMemoria1", "Fragmento de Memória"],
]
const LEAVE := [
	["ledge", 6],
	["hop", "move_left", 8, 0, 3, "volta ao beiral 4"],
	["exit", "move_left", "vila_05_ponte.tscn"],
]
const RUN := [
	["walk", 5],
	["land", 20, 3, 8, "desce da torre"],
	["exit", "move_right", "vila_02_ruas.tscn"],
	["use", "Exits/PortaDoColetor", "Entrar", "vila_04_porao.tscn"],
	["land", 5, 64, 69, "patamar da escada"],
	["walk", 56],
	["land", 20, 54, 59, "antessala"],
	["walk", 48],
]

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _refuge()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _refuge() -> void:
	var gm := root.get_node("GameManager")
	await _enter_at(VILA + "vila_03_capela.tscn", "porta_dir")
	if not await _route("Capela", CLIMB):
		return
	var terrain: TileMapLayer = current_scene.get_node("Terrain")
	check(terrain.get_cell_source_id(Vector2i(18, 3)) != -1, "a parede rachada fecha o refúgio")
	if not await _route("Capela", [["walk", 17], ["strike", "move_right", 3], ["walk", 23]]):
		return
	check(terrain.get_cell_source_id(Vector2i(18, 3)) == -1, "três golpes abrem a parede")
	await _tap("interact")
	await _wait(1.5)
	check(str(gm.get("respawn_scene")).ends_with("vila_03_capela.tscn"), "descansar no refúgio: renasce na Capela")
	for i in 100: # a Âncora acende, o letreiro passa e só então o menu abre (o jogo pausa)
		if paused:
			break
		await _wait(0.1)
	check(paused, "o menu da Âncora abre")
	await _wait(0.5)
	get_first_node_in_group("rest_menu").call("close")
	await _wait(1.5)
	await _route("Refúgio", LEAVE)
	await _timed("Vila: Âncora escondida -> Carrasco", VILA + "vila_03_capela.tscn", RUN)
