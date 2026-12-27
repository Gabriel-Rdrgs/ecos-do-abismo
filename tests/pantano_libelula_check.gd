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
	var far: Node2D = (load(BUG) as PackedScene).instantiate()
	far.position = p.global_position + Vector2(520, -90)
	current_scene.add_child(far)
	await create_timer(0.2).timeout
	var start: Vector2 = far.global_position
	var prev_vel: Vector2 = far.velocity
	var worst_jump := 0.0
	var slowest := 999.0
	for _i in 16:
		await create_timer(0.07).timeout
		worst_jump = maxf(worst_jump, prev_vel.distance_to(far.velocity))
		slowest = minf(slowest, far.velocity.length())
		prev_vel = far.velocity
	var flew: float = start.distance_to(far.global_position)
	check(flew > 36.0, "longe do jogador, ela continua voando em volta de casa (andou %.0f px)" % flew)
	check(int(far.get("ai_state")) == 0, "longe, ela não entra no aviso")
	check(worst_jump < 48.0, "a velocidade muda aos poucos, sem salto (pior %.0f)" % worst_jump)
	check(slowest > 18.0, "no passeio ela não para no ar (mínimo %.0f px/s)" % slowest)
	far.queue_free()

	var bug: Node = (load(BUG) as PackedScene).instantiate()
	bug.position = p.global_position + Vector2(48, -8)
	current_scene.add_child(bug)
	await create_timer(0.2).timeout
	check(int(bug.get("ai_state")) == 1, "perto do jogador, a libélula entra no aviso")
	var hp_before: int = int(p.get("current_hp"))
	await create_timer(0.7).timeout
	check(int(bug.get("ai_state")) == 2, "depois do aviso, ela mergulha")
	var lowest: float = bug.global_position.y
	for _j in 8:
		await create_timer(0.06).timeout
		lowest = maxf(lowest, bug.global_position.y)
	var dealt: int = hp_before - int(p.get("current_hp"))
	check(dealt == 77, "o mergulho tira o golpe comum da F2, 77 (tirou %d)" % dealt)
	check(lowest < p.global_position.y + 36.0, "o mergulho não atravessa o chão (desceu até %.0f)" % lowest)
	bug.queue_free()

	change_scene_to_file(CHARCO)
	await create_timer(0.4).timeout
	var found := 0
	for n in current_scene.get_node("Enemies").get_children():
		if str(n.name).begins_with("Libelula"):
			found += 1
	check(found == 1, "no Charco há uma libélula só, o primeiro encontro (%d)" % found)
	var marsh: Node2D = null
	for n in current_scene.get_node("Enemies").get_children():
		if str(n.name).begins_with("Libelula"):
			marsh = n
	var hero: Node2D = current_scene.get_node("Player")
	hero.set_physics_process(false)
	hero.global_position = Vector2(marsh.global_position.x - 36.0, 495.0)
	var deep := marsh.global_position.y
	for _k in 28:
		await create_timer(0.08).timeout
		deep = maxf(deep, marsh.global_position.y)
	check(deep < 523.0, "no Charco o mergulho sobe antes de afundar no lodo (desceu até %.0f)" % deep)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
