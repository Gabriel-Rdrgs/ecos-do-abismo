extends SceneTree

## Teste automático do rascunho das Ruínas Cinzentas (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/ruinas_layout_check.gd
## Confere que cada porta leva a uma entrada que existe e simula, com teclas de verdade
## (Input.action_press), os pulos que decidem a rota: o 1º vão da Ponte e os três vãos da Âncora do
## Colosso (sem dash não passa; com dash passa), mais o desvio do Fôlego (só com dash). Por fim, vence o
## chefe provisório e confere que a porta da arena abre e continua aberta ao voltar.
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

func fy(r: int) -> float:
	return 11.0 + 32.0 * r

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	_check_doors()
	await _check_jumps()
	await _check_boss_gate()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

## Toda RoomExit aponta para uma cena que existe e que tem a RoomEntry pedida.
func _check_doors() -> void:
	var files := Array(DirAccess.get_files_at(DIR)).filter(func(f: String) -> bool: return f.ends_with(".tscn"))
	check(files.size() == 9, "9 salas (%d)" % files.size())
	for f: String in files:
		var room: Node = load(DIR + f).instantiate()
		for exit: Node in room.get_node("Exits").get_children():
			var target: String = exit.get("target_scene")
			var entry: StringName = exit.get("target_entry")
			var ok := ResourceLoader.exists(target)
			if ok:
				var other: Node = load(target).instantiate()
				ok = other.get_node("Entries").get_children().any(func(e: Node) -> bool: return e.get("entry_id") == entry)
				other.free()
			check(ok, "%s/%s -> %s (%s)" % [f.get_basename(), exit.name, target.get_file(), entry])
		room.free()

## Coloca o player, segura a direção, pula (e dá dash perto do alto do pulo, quando a velocidade
## de subida cai abaixo de `dash_after` px/s; -1 = sem dash) e diz onde ele parou.
func _jump(scene: String, start: Vector2, dir: String, dash_after := -1.0, run := 0.0) -> Vector2:
	change_scene_to_file(DIR + scene)
	await wait(0.5)
	var p: Node = current_scene.get_node("Player")
	p.get("abilities").unlock(&"dash") # aqui só importa o pulo (o dash é ganho na sala 6)
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free() # só o pulo importa aqui
	for item: Node in current_scene.get_node("Items").get_children():
		item.queue_free() # pegar um item pausa o jogo (cerimônia): fora daqui
	p.global_position = start
	await wait(0.3)
	Input.action_press(dir)
	if run > 0.0:
		await wait(run)
	Input.action_press("jump") # segura o pulo inteiro (soltar cedo dá pulo curto)
	await physics_frame
	await physics_frame
	if dash_after >= 0.0:
		# dash no alto do pulo: espera a subida acabar (não depende do relógio do teste)
		await physics_frame
		while p.velocity.y < -dash_after:
			await physics_frame
		Input.action_press("dash")
		await physics_frame
		await physics_frame
		Input.action_release("dash")
	await wait(1.2)
	Input.action_release("jump")
	Input.action_release(dir)
	await wait(0.3)
	return p.global_position

func _check_jumps() -> void:
	# Ponte: do patamar da entrada (até a coluna 9) ao 1º vão da ponte (colunas 13..22), só com pulo
	var pos := await _jump("ruinas_05_corredor.tscn", Vector2(9 * 32 + 16, fy(0) - 28), "move_right", -1.0, 0.1)
	check(pos.x > 13 * 32 and absf(pos.y - (fy(0) - 28)) < 4.0, "Ponte: pula do patamar para a ponte (%s)" % pos)
	# Âncora do Colosso: cada vão sai da beirada (12 px antes, andando 0,1 s: o pulo sai no tempo de coiote,
	# como um jogador que pula no último instante). Sem dash nem assim passa; com dash passa.
	var edge := func(col: int) -> float: return (col + 1) * 32.0 - 12.0
	# vão 1 (colunas 14..20, 7 tiles, mesma altura)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(13), fy(0) - 28), "move_right", -1.0, 0.1)
	check(pos.x < 21 * 32 or pos.y > fy(0), "Âncora do Colosso, vão 1: sem dash não passa (%s)" % pos)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(13), fy(0) - 28), "move_right", 40.0, 0.1)
	check(pos.x > 21 * 32 and absf(pos.y - (fy(0) - 28)) < 4.0, "Âncora do Colosso, vão 1: com dash passa (%s)" % pos)
	# vão 2 (colunas 30..35, 6 tiles e sobe 2)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(29), fy(0) - 28), "move_right", -1.0, 0.1)
	check(pos.x < 36 * 32 or pos.y > fy(-2), "Âncora do Colosso, vão 2: sem dash não passa (%s)" % pos)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(29), fy(0) - 28), "move_right", 40.0, 0.1)
	check(pos.x > 36 * 32 and absf(pos.y - (fy(-2) - 28)) < 4.0, "Âncora do Colosso, vão 2: com dash passa (%s)" % pos)
	# vão 3: da laje que vira (colunas 46..47) até o último patamar (coluna 55+, 7 tiles)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(47), fy(-1) - 28), "move_right", -1.0, 0.1)
	check(pos.x < 55 * 32 or pos.y > fy(-1), "Âncora do Colosso, vão 3: sem dash não passa (%s)" % pos)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(47), fy(-1) - 28), "move_right", 40.0, 0.1)
	check(pos.x > 55 * 32 and absf(pos.y - (fy(-1) - 28)) < 4.0, "Âncora do Colosso, vão 3: com dash passa (%s)" % pos)
	# desvio do Fôlego: da sacada (até a coluna 3, linha -6) ao nicho no teto (colunas 11..12, linha -6): só com dash
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(3), fy(-6) - 28), "move_right", -1.0, 0.1)
	check(pos.x < 11 * 32 or pos.y > fy(-6), "Fôlego: sem dash não alcança o nicho (%s)" % pos)
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(3), fy(-6) - 28), "move_right", 40.0, 0.1)
	check(pos.x > 11 * 32 and absf(pos.y - (fy(-6) - 28)) < 4.0, "Fôlego: com dash chega ao nicho (%s)" % pos)
	# nem do degrau de pedra (colunas 3..4, linha -3) dá para chegar ao nicho sem dash
	pos = await _jump("ruinas_07_ancora_colosso.tscn", Vector2(edge.call(4), fy(-3) - 28), "move_right", -1.0, 0.1)
	check(pos.x < 11 * 32 or pos.y > fy(-6), "Fôlego: do degrau, sem dash não alcança (%s)" % pos)

## Arena: o chefe morre -> BossGate some; ao recarregar a sala, nem chefe nem porta voltam.
func _check_boss_gate() -> void:
	change_scene_to_file(DIR + "ruinas_08_arena.tscn")
	await wait(0.5)
	check(current_scene.has_node("BossGate"), "Arena: porta fechada antes do chefe")
	current_scene.get_node("GuardiaoProvisorio")._die()
	await wait(0.2)
	check(not current_scene.has_node("BossGate"), "Arena: porta abre quando o chefe morre")
	change_scene_to_file(DIR + "ruinas_08_arena.tscn")
	await wait(0.5)
	check(not current_scene.has_node("BossGate") and not current_scene.has_node("GuardiaoProvisorio"),
		"Arena: chefe e porta continuam fora ao voltar")
