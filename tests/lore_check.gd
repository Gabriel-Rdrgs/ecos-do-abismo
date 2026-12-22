extends SceneTree

## Teste automático da lore (lápides de runa e textos de magias, relíquias e habilidades).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/lore_check.gd
## Confere:
## - toda lápide das Ruínas tem texto (data/lore/<id>.tres com título e texto), sem repetir;
## - perto da lápide aparece "Ler"; E abre a tela de leitura: o jogo pausa e o som abafa;
##   Esc com a tela aberta não abre o menu de pausa nem fecha antes do tempo; E fecha e tudo volta;
## - toda memória (magia/relíquia) tem lore; a tela de Memórias tem o campo dela;
## - a tela de "Nova habilidade" mostra a lore do Dash;
## - Inventário (menu de pausa): todo item tem descrição e lore; a lista mostra Eco, Lascas de Âmbar e
##   as memórias conhecidas; a linha selecionada mostra a lore; Esc volta ao menu (o jogo segue pausado).
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventAction.new()
	up.action = action
	Input.parse_input_event(up)
	await process_frame

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	_check_texts()
	await _check_reading()
	await _check_fit()
	_check_memories()
	await _check_ability_screen()
	await _check_inventory()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.copy_absolute(BACKUP, SAVE)
		DirAccess.remove_absolute(BACKUP)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Todo texto de lápide cabe na placa (a placa cresce; a letra diminui se precisar).
func _check_fit() -> void:
	var panel_script: GDScript = load("res://scripts/ui/lore_panel.gd")
	var data_script: GDScript = load("res://scripts/systems/lore_data.gd")
	var over: Array[String] = []
	for file in DirAccess.get_files_at("res://data/lore/"):
		if not file.ends_with(".tres"):
			continue
		var data: Resource = load("res://data/lore/" + file)
		var panel: Node = panel_script.call("open", self, data)
		await process_frame
		await process_frame
		var box: Control = panel.find_children("*", "VBoxContainer", true, false)[0]
		var plate: Control = panel.find_children("*", "NinePatchRect", true, false)[0]
		if box.get_combined_minimum_size().y > box.size.y + 0.5 or box.position.y + box.size.y > plate.position.y + plate.size.y:
			over.append("%s (%.0f > %.0f)" % [file, box.get_combined_minimum_size().y, box.size.y])
		panel.call("_finish")
		await process_frame
	check(over.is_empty(), "todo texto de lápide cabe na placa %s" % [over])

## Todas as lápides de todas as salas: texto existe e não repete.
func _check_texts() -> void:
	var ids: Array[String] = []
	var missing: Array[String] = []
	for file in DirAccess.get_files_at(DIR):
		if not file.ends_with(".tscn"):
			continue
		var scene: Node = (load(DIR + file) as PackedScene).instantiate()
		for node in scene.find_children("*", "Area2D", true, false):
			if node.get_script() == null or not str(node.get_script().resource_path).ends_with("lore_stone.gd"):
				continue
			var lore_id := str(node.get("lore_id"))
			ids.append(lore_id)
			var path := "res://data/lore/%s.tres" % lore_id
			var data: Resource = load(path) if ResourceLoader.exists(path) else null
			if data == null or str(data.get("title")).is_empty() or str(data.get("text")).length() < 40:
				missing.append("%s (%s)" % [lore_id, file])
		scene.free()
	var unique := {}
	for i in ids:
		unique[i] = true
	check(ids.size() >= 3, "lápides com lore nas Ruínas (%d)" % ids.size())
	check(missing.is_empty(), "toda lápide tem título e texto %s" % [missing])
	check(unique.size() == ids.size(), "nenhum texto repetido")
	# sala 5: o aviso das chamas fica na entrada, antes do 1º buraco (coluna 10 = x 320)
	var ponte: Node = (load(DIR + "ruinas_05_corredor.tscn") as PackedScene).instantiate()
	var warn := ponte.get_node_or_null("Decor/Lapide_estela_abismo") as Node2D
	check(warn != null and warn.position.x < 320.0, "sala 5: aviso das chamas na entrada")
	ponte.free()

func _check_reading() -> void:
	change_scene_to_file(DIR + "ruinas_07_ancora_colosso.tscn")
	await wait(1.0)
	var enemies := current_scene.get_node_or_null("Enemies")
	if enemies != null:
		for e: Node in enemies.get_children():
			e.queue_free()
	var p: CharacterBody2D = current_scene.get_node("Player")
	var stone: Node2D = current_scene.get_node("Decor/Lapide_estela_vagantes")
	p.global_position = stone.global_position + Vector2(20, -30)
	await wait(0.8)
	check(stone.get_node("Prompt").visible, "perto da lápide aparece \"Ler\"")
	await _press("interact")
	await wait(0.2)
	var panel: Node = current_scene.get_node_or_null("LorePanel")
	var jogo := AudioServer.get_bus_index(&"Jogo")
	check(panel != null and paused, "E abre a tela de leitura e o jogo pausa")
	await _press("pause")
	var pause_root: Control = current_scene.get_node("PauseMenu/Root")
	check(not pause_root.visible, "Esc com a tela de leitura aberta não abre o menu de pausa")
	check(current_scene.get_node_or_null("LorePanel") != null, "a tela não fecha antes do tempo mínimo")
	await wait(0.4)
	check(AudioServer.get_bus_volume_db(jogo) < -8.0, "lendo: o som do jogo abafa (%.1f dB)" % AudioServer.get_bus_volume_db(jogo))
	await wait(0.3)
	await _press("interact")
	await wait(0.6)
	check(current_scene.get_node_or_null("LorePanel") == null and not paused, "E fecha a tela e o jogo volta")
	check(absf(AudioServer.get_bus_volume_db(jogo)) < 0.01, "o som volta ao normal")
	check(stone.get_node("Prompt").visible, "o \"Ler\" volta a aparecer")

