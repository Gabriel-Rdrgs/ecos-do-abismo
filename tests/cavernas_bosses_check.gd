extends SceneTree

## Teste dos chefes das Cavernas de Cristal, nas salas de verdade.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_bosses_check.gd
## Lapidário (K2, Mina dos Lapidários):
## - dorme até o jogador descer para a arena; aí acorda, a tranca da entrada fecha e a barra aparece;
## - lapidação: 4 cortes com a PAUSA antes do último (o ritmo que ensina a contar);
## - estocada: não aparável (dano mesmo aparando) e depois ele fica de costas;
## - corte em X: parry atordoa na hora;
## - na metade da vida "lapida a sala": 3 pontos laranja no chão;
## - morto: grava "lapidario_vencido", abre a tranca e o portão de cristal, vai para o save; voltando à
##   sala ele não está mais lá e o portão continua aberto.
## (O save do jogador é guardado antes e devolvido no fim.)

const DIR := "res://scenes/world/cavernas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
# CavernasLapidario.AiState
const L_DORMANT := 0
const L_CUT_WINDUP := 2
const L_CUT := 3
const L_THRUST_WINDUP := 6
const L_EXPOSED := 8
const L_X_HOLD := 9
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func fy(r: float) -> float: return 11.0 + 32.0 * r

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _check_lapidario()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _enter(scene: String, entry: String) -> void:
	var gm := root.get_node("GameManager")
	gm.set("_pending_entry", StringName(entry))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + scene)
	for i in 30:
		await physics_frame
	p = current_scene.get_node("Player")
	for i in 240:
		if not bool(p.get("transition").get("is_active")):
			break
		await physics_frame
	await wait(0.2)

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func _until(cond: Callable, max_sec: float) -> bool:
	var t := 0.0
	while t < max_sec:
		if cond.call():
			return true
		await physics_frame
		t += 1.0 / 60.0
	return false

## Player cheio e parado a `dx` px do Lapidário, no chão da arena, de frente para ele.
func _face(l: Node2D, dx: float) -> void:
	p.global_position = Vector2(l.global_position.x + dx, fy(18) - 28.0)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.call("face", -1 if dx > 0.0 else 1)
	p.get_node("Defense").call("reset")

func _check_lapidario() -> void:
	root.get_node("GameManager").new_game()
	await _enter("cavernas_02_mina.tscn", "porta_esq")
	var l: Node2D = current_scene.get_node("Enemies/Lapidario")
	var lock: Node = current_scene.get_node("TrancaDaArena")
	var gate: Node = current_scene.get_node("PortaoDeCristal")
	check(int(l.get("ai_state")) == L_DORMANT, "Lapidário: dorme enquanto o jogador está no degrau da entrada")
	check(not bool(lock.get("is_closed")), "Lapidário: a entrada da arena está aberta antes da luta")
	check(bool(gate.get("is_closed")), "Lapidário: o portão de cristal (para o Poço) está fechado")
	# desce para a arena
	_face(l, -300.0)
	var woke: bool = await _until(func() -> bool: return int(l.get("ai_state")) != L_DORMANT, 1.0)
	check(woke, "Lapidário: acorda quando o jogador desce para a arena")
	check(bool(lock.get("is_closed")), "Lapidário: a arena tranca")
	check(bool((l.get_node("HealthBar") as CanvasLayer).visible), "Lapidário: a barra de chefe aparece")
	l.set("rng", _fixed_rng())
	# lapidação: a pausa antes do último corte é a maior
	_face(l, -300.0)
	await wait(0.1)
	var gaps: Array[float] = []
	var t0 := [Time.get_ticks_msec()]
	l.connect("ai_state_changed", func(s: int) -> void:
		if s == L_CUT:
			gaps.append((Time.get_ticks_msec() - t0[0]) / 1000.0)
			t0[0] = Time.get_ticks_msec())
	l.call("start_lapidation")
	await _until(func() -> bool: return gaps.size() >= 4, 3.0)
	check(gaps.size() == 4 and gaps[3] > gaps[1] + 0.3 and gaps[3] > gaps[2] + 0.3,
		"Lapidário: 4 cortes, com a pausa antes do último (%s)" % [gaps])
	await wait(1.0)
	# estocada: aparar não adianta
	_face(l, -150.0)
	l.call("set_facing", -1)
	var hp0: int = p.get("current_hp")
	l.call("start_thrust")
	await _until(func() -> bool: return int(l.get("ai_state")) == L_THRUST_WINDUP, 1.0)
	await _press("parry")
	var exposed: bool = await _until(func() -> bool: return int(l.get("ai_state")) == L_EXPOSED, 1.5)
	check(int(p.get("current_hp")) < hp0, "Lapidário: a estocada não é aparável (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	check(exposed, "Lapidário: depois da estocada fica de costas")
	await wait(1.6)
	# corte em X: parry no tempo atordoa
	_face(l, -44.0)
	l.call("set_facing", -1)
	hp0 = p.get("current_hp")
	l.call("start_x")
	await _until(func() -> bool: return int(l.get("ai_state")) == L_X_HOLD \
		and (l.get_node("StateTimer") as Timer).time_left < 0.06, 2.0)
	await _press("parry")
	await wait(0.3)
	check(bool(l.get("is_stunned")), "Lapidário: parry no corte em X atordoa")
	check(int(p.get("current_hp")) == hp0, "Lapidário: corte em X aparado, sem dano")
	await wait(2.5)
	# metade da vida: lapida a sala
	p.global_position.x = l.global_position.x - 300.0
	var hb: Area2D = l.get_node("HurtBox")
	hb.call("take_damage", 400, l.global_position + Vector2(-30, -30), 0.0, false)
	check(bool(l.get("in_phase2")), "Lapidário: passa da metade da vida")
	await wait(0.1)
	l.call("start_carve")
	await physics_frame
	var marks := 0
	for n: Node in current_scene.get_children():
		if n.name.begins_with("PerigoNoChao"):
			marks += 1
	check(marks == 3, "Lapidário: lapidar a sala marca 3 pontos no chão (%d)" % marks)
	# morte
	await wait(1.5)
	p.global_position.x = l.global_position.x - 300.0
	hb.call("take_damage", 5000, l.global_position + Vector2(-30, -30), 0.0, false)
	await wait(0.5)
	var gm := root.get_node("GameManager")
	check(bool(gm.call("has_flag", "lapidario_vencido")), "Lapidário: a vitória vira marca da história")
	check(not bool(lock.get("is_closed")), "Lapidário: vencido, a tranca da arena abre")
	check(not bool(gate.get("is_closed")), "Lapidário: vencido, o portão de cristal abre")
	# voltando à sala
	await wait(2.0)
	await _enter("cavernas_02_mina.tscn", "porta_esq")
	check(not current_scene.has_node("Enemies/Lapidario"), "Lapidário: voltando à sala, ele não está mais lá")
	check(not bool(current_scene.get_node("PortaoDeCristal").get("is_closed")), "Lapidário: o portão continua aberto")

func _fixed_rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r
