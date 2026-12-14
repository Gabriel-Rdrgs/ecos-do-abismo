extends SceneTree

## Teste automático dos golpes para cima/baixo e do pogo (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/directional_attack_check.gd
## Confere: W + ataque bate para cima; S + ataque no chão é golpe normal de lado;
## S + ataque no ar bate para baixo e, acertando o dummy, o player quica (pogo) uma vez só.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const DUMMY := "res://scenes/enemy/EnemyDummy.tscn"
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
	var p: Node = current_scene.get_node("Player")
	var combat: Node = p.get_node("Combat")
	var shape: CollisionShape2D = p.get_node("AttackArea/CollisionShape2D")
	await wait(0.5)
	check(p.is_on_floor(), "player começa no chão")

	# W + ataque: para cima
	Input.action_press("move_up")
	await _attack()
	check(combat.get("attack_direction") == Vector2i.UP, "W + ataque = golpe para cima")
	check(shape.position.y < -30.0 and absf(shape.position.x) < 1.0, "hitbox em cima da cabeça (%s)" % shape.position)
	Input.action_release("move_up")
	await wait(0.6)

	# S + ataque no chão: golpe normal de lado
	Input.action_press("move_down")
	await _attack()
	check(combat.get("attack_direction").y == 0, "S + ataque no chão = golpe de lado")
	Input.action_release("move_down")
	await wait(0.6)
	check(combat.get("attack_direction").y == 0 and shape.position.x > 20.0, "fora do golpe a hitbox volta para o lado")

	# Pogo: dummy no ar, player caindo em cima dele segurando S
	var dummy: Node2D = load(DUMMY).instantiate()
	current_scene.add_child(dummy)
	dummy.set_physics_process(false)
	dummy.global_position = p.global_position + Vector2(0, -200)
	var dmg_before: int = dummy.get("total_damage_taken")
	p.global_position = dummy.global_position + Vector2(0, -70)
	p.set("velocity", Vector2(0, 150))
	await physics_frame
	Input.action_press("move_down")
	await _attack()
	await physics_frame
	check(combat.get("attack_direction") == Vector2i.DOWN, "S + ataque no ar = golpe para baixo")
	check(int(dummy.get("total_damage_taken")) > dmg_before, "o golpe para baixo acerta o dummy")
	check(int(dummy.get("current_hp")) == int(dummy.get("max_hp")), "dummy com vida infinita não perde vida")
	check(p.get("velocity").y < -250.0, "pogo: o player quica para cima (vy = %.0f)" % p.get("velocity").y)
	Input.action_release("move_down")

	# Golpe para baixo no vazio: nada de quique
	dummy.queue_free()
	await wait(0.6)
	p.global_position = p.global_position + Vector2(0, -100)
	p.set("velocity", Vector2(0, 100))
	Input.action_press("move_down")
	await _attack()
	await physics_frame
	check(p.get("velocity").y > 0.0, "golpe para baixo sem alvo não quica")
	Input.action_release("move_down")

	print("FALHAS: %d" % fails)
	quit(fails)

func _attack() -> void:
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await physics_frame
