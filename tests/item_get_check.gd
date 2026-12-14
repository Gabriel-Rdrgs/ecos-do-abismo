extends SceneTree

## Teste automático das cerimônias de coleta, sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/item_get_check.gd
## Veio de Âmbar (sala 7): o jogo pausa, o âmbar entra no player, a lasca máxima sobe e o jogo volta.
## Dash (sala 6): depois do âmbar subir, abre a tela "Nova habilidade" (jogo pausado); antes do tempo
## mínimo, J não fecha; depois fecha e o jogo volta, com a habilidade ganha.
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
	await create_timer(sec).timeout # conta mesmo com o jogo pausado

func _initialize() -> void:
	_run.call_deferred()

func _press_attack() -> void:
	var ev := InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventAction.new()
	up.action = "attack"
	Input.parse_input_event(up)

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()

	# Veio de Âmbar
	change_scene_to_file(DIR + "ruinas_07_ancora_colosso.tscn")
	await wait(0.8)
	var p: Node2D = current_scene.get_node("Player")
	var vein: Node2D = current_scene.get_node("Items/VeioDeAmbar")
	var max0: int = p.get("amber").get("max_shards")
	p.global_position = vein.global_position
	await wait(0.2)
	check(paused, "âmbar: o jogo pausa na cerimônia")
	check(int(p.get("amber").get("max_shards")) == max0, "âmbar: a lasca só conta quando ele entra no player")
	await wait(2.2)
	check(not paused, "âmbar: o jogo volta sozinho")
	check(int(p.get("amber").get("max_shards")) == max0 + 1, "âmbar: +1 lasca máxima (%d → %d)" % [max0, int(p.get("amber").get("max_shards"))])
	check(not is_instance_valid(vein), "âmbar: o veio some")

	# Dash
	change_scene_to_file(DIR + "ruinas_06_galeria.tscn")
	await wait(0.8)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var item: Node2D = current_scene.get_node("Items/DashColossoVeloz")
	p.global_position = item.global_position
	await wait(0.2)
	check(bool(p.get("abilities").call("has", &"dash")), "dash: habilidade ganha ao tocar")
	await wait(2.0)
	var screen: Node = null
	for n: Node in current_scene.get_children():
		if n.get_class() == "CanvasLayer" and n.has_signal("closed") and n.has_method("close"):
			screen = n
	check(screen != null, "dash: abre a tela de nova habilidade")
	check(paused, "dash: jogo pausado na tela")
	await _press_attack()
	await wait(0.6)
	check(is_instance_valid(screen) and paused, "dash: J antes do tempo mínimo não fecha")
	await wait(2.0)
	await _press_attack()
	await wait(1.2)
	check(not is_instance_valid(screen), "dash: J fecha a tela depois do tempo mínimo")
	check(not paused, "dash: o jogo volta")
	p = current_scene.get_node("Player")
	check(bool(p.get("abilities").call("has", &"dash")), "dash: continua com a habilidade depois da tela")

	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)
