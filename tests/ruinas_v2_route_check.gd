extends SceneTree

## Teste automático das Áreas 1–4 das Ruínas (layout v2), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/ruinas_v2_route_check.gd
## Simula, com teclas de verdade, os pulos que decidem a rota (degraus, beirais, lajes, vãos)
## e a queda sem volta do Despertar para a Escadaria. Os mapas estão em tools/levels/ruinas_v2/.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

## Topo da linha r e centro do player em pé nela; meio da coluna c.
func fy(r: float) -> float: return 11.0 + 32.0 * r
func py(r: float) -> float: return fy(r) - 28.0
func mx(c: float) -> float: return 32.0 * c + 16.0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	await _check_despertar()
	await _check_limiar()
	await _check_salao()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

## Abre a sala sem inimigos e devolve o player.
func _open(scene: String) -> Node:
	change_scene_to_file(DIR + scene)
	await wait(0.5)
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	return current_scene.get_node("Player")

## Põe o player em `start` e pula segurando o botão (pulo inteiro), guiando no ar como um
## jogador: segura `dir` até estar ACIMA do destino (linha `row`, colunas c0..c1) e então solta.
## dir vazio = pulo parado. Diz onde ele parou.
func _hop(p: Node, start: Vector2, dir: String, row: float, c0: float, c1: float) -> Vector2:
	p.global_position = start
	p.velocity = Vector2.ZERO
	await wait(0.3)
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	var holding := dir != ""
	for i in 90:
		await physics_frame
		var inside: bool = p.global_position.x > c0 * 32.0 + 14.0 and p.global_position.x < (c1 + 1) * 32.0 - 14.0
		if holding and inside and p.global_position.y + 28.0 < fy(row):
			Input.action_release(dir)
			holding = false
	if holding:
		Input.action_release(dir)
	Input.action_release("jump")
	await wait(0.2)
	return p.global_position

func _landed(pos: Vector2, row: float, c0: float, c1: float) -> bool:
	return absf(pos.y - py(row)) < 3.0 and pos.x > c0 * 32.0 and pos.x < (c1 + 1) * 32.0

func _check_despertar() -> void:
	var p := await _open("ruinas_01_despertar.tscn")
	var pos := await _hop(p, Vector2(mx(26), py(5)), "move_right", 2, 28, 41)
	check(_landed(pos, 2, 28, 41), "Despertar: sobe o degrau alto (%s)" % pos)
	pos = await _hop(p, Vector2(mx(48), py(4)), "move_right", 4, 53, 60)
	check(_landed(pos, 4, 53, 60), "Despertar: pula o fosso dos espinhos (%s)" % pos)
	# a queda: anda para o buraco e cai até a Escadaria (sem andar sozinho para o lado)
	p.global_position = Vector2(mx(63), py(4) - 40)
	await wait(2.5)
	check(current_scene.scene_file_path.ends_with("ruinas_02_escadaria.tscn"), "Despertar: a queda leva à Escadaria")
	p = current_scene.get_node("Player")
	await wait(1.0)
	check(p.is_on_floor() and _landed(p.global_position, -20, 0, 15),
		"Escadaria: cai do poço no primeiro patamar (%s)" % p.global_position)

func _check_limiar() -> void:
	var p := await _open("ruinas_03_limiar.tscn")
	var pos := await _hop(p, Vector2(mx(23), py(6)), "move_right", 3, 25, 27)
	check(_landed(pos, 3, 25, 27), "Limiar: 1º beiral do pilar (%s)" % pos)
	pos = await _hop(p, Vector2(mx(25), py(3)), "move_left", 0, 21, 23)
	check(_landed(pos, 0, 21, 23), "Limiar: 2º beiral (%s)" % pos)
	pos = await _hop(p, Vector2(mx(23), py(0)), "move_right", -3, 25, 27)
	check(_landed(pos, -3, 25, 27), "Limiar: 3º beiral (%s)" % pos)
	pos = await _hop(p, Vector2(mx(26), py(-3)), "", -6, 9, 27)
	check(_landed(pos, -6, 9, 27), "Limiar: atravessa a viga de baixo para cima (%s)" % pos)

func _check_salao() -> void:
	var p := await _open("ruinas_04_salao.tscn")
	var jumps := [
		# [início (coluna, linha), destino (linha, coluna inicial, coluna final), nome]
		[Vector2(6, -6), Vector3(-6, 10, 14), "entrada -> 1ª laje"],
		[Vector2(14, -6), Vector3(-4, 18, 21), "1ª -> 2ª laje"],
		[Vector2(21, -4), Vector3(-7, 25, 30), "2ª -> 3ª laje (sobe 3)"],
		[Vector2(30, -7), Vector3(-6, 34, 38), "3ª -> 4ª laje"],
		[Vector2(38, -6), Vector3(-5, 42, 46), "4ª -> 5ª laje"],
		[Vector2(46, -5), Vector3(-7, 50, 54), "5ª -> 6ª laje (sobe 2)"],
		[Vector2(54, -7), Vector3(-5, 58, 63), "6ª -> 7ª laje"],
		[Vector2(63, -5), Vector3(-3, 65, 69), "7ª -> 8ª laje"],
		[Vector2(69, -3), Vector3(0, 74, 95), "8ª laje -> encontro das rotas"],
		[Vector2(66, 6), Vector3(3, 70, 73), "chão de baixo -> degrau"],
		[Vector2(72, 3), Vector3(0, 74, 95), "degrau -> encontro das rotas"],
	]
	for j: Array in jumps:
		var start: Vector2 = j[0]
		var dest: Vector3 = j[1]
		var pos := await _hop(p, Vector2(mx(start.x), py(start.y)), "move_right", dest.x, dest.y, dest.z)
		check(_landed(pos, dest.x, dest.y, dest.z), "Salão: %s (%s)" % [j[2], pos])
	# desvio alto: beirais na parede esquerda até a viga da memória
	var pos := await _hop(p, Vector2(mx(3), py(-6)), "move_left", -9, 0, 1)
	check(_landed(pos, -9, 0, 1), "Salão: 1º beiral do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(1), py(-9)), "move_right", -12, 3, 5)
	check(_landed(pos, -12, 3, 5), "Salão: 2º beiral do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(5), py(-12)), "move_right", -15, 7, 17)
	check(_landed(pos, -15, 7, 17), "Salão: viga da memória (%s)" % pos)
