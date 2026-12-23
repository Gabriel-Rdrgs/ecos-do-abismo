extends "res://tests/hidden_anchor_check.gd"

## Atalho da ronda, na Ponte da Vila (V5). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/ronda_shortcut_check.gd
## O alçapão da guarita não abre pelo lado da Capela; o de perto da Vigília abre os dois, para sempre; e a corrida do
## refúgio da Capela até a Vigília cabe na faixa das diretrizes (seção 7).

const PONTE := VILA + "vila_05_ponte.tscn"
const HATCH_FLAG := "atalho_ronda"
const TO_VIGILIA := [
	["ledge", 6],
	["hop", "move_left", 8, 0, 3, "volta ao beiral 4"],
	["exit", "move_left", "vila_05_ponte.tscn"],
	["ledge", 282],
	["hop", "move_left", 9, 276, 279, "laje que cede"],
	["hop", "move_left", 9, 256, 272, "pouso do Vagante"],
	["walk", 257],
	["pogo_left", 252, true, 9, 234, 247, "pogo + dash sobre os espinhos"],
	["walk", 240],
	["use", "Exits/AlcapaoDaGuarita", "Descer", "vila_05_ponte.tscn"],
	["walk", 46],
]

var _p: Node2D

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _hatch()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _stand(c: int) -> void:
	_p = current_scene.get_node("Player")
	_p.global_position = Vector2(32.0 * c, 271.0)
	_p.set("velocity", Vector2.ZERO)
	await _wait(0.4)

func _hatch() -> void:
	var gm := root.get_node("GameManager")
	await _enter_at(PONTE, "porta_dir")
	await _stand(240)
	await _tap("interact")
	await _wait(1.2)
	check(not bool(gm.call("has_flag", HATCH_FLAG)) and _p.global_position.x > 7000.0, "pelo lado da Capela o alçapão não abre")
	await _stand(64)
	await _tap("interact")
	await _wait(0.3)
	check(bool(gm.call("has_flag", HATCH_FLAG)), "perto da Vigília: abre, e fica marcado na história")
	await _tap("interact")
	await _wait(2.0)
	_p = current_scene.get_node("Player")
	check(_p.global_position.x > 7000.0, "desce ali e sai perto da guarita")
	await _timed("Refúgio -> Vigília pela ronda", VILA + "vila_03_capela.tscn", TO_VIGILIA)

func _at_anchor(scene: String, with_dash: bool) -> void:
	await super._at_anchor(scene, with_dash)
	root.get_node("GameManager").call("set_flag", HATCH_FLAG)
	current_scene.get_node("ParedeRachada1").call("open_from", (current_scene.get_node("Player") as Node2D).global_position)
	await _wait(1.0)
