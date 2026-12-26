extends "res://tests/vila_route_check.gd"

## Rota das salas C1 e C2 do Vale, só com teclas simuladas. Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_route_check.gd
## C1 (a volta no pé) → C2 (sobe a mão) → o vão de 10 com a Passada → a Âncora; e a volta.
## Sem a Passada o vão não se cruza; quem cai volta ao chão seguro com o dano da faixa (120).
## A regra da Passada, a pedra e as salas: vale_passada_check.gd.

const VALE := "res://scenes/world/vale/"
const VALE_ROOMS := ["vale_01_pe.tscn", "vale_02_braco.tscn", "vale_03_peito.tscn"]
const PE := [
	["walk", 48],
	["hop", "move_right", 19, 50, 53, "dedo 1"],
	["hop", "move_right", 17, 54, 57, "dedo 2"],
	["hop", "move_right", 15, 58, 61, "dedo 3"],
	["hop", "move_right", 13, 62, 65, "dedo 4"],
	["hop", "move_right", 11, 66, 67, "dedo 5"],
	["hop", "move_right", 9, 68, 71, "dedão"],
	["walk", 46],
	["hop", "", 9, 45, 47, "pula em cima da correia"],
	["exit", "move_left", "vale_02_braco.tscn"],
]
const MAO := [
	["walk", 91],
	["hop", "move_left", 12, 87, 89, "nó dos dedos 1"],
	["hop", "move_left", 10, 85, 86, "nó dos dedos 2"],
	["hop", "move_left", 8, 70, 84, "costas da mão"],
	["walk", 68],
	["land", 9, 66, 69, "polegar"],
	["walk", 64],
	["land", 14, 60, 65, "chão da palma"],
]

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _checks()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Em velocidade real: a duração do dash depende do relógio, e acelerado o vão ora passa, ora não.
func _checks() -> void:
	await _route_there_and_back()

## A sala trocou ou recarregou (morte): pega o player novo; chamar o antigo, já apagado, derruba o Godot.
func _tick() -> void:
	await super()
	if not is_instance_valid(p):
		p = root.get_node("GameManager").call("current_player")

func _enter_vale(scene: String, entry_id: String) -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	gm.get("visited_rooms").append("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	gm.set("_pending_entry", StringName(entry_id))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(VALE + scene)
	await _settle_room()
	p.get("abilities").call("unlock", &"dash")

func _put(col: float, row: float) -> void:
	p.global_position = Vector2(mx(col), py(row))
	p.velocity = Vector2.ZERO
	await _until_floor()

func _route_there_and_back() -> void:
	await _enter_vale("vale_01_pe.tscn", "do_pantano")
	if not await _route("C1", PE):
		return
	if not await _route("C2", MAO):
		return
	# sem a Passada: desvia da pegada pulando por cima dela
	await _walk_to(mx(65))
	await _hop("move_left", 14, 54, 58)
	check(int(current_scene.get_node("Pegada62").get("phase")) == 0, "dá para pular por cima da pegada")
	var hp: int = p.get("current_hp")
	await _walk_to(50 * 32.0 + 14.0)
	await _dash_jump_left()
	await _wait(1.0)
	check(p.global_position.x > 49 * 32.0, "sem a Passada o vão de 10 não se cruza (parou em %s)" % p.global_position)
	check(hp - int(p.get("current_hp")) == 120, "a queda tira 120 (%d)" % (hp - int(p.get("current_hp"))))
	check(await _cross(62, "move_left", 50 * 32.0 + 14.0), "com a Passada se cruza o vão para a esquerda (parou em %s)" % p.global_position)
	await _walk_to(mx(20))
	check(absf(p.global_position.x - (current_scene.get_node("Checkpoint") as Node2D).global_position.x) < 40.0, "chega na Âncora")
	check(await _cross(26, "move_right", 40 * 32.0 - 14.0), "e a volta para a direita (parou em %s)" % p.global_position)
	await _walk_to(mx(66))
	var up := await _hop("", 11, 66, 69)
	up = await _hop("", 9, 66, 69)
	up = await _hop("move_right", 8, 70, 84)
	check(_landed(up, 8, 70, 84), "sobe na mão pelo polegar (%s)" % up)
	check(await _exit("move_right", "vale_01_pe.tscn"), "volta para a C1")

## Pisa na pegada e corre sem parar até a beirada, pula e dá o dash: como um jogador.
func _cross(mark_col: int, dir: String, edge: float) -> bool:
	p.call("heal", 999)
	var mark: Node = current_scene.get_node("Pegada%d" % mark_col)
	for i in 600: # passou por cima dela antes: espera a esteira velha acabar
		if int(mark.get("phase")) == 0:
			break
		await _tick()
	await _walk_to(mx(mark_col))
	check(int(mark.get("phase")) == 1, "pegada %d acesa" % mark_col)
	await _walk_to(edge)
	if dir == "move_left":
		await _dash_jump_left()
	else:
		await _dash_jump_right()
	await _wait(0.4)
	return p.global_position.x < 40 * 32.0 if dir == "move_left" else p.global_position.x > 50 * 32.0