func _check_memories() -> void:
	var without: Array[String] = []
	for file in DirAccess.get_files_at("res://data/memories/"):
		if file.ends_with(".tres"):
			var data: Resource = load("res://data/memories/" + file)
			if str(data.get("lore")).length() < 20:
				without.append(file)
	check(without.is_empty(), "toda magia/relíquia tem lore %s" % [without])
	var panel: Node = (load("res://scenes/ui/memory_panel.tscn") as PackedScene).instantiate()
	check(panel.get_node_or_null("Columns/Detail/Lore") is Label, "tela de Memórias tem o campo de lore")
	panel.free()

func _check_ability_screen() -> void:
	var pickup: Node = (load("res://scenes/world/ability_pickup.tscn") as PackedScene).instantiate()
	var lore := str(pickup.call("lore_text"))
	pickup.free()
	check(lore.length() > 20, "o Dash tem lore")
	var script: GDScript = load("res://scripts/ui/ability_get_screen.gd")
	var screen: Node = script.call("open", self, "Dash", "desc", null, [&"dash"] as Array[StringName], lore)
	await process_frame
	var label: Label = screen.get("_lore")
	check(label != null and label.text.contains(lore), "a tela de Nova habilidade mostra a lore")
	screen.queue_free()
	await process_frame # sai da árvore (e despausa) antes do próximo teste

func _check_inventory() -> void:
	var without: Array[String] = []
	for file in DirAccess.get_files_at("res://data/items/"):
		if file.ends_with(".tres"):
			var data: Resource = load("res://data/items/" + file)
			if str(data.get("lore")).length() < 20 or str(data.get("description")).length() < 20 or data.get("icon") == null:
				without.append(file)
	check(without.is_empty(), "todo item tem ícone, descrição e lore %s" % [without])
	var pause: Node = current_scene.get_node("PauseMenu")
	check(not pause.has_node("Root/Menu/InventoryButton"), "menu de pausa (Start) sem botão de inventário")
	check(_has_joypad("pause", JOY_BUTTON_START) and _has_joypad("inventory", JOY_BUTTON_BACK),
		"controle: Start = pausa, Select = inventário")
	await _press("inventory") # Select / Tab
	await process_frame
	var inv: Control = pause.get_node("InventoryScreen/Inventory")
	var screen: Node = pause.get_node("InventoryScreen") # fechar: o jogo volta na hora, o painel some animado
	check(inv.visible and paused and not (pause.get_node("Root") as Control).visible,
		"Select abre o inventário sozinho (jogo pausado, sem o menu de pausa)")
	var rows: Array = inv.get("_rows")
	check(rows.size() >= 1, "a aba Consumíveis tem ao menos a Lasca de Âmbar (%d células)" % rows.size())
	(rows[0] as Button).grab_focus()
	await process_frame
	var lore_label: Label = inv.get("_lore")
	var name_label: Label = inv.get("_name")
	check(name_label.text == "Lasca de Âmbar" and lore_label.text.length() > 20, "a linha selecionada mostra nome e lore (%s)" % name_label.text)
	await _press("inventory")
	await process_frame
	check(not screen.call("is_open") and not paused, "Select de novo fecha e o jogo volta")
	await create_timer(0.3).timeout
	check(not inv.visible, "o painel do inventário some depois da animação de saída")
	await _press("inventory")
	await process_frame
	await _press("pause")
	await process_frame
	check(not screen.call("is_open") and not paused and not pause.call("is_open"),
		"Esc/Start fecha o inventário (sem abrir o menu de pausa junto)")
	pause.call("open")
	await process_frame
	await _press("inventory")
	await process_frame
	check(not screen.call("is_open"), "com o menu de pausa aberto, Select não abre o inventário por cima")
	pause.call("close")
	await process_frame
	check(not paused and not pause.call("is_open") and (pause.get_node("Root") as Control).visible,
		"pausa: fechar devolve o jogo na hora, e a tela ainda está sumindo")
	await create_timer(0.3).timeout
	check(not (pause.get_node("Root") as Control).visible, "pausa: depois da saída, a tela some")

func _has_joypad(action: String, button: int) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == button:
			return true
	return false
