extends SceneTree

## Teste automático dos perigos das Cavernas (diretrizes HK, seção 8.2; Fase 4).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_hazards_check.gd
## Confere:
## - cristais cortantes: são espinhos (dano da faixa, volta ao chão seguro, pogo) com a arte laranja;
## - cristal que cai: o jogador passa embaixo → treme 0,6 s (não cai antes) → cai e fere com o golpe comum da faixa;
##   quebra no chão; volta ao descansar; um golpe derruba na hora; caindo em cima de um inimigo, mata.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const CUTTING := "res://scenes/world/cutting_crystals.tscn"
const FALLING := "res://scenes/world/falling_crystal.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
# FallingCrystal.State
const HANGING := 0
const WARNING := 1
const FALLING_STATE := 2
const BROKEN := 3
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
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.5)

	# --- cristais cortantes ---
	var cc: Node2D = load(CUTTING).instantiate()
	check(str(cc.get_script().get_base_script().resource_path).ends_with("spikes.gd"), "cristais cortantes seguem a regra dos espinhos")
	var sp: Node = load("res://scenes/world/spikes.tscn").instantiate()
	check(cc.call("_strip") != sp.call("_strip"), "com a arte própria (laranja)")
	cc.free()
	sp.free()

	# --- cristal que cai: aviso, queda, dano ---
	var x := 420.0 # longe dos itens da sala de teste (pegar um pausa o jogo)
	var ray := PhysicsRayQueryParameters2D.create(Vector2(x, 0), Vector2(x, 600), 16)
	var ground_y: float = p.get_world_2d().direct_space_state.intersect_ray(ray)["position"].y
	var crystal: Node2D = load(FALLING).instantiate()
	current_scene.add_child(crystal)
	crystal.global_position = Vector2(x, ground_y - 150.0)
	await physics_frame
	await physics_frame
	check(absf(crystal.to_global(Vector2(0, crystal.get("floor_y"))).y - ground_y) < 2.0,
		"achou o chão embaixo (%.0f, chão %.0f)" % [crystal.to_global(Vector2(0, crystal.get("floor_y"))).y, ground_y])
	check(int(crystal.get("state")) == HANGING, "pendurado, sem ninguém embaixo")
	var hp: int = p.get("current_hp")
	p.global_position = Vector2(x, ground_y - 28.0)
	await wait(0.15)
	check(int(crystal.get("state")) == WARNING, "o jogador passa embaixo: treme (aviso)")
	await wait(0.3)
	check(int(crystal.get("state")) == WARNING, "ainda não caiu (aviso de 0,6 s)")
	await _until(func() -> bool: return int(crystal.get("state")) == BROKEN, 2.0)
	var dmg: int = crystal.call("hit_damage")
	check(dmg == 49, "dano: golpe comum da faixa (F1 49)")
	check(int(p.get("current_hp")) == hp - dmg, "caiu em cima do jogador: %d → %d" % [hp, int(p.get("current_hp"))])
	check(int(crystal.get("state")) == BROKEN and not (crystal.get_node("Crystal") as Sprite2D).visible, "quebrou no chão")

	# --- volta ao descansar ---
	p.global_position = Vector2(x + 200.0, ground_y - 28.0)
	await wait(1.2)
	root.get_node("GameManager").call("rest_at", p, p.global_position)
	await physics_frame
	check(int(crystal.get("state")) == HANGING and (crystal.get_node("Crystal") as Sprite2D).visible, "descansar: o cristal volta")

	# --- um golpe derruba; caindo num inimigo, mata ---
	var oco: Node2D = load(OCO).instantiate()
	current_scene.add_child(oco)
	oco.global_position = Vector2(x, ground_y - 30.0)
	oco.set("process_mode", Node.PROCESS_MODE_DISABLED) # parado embaixo
	await wait(0.2)
	oco.set("process_mode", Node.PROCESS_MODE_INHERIT)
	oco.global_position = Vector2(x, oco.global_position.y)
	(crystal.get_node("HitBox") as Area2D).call("take_damage", 10, p.global_position)
	check(int(crystal.get("state")) == FALLING_STATE, "um golpe no cristal derruba na hora")
	await _until(func() -> bool: return int(crystal.get("state")) == BROKEN, 2.0)
	await physics_frame
	check(not is_instance_valid(oco) or bool(oco.get("is_dead")), "o cristal mata o inimigo embaixo")

	print("FALHAS: %d" % fails)
	quit(fails)

func _until(cond: Callable, timeout: float) -> void:
	var t := 0.0
	while t < timeout and not cond.call():
		await physics_frame
		t += 1.0 / 60.0
