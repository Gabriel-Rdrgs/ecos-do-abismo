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
func cx_of(c: float) -> float: return 32.0 * c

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
	var salao: Node = load(DIR + "ruinas_04_salao.tscn").instantiate()
	check(salao.get_node("Items").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("VeioDeAmbar")).size() == 1,
		"Salão: um único Veio de Âmbar (cura é rara)")
	salao.free()
	for scene in ["ruinas_01_despertar.tscn", "ruinas_02_escadaria.tscn", "ruinas_03_limiar.tscn", "ruinas_04_salao.tscn"]:
		_check_decor_grounded(load(DIR + scene).instantiate())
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
	var airborne := false
	var landing := Vector2.INF
	for i in 90:
		await physics_frame
		var inside: bool = p.global_position.x > c0 * 32.0 + 14.0 and p.global_position.x < (c1 + 1) * 32.0 - 14.0
		if holding and inside and p.global_position.y + 28.0 < fy(row):
			Input.action_release(dir)
			holding = false
		if not p.is_on_floor():
			airborne = true
		elif airborne:
			landing = p.global_position # onde pousou (a laje de uma corrente vira logo depois)
			break
	if holding:
		Input.action_release(dir)
	Input.action_release("jump")
	if landing != Vector2.INF:
		return landing
	await wait(0.2)
	return p.global_position

## Pousou na linha `row` (até 20 px abaixo: o capuz do colosso é arredondado, não plano; um pulo que
## não alcança cai pelo menos 3 tiles, então a folga não esconde erro).
func _landed(pos: Vector2, row: float, c0: float, c1: float) -> bool:
	return pos.y > py(row) - 3.0 and pos.y < py(row) + 20.0 and pos.x > c0 * 32.0 and pos.x < (c1 + 1) * 32.0

## Nada de decoração flutuando: o pé de cada estátua, coluna, estela etc. (o meio de 60% da largura)
## tem que estar inteiro em cima de pedra, e o espaço logo acima do pé tem que estar livre.
## O que é pendurado (nome "Pendurado...", ex.: estandarte) tem que tocar o teto em cima.
func _check_decor_grounded(room: Node) -> void:
	var terrain: TileMapLayer = room.get_node("Terrain")
	var floating: Array[String] = []
	for group in ["Decor", "DecorBack"]:
		for d: Node in room.get_node(group).get_children():
			var sprite := d as Sprite2D
			if sprite == null or sprite.name.begins_with("Corrente"):
				continue
			if sprite.name.begins_with("Pendurado"):
				var top_row := roundi((sprite.position.y + 2.0 - 11.0) / 32.0) - 1
				if terrain.get_cell_source_id(Vector2i(floori(sprite.position.x / 32.0), top_row)) == -1:
					floating.append("%s (%.0f, %.0f)" % [sprite.name, sprite.position.x, sprite.position.y])
				continue
			var row := roundi((sprite.position.y - 2.0 - 11.0) / 32.0)
			var half := sprite.texture.get_width() * sprite.scale.x * 0.3
			var ok := terrain.get_cell_source_id(Vector2i(floori(sprite.position.x / 32.0), row - 1)) == -1
			var x := sprite.position.x - half
			while x <= sprite.position.x + half:
				if terrain.get_cell_source_id(Vector2i(floori(x / 32.0), row)) == -1:
					ok = false
				x += 8.0
			if not ok:
				floating.append("%s (%.0f, %.0f)" % [sprite.name, sprite.position.x, sprite.position.y])
	check(floating.is_empty(), "%s: decoração toda apoiada no chão %s" % [room.name, floating])
	room.free()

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
	# poço de lajes à direita do pilar: chão -> laje -> laje de uma corrente -> laje -> viga de cima
	pos = await _hop(p, Vector2(mx(32), py(5)), "move_right", 3, 33, 36)
	check(_landed(pos, 3, 33, 36), "Limiar: poço, 1ª laje (%s)" % pos)
	pos = await _hop(p, Vector2(mx(33), py(3)), "move_left", 0, 30, 32)
	check(_landed(pos, 0, 30, 32), "Limiar: poço, laje de uma corrente (%s)" % pos)
	pos = await _hop(p, Vector2(mx(32), py(0)), "move_right", -3, 35, 38)
	check(_landed(pos, -3, 35, 38), "Limiar: poço, 3ª laje (%s)" % pos)
	pos = await _hop(p, Vector2(mx(37), py(-3)), "", -6, 30, 39)
	check(_landed(pos, -6, 30, 39), "Limiar: poço, sobe para a viga (%s)" % pos)

