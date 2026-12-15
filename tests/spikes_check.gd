extends SceneTree

## Teste automático dos espinhos (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/spikes_check.gd
## Confere: dano fixo (85, não depende da vida máxima); o player some e volta ao último chão seguro
## (antes dos espinhos, nunca em cima deles); depois fica com i-frames; pogo nos espinhos quica
## sem dano e devolve 10 de stamina; com pouca vida, os espinhos matam como qualquer dano.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const SPIKES := "res://scenes/world/spikes.tscn"
var fails := 0
var p: Node2D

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
	check(calc.calculate_hazard_damage(85) == 85, "conta: dano fixo (não depende da vida máxima)")
	check(calc.calculate_hazard_damage(0) == 1, "conta: no mínimo 1")

	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.5)
	var start: Vector2 = p.global_position
	var hazard: Node = p.get_node("Hazard")
	check(hazard.get("safe_position").distance_to(start) < 4.0, "chão seguro = onde está parado")

	var spikes: Node2D = load(SPIKES).instantiate()
	spikes.set("width_tiles", 3)
	current_scene.add_child(spikes)
	spikes.global_position = Vector2(start.x + 70.0, start.y + 28.0)
	await physics_frame

	# 1) anda para os espinhos
	var hp: int = p.get("current_hp")
	Input.action_press("move_right")
	var hit := false
	for i in 120:
		await physics_frame
		if bool(hazard.get("is_returning")):
			hit = true
			break
	Input.action_release("move_right")
	check(hit, "encostou nos espinhos")
	check(int(p.get("current_hp")) == hp - 85, "perdeu 85 de vida (%d → %d)" % [hp, p.get("current_hp")])
	await wait(0.5)
	check(not bool(hazard.get("is_returning")), "voltou")
	check(p.global_position.x < spikes.global_position.x - 8.0, "reapareceu antes dos espinhos (x %.0f, espinhos em %.0f)" % [p.global_position.x, spikes.global_position.x])
	check(bool(p.get_node("Defense").call("is_invulnerable")), "com i-frames depois de voltar")
	check(not bool(p.get("is_dead")), "não morreu")

	# 2) pogo nos espinhos: quica, sem dano, devolve 10
	await wait(1.0)
	hp = p.get("current_hp")
	p.global_position = Vector2(spikes.global_position.x + 48.0, spikes.global_position.y - 28.0 - 58.0)
	p.set("velocity", Vector2(0, 100))
	await physics_frame
	await physics_frame
	p.call("_set_stamina", 100.0)
	Input.action_press("move_down")
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await physics_frame
	Input.action_release("move_down")
	check(p.get("velocity").y < -250.0, "pogo nos espinhos quica (vy %.0f)" % p.get("velocity").y)
	check(is_equal_approx(p.get("current_stamina"), 98.0), "pogo preciso nos espinhos devolve 10 (%.1f)" % p.get("current_stamina"))
	check(int(p.get("current_hp")) == hp, "sem dano no pogo (%d → %d)" % [hp, p.get("current_hp")])
	await wait(1.5)

	# 3) pouca vida: morre
	p.call("restore_vitals", 50, 999.0, 999)
	p.global_position = Vector2(spikes.global_position.x + 48.0, spikes.global_position.y - 60.0)
	p.set("velocity", Vector2.ZERO)
	await wait(0.6)
	check(bool(p.get("is_dead")), "com 50 de vida, os espinhos matam")

	print("FALHAS: %d" % fails)
	quit(fails)
