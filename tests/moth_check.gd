extends SceneTree

## Teste automático da Mariposa de Cinza (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/moth_check.gd
## Confere (também debaixo de teto baixo, onde ela não pode ficar só ameaçando): flutua sem cair; sem ver o player, não ataca; vendo, recua (aviso), mergulha em
## linha reta e machuca; depois NÃO volta para casa: persegue e ataca de novo perto do player;
## a mira acompanha o player no aviso; depois do aviso o mergulho sempre sai; longe demais,
## desiste e volta; golpe no aviso cancela; pogo nela quica; morre com 3 golpes e cai.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const MOTH := "res://scenes/enemy/enemy_moth.tscn"
enum S { HOVER, WINDUP, DIVE, RECOVER, RETURN, CHASE }
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.3)
	var floor_pos := p.global_position

	# 1) longe do player: só flutua, não cai
	var m: Node2D = _spawn(floor_pos + Vector2(500, -120))
	var y0 := m.global_position.y
	await wait(1.5)
	check(absf(m.global_position.y - y0) < 25.0, "flutua sem cair (dy %.0f)" % (m.global_position.y - y0))
	check(m.get("ai_state") == S.HOVER, "sem ver o player, continua flutuando")
	m.queue_free()

	# 2) vê o player: recua, mergulha e machuca
	var hp_before: int = p.get("current_hp")
	m = _spawn(floor_pos + Vector2(140, -110))
	var states := []
	var start := m.global_position
	var windup_pos := Vector2.ZERO
	for i in 120:
		await physics_frame
		var s: int = m.get("ai_state")
		if states.is_empty() or states[-1] != s:
			states.append(s)
			if s == S.WINDUP:
				start = m.global_position
			if s == S.DIVE:
				windup_pos = m.global_position
	check(states.has(S.WINDUP) and states.has(S.DIVE), "vê o player: aviso e mergulho (%s)" % str(states))
	check(windup_pos.distance_to(floor_pos) > start.distance_to(floor_pos), "no aviso recua (se afasta do player)")
	check(int(p.get("current_hp")) < hp_before, "o mergulho machuca o player parado (%d → %d)" % [hp_before, p.get("current_hp")])
	var dir: Vector2 = m.get("dive_direction")
	check(dir.x > 0.3 or dir.x < -0.3 or dir.y > 0.5, "mergulho aponta para o player (%s)" % dir)

	# 3) depois do mergulho não volta para casa: persegue e ataca de novo perto do player
	var home: Vector2 = m.get("_home")
	var second_windup := Vector2.INF
	var went_home := false
	for i in 200:
		await physics_frame
		if m.get("ai_state") == S.RETURN:
			went_home = true
		if m.get("ai_state") == S.WINDUP:
			second_windup = m.global_position
			break
	check(not went_home, "depois do mergulho não volta para casa")
	check(second_windup != Vector2.INF, "segundo aviso em menos de 3,4 s")
	check(second_windup.distance_to(p.global_position) < 220.0, "segundo ataque sai perto do player (%.0f px)" % second_windup.distance_to(p.global_position))
	m.queue_free()
	p.call("restore_vitals", 9999, 999.0, 999)
	await wait(1.0)

	# 3b) a mira acompanha o player no aviso, e o mergulho sai mesmo se ele se afastar
	m = _spawn(floor_pos + Vector2(120, -90))
	for i in 120:
		await physics_frame
		if m.get("ai_state") == S.WINDUP:
			break
	check(m.get("ai_state") == S.WINDUP, "entrou no aviso (mira)")
	p.global_position += Vector2(-160, 0) # foge para o outro lado logo no começo do aviso
	var dove := false
	for i in 60:
		await physics_frame
		if m.get("ai_state") == S.DIVE:
			dove = true
			break
	check(dove, "depois do aviso o mergulho sempre sai")
	var to_player: Vector2 = (p.global_position - m.global_position).normalized()
	check(to_player.dot(m.get("dive_direction")) > 0.9, "a mira acompanhou o player (dot %.2f)" % to_player.dot(m.get("dive_direction")))
	m.queue_free()
	p.global_position = floor_pos
	p.call("restore_vitals", 9999, 999.0, 999)
	await wait(1.0)

	# 3c) longe demais: desiste e volta para casa
	m = _spawn(floor_pos + Vector2(150, -100))
	for i in 40:
		await physics_frame
	check(m.get("target") != null, "viu o player")
	p.global_position = floor_pos + Vector2(900, 0)
	var returned := false
	for i in 240:
		await physics_frame
		if m.get("ai_state") == S.HOVER:
			returned = true
			break
	check(returned and m.global_position.distance_to(m.get("_home")) < 30.0, "player longe: volta para casa")
	m.queue_free()
	p.global_position = floor_pos
	p.call("restore_vitals", 9999, 999.0, 999)
	await wait(1.0)

	# 4) golpe no aviso cancela o mergulho
	m = _spawn(floor_pos + Vector2(60, -70))
	for i in 60:
		await physics_frame
		if m.get("ai_state") == S.WINDUP:
			break
	check(m.get("ai_state") == S.WINDUP, "entrou no aviso")
	m.get_node("HurtBox").call("take_damage", 1, p.global_position)
	await physics_frame
	check(m.get("ai_state") == S.RECOVER, "golpe no aviso cancela o mergulho (estado %d)" % m.get("ai_state"))
	m.queue_free()
	await wait(1.0)

	# 5) pogo na mariposa: quica
	p.call("_set_stamina", 999.0)
	m = _spawn(floor_pos + Vector2(0, -240))
	m.set_physics_process(false) # parada, só para o teste do pogo
	await physics_frame
	p.global_position = m.global_position + Vector2(0, -60)
	p.set("velocity", Vector2(0, 100))
	await physics_frame
	await physics_frame
	Input.action_press("move_down")
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await physics_frame
	Input.action_release("move_down")
	check(p.get("velocity").y < -250.0, "pogo na mariposa quica (vy %.0f)" % p.get("velocity").y)
	m.queue_free()
	await wait(1.5)

	# 6) morre com 3 golpes de espada e cai
	m = _spawn(floor_pos + Vector2(300, -150))
	m.set("target", null)
	var hb: Node = m.get_node("HurtBox")
	var sword: int = load("res://scripts/systems/combat_calculator.gd").calculate_physical_damage(p.get("stats"))
	hb.call("take_damage", sword, Vector2.INF)
	hb.call("take_damage", sword, Vector2.INF)
	check(not bool(m.get("is_dead")), "aguenta 2 golpes (%d de dano cada)" % sword)
	hb.call("take_damage", sword, Vector2.INF)
	check(bool(m.get("is_dead")), "morre no 3º golpe")
	var yd := m.global_position.y
	await wait(0.5)
	check(is_instance_valid(m) and m.global_position.y > yd + 20.0, "morta, cai")

	# 5) teto baixo (corredor da saída do Limiar, no alto da torre: 4 tiles de altura): ela mergulha de verdade
	change_scene_to_file("res://scenes/world/ruinas/ruinas_03_limiar.tscn")
	await wait(0.6)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	p.global_position = Vector2(40 * 32 + 16, 11 - 6 * 32 - 28) # topo da torre da saída
	await wait(0.4)
	m = _spawn(p.global_position + Vector2(120, -60))
	var hp0: int = p.get("current_hp")
	var longest_dive := 0
	var dive_len := 0
	for i in 300:
		await physics_frame
		if m.get("ai_state") == S.DIVE:
			dive_len += 1
			longest_dive = maxi(longest_dive, dive_len)
		else:
			dive_len = 0
	check(longest_dive > 5, "teto baixo: o mergulho sai (dura %d frames)" % longest_dive)
	check(int(p.get("current_hp")) < hp0, "teto baixo: machuca o player parado (%d → %d)" % [hp0, int(p.get("current_hp"))])

	print("FALHAS: %d" % fails)
	quit(fails)

func _spawn(pos: Vector2) -> Node2D:
	var m: Node2D = load(MOTH).instantiate()
	current_scene.add_child(m)
	m.global_position = pos
	m.set("_home", pos)
	return m
