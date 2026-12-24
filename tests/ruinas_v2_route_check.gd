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
	await _check_escadaria()
	await _check_limiar()
	await _check_salao()
	await _check_ponte()
	await _check_poco()
	await _check_colosso()
	await _check_visao()
	_check_single_amber()
	for scene in ["ruinas_00_leito.tscn", "ruinas_01_despertar.tscn", "ruinas_02_escadaria.tscn", "ruinas_03_limiar.tscn", "ruinas_04_salao.tscn",
			"ruinas_05_corredor.tscn", "ruinas_06_galeria.tscn", "ruinas_07_ancora_colosso.tscn", "ruinas_08_arena.tscn",
			"ruinas_09_visao.tscn"]:
		_check_decor_grounded(load(DIR + scene).instantiate())
		_check_nothing_floats(load(DIR + scene).instantiate())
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
	return pos.y > py(row) - 6.0 and pos.y < py(row) + 20.0 and pos.x > c0 * 32.0 and pos.x < (c1 + 1) * 32.0

## Sala 9 (bug de 22/12): quem cai à direita do altar volta por um degrau. O beiral da saída continua
## pedindo o Dash: do degrau, só pulando, não chega.
func _check_visao() -> void:
	var p: Node = await _open("ruinas_09_visao.tscn")
	current_scene.get_node("Items/DashColossoVeloz").free() # a cerimônia pausaria o jogo
	current_scene.get_node("Visao").free()
	var pos := await _hop(p, Vector2(mx(15), py(4)), "move_left", 2, 13, 13)
	check(_landed(pos, 2, 13, 13), "Visão: do chão à direita, sobe no degrau (%s)" % pos)
	pos = await _hop(p, Vector2(mx(13), py(2)), "move_left", 0, 10, 12)
	check(_landed(pos, 0, 10, 12), "Visão: do degrau da direita, volta ao topo do altar (%s)" % pos)
	pos = await _hop(p, Vector2(cx_of(14), py(2)), "move_right", 0, 20, 24)
	check(not _landed(pos, 0, 20, 24), "Visão: do degrau, sem Dash, o beiral da saída não alcança (%s)" % pos)

## Cura é rara: no nível 1 inteiro (salas 1–9) há um único Veio de Âmbar, na sala antes do chefe.
func _check_single_amber() -> void:
	var found: Array[String] = []
	for i in range(1, 10):
		var dir := DirAccess.open(DIR)
		for f in dir.get_files():
			if f.begins_with("ruinas_%02d" % i) and f.ends_with(".tscn"):
				var room: Node = load(DIR + f).instantiate()
				for item: Node in room.get_node("Items").get_children():
					if item.name.begins_with("VeioDeAmbar"):
						found.append(f)
				room.free()
	check(found == ["ruinas_07_ancora_colosso.tscn"], "Nível 1: um único Veio de Âmbar, perto do chefe %s" % [found])

