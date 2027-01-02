extends SceneTree

## Testa a Queda de Impacto (S + K no ar, estilo Desolate Dive / Stomp) e a Cripta Subterrânea
## sob o PisoSelado na sala 7 das Ruínas (ruinas_07_ancora_colosso.tscn) com a relíquia Sede Voraz.

const ROOM_R7 := "res://scenes/world/ruinas/ruinas_07_ancora_colosso.tscn"

var _fails: int = 0

func _initialize() -> void:
	_run.call_deferred()

func _check(cond: bool, msg: String) -> void:
	if cond:
		print("OK   ", msg)
	else:
		print("FAIL ", msg)
		_fails += 1

func _frames(n: int) -> void:
	for _i in n:
		await physics_frame

func _load_room(path: String) -> Node:
	change_scene_to_file(path)
	await process_frame
	await process_frame
	await _frames(4)
	return current_scene

func _run() -> void:
	var room := await _load_room(ROOM_R7)
	_check(room != null, "R7 carregou")
	if room == null:
		quit(1)
		return

	var player: Node = room.get_node("Player")
	var combat: Node = player.get_node("Combat")
	var abilities: Node = player.get_node("Abilities")
	var seal: Node = room.get_node_or_null("PisoSelado")
	var sede: Node = room.get_node_or_null("Items/SedeVoraz")

	_check(seal != null, "R7: PisoSelado existe na antessala")
	_check(sede != null, "R7: relíquia SedeVoraz existe na cripta subterrânea")
	_check(seal != null and not bool(seal.call("is_broken")), "R7: PisoSelado começa fechado")

	# 1) Sem a habilidade "impacto", S + K no ar NÃO inicia a Queda de Impacto
	player.set("global_position", Vector2(seal.get("global_position").x, seal.get("global_position").y - 110.0))
	player.set("velocity", Vector2.ZERO)
	await _frames(2)
	Input.action_press("move_down")
	combat.call("try_heavy_attack")
	_check(not bool(combat.get("is_impact_diving")), "sem Impacto: S+K no ar não dispara Queda de Impacto")
	Input.action_release("move_down")
	await _frames(35)

	# 2) Com a habilidade "impacto", S + K no ar dispara a Queda de Impacto e quebra o PisoSelado
	abilities.call("unlock", &"impacto")
	player.set("current_stamina", 100.0)
	player.set("can_attack", true)
	player.set("is_attacking", false)
	player.set("global_position", Vector2(seal.get("global_position").x, seal.get("global_position").y - 120.0))
	player.set("velocity", Vector2.ZERO)
	await _frames(2)

	Input.action_press("move_down")
	combat.call("try_heavy_attack")
	var started_dive := bool(combat.get("is_impact_diving"))
	_check(started_dive, "com Impacto: S+K no ar inicia Queda de Impacto")
	Input.action_release("move_down")

	# Deixa cair até bater no PisoSelado e quebrar a laje
	var broke := false
	for _i in 60:
		await physics_frame
		if bool(seal.call("is_broken")):
			broke = true
			break
	_check(broke, "Queda de Impacto quebra o PisoSelado ao pousar")

	# Confirma que os tiles do chão (56..59, -1..0) foram removidos e o player cai na cripta
	var terrain := room.get_node("Terrain") as TileMapLayer
	_check(terrain.get_cell_source_id(Vector2i(57, -1)) == -1, "tiles do PisoSelado foram apagados do Terrain")
	await _frames(40)
	var player_y: float = float(player.get("global_position").y)
	var seal_y: float = float(seal.get("global_position").y)
	_check(player_y > seal_y + 60.0, "player desce para a cripta subterrânea (y=%.0f > %.0f)" % [player_y, seal_y])

	# 3) Dano em área da Queda de Impacto atinge um inimigo próximo do ponto de pouso
	var enemy_scene := load("res://scenes/enemy/enemy_basic.tscn") as PackedScene
	var oco: Node2D = enemy_scene.instantiate()
	oco.global_position = Vector2(float(player.get("global_position").x) + 75.0, float(player.get("global_position").y))
	room.add_child(oco)
	await _frames(4)
	var hp_before: int = int(oco.get("current_hp"))

	player.set("current_stamina", 100.0)
	player.set("can_attack", true)
	player.set("is_attacking", false)
	player.set("global_position", Vector2(oco.global_position.x - 60.0, oco.global_position.y - 96.0))
	player.set("velocity", Vector2.ZERO)
	await _frames(2)
	Input.action_press("move_down")
	combat.call("try_heavy_attack")
	Input.action_release("move_down")
	await _frames(35)
	var hp_after: int = int(oco.get("current_hp"))
	_check(hp_after < hp_before, "onda de choque da Queda de Impacto acerta inimigo próximo (%d -> %d)" % [hp_before, hp_after])

	print("FALHAS: %d" % _fails)
	quit(0 if _fails == 0 else 1)
