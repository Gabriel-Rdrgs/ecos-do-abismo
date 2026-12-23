extends SceneTree

## Teste do Golem Espelhado (elite das Cavernas, K6).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/golem_espelhado_check.gd
## Confere: espera no posto; magia pela frente volta e pelas costas entra; de longe, fileira de 3 cristais para a frente;
## a maça tem aviso maior que a do Golem; na metade da vida as placas caem (não reflete, vira mais rápido); a maça abre a
## parede do Coração de Âmbar; longe do posto ele desiste; vencido: marca e não volta. Sem tipos do jogo (ver room_transition_check.gd).

const ROOM := "res://scenes/world/cavernas/cavernas_06_espelhos.tscn"
const PATROL := 0
const CHASE := 1
const WINDUP := 3
var fails := 0
var p: Node2D
var e: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func mx(c: float) -> float: return 32.0 * c + 16.0
func fy(r: float) -> float: return 11.0 + 32.0 * r

func _open() -> void:
	change_scene_to_file(ROOM)
	await wait(0.6)
	p = current_scene.get_node("Player")
	e = current_scene.get_node_or_null("Enemies/GolemEspelhado")

func _place(c: float) -> void:
	p.global_position = Vector2(mx(c), fy(14) - 28)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))

## Um Dardo de Eco vindo de `side` (-1 = da esquerda dele); devolve quanta vida ele perdeu.
func _dart(side: int) -> int:
	var hp := int(e.get("current_hp"))
	var dart: Node2D = (load("res://scenes/projectiles/eco_projectile.tscn") as PackedScene).instantiate()
	dart.set("direction", -side)
	dart.set("caster_stats", p.get("stats"))
	current_scene.add_child(dart)
	dart.global_position = e.global_position + Vector2(120.0 * side, -30)
	await wait(0.5)
	return hp - int(e.get("current_hp"))

func _hazards() -> Array[Node]:
	return current_scene.find_children("PerigoNoChao*", "", true, false)

func _until(cond: Callable, limit: float) -> bool:
	for i in int(limit * 60.0):
		if cond.call():
			return true
		p.set("current_hp", int(p.get("max_hp")))
		await physics_frame
	return false

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	await _open()
	check(e != null, "K6: o Golem Espelhado guarda o beco")
	_place(40)
	var home := e.global_position.x
	await wait(1.0)
	check(absf(e.global_position.x - home) < 4.0 and int(e.get("ai_state")) == PATROL, "sem ninguém por perto, espera no lugar dele")

	# a magia (parado e sem IA, para medir só o espelho)
	e.set_physics_process(false)
	var facing := int(e.get("facing_direction"))
	check(await _dart(facing) == 0, "pela frente a magia não entra")
	check(await _dart(-facing) > 0, "pelas costas ela entra")
	e.set_physics_process(true)

	# de longe: a fileira de cristais
	e.call("set_facing", 1)
	_place(16)
	var seen: Array[float] = []
	check(await _until(func() -> bool: return bool(e.get("is_row")) and int(e.get("ai_state")) == WINDUP, 4.0), "de longe, prepara a fileira")
	check(await _until(func() -> bool:
		for h in _hazards():
			var x := (h as Node2D).global_position.x
			if not seen.has(x):
				seen.append(x)
		return seen.size() >= 3, 4.0), "três cristais, um depois do outro")
	check(seen.size() == 3 and seen[0] > e.global_position.x and seen[1] > seen[0] and seen[2] > seen[1], "a fileira corre para a frente dele")
	check(seen.size() > 0 and absf((_hazards()[0] as Node2D).global_position.y - fy(14)) < 6.0 if not _hazards().is_empty() else true, "os cristais saem do chão")
	await wait(1.6)

	# de perto: a maça, com aviso maior que a do Golem comum
	var golem: Node = (load("res://scenes/enemy/cavernas_golem.tscn") as PackedScene).instantiate()
	check(float(e.get("windup_time")) > float(golem.get("windup_time")) * 2.0, "a maça avisa por mais tempo que a do Golem (%.2f s)" % float(e.get("windup_time")))
	golem.free()

	# metade da vida: as placas caem
	e.set("current_hp", int(e.get("max_hp")) / 2 - 10)
	p.global_position.x = e.global_position.x + 70.0
	check(await _until(func() -> bool: return not bool(e.get("has_plates")), 8.0), "na metade da vida as placas caem")
	check(is_equal_approx(float(e.get("turn_time")), 0.45), "e ele se vira mais rápido")
	e.set_physics_process(false)
	await wait(0.2)
	check(await _dart(int(e.get("facing_direction"))) > 0, "sem placas, a magia entra pela frente")
	e.set_physics_process(true)

	# a maça abre a parede do segredo
	check(current_scene.has_node("ParedeRachada1"), "a parede rachada está fechada")
	e.global_position = Vector2(mx(6.2), fy(14))
	e.call("set_facing", -1)
	_place(5)
	check(await _until(func() -> bool:
		p.global_position.x = mx(5)
		return (current_scene.get_node("Terrain") as TileMapLayer).get_cell_source_id(Vector2i(4, 12)) == -1, 9.0), "a maça dele quebra a parede do beco")

	# longe do posto: desiste
	e.set("current_hp", 200)
	_place(34)
	await wait(1.0)
	check(int(e.get("ai_state")) == PATROL or e.get("target") == null, "longe, ele desiste")

	# vencido não volta
	e.set("current_hp", 1)
	e.call("_on_hurt", 5, Vector2.INF)
	check(bool(root.get_node("GameManager").call("has_flag", "golem_espelhado_vencido")), "vencido: marca da história")
	await wait(0.3)
	await _open()
	await wait(0.2)
	check(not is_instance_valid(e) or e == null or e.is_queued_for_deletion(), "não volta à sala")
	(current_scene.get_node("Enemies") as Node).call("respawn_all")
	await wait(0.3)
	check(not current_scene.has_node("Enemies/GolemEspelhado"), "nem depois de descansar")
	print("FALHAS: %d" % fails)
	quit(fails)
