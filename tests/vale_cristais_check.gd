extends "res://tests/vale_route_check.gd"

## Cristais grossos quebráveis pela Investida (C2, K4, Alcova do Colosso) e travessia da Ponte Partida (V5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_cristais_check.gd

func cx(c: float) -> float:
	return c * 32.0

func _checks() -> void:
	await _c2_crystal()
	await _k4_crystal()
	await _alcova_crystal()
	await _ponte_partida()

func _give_investida() -> void:
	var ab: Node = p.get_node("Abilities")
	for id: StringName in [&"dash", &"garra", &"investida"]:
		if not ab.call("has", id):
			ab.call("unlock", id)

## Carrega e solta a Investida na direção `dir` (1 = direita, -1 = esquerda) até ela terminar.
func _run_investida(dir: int) -> void:
	p.call("face", dir)
	await _wait(0.05)
	Input.action_press("move_down")
	Input.action_press("dash")
	await _wait(0.7)
	Input.action_release("dash")
	Input.action_release("move_down")
	var charge: Node = p.get_node("Charge")
	for i in 120:
		if not bool(charge.get("is_active")):
			break
		await _tick()
	await _wait(0.15)

func _open_scene(scene_path: String, entry_id: String, reset_save: bool = true) -> void:
	var gm := root.get_node("GameManager")
	if reset_save:
		gm.call("new_game")
		gm.get("visited_rooms").append("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	gm.set("_pending_entry", StringName(entry_id))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(scene_path)
	await _settle_room()
	_give_investida()

func _c2_crystal() -> void:
	await _open_scene(VALE + "vale_02_braco.tscn", "porta_dir", true)
	var crystal: Node = current_scene.get_node_or_null("CristalGrosso")
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(crystal != null and not bool(crystal.call("is_crystal_broken")), "C2: cristal grosso existe e começa inteiro")
	# Golpe comum não quebra o cristal
	await _put(84, 8)
	p.call("face", 1)
	await _wait(0.1)
	Input.action_press("attack")
	await _wait(0.1)
	Input.action_release("attack")
	await _wait(0.3)
	check(not bool(crystal.call("is_crystal_broken")) and terrain.get_cell_source_id(Vector2i(90, 6)) != -1,
		"C2: golpe comum não quebra o cristal grosso")
	# Investida do alto da mão (col. 82) cruza o vão de 5 tiles e estilhaça o cristal (col. 90-91)
	await _put(82, 8)
	await _run_investida(1)
	check(bool(crystal.call("is_crystal_broken")), "C2: Investida estilhaça o cristal grosso")
	check(terrain.get_cell_source_id(Vector2i(90, 6)) == -1 and terrain.get_cell_source_id(Vector2i(91, 6)) == -1,
		"C2: tiles sólidos do cristal somem do Terrain")
	check(p.global_position.x > cx(92), "C2: player atravessa direto para dentro do nicho (x=%.1f)" % p.global_position.x)
	# Voltando à sala sem zerar o save, o cristal continua quebrado
	await _open_scene(VALE + "vale_02_braco.tscn", "porta_dir", false)
	var terrain2 := current_scene.get_node("Terrain") as TileMapLayer
	check(current_scene.get_node_or_null("CristalGrosso") == null and terrain2.get_cell_source_id(Vector2i(90, 6)) == -1,
		"C2: ao voltar à sala, o cristal continua quebrado no save")

func _k4_crystal() -> void:
	await _open_scene("res://scenes/world/cavernas/cavernas_04_laboratorio.tscn", "porta_dir", true)
	var crystal: Node = current_scene.get_node_or_null("TravaCristal")
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(crystal != null and not bool(crystal.call("is_crystal_broken")), "K4: cristal grosso existe atrás da Nara")
	await _put(2, 20)
	await _run_investida(-1)
	check(bool(crystal.call("is_crystal_broken")), "K4: Investida quebra o cristal grosso")
	check(terrain.get_cell_source_id(Vector2i(-1, 18)) == -1 and terrain.get_cell_source_id(Vector2i(-2, 18)) == -1,
		"K4: tiles sólidos do cristal somem")
	check(p.global_position.x < cx(-2), "K4: player entra no nicho do Fragmento (x=%.1f)" % p.global_position.x)

func _alcova_crystal() -> void:
	await _open_scene("res://scenes/world/ruinas/ruinas_04_salao.tscn", "porta_esq", true)
	var crystal: Node = current_scene.get_node_or_null("TravaCristal")
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(crystal != null and not bool(crystal.call("is_crystal_broken")), "Alcova (Ruínas 4): cristal grosso existe")
	# Lançando da laje da linha -12 (col. 48–51)
	await _put(50, -12)
	check(p.is_on_floor(), "Alcova: laje da linha -12 sustenta o player antes da Investida")
	await _run_investida(1)
	check(bool(crystal.call("is_crystal_broken")), "Alcova: Investida quebra o cristal grosso")
	check(terrain.get_cell_source_id(Vector2i(64, -14)) == -1, "Alcova: tiles sólidos do cristal somem")
	check(p.global_position.x > cx(65) and p.global_position.y < fy(-11),
		"Alcova: player chega dentro da alcova do Fragmento (%.1f, %.1f)" % [p.global_position.x, p.global_position.y])

func _ponte_partida() -> void:
	await _open_scene("res://scenes/world/vila/vila_05_ponte.tscn", "porta_dir", true)
	await _put(25, 9)
	await _run_investida(-1)
	check(p.global_position.x < cx(10) and p.is_on_floor(),
		"Ponte Partida (V5): Investida cruza o vão de 14 tiles até o outro lado (x=%.1f, chão=%s)" % [p.global_position.x, p.is_on_floor()])
