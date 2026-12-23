extends SceneTree

## Teste automático das cerimônias de coleta, sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/item_get_check.gd
## Veio de Âmbar (sala 7): coleta comum, sem pausar; vira Âmbar de Colosso na bolsa (e no save).
## Queimar na Âncora (botão do menu): o âmbar sai da bolsa e vira +1 lasca máxima.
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

	# Veio de Âmbar: coleta comum (sem pausa) — vira Âmbar de Colosso na bolsa
	change_scene_to_file(DIR + "ruinas_07_ancora_colosso.tscn")
	await wait(0.8)
	var p: Node2D = current_scene.get_node("Player")
	var amber: Node = p.get("amber")
	var vein: Node2D = current_scene.get_node("Items/VeioDeAmbar")
	var max0: int = amber.get("max_shards")
	p.global_position = vein.global_position
	await wait(0.2)
	check(not paused, "âmbar: pegar não pausa o jogo")
	check(int(amber.get("raw")) == 1, "âmbar: vai para a bolsa como Âmbar de Colosso")
	check(int(amber.get("max_shards")) == max0, "âmbar: a lasca ainda não conta (só queimando na Âncora)")
	await wait(0.8)
	check(not is_instance_valid(vein), "âmbar: o veio some")
	var save: Dictionary = root.get_node("SaveManager").load_game()
	check(int(((save.get("inventory", {}) as Dictionary).get("counts", {}) as Dictionary).get("ambar_de_colosso", -1)) == 1,
		"âmbar: o save guarda o âmbar na bolsa (inventário)")

	# Queimar na Âncora: menu da Âncora, botão "Queimar âmbar"
	change_scene_to_file(DIR + "ruinas_06_galeria.tscn") # a Âncora fica na sala antes (22/12)
	await wait(0.8)
	p = current_scene.get_node("Player")
	amber = p.get("amber")
	p.global_position = (current_scene.get_node("Checkpoint") as Node2D).global_position + Vector2(0, -28)
	await wait(0.3)
	var menu: Node = current_scene.get_node("RestMenu")
	var anchor: Node2D = current_scene.get_node("Checkpoint")
	menu.call("open", p, anchor.global_position + Vector2(0, -49))
	await wait(0.6)
	var offer: Button = menu.get_node("Root/Main/OfferButton")
	check(offer.visible, "Âncora: aparece \"Queimar âmbar\" com âmbar na bolsa")
	offer.pressed.emit()
	await wait(0.3)
	check(paused, "Âncora: jogo continua pausado enquanto queima")
	await wait(2.0)
	check(int(amber.get("raw")) == 0, "Âncora: o âmbar saiu da bolsa")
	check(int(amber.get("max_shards")) == max0 + 1, "Âncora: +1 lasca máxima (%d → %d)" % [max0, int(amber.get("max_shards"))])
	check(not offer.visible, "Âncora: sem âmbar, o botão some")
	menu.call("close")
	await wait(0.6)
	check(not paused, "Âncora: levanta e o jogo volta")

	# Dash (na sala 9, depois do chefe)
	change_scene_to_file(DIR + "ruinas_09_visao.tscn")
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
