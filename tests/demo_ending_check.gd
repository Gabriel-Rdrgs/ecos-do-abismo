extends SceneTree

## Fim da demonstração (DemoEnding + CreditsScreen por cima do jogo). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/demo_ending_check.gd
## Confere: a visão das Cavernas acaba -> o jogo para, o letreiro e os créditos passam -> Esc devolve o jogador ao mesmo
## lugar, com o som da sala; a rolagem inteira também devolve; sem a visão, nada abre.

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.demo_ending_check_bak"
const ROOM := "res://scenes/world/cavernas/cavernas_07_coracao.tscn"

var fails := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec, true).timeout

func _press(action: StringName) -> void:
	for down in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = down
		Input.parse_input_event(ev)
		await process_frame

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	var audio: Node = root.get_node("AudioManager")
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("SaveManager").set("current_slot", 1)
	gm.call("new_game")
	gm.call("set_flag", "cristal_vivo_vencido")
	change_scene_to_file(ROOM)
	await wait(1.5)
	var room := current_scene
	var p: Node2D = gm.call("current_player")
	var at := p.global_position
	var ambience: StringName = audio.call("ambience_id")
	check(_layer(room) == null and not paused, "Sem a visão, nada abre")

	room.get_node("Visao").emit_signal("vision_finished")
	await wait(0.6)
	check(not paused, "Depois da visão, o jogo volta por um instante")
	await wait(1.2)
	var layer := _layer(room)
	check(layer != null and paused, "O letreiro abre com o jogo parado")
	if layer == null:
		quit(1)
		return
	await wait(2.6)
	var texts := ""
	for label: Label in layer.find_children("*", "Label", true, false):
		texts += label.text + "\n"
	check(texts.contains("Fim da demonstração") and texts.contains("Gabriel Rodrigues"), "Letreiro de fim e créditos")
	check(texts.contains("você volta ao jogo"), "O letreiro avisa que o jogo continua")
	await _press(&"ui_cancel")
	await wait(1.1)
	check(not paused, "Esc: o jogo volta")
	await wait(1.6)
	check(_layer(room) == null and current_scene == room, "Mesma sala, sem a tela de créditos")
	check(p.global_position.distance_to(at) < 4.0 and not bool(p.get("is_dead")), "O jogador está no mesmo lugar")
	check(audio.call("ambience_id") == ambience, "O som da sala volta")
	check(FileAccess.file_exists(SAVE), "O jogo foi salvo antes")

	var screen: Node = (load("res://scripts/ui/credits_screen.gd") as GDScript).call("open_over_game", room)
	screen.set("scroll_speed", 9000.0)
	await wait(4.2)
	await _press(&"ui_accept") # passa o letreiro
	await wait(11.5)
	check(_layer(room) == null and not paused and current_scene == room, "Créditos até o fim: volta sozinho ao jogo")

	root.get_node("SaveManager").call("delete_save")
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _layer(room: Node) -> CanvasLayer:
	for child: Node in room.get_children():
		if child is CanvasLayer and child.name.begins_with("TelaDeCreditos"):
			return child as CanvasLayer
	return null
