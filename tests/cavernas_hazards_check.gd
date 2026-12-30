extends SceneTree

## Teste automático dos perigos das Cavernas (diretrizes HK, seção 8.2; Fase 4).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_hazards_check.gd
## Confere:
## - cristais cortantes: são espinhos (dano da faixa, volta ao chão seguro, pogo) com a arte laranja;
## - cristal que cai: o jogador passa embaixo → treme 0,6 s (não cai antes) → cai e fere com o golpe comum da faixa;
##   quebra no chão; volta ao descansar; um golpe derruba na hora; caindo em cima de um inimigo, mata;
## - nas salas (K1, K4, K5, K6): cada cristal pende de pedra e acha o chão; dano da faixa 2; dá para pular os cortantes
##   nos dois sentidos, sem Dash; os inimigos da sala não morrem sozinhos neles; o da K4 mata o Golem.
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
	for i in 5: # o cristal espera a física da sala antes de procurar o chão
		await physics_frame
	check(absf(crystal.to_global(Vector2(0, crystal.get("floor_y"))).y - ground_y) < 2.0,
		"achou o chão embaixo (%.0f, chão %.0f)" % [crystal.to_global(Vector2(0, crystal.get("floor_y"))).y, ground_y])
	check(int(crystal.get("state")) == HANGING, "pendurado, sem ninguém embaixo")
	var hp: int = p.get("current_hp")
	p.global_position = Vector2(x, ground_y - 28.0)
	await wait(0.15)
	check(int(crystal.get("state")) == WARNING, "o jogador passa embaixo: treme (aviso)")
	await wait(0.15)
	check(int(crystal.get("state")) == WARNING, "ainda não caiu (aviso de 0,38 s)")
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

	await _check_rooms()
	print("FALHAS: %d" % fails)
	quit(fails)

const CAV := "res://scenes/world/cavernas/"
## Sala -> [quantos cristais que caem, quantos trechos de cortantes].
const ROOMS := {"cavernas_01_galeria": [1, 0], "cavernas_04_laboratorio": [3, 0], "cavernas_05_criptas": [2, 1],
	"cavernas_06_espelhos": [1, 2]}

func _check_rooms() -> void:
	for room_name: String in ROOMS:
		change_scene_to_file(CAV + room_name + ".tscn")
		await wait(0.8)
		p = current_scene.get_node("Player")
		var terrain: TileMapLayer = current_scene.get_node("Terrain")
		var falling := current_scene.find_children("CristalQueCai*", "", false, false)
		var cutting := current_scene.find_children("CristaisCortantes*", "", false, false)
		check([falling.size(), cutting.size()] == ROOMS[room_name], "%s: %d que caem, %d cortantes" % [room_name, falling.size(), cutting.size()])
		var before := current_scene.get_node("Enemies").get_child_count()
		await wait(4.0)
		check(current_scene.get_node("Enemies").get_child_count() == before, "%s: nenhum inimigo morre sozinho" % room_name)
		for f: Node2D in falling:
			var cell := terrain.local_to_map(terrain.to_local(f.global_position + Vector2(0, -8)))
			check(terrain.get_cell_source_id(cell) != -1 and terrain.get_cell_source_id(cell + Vector2i.DOWN) == -1,
				"%s/%s: pende da pedra do teto" % [room_name, f.name])
			check(float(f.get("floor_y")) < 320.0 and int(f.call("hit_damage")) == 77, "%s/%s: acha o chão (%.0f px) e tira 77" % [room_name, f.name, f.get("floor_y")])
		if room_name == "cavernas_04_laboratorio":
			await _drop_on_golem(falling[0])
		for e: Node in current_scene.get_node("Enemies").get_children():
			e.queue_free()
		for item: Node in current_scene.get_node("Items").get_children():
			item.queue_free() # pegar um item pausa o jogo e estraga a corrida do robô
		await physics_frame
		for c: Node2D in cutting:
			var w := float(c.get("width_tiles")) * 32.0
			await _jump_over(c, c.global_position.x - 60.0, "move_right", c.global_position.x + w, room_name)
			await _jump_over(c, c.global_position.x + w + 60.0, "move_left", c.global_position.x, room_name)

## Corre e pula na beira dos cristais, segurando o pulo: passa sem se ferir.
func _jump_over(c: Node2D, from_x: float, dir: String, far_x: float, room_name: String) -> void:
	var s := 1.0 if dir == "move_right" else -1.0
	var near_x := c.global_position.x if s > 0.0 else c.global_position.x + float(c.get("width_tiles")) * 32.0
	p.global_position = Vector2(from_x, c.global_position.y - 28.0)
	p.set("velocity", Vector2.ZERO)
	await wait(0.4)
	var hp: int = p.get("current_hp")
	Input.action_press(dir)
	for i in 120:
		await physics_frame
		if (near_x - p.global_position.x) * s < 28.0:
			Input.action_press("jump")
		if p.global_position.x * s > far_x * s + 20.0:
			break
	Input.action_release(dir)
	Input.action_release("jump")
	await wait(0.6)
	check(int(p.get("current_hp")) == hp and p.global_position.x * s > far_x * s,
		"%s/%s: dá para pular (%s, sem Dash)" % [room_name, c.name, dir])

func _drop_on_golem(crystal: Node2D) -> void:
	var golem: Node2D = null
	for e: Node2D in current_scene.get_node("Enemies").get_children():
		if e.name.begins_with("Golem"):
			golem = e
	check(golem != null and absf(golem.global_position.x - crystal.global_position.x) < 200.0, "K4: o Golem fica perto do cristal")
	if golem == null:
		return
	golem.global_position.x = crystal.global_position.x
	(crystal.get_node("HitBox") as Area2D).call("take_damage", 10, p.global_position)
	await _until(func() -> bool: return int(crystal.get("state")) == BROKEN, 2.0)
	await physics_frame
	check(not is_instance_valid(golem) or bool(golem.get("is_dead")), "K4: o cristal derrubado mata o Golem")

func _until(cond: Callable, timeout: float) -> void:
	var t := 0.0
	while t < timeout and not cond.call():
		await physics_frame
		t += 1.0 / 60.0
