extends SceneTree

## Teste automático da tela de créditos e do fim do level 1.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/credits_check.gd
## Confere:
## - o texto tem o autor e o crédito obrigatório da música CC-BY ("Ruinous Laments", el-corleo);
## - título: o botão "Créditos" abre a tela de créditos; os nomes sobem; Esc volta ao título;
## - a rolagem chega ao fim, mostra "Obrigado por jogar." e volta sozinha ao título;
## - sala 9: a passagem da direita está aberta; andando por ela, o jogo salva, escurece e abre os
##   créditos de fim de level (com o letreiro "Fim da demonstração").
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const TITLE := "res://scenes/ui/title_screen.tscn"
const CREDITS := "res://scenes/ui/credits_screen.tscn"
const ENDING := "res://scenes/ui/credits_ending.tscn"
const ROOM9 := "res://scenes/world/ruinas/ruinas_09_visao.tscn"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec, true).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	_check_text()
	await _check_from_title()
	await _check_roll_end()
	await _check_demo_end()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _scene_path() -> String:
	return current_scene.scene_file_path if current_scene != null else ""

func _press(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)

func _check_text() -> void:
	var data: Script = load("res://scripts/ui/credits_data.gd")
	var all := ""
	for entry: Array in data.get_script_constant_map()["LINES"]:
		all += str(entry[1]) + "\n"
	check(all.contains("Gabriel Rodrigues"), "Créditos: autor")
	check(all.contains("Ruinous Laments") and all.contains("el-corleo") and all.contains("CC-BY"),
		"Créditos: música CC-BY com título, autor e licença")
	check(all.contains("Laments of the War") and all.contains("Godot"), "Créditos: outra música e a engine")

func _check_from_title() -> void:
	change_scene_to_file(TITLE)
	await wait(1.2)
	var button: Button = current_scene.get_node_or_null("Menu/CreditsButton")
	check(button != null and button.visible, "Título: tem o botão Créditos")
	if button == null:
		return
	button.pressed.emit()
	await wait(1.2)
	check(_scene_path() == CREDITS, "Título: Créditos abre a tela de créditos (%s)" % _scene_path())
	await wait(1.5)
	var cs := current_scene
	check(bool(cs.call("is_rolling")), "Créditos: os nomes estão subindo")
	var roll: Control = null
	for child: Node in cs.get_children():
		if child is VBoxContainer:
			roll = child
	var y0 := roll.position.y if roll != null else 0.0
	await wait(1.0)
	check(roll != null and roll.position.y < y0 - 20.0, "Créditos: a rolagem anda (%.0f -> %.0f)" % [y0, roll.position.y if roll else 0.0])
	await _press(&"ui_cancel")
	await wait(1.4)
	check(_scene_path() == TITLE, "Créditos: Esc volta ao título")

func _check_roll_end() -> void:
	change_scene_to_file(CREDITS)
	await wait(0.2)
	current_scene.set("scroll_speed", 6000.0)
	await wait(4.0)
	var thanks_seen := false
	for child: Node in current_scene.get_children():
		if child is Label and (child as Label).text.begins_with("Obrigado") and (child as Label).modulate.a > 0.5:
			thanks_seen = true
	check(thanks_seen, "Créditos: no fim aparece \"Obrigado por jogar.\"")
	await wait(6.0)
	check(_scene_path() == TITLE, "Créditos: depois volta sozinho ao título")

func _check_demo_end() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", &"porta_esq")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(ROOM9)
	await wait(1.5)
	var exit: Node2D = current_scene.get_node_or_null("Exits/FimDaDemo")
	check(exit != null, "Sala 9: tem a saída de fim do level")
	if exit == null:
		return
	var vision := current_scene.get_node_or_null("Visao")
	if vision != null:
		vision.free() # a visão já é testada em cutscene_check
	var p: Node2D = current_scene.get_node("Player")
	p.global_position.x = exit.global_position.x - 260.0
	Input.action_press("move_right")
	for i in 300:
		await physics_frame
		if bool(exit.call("has_started")):
			break
	Input.action_release("move_right")
	check(bool(exit.call("has_started")), "Sala 9: a passagem da direita está aberta e leva ao fim")
	check(FileAccess.file_exists(SAVE), "Sala 9: o progresso é salvo ao sair")
	await wait(2.8)
	check(_scene_path() == ENDING, "Fim: abre os créditos de fim de level (%s)" % _scene_path())
	if _scene_path() == ENDING:
		check(bool(current_scene.get("ending")), "Fim: com o letreiro \"Fim da demonstração\"")
		check(not bool(current_scene.call("is_rolling")), "Fim: o letreiro vem antes da rolagem")
		await wait(7.5)
		check(bool(current_scene.call("is_rolling")), "Fim: depois do letreiro os nomes sobem")