## Nada de pedra solta no ar: cada bloco de pedra encosta na borda da sala (paredes, teto, chão) ou
## está apoiado numa coluna de sustentação. Cada fileira de plataforma encosta em pedra em pelo menos
## uma ponta (beiral ou ponte); lajes soltas só penduradas (HangingSlab, fora do TileMap).
func _check_nothing_floats(room: Node) -> void:
	var terrain: TileMapLayer = room.get_node("Terrain")
	var used := terrain.get_used_rect()
	var solid := {}
	for cell: Vector2i in terrain.get_used_cells():
		if terrain.get_cell_atlas_coords(cell) == Vector2i(0, 0):
			solid[cell] = true
	var anchors := {}
	for d: Node in room.get_node("DecorBack").get_children():
		if d.name.begins_with("PeitoAoFundo"): # Vale: a coluna e as costelas da pintura do fundo seguram o esterno
			var top: PackedVector2Array = (d as Polygon2D).polygon
			var held := Vector2i(floori((top[0].x + top[1].x) / 64.0), floori((top[0].y - 11.0) / 32.0) - 1)
			if held.x >= 38 and held.x <= 54:
				continue # onde o esterno se partiu
			check(solid.has(held), "%s: %s entra na pedra de cima" % [room.name, d.name])
			anchors[held] = true
		if d.name.begins_with("Sustentacao"):
			var top_y: float = (d as Node2D).position.y - float(d.get("height"))
			var cell := Vector2i(floori((d as Node2D).position.x / 32.0), roundi((top_y - 11.0) / 32.0) - 1)
			check(solid.has(cell), "%s: coluna %s encosta no piso de cima" % [room.name, d.name])
			anchors[cell] = true
	var seen := {}
	var loose: Array[Vector2i] = []
	for start: Vector2i in solid:
		if seen.has(start):
			continue
		var stack: Array[Vector2i] = [start]
		seen[start] = true
		var anchored := false
		while not stack.is_empty():
			var c: Vector2i = stack.pop_back()
			if c.x == used.position.x or c.y == used.position.y or c.x == used.end.x - 1 or c.y == used.end.y - 1 or anchors.has(c):
				anchored = true
			for o: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if solid.has(c + o) and not seen.has(c + o):
					seen[c + o] = true
					stack.append(c + o)
		if not anchored:
			loose.append(start)
	for cell: Vector2i in terrain.get_used_cells():
		if terrain.get_cell_atlas_coords(cell) == Vector2i(1, 0) and terrain.get_cell_atlas_coords(cell + Vector2i.LEFT) != Vector2i(1, 0):
			var end := cell
			while terrain.get_cell_atlas_coords(end + Vector2i.RIGHT) == Vector2i(1, 0):
				end += Vector2i.RIGHT
			if not solid.has(cell + Vector2i.LEFT) and not solid.has(end + Vector2i.RIGHT):
				loose.append(cell)
	check(loose.is_empty(), "%s: nada de pedra ou plataforma solta no ar %s" % [room.name, loose])
	room.free()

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
	# fosso de espinhos (colunas 13-19): largo demais para um pulo, passa com o golpe para baixo
	var pos := await _hop(p, Vector2(mx(12), py(6)), "move_right", 6, 20, 24)
	check(pos.x < cx_of(20), "Limiar: o fosso não passa só pulando (%s)" % pos)
	await wait(1.2) # os espinhos devolvem o player ao chão seguro
	pos = await _pogo_hop(p, Vector2(mx(12), py(6)), 15.5)
	check(_landed(pos, 6, 20, 24), "Limiar: atravessa o fosso quicando nos espinhos (%s)" % pos)
	# colunata partida, beiral e laje de uma corrente até a torre da saída
	for j: Array in [
			[Vector2(23, 6), Vector3(3, 25, 26), "chão -> 1ª coluna"],
			[Vector2(26, 3), Vector3(0, 29, 30), "1ª -> 2ª coluna"],
			[Vector2(30, 0), Vector3(-3, 33, 34), "2ª coluna -> laje de uma corrente"],
			[Vector2(34, -3), Vector3(-6, 37, 47), "laje -> torre da saída"],
			# quem cai da laje volta pelo beiral da 2ª coluna
			[Vector2(35, 6), Vector3(3, 31, 32), "chão -> beiral da coluna", "move_left"],
			[Vector2(31, 3), Vector3(0, 29, 30), "beiral -> topo da 2ª coluna", "move_left"]]:
		var start: Vector2 = j[0]
		var dest: Vector3 = j[1]
		var dir: String = j[3] if j.size() > 3 else "move_right"
		pos = await _hop(p, Vector2(mx(start.x), py(start.y)), dir, dest.x, dest.y, dest.z)
		check(_landed(pos, dest.x, dest.y, dest.z), "Limiar: %s (%s)" % [j[2], pos])
		await wait(0.1)

## Pulo para a direita e, depois de passar a coluna `strike_col` caindo e já perto dos espinhos
## (pés a menos de `strike_height` px da linha do chão), golpe para baixo (S + J).
## Segue segurando a direita e diz onde pousou.
func _pogo_hop(p: Node, start: Vector2, strike_col: float, strike_height := 40.0) -> Vector2:
	p.global_position = start
	p.velocity = Vector2.ZERO
	await wait(0.3)
	Input.action_press("jump")
	Input.action_press("move_right")
	var struck := false
	var airborne := false
	var landing := Vector2.INF
	for i in 150:
		await physics_frame
		if not struck and p.global_position.x > strike_col * 32.0 and p.velocity.y > 0.0 \
				and p.global_position.y + 28.0 > start.y + 28.0 - strike_height:
			Input.action_release("jump")
			Input.action_press("move_down")
			Input.action_press("attack")
			struck = true
		elif struck and Input.is_action_pressed("attack"):
			Input.action_release("attack")
		elif struck and p.velocity.y < 0.0:
			Input.action_release("move_down")
		if not p.is_on_floor():
			airborne = true
		elif airborne:
			landing = p.global_position
			break
	for action in ["jump", "move_right", "move_down", "attack"]:
		Input.action_release(action)
	return landing if landing != Vector2.INF else p.global_position

