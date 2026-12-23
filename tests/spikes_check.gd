extends SceneTree

## Teste automático dos espinhos (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/spikes_check.gd
## Confere: dano = golpe comum da faixa da área (F1 49 … F4 165; diretrizes HK 8.1), fixo (não depende da vida
## máxima); faixa automática pela pasta da sala; HazardRespawn manda no ponto de volta; o player some e volta ao último chão seguro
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
	check([0, 1, 2, 3].map(func(t: int) -> int: return calc.hazard_tier_damage(t)) == [49, 77, 120, 164],
		"perigo = golpe comum da faixa: F1 49, F2 77, F3 120, F4 164")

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
	check(int(spikes.call("hit_damage")) == 49, "sala de teste: faixa F1 (49)")
	spikes.set("auto_tier", false)
	spikes.set("tier", 2)
	check(int(spikes.call("hit_damage")) == 120, "faixa escolhida à mão: F3 (120)")
	spikes.set("hazard_damage", 30)
	check(int(spikes.call("hit_damage")) == 30, "dano à mão vence a faixa")
	spikes.set("hazard_damage", 0)
	spikes.set("auto_tier", true)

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
	check(int(p.get("current_hp")) == hp - 49, "perdeu 49 de vida (%d → %d)" % [hp, p.get("current_hp")])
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

	# 3) HazardRespawn: dentro da zona, a volta é para o Point (e não para o último chão seguro)
	var zone: Node2D = load("res://scenes/world/hazard_respawn.tscn").instantiate()
	current_scene.add_child(zone)
	zone.global_position = Vector2(spikes.global_position.x - 40.0, spikes.global_position.y)
	var point: Vector2 = zone.get_node("Point").global_position
	p.global_position = Vector2(spikes.global_position.x - 140.0, start.y)
	await wait(0.6) # chão seguro fora da zona
	p.global_position = Vector2(spikes.global_position.x + 48.0, spikes.global_position.y - 60.0)
	p.set("velocity", Vector2.ZERO)
	await wait(0.7)
	check(p.global_position.distance_to(point) < 2.0 or absf(p.global_position.x - point.x) < 2.0,
		"HazardRespawn: voltou ao Point da zona (%s, Point %s)" % [p.global_position, point])
	zone.queue_free()
	await wait(1.5)

	# 4) pouca vida: morre
	p.call("restore_vitals", 40, 999.0, 999)
	p.global_position = Vector2(spikes.global_position.x + 48.0, spikes.global_position.y - 60.0)
	p.set("velocity", Vector2.ZERO)
	await wait(0.6)
	check(bool(p.get("is_dead")), "com 40 de vida, os espinhos matam")

	print("FALHAS: %d" % fails)
	quit(fails)
