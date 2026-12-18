extends SceneTree

## Teste dos ritmos novos dos inimigos da Vila Cerrada (inimigos_vila.md; EnemyBase "golpe segurado").
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/enemy_rhythm_check.gd
## Confere:
## - golpe segurado: o aviso sorteado fica entre windup_min e windup_max e varia; sem sorteio (Oco), o fixo;
## - Vagante Partido: o aviso real fica na faixa, a pose treme durante a espera; 2 golpes seguidos = recuo;
## - Lanterneiro Oco: joga o frasco com o player a média distância; foge quando ele chega perto;
## - frasco: NÃO se apara (dano mesmo com o parry ativo) e deixa fogo no chão; caindo no chão (sem o player), também;
## - fogo: machuca quem pisa e some depois de 3 s.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
const PARTIDO := "res://scenes/enemy/vila_partido.tscn"
const LANTERNEIRO := "res://scenes/enemy/vila_lanterneiro.tscn"
const FRASCO := "res://scenes/projectiles/vila_frasco.tscn"
const FOGO := "res://scenes/projectiles/vila_fogo.tscn"
const WINDUP := 2 # EnemyBasic.AiState.WINDUP
const ATTACK := 3 # EnemyBasic.AiState.ATTACK
const L_THROW_WINDUP := 2 # VilaLanterneiro.AiState.THROW_WINDUP
var fails := 0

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
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	for e in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.2)
	_check_roll()
	await _check_partido(p)
	await _check_backstep(p)
	await _check_flask(p)
	await _check_flask_ground(p)
	await _check_fire(p)
	await _check_lanterneiro(p)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _spawn(path: String, pos: Vector2) -> Node2D:
	var e: Node2D = load(path).instantiate()
	current_scene.add_child(e)
	e.global_position = pos
	return e

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func _reset(p: Node2D) -> void:
	p.global_position = Vector2(900, 205)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.call("face", 1)
	p.get_node("Defense").call("reset")

func _check_roll() -> void:
	var partido: Node2D = load(PARTIDO).instantiate()
	var lo := 99.0
	var hi := 0.0
	for i in 300:
		var t: float = partido.call("roll_windup", 0.45)
		lo = minf(lo, t)
		hi = maxf(hi, t)
	check(lo >= 0.35 - 0.001 and hi <= 1.0 + 0.001, "Partido: aviso sorteado entre 0,35 e 1,0 s (%.2f–%.2f)" % [lo, hi])
	check(hi - lo > 0.4, "Partido: o aviso varia de verdade")
	partido.free()
	var oco: Node2D = load(OCO).instantiate()
	check(is_equal_approx(float(oco.call("roll_windup", 0.45)), 0.45), "Oco: sem sorteio, o aviso fixo de sempre")
	oco.free()

func _check_partido(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var o := _spawn(PARTIDO, p.global_position + Vector2(40, -10))
	o.set("second_cut_chance", 0.0)
	for i in 400:
		if int(o.get("ai_state")) == WINDUP:
			break
		await physics_frame
	var timer: Timer = o.get_node("StateTimer")
	var hold := timer.wait_time
	check(int(o.get("ai_state")) == WINDUP, "Partido: começa o golpe segurado")
	check(hold >= 0.35 - 0.001 and hold <= 1.0 + 0.001, "Partido: aviso real na faixa (%.2f s)" % hold)
	var visual: Node2D = o.get_node("Visual")
	var moved := false
	for i in 30:
		await physics_frame
		if absf(visual.position.x) > 0.3:
			moved = true
			break
	check(moved or hold < 0.3, "Partido: a pose treme durante a espera")
	o.queue_free()
	await wait(0.6)

func _check_backstep(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var o := _spawn(PARTIDO, p.global_position + Vector2(90, -10))
	o.set("windup_min", 3.0) # não ataca durante o teste
	o.set("windup_max", 3.0)
	await wait(0.1)
	var box: Area2D = o.get_node("HurtBox")
	box.call("take_damage", 5, p.global_position)
	await wait(0.12)
	box.call("take_damage", 5, p.global_position)
	await physics_frame
	var vx: float = o.get("velocity").x
	check(vx > 200.0, "Partido: 2 golpes seguidos = recuo rápido para longe (vx %.0f)" % vx)
	o.queue_free()
	await wait(0.4)

func _check_flask(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var hp0: int = p.get("current_hp")
	var flask: Node2D = load(FRASCO).instantiate()
	var from := p.global_position + Vector2(120, -4)
	flask.set("velocity", Vector2(-480, 0))
	flask.set("fall_gravity", 0.0)
	current_scene.add_child(flask)
	flask.global_position = from
	await wait(0.19)
	await _press("parry") # o frasco chega (0,25 s) no meio da janela do parry
	await wait(0.4)
	check(int(p.get("current_hp")) < hp0, "frasco: não se apara (dano mesmo com o parry)")
	var fires := _fires()
	check(fires.size() >= 1, "frasco: deixa fogo no chão")
	for f in fires:
		f.queue_free()
	await wait(1.2)

## Frasco que erra o player e cai rápido no chão: quebra e o fogo fica ali.
func _check_flask_ground(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var flask: Node2D = load(FRASCO).instantiate()
	flask.set("velocity", Vector2(0, 420))
	current_scene.add_child(flask)
	flask.global_position = p.global_position + Vector2(260, -120)
	await wait(1.0)
	var fires := _fires()
	check(fires.size() >= 1, "frasco: caindo no chão (longe do player), também deixa fogo")
	for f in fires:
		f.queue_free()
	await wait(0.3)

func _fires() -> Array:
	var list := []
	for n in current_scene.get_children():
		if n.get_script() == load("res://scripts/projectiles/vila_fogo.gd"):
			list.append(n)
	return list

func _check_fire(p: Node2D) -> void:
	_reset(p)
	await wait(1.2) # sai da invencibilidade do golpe anterior
	var hp0: int = p.get("current_hp")
	var fire := _spawn(FOGO, p.global_position + Vector2(0, 26))
	await wait(0.3)
	check(int(p.get("current_hp")) < hp0, "fogo: machuca quem está em cima")
	p.global_position += Vector2(-200, 0)
	await wait(3.2)
	check(not is_instance_valid(fire) or not bool(fire.call("is_burning")), "fogo: apaga depois de 3 s")
	await wait(1.0)
	check(not is_instance_valid(fire), "fogo: sai da cena")

func _check_lanterneiro(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var l := _spawn(LANTERNEIRO, p.global_position + Vector2(-220, -10))
	var threw := false
	for i in 200:
		if not is_instance_valid(l):
			break
		if int(l.get("ai_state")) == L_THROW_WINDUP:
			threw = true
			break
		await physics_frame
	check(threw, "Lanterneiro: a 7 tiles, prepara o arremesso")
	await wait(0.7)
	if is_instance_valid(l):
		l.queue_free()
	for f in _fires():
		f.queue_free()
	await wait(0.3)
	_reset(p)
	p.global_position.x = 1040.0 # chão liso dos dois lados (em x ~800 o nível tem um degrau)
	await wait(0.1)
	l = _spawn(LANTERNEIRO, p.global_position + Vector2(-70, -10))
	var fled := false
	for i in 60:
		await physics_frame
		if is_instance_valid(l) and float(l.get("velocity").x) < -10.0:
			fled = true
			break
	check(fled, "Lanterneiro: com o player perto, foge")
	if is_instance_valid(l):
		l.queue_free()
	await wait(0.2)