func _check_salao() -> void:
	var p := await _open("ruinas_04_salao.tscn")
	var jumps := [
		# [início (coluna, linha), destino (linha, coluna inicial, coluna final), nome]
		# rota de cima: lajes penduradas e cabeças dos colossos até a sacada (Veio de Âmbar)
		[Vector2(6, -6), Vector3(-6, 10, 14), "entrada -> laje 1"],
		[Vector2(14, -6), Vector3(-5, 18, 20), "laje 1 -> laje 2 (uma corrente)"],
		[Vector2(20, -5), Vector3(-7, 23, 26), "laje 2 -> laje 3 (sobe 2)"],
		[Vector2(26, -7), Vector3(-6, 29, 31), "laje 3 -> cabeça do 1º colosso"],
		[Vector2(31, -6), Vector3(-5, 35, 37), "cabeça -> laje 4 (uma corrente)"],
		[Vector2(37, -5), Vector3(-6, 41, 45), "laje 4 -> laje 5"],
		[Vector2(45, -6), Vector3(-5, 49, 51), "laje 5 -> laje 6 (uma corrente)"],
		[Vector2(51, -5), Vector3(-6, 56, 58), "laje 6 -> cabeça do 2º colosso"],
		[Vector2(58, -6), Vector3(-5, 61, 64), "cabeça -> laje 7"],
		[Vector2(64, -5), Vector3(-5, 68, 72), "laje 7 -> laje 8"],
		[Vector2(72, -5), Vector3(-5, 76, 78), "laje 8 -> laje 9 (uma corrente)"],
		[Vector2(78, -5), Vector3(-4, 80, 95), "laje 9 -> sacada da saída"],
		# quem cai depois de um colosso sobe pelo lado direito dele e retoma pela cabeça
		[Vector2(40, 6), Vector3(3, 36, 37), "caiu depois do 1º colosso: entulho", "move_left"],
		[Vector2(37, 3), Vector3(0, 34, 35), "1º colosso: mão", "move_left"],
		[Vector2(35, 0), Vector3(-3, 32, 33), "1º colosso: ombro", "move_left"],
		[Vector2(33, -3), Vector3(-6, 30, 31), "1º colosso: cabeça (retoma a rota)", "move_left"],
		[Vector2(67, 6), Vector3(3, 63, 64), "caiu depois do 2º colosso: entulho", "move_left"],
		[Vector2(64, 3), Vector3(0, 61, 62), "2º colosso: mão", "move_left"],
		[Vector2(62, 0), Vector3(-3, 59, 60), "2º colosso: ombro", "move_left"],
		[Vector2(60, -3), Vector3(-6, 57, 58), "2º colosso: cabeça (retoma a rota)", "move_left"],
		[Vector2(45, 6), Vector3(6, 50, 54), "chão: pula o fosso de espinhos"],
		# caiu antes do 1º colosso: escadaria até a entrada
		[Vector2(17, 6), Vector3(3, 13, 15), "chão -> escadaria (1º degrau)", "move_left"],
		[Vector2(13, 3), Vector3(0, 10, 12), "escadaria: 2º degrau", "move_left"],
		[Vector2(10, 0), Vector3(-3, 7, 9), "escadaria: 3º degrau", "move_left"],
		[Vector2(7, -3), Vector3(-6, 0, 6), "escadaria -> entrada da rota de cima", "move_left"],
	]
	for j: Array in jumps:
		var start: Vector2 = j[0]
		var dest: Vector3 = j[1]
		var dir: String = j[3] if j.size() > 3 else "move_right"
		var pos := await _hop(p, Vector2(mx(start.x), py(start.y)), dir, dest.x, dest.y, dest.z)
		check(_landed(pos, dest.x, dest.y, dest.z), "Salão: %s (%s)" % [j[2], pos])
	# o chão de baixo nunca é atalho para a frente: as costas dos colossos e a torre da saída não se escalam
	for wall: Array in [[Vector2(26, 6), 28, "costas do 1º colosso"], [Vector2(53, 6), 55, "costas do 2º colosso"],
			[Vector2(78, 6), 80, "torre da saída"]]:
		var from: Vector2 = wall[0]
		var top := await _hop(p, Vector2(mx(from.x), py(from.y)), "move_right", -12, wall[1], wall[1] + 3)
		check(top.y > py(3) + 4.0 or top.x < cx_of(wall[1]), "Salão: não dá para subir pelas %s (%s)" % [wall[2], top])
	# desvio alto: beirais na parede esquerda até a viga da memória
	var pos := await _hop(p, Vector2(mx(3), py(-6)), "move_left", -9, 0, 1)
	check(_landed(pos, -9, 0, 1), "Salão: 1º beiral do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(1), py(-9)), "move_right", -12, 3, 5)
	check(_landed(pos, -12, 3, 5), "Salão: 2º beiral do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(5), py(-12)), "move_right", -15, 7, 17)
	check(_landed(pos, -15, 7, 17), "Salão: viga da memória (%s)" % pos)
