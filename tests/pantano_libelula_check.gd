extends SceneTree

## Libélula do Brejo: aviso, mergulho com dano de comum da F2 (77) e o Charco com uma só, à vista.
##     godot --headless --path . -s res://tests/pantano_libelula_check.gd

const LEVEL := "res://scenes/world/test_level.tscn"
const BUG := "res://scenes/enemy/pantano_libelula.tscn"
const CHARCO := "res://scenes/world/pantano/pantano_02_charco.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	change_scene_to_file(LEVEL)
	await create_timer(1.2).timeout
	var p: Node2D = current_scene.get_node("Player")
	p.set_physics_process(false)
	var bug: Node = (load(BUG) as PackedScene).instantiate()
	bug.position = p.global_position + Vector2(48, -8)
	current_scene.add_child(bug)
	await create_timer(0.15).timeout
	check(int(bug.get("ai_state")) == 1, "perto do jogador, a libélula entra no aviso (asas param)")
	var hp_before: int = int(p.get("current_hp"))
	await create_timer(0.55).timeout
	check(int(bug.get("ai_state")) == 2, "depois do aviso, ela mergulha")
	await create_timer(0.4).timeout
	var dealt: int = hp_before - int(p.get("current_hp"))
	check(dealt == 77, "o mergulho tira o golpe comum da F2, 77 (tirou %d)" % dealt)
	bug.queue_free()

	change_scene_to_file(CHARCO)
	await create_timer(0.4).timeout
	var found := 0
	for n in current_scene.get_node("Enemies").get_children():
		if str(n.name).begins_with("Libelula"):
			found += 1
	check(found == 1, "no Charco há uma libélula só, o primeiro encontro (%d)" % found)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