## Escadaria: quem volta da Âncora do Limiar sobe do fundo até o andar do meio por beirais presos na parede.
func _check_escadaria() -> void:
	var p := await _open("ruinas_02_escadaria.tscn")
	for j: Array in [
			[Vector2(1, 4), Vector3(1, 0, 2), "fundo -> beiral 1", ""],
			[Vector2(1, 1), Vector3(-2, 3, 5), "beiral 1 -> beiral 2", "move_right"],
			[Vector2(5, -2), Vector3(-4, 6, 12), "beiral 2 -> andar do meio", "move_right"]]:
		var start: Vector2 = j[0]
		var dest: Vector3 = j[1]
		var pos := await _hop(p, Vector2(mx(start.x), py(start.y)), j[3], dest.x, dest.y, dest.z)
		check(_landed(pos, dest.x, dest.y, dest.z), "Escadaria: %s (%s)" % [j[2], pos])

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
	# desvio alto: laje curta, beiral preso na parede esquerda e a laje comprida da memória
	var pos := await _hop(p, Vector2(mx(3), py(-6)), "move_left", -9, 0, 2)
	check(_landed(pos, -9, 0, 2), "Salão: laje curta do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(1), py(-9)), "", -12, 0, 2)
	check(_landed(pos, -12, 0, 2), "Salão: beiral do desvio (%s)" % pos)
	pos = await _hop(p, Vector2(mx(2), py(-12)), "move_right", -15, 5, 15)
	check(_landed(pos, -15, 5, 15), "Salão: laje da memória (%s)" % pos)

## Uma lista de pulos guiados [início (coluna, linha), destino (linha, coluna inicial, final), nome, direção].
func _hops(p: Node, area: String, jumps: Array) -> void:
	for j: Array in jumps:
		var start: Vector2 = j[0]
		var dest: Vector3 = j[1]
		var dir: String = j[3] if j.size() > 3 else "move_right"
		var pos := await _hop(p, Vector2(mx(start.x), py(start.y)), dir, dest.x, dest.y, dest.z)
		check(_landed(pos, dest.x, dest.y, dest.z), "%s: %s (%s)" % [area, j[2], pos])
		await wait(0.1)

## Golpes seguidos virado para `dir` (quebra parede rachada).
func _strike(dir: String, times: int) -> void:
	Input.action_press(dir)
	await wait(0.1) # tempo de virar (encostado na parede, não anda)
	Input.action_release(dir)
	for i in times:
		Input.action_press("attack")
		await physics_frame
		await physics_frame
		Input.action_release("attack")
		await wait(0.6)

## Ponte das Correntes: a ponte inteira só com pulo (sem dash, que só vem na sala 6) e o caminho opcional:
## a subida pelas lajes do 2º pilar até o alçapão da galeria de cima e o fosso de espinhos dela (pogo).
## A rota de porta a porta (sem teletransporte) fica no ruinas_critical_path_check.
func _check_ponte() -> void:
	var p := await _open("ruinas_05_corredor.tscn")
	await _hops(p, "Ponte", [
		[Vector2(8, -1), Vector3(0, 13, 22), "patamar -> 1º vão da ponte"],
		[Vector2(21, -1), Vector3(-1, 25, 28), "ponte -> laje fixa"],
		[Vector2(27, -2), Vector3(0, 32, 48), "laje -> 2º vão (o do Oco)"],
		[Vector2(47, -1), Vector3(-2, 51, 53), "ponte -> laje que vira"],
		[Vector2(52, -3), Vector3(-1, 56, 59), "laje que vira -> laje fixa"],
		[Vector2(58, -2), Vector3(0, 63, 70), "laje -> 3º vão"],
		[Vector2(69, -1), Vector3(-2, 74, 76), "ponte -> laje que vira"],
		[Vector2(75, -3), Vector3(-1, 79, 95), "laje que vira -> patamar da saída"],
		[Vector2(47, -1), Vector3(-3, 44, 46), "opcional: pilar -> laje que vira", "move_left"],
		[Vector2(45, -4), Vector3(-6, 37, 43), "opcional: laje que vira -> laje fixa", "move_left"],
		[Vector2(40, -7), Vector3(-9, 38, 42), "opcional: laje fixa -> alçapão da galeria", ""]])
	# não há mais coluna entre o patamar e a porta: andando, chega-se à saída
	check(current_scene.get_node("Terrain").get_cell_source_id(Vector2i(86, -2)) == -1 and
		current_scene.get_node("Terrain").get_cell_source_id(Vector2i(87, -2)) == -1,
		"Ponte: nada fecha a passagem do patamar até a porta")
	check(current_scene.has_node("Items/FolegoDoColosso"), "Ponte: o Fôlego do Colosso fica na galeria de cima")
	# o fosso de espinhos da galeria não passa só pulando (tem 7 tiles): pede o golpe para baixo
	var pos := await _hop(p, Vector2(mx(49), py(-9)), "move_right", -9, 57, 67)
	check(pos.x < cx_of(57), "Ponte: o fosso da galeria não passa só pulando (%s)" % pos)

## Poço da Galeria: sobe os quatro andares (beirais, lajes, fosso de espinhos) até o topo (sem Dash:
## ele foi para a sala 9) e o nicho secreto do andar 2 guarda a Lança Cristalina atrás da parede rachada.
func _check_poco() -> void:
	var p := await _open("ruinas_06_galeria.tscn")
	await _hops(p, "Poço", [
		[Vector2(41, 5), Vector3(3, 40, 43), "chão -> beiral", ""],
		[Vector2(41, 2), Vector3(0, 40, 43), "beiral -> beiral", ""],
		[Vector2(40, -1), Vector3(-3, 24, 37), "beiral -> andar 1", "move_left"],
		[Vector2(25, -4), Vector3(-4, 18, 21), "andar 1 -> laje sobre o buraco", "move_left"],
		[Vector2(19, -5), Vector3(-3, 0, 15), "laje -> andar 1 (esquerda)", "move_left"],
		[Vector2(2, -4), Vector3(-6, 0, 3), "andar 1 -> beiral", ""],
		[Vector2(2, -7), Vector3(-9, 0, 3), "beiral -> beiral", ""],
		[Vector2(3, -10), Vector3(-12, 6, 17), "beiral -> andar 2"],
		[Vector2(17, -13), Vector3(-12, 22, 43), "andar 2: pula o fosso de espinhos"],
		[Vector2(41, -13), Vector3(-15, 40, 43), "andar 2 -> beiral", ""],
		[Vector2(41, -16), Vector3(-18, 40, 43), "beiral -> beiral", ""],
		[Vector2(40, -19), Vector3(-21, 22, 37), "beiral -> andar 3", "move_left"],
		[Vector2(23, -22), Vector3(-22, 16, 18), "andar 3 -> laje que vira", "move_left"],
		[Vector2(17, -23), Vector3(-21, 0, 13), "laje que vira -> andar 3 (esquerda)", "move_left"],
		[Vector2(2, -22), Vector3(-24, 0, 3), "andar 3 -> beiral", ""],
		[Vector2(2, -25), Vector3(-27, 0, 3), "beiral -> beiral", ""],
		[Vector2(3, -28), Vector3(-30, 6, 20), "beiral -> topo"]])
	check(not current_scene.has_node("Items/DashColossoVeloz"), "Poço: o Dash não fica mais aqui (foi para a sala 9)")
	check(current_scene.has_node("ParedeRachada1") and current_scene.has_node("Items/LancaCristalina"),
		"Poço: parede rachada no andar 2 guarda a Lança Cristalina")
	var cam: Camera2D = current_scene.get_node("GameCamera")
	check(cam.limit_right >= cx_of(49), "Poço: a câmera mostra o nicho dentro da parede")

## Âncora do Colosso: o poço e a passagem do antigo atalho para a sala 3 estão fechados (backtracking futuro).
func _check_colosso() -> void:
	await _open("ruinas_07_ancora_colosso.tscn")
	var terrain: TileMapLayer = current_scene.get_node("Terrain")
	var closed := true
	for c in range(60, 69):
		for r in range(-1, 6):
			if terrain.get_cell_source_id(Vector2i(c, r)) == -1:
				closed = false
	check(closed and not current_scene.has_node("Exits/ParaAtalho"), "Âncora do Colosso: o atalho para a sala 3 está fechado")

