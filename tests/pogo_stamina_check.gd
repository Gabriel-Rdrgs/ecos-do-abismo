extends SceneTree

## Teste automático da stamina devolvida pelo pogo (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/pogo_stamina_check.gd
## Confere a conta do CombatCalculator.calculate_pogo_refund e, no jogo:
## pogo preciso no dummy devolve 6 (golpe 12 → custa 6); no MESMO dummy sem tocar o chão não
## devolve; pogo atrasado (fora da janela) não devolve; pogo preciso em obstáculo devolve 10.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const DUMMY := "res://scenes/enemy/EnemyDummy.tscn"
var fails := 0
var p: Node2D
var last_precise := false
var bounces := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	check(calc.calculate_pogo_refund(12.0, true, 0.5, false) == 6.0, "conta: preciso em inimigo devolve 6")
	check(calc.calculate_pogo_refund(12.0, true, 0.85, false) == 10.0, "conta: preciso em obstáculo devolve 10")
	check(calc.calculate_pogo_refund(12.0, false, 0.85, false) == 0.0, "conta: atrasado não devolve")
	check(calc.calculate_pogo_refund(12.0, true, 0.5, true) == 0.0, "conta: mesmo inimigo de novo não devolve")

	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	p = current_scene.get_node("Player")
	p.get_node("Combat").pogo_bounced.connect(func(_pt: Vector2, precise: bool) -> void:
		last_precise = precise
		bounces += 1)
	var target: Node2D = load(DUMMY).instantiate()
	current_scene.add_child(target)
	target.set_physics_process(false)
	target.global_position = p.global_position + Vector2(0, -260)
	await physics_frame

	# 1) preciso no dummy: 100 - 12 + 6 = 94
	await _pogo_from(target, -100.0, 100.0)
	check(bounces == 1 and last_precise, "pogo colado no dummy é preciso")
	check(is_equal_approx(p.get("current_stamina"), 94.0), "preciso no dummy: stamina 100 → 94 (%.1f)" % p.get("current_stamina"))

	# 2) mesmo dummy, sem tocar o chão: 100 - 12 = 88
	await wait(0.5)
	await _pogo_from(target, -100.0, 100.0)
	check(bounces == 2, "quicou de novo")
	check(is_equal_approx(p.get("current_stamina"), 88.0), "mesmo dummy de novo: sem devolver (%.1f)" % p.get("current_stamina"))

	# 3) atrasado (apertou longe do alvo): toca o chão antes para zerar o "mesmo inimigo"
	await _touch_floor()
	await _pogo_from(target, -108.0, 300.0) # acerta ~0,1 s depois de apertar
	check(bounces == 3 and not last_precise, "pogo apertado cedo demais não é preciso")
	check(is_equal_approx(p.get("current_stamina"), 88.0), "atrasado: sem devolver (%.1f)" % p.get("current_stamina"))

	# 4) obstáculo (grupo pogo_obstacle): 100 - 12 + 10 = 98
	await wait(0.5)
	var spot := target.global_position
	target.queue_free()
	var obstacle := _make_obstacle(spot)
	await physics_frame
	await _pogo_from(obstacle, -96.0, 100.0)
	check(bounces == 4 and last_precise, "pogo no obstáculo é preciso")
	check(is_equal_approx(p.get("current_stamina"), 98.0), "preciso no obstáculo: stamina 100 → 98 (%.1f)" % p.get("current_stamina"))

	print("FALHAS: %d" % fails)
	quit(fails)

## Põe o player acima do alvo (dy), caindo a vy, com stamina 100, e golpeia para baixo.
func _pogo_from(target: Node2D, dy: float, vy: float) -> void:
	p.global_position = target.global_position + Vector2(0, dy)
	p.set("velocity", Vector2(0, vy))
	await physics_frame # o sinal vem antes do passo de física: espera dois
	await physics_frame # para o is_on_floor() do teleporte estar atualizado
	p.call("_set_stamina", 100.0)
	Input.action_press("move_down")
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await wait(0.2)
	Input.action_release("move_down")

func _touch_floor() -> void:
	p.global_position = current_scene.get_node("PlayerSpawn").global_position
	await wait(0.8)
	check(p.is_on_floor(), "tocou o chão")

## HurtBox solta no grupo "pogo_obstacle" (como serão os espinhos).
func _make_obstacle(where: Vector2) -> Area2D:
	var area := Area2D.new()
	area.set_script(load("res://scripts/systems/hurt_box.gd"))
	area.collision_layer = 8
	area.collision_mask = 0
	area.monitoring = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 62)
	shape.shape = rect
	area.add_child(shape)
	area.add_to_group(&"pogo_obstacle")
	current_scene.add_child(area)
	area.global_position = where
	return area
