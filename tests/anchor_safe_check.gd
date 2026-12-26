extends SceneTree

## Teste automático: descansar é seguro (dev, 22/12). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/anchor_safe_check.gd
## Em toda sala com Âncora e inimigos: o player fica parado de cada lado dela por 40 s de jogo (acelerado) e nada o acerta nem mira nele.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

## Só uma área: ONLY_AREA=vale godot ...
const AREAS := ["ruinas", "santuario", "vila", "cavernas", "vale", "pantano"]
const SIDE := 80.0
const STAY := 40.0
const SPEED := 5 # acelera o relógio e a física juntos: cada passo da física continua com 1/60 s
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	Engine.physics_ticks_per_second = 60 * SPEED
	Engine.max_physics_steps_per_frame = 8 * SPEED
	Engine.time_scale = SPEED
	var rooms: Array[String] = []
	var only := OS.get_environment("ONLY_AREA")
	for area: String in AREAS:
		if not only.is_empty() and area != only:
			continue
		var dir := "res://scenes/world/%s/" % area
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".tscn"):
				continue
			var room: Node = (load(dir + file) as PackedScene).instantiate()
			if room.has_node("Checkpoint") and room.has_node("Enemies") and room.get_node("Enemies").get_child_count() > 0:
				rooms.append(dir + file)
			room.free()
	check(rooms.size() >= (4 if only.is_empty() else 1), "salas com Âncora e inimigos: %d" % rooms.size())
	for path: String in rooms:
		for side: float in [-SIDE, SIDE]:
			await _stay(path, side)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Sem parede entre os dois (um inimigo do outro lado do piso não ameaça).
func _in_sight(e: Node2D, p: Node2D) -> bool:
	var up := Vector2(0, -24)
	var query := PhysicsRayQueryParameters2D.create(e.global_position + up, p.global_position + up, 16)
	return e.get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _stay(path: String, side: float) -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(path)
	await create_timer(0.4).timeout
	for wall: Node in current_scene.get_children(): # Âncora escondida: testa com a parede já aberta
		if wall.name.begins_with("ParedeRachada"):
			wall.call("apply_collected")
	await create_timer(0.2).timeout
	var p: Node2D = current_scene.get_node("Player")
	p.global_position = (current_scene.get_node("Checkpoint") as Node2D).global_position + Vector2(side, -28)
	p.set("velocity", Vector2.ZERO)
	var hp: int = p.get("current_hp")
	var closest := INF
	var who := ""
	var aimed := false
	var left := STAY
	while left > 0.0:
		await create_timer(0.1).timeout
		left -= 0.1
		for e: Node in current_scene.get_node("Enemies").get_children():
			if not e is Node2D or e.get("is_dead") == true:
				continue
			var d := (e as Node2D).global_position.distance_to(p.global_position)
			if d < closest and _in_sight(e as Node2D, p):
				closest = d
				who = e.name
			# Prisma Vigia: 0 = parado; fora disso está mirando ou atirando
			if e.has_signal("beam_fired") and int(e.get("ai_state")) != 0:
				aimed = true
	check(int(p.get("current_hp")) == hp and not aimed and closest > 200.0, "%s, %s da Âncora: ninguém ataca (mais perto à vista: %s a %.0f px)"
		% [path.get_file(), "esquerda" if side < 0 else "direita", who, closest])
