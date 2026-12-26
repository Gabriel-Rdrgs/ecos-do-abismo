extends SceneTree

## Teste automático do golpe pesado (L / RT).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/heavy_attack_check.gd
## Confere:
## - CombatCalculator: o pesado dá 1,8× o dano do leve;
## - L gasta 20 de stamina, tem preparo (a hitbox só liga depois de ~0,28 s), hitbox maior que a do leve,
##   e no chão o player quase não anda durante o golpe;
## - acerta o dummy com mais dano que o golpe leve;
## - sem stamina não sai; apanhar no preparo cancela o golpe; a animação usada é "attack_heavy".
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
	_check_calculator()
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	var combat: Node = p.get_node("Combat")
	var area: Area2D = p.get_node("AttackArea")
	var shape: CollisionShape2D = p.get_node("AttackArea/CollisionShape2D")
	check(p.is_on_floor(), "player começa no chão")

	# hitbox do leve, para comparar
	await _press("attack")
	var light_size: Vector2 = (shape.shape as RectangleShape2D).size
	await wait(0.6)

	# pesado: stamina, preparo, hitbox
	var sta: float = p.get("current_stamina")
	await _press("heavy_attack")
	check(bool(combat.get("is_heavy_windup")), "L começa o preparo do golpe pesado")
	check(absf(sta - float(p.get("current_stamina")) - 20.0) < 0.6, "gasta 20 de stamina (%.1f -> %.1f)" % [sta, p.get("current_stamina")])
	check(not area.monitoring, "no preparo a lâmina ainda não acerta")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	check(anim.current_animation == "attack_heavy", "animação do golpe pesado (%s)" % anim.current_animation)
	var sprite: Sprite2D = p.get_node("Sprite2D")
	check(sprite.frame >= 84 and sprite.frame <= 89, "usa os quadros da tira do golpe pesado (%d)" % sprite.frame)
	check(sprite.vframes == 23, "folha do player com 23 linhas (a 20 vazia, a 21 é a misericórdia do Carrasco, a 22 é a Investida)")
	# anda devagar no chão durante o golpe
	var x0 := p.global_position.x
	Input.action_press("move_right")
	await wait(0.2)
	Input.action_release("move_right")
	var walked := p.global_position.x - x0
	check(walked < 15.0, "no chão quase não anda durante o golpe (%.1f px em 0,2 s)" % walked)
	await wait(0.12)
	check(area.monitoring and not bool(combat.get("is_heavy_windup")), "depois do preparo a lâmina sai")
	var heavy_size: Vector2 = (shape.shape as RectangleShape2D).size
	check(heavy_size.x > light_size.x * 1.3 and heavy_size.y > light_size.y * 1.2, "hitbox maior que a do leve (%s x %s)" % [heavy_size, light_size])
	await wait(0.8)
	check(bool(p.get("can_attack")) and not bool(combat.get("is_heavy")), "no fim pode atacar de novo")

	# dano no dummy: pesado > leve
	var dummy: Node2D = load(DUMMY).instantiate()
	current_scene.add_child(dummy)
	dummy.set_physics_process(false)
	dummy.global_position = p.global_position + Vector2(48 * int(p.get("facing_direction")), 0)
	await wait(0.2)
	var before: int = dummy.get("total_damage_taken")
	await _press("attack")
	await wait(0.6)
	var light_dmg: int = int(dummy.get("total_damage_taken")) - before
	before = dummy.get("total_damage_taken")
	p.call("_set_stamina", 999.0)
	await _press("heavy_attack")
	await wait(0.9)
	var heavy_dmg: int = int(dummy.get("total_damage_taken")) - before
	check(light_dmg > 0 and heavy_dmg > light_dmg, "o pesado tira mais que o leve (%d x %d)" % [heavy_dmg, light_dmg])
	dummy.queue_free()

	# sem stamina não sai
	p.call("_set_stamina", 10.0)
	await _press("heavy_attack")
	check(not bool(combat.get("is_heavy")), "sem stamina (10 < 20) o golpe pesado não sai")
	p.call("_set_stamina", 999.0)
	await wait(0.3)

	# apanhar no preparo cancela
	await _press("heavy_attack")
	p.call("take_damage", 1)
	await wait(0.4)
	check(not area.monitoring and not bool(combat.get("is_heavy_windup")), "apanhar no preparo cancela o golpe")
	await wait(0.6)
	check(bool(p.get("can_attack")), "e depois pode atacar de novo")

	print("FALHAS: %d" % fails)
	quit(fails)

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func _check_calculator() -> void:
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	var stats: Resource = load("res://scripts/player/player_stats.gd").new()
	var light: int = calc.call("calculate_physical_damage", stats)
	var heavy: int = calc.call("calculate_heavy_damage", stats)
	check(heavy == int(light * 1.35), "CombatCalculator: pesado = leve × 1,35 (%d -> %d)" % [light, heavy])
	# proporção 4:3 (decisão do dev): o Oco (90) cai com 4 leves e com 3 pesados, não com 2
	check(ceili(90.0 / light) == 4 and ceili(90.0 / heavy) == 3,
		"Oco: %d leves, %d pesados (esperado 4 e 3)" % [ceili(90.0 / light), ceili(90.0 / heavy)])
