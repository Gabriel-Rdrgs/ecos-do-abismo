extends SceneTree

## Teste automático: inimigos morrem ao encostar no abismo (KillZone) ou nos espinhos.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/hazard_kill_check.gd
## Confere: um inimigo comum largado em cima dos espinhos morre; outro largado no abismo morre;
## a PogoBox dos espinhos não é confundida com inimigo; o chefe (immune_to_hazards) não morre.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const SPIKES := "res://scenes/world/spikes.tscn"
const KILL_ZONE := "res://scenes/world/kill_zone.tscn"
const ENEMY := "res://scenes/enemy/enemy_basic.tscn"
const BOSS := "res://scenes/enemy/boss_guardiao.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	var p: Node2D = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.3)
	var far := p.global_position + Vector2(-600, 0)

	# 1) espinhos longe do player; inimigo cai em cima deles
	var spikes: Node2D = load(SPIKES).instantiate()
	spikes.set("width_tiles", 4)
	current_scene.add_child(spikes)
	spikes.global_position = far
	var enemy: Node2D = load(ENEMY).instantiate()
	current_scene.add_child(enemy)
	enemy.global_position = far + Vector2(64, -60)
	await _wait_dead(enemy, 1.5)
	check(is_instance_valid(enemy) and bool(enemy.get("is_dead")), "inimigo morreu nos espinhos")
	check(is_instance_valid(enemy) and enemy.global_position.y < far.y + 16.0, "morreu em cima dos espinhos (não caiu em outro lugar)")
	check(spikes.get_node("PogoBox").is_in_group(&"pogo_obstacle"), "PogoBox continua lá (não foi tratada como inimigo)")

	# 2) abismo: KillZone solta no ar, inimigo cai dentro
	var zone: Area2D = load(KILL_ZONE).instantiate()
	zone.set("show_haze", false)
	current_scene.add_child(zone)
	zone.global_position = far + Vector2(0, -400)
	(zone.get_node("CollisionShape2D").shape as RectangleShape2D).size = Vector2(200, 100)
	check(zone.get_collision_mask_value(4), "abismo enxerga a Layer 8 (HurtBox dos inimigos)")
	var enemy2: Node2D = load(ENEMY).instantiate()
	current_scene.add_child(enemy2)
	enemy2.global_position = far + Vector2(0, -520)
	await _wait_dead(enemy2, 1.5)
	check(is_instance_valid(enemy2) and bool(enemy2.get("is_dead")), "inimigo morreu no abismo")

	# 3) chefe é imune
	var boss: Node2D = load(BOSS).instantiate()
	check(bool(boss.get("immune_to_hazards")), "chefe tem immune_to_hazards")
	current_scene.add_child(boss)
	boss.global_position = far + Vector2(0, -420)
	await wait(0.3)
	boss.call("die_by_hazard")
	check(not bool(boss.get("is_dead")), "chefe não morre no perigo")
	boss.queue_free()

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _wait_dead(enemy: Node, limit: float) -> void:
	var t := 0.0
	while t < limit and is_instance_valid(enemy) and not bool(enemy.get("is_dead")):
		await physics_frame
		t += 1.0 / 60.0
