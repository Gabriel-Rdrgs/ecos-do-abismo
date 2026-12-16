extends SceneTree

## Teste automático do parry (U / LB).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/parry_check.gd
## Confere:
## - CombatCalculator: postura que o parry tira (Oco quebra; Guardião em 3 parries);
## - aparar o golpe do Oco na janela (0,12 s): sem dano, metade da stamina de volta, Oco atordoado (misericórdia liberada);
## - apertar cedo demais: errou, fica preso sem agir (sem atacar, sem repetir o parry) e leva o golpe;
## - golpe por trás não é aparado;
## - Mariposa: aparar o mergulho a empurra e tira 60% da postura (não atordoa); +1 golpe leve atordoa;
## - Guardião: golpe largo aparado = sem dano, perde ~1/3 da postura e recua (PARRIED) e volta a andar;
##   3 parries quebram a postura; a investida não pode ser aparada (dano mesmo aparando) e o aviso dela
##   acende o brilho laranja.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
const MOTH := "res://scenes/enemy/enemy_moth.tscn"
const BOSS := "res://scenes/enemy/boss_guardiao.tscn"
const OCO_WINDUP := 2 # EnemyBasic.AiState.WINDUP
const MOTH_DIVE := 2 # EnemyMoth.AiState.DIVE
const BOSS_WALK := 1
const BOSS_SWEEP := 4
const BOSS_CHARGE_WINDUP := 8
const BOSS_CHARGE := 9
const BOSS_PARRIED := 23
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
	_check_calculator()
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	for e in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.2)
	p.global_position = Vector2(900, 180)
	await wait(0.4)
	await _check_oco(p)
	await _check_whiff(p)
	await _check_behind(p)
	await _check_moth(p)
	await _check_boss(p)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _check_calculator() -> void:
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	check(float(calc.call("calculate_parry_posture", 40.0, 1.0)) == 40.0, "parry no Oco tira a postura inteira")
	var boss: float = calc.call("calculate_parry_posture", 160.0, 0.34)
	check(boss < 160.0 / 2.0 and boss * 3.0 >= 160.0, "parry no Guardião: ~1/3, 3 quebram (%.0f)" % boss)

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

## Player inteiro, parado e no mesmo ponto firme do chão (os empurrões o levariam ao buraco do nível).
func _reset(p: Node2D) -> void:
	p.global_position = Vector2(900, 205) # de pé no chão (centro do corpo em y ≈ 207)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.call("face", 1)
	p.get_node("Defense").call("reset")

## Espera o Oco começar o golpe e aperta U logo antes da lâmina sair.
func _parry_oco_attack(o: Node2D) -> void:
	for i in 400:
		if int(o.get("ai_state")) == OCO_WINDUP and (o.get_node("StateTimer") as Timer).time_left < 0.06:
			break
		await physics_frame
	await _press("parry")

func _check_oco(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var parry: Node = p.get_node("Parry")
	var got := [0]
	parry.connect("succeeded", func(_a: Node2D) -> void: got[0] += 1)
	var o := _spawn(OCO, p.global_position + Vector2(36, -10))
	var hp0: int = p.get("current_hp")
	var regen: float = p.get("stamina_recover_rate")
	p.set("stamina_recover_rate", 0.0) # sem regeneração: mede só a devolução do parry
	await _parry_oco_attack(o)
	check(bool(parry.get("is_active")), "U no chão: parry começa")
	var sta_after_press: float = p.get("current_stamina")
	await wait(0.3)
	check(got[0] == 1, "aparou o golpe do Oco")
	check(int(p.get("current_hp")) == hp0, "aparado: sem dano")
	check(bool(o.get("is_stunned")), "Oco atordoado pelo parry (misericórdia liberada)")
	var back := float(p.get("current_stamina")) - sta_after_press
	check(absf(back - 5.0) < 0.5, "metade da stamina do parry volta ao aparar (+%.1f)" % back)
	p.set("stamina_recover_rate", regen)
	await wait(0.2)
	check(not bool(parry.get("is_active")), "depois do desvio o player volta a agir")
	o.queue_free()
	await wait(0.4)

func _check_whiff(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var parry: Node = p.get_node("Parry")
	var whiffs := [0]
	parry.connect("whiffed", func() -> void: whiffs[0] += 1)
	var sta0: float = p.get("current_stamina")
	await _press("parry")
	check(absf(float(p.get("current_stamina")) - (sta0 - 10.0)) < 1.0, "parry gasta 10 de stamina")
	await wait(0.2)
	check(whiffs[0] == 1 and bool(parry.get("is_active")), "sem golpe: errou e ainda está preso")
	var sta1: float = p.get("current_stamina")
	await _press("parry")
	await _press("attack")
	check(not bool(p.get_node("Combat").get("is_heavy")) and bool(p.get("can_attack")), "preso no erro: não ataca")
	check(float(p.get("current_stamina")) >= sta1 and whiffs[0] == 1, "apertar de novo no erro não gasta nem recomeça")
	await wait(0.25)
	check(bool(parry.get("is_active")), "o erro prende ~0,5 s (ainda preso)")
	await wait(0.3)
	check(not bool(parry.get("is_active")), "recuperação do erro acaba")
	# cedo demais: o golpe do Oco chega depois da janela e acerta
	_reset(p)
	await wait(0.15)
	var o := _spawn(OCO, p.global_position + Vector2(36, -10))
	for i in 400:
		if int(o.get("ai_state")) == OCO_WINDUP:
			break
		await physics_frame
	var hp0: int = p.get("current_hp")
	await _press("parry") # no começo do aviso (0,45 s): a janela de 0,12 s acaba antes
	await wait(0.6)
	check(int(p.get("current_hp")) < hp0, "parry cedo demais: leva o golpe")
	check(not bool(o.get("is_stunned")), "parry errado não atordoa")
	o.queue_free()
	await wait(1.0)

func _check_behind(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	p.call("face", -1) # de costas para o Oco
	var o := _spawn(OCO, p.global_position + Vector2(36, -10))
	o.set("target", p)
	var hp0: int = p.get("current_hp")
	for i in 400:
		if int(o.get("ai_state")) == OCO_WINDUP and (o.get_node("StateTimer") as Timer).time_left < 0.06:
			break
		await physics_frame
	p.call("face", -1)
	await _press("parry")
	await wait(0.3)
	check(int(p.get("current_hp")) < hp0, "golpe pelas costas não é aparado")
	o.queue_free()
	await wait(1.0)

func _check_moth(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var m := _spawn(MOTH, p.global_position + Vector2(40, -30))
	m.get_node("DetectionArea").set_deferred("monitoring", false) # parada até o mergulho do teste
	m.set("_home", m.global_position)
	await wait(0.4)
	var hp0: int = p.get("current_hp")
	m.set("target", p)
	m.set("dive_direction", (p.global_position + Vector2(0, -10) - m.global_position).normalized())
	await _press("parry")
	m.call("_start_dive") # 520 px/s: chega em ~0,06 s, dentro da janela
	var at_parry := [INF]
	m.connect("parried", func() -> void: at_parry[0] = m.global_position.x)
	await wait(0.15)
	check(int(p.get("current_hp")) == hp0, "mergulho da Mariposa aparado")
	check(not bool(m.get("is_stunned")), "Mariposa NÃO atordoa só com o parry (decisão do dev)")
	var post: float = m.get_node("Posture").get("current")
	check(absf(post - 9.0) < 0.5, "parry tira 60%% da postura da Mariposa (sobra %.0f de 24)" % post)
	check(m.global_position.x > at_parry[0] + 4.0, "Mariposa empurrada para trás")
	(m.get_node("HurtBox") as Area2D).call("take_damage", 1, Vector2.INF, 12.0, false) # um golpe leve
	await physics_frame
	check(bool(m.get("is_stunned")), "parry + 1 golpe leve atordoam a Mariposa")
	m.queue_free()
	await wait(0.6)

func _check_boss(p: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	var b := _spawn(BOSS, p.global_position + Vector2(90, -10))
	await wait(0.4)
	b.call("_awaken")
	b.call("set_facing", -1)
	var posture: Node = b.get_node("Posture")
	var hp0: int = p.get("current_hp")
	var bhp0: int = b.get("current_hp")
	var post0: float = posture.get("current")
	await _boss_sweep_parried(p, b)
	check(int(p.get("current_hp")) == hp0, "golpe largo do Guardião aparado: sem dano")
	check(int(b.get("state")) == BOSS_PARRIED, "Guardião recua (PARRIED)")
	check(int(b.get("current_hp")) == bhp0, "parry não tira vida do chefe")
	var lost := post0 - float(posture.get("current"))
	check(lost > 40.0 and lost < 80.0, "Guardião perde ~1/3 da postura (%.0f)" % lost)
	await wait(0.7)
	check(int(b.get("state")) != BOSS_PARRIED, "depois do recuo volta a agir")
	# mais dois parries: quebra a postura
	await _boss_sweep_parried(p, b)
	await _boss_sweep_parried(p, b)
	check(bool(b.get("is_stunned")), "3 parries quebram a postura do Guardião")
	posture.call("end_stun")
	await wait(0.5)
	# investida: não dá para aparar, e o aviso brilha em laranja
	_reset(p)
	await wait(0.15)
	b.set("state", BOSS_WALK)
	var before := _glints()
	b.call("_start", BOSS_CHARGE_WINDUP, 0.3)
	await physics_frame
	check(_glints() > before, "aviso da investida: brilho laranja")
	hp0 = p.get("current_hp")
	await wait(0.22)
	await _press("parry")
	await wait(0.5)
	check(int(p.get("current_hp")) < hp0, "investida não pode ser aparada")
	b.queue_free()
	await wait(0.5)

func _glints() -> int:
	var n := 0
	for c in current_scene.get_children():
		if c.get_script() == load("res://scripts/vfx/parry_spark.gd"):
			n += 1
	return n

func _boss_sweep_parried(p: Node2D, b: Node2D) -> void:
	_reset(p)
	await wait(0.15)
	b.global_position.x = p.global_position.x + 90.0 # (o _reset já esperou o player pousar)
	b.call("set_facing", -1)
	b.set("state", BOSS_WALK)
	await _press("parry")
	b.call("_strike", BOSS_SWEEP, b.get_node("SweepHitbox"), 0.2)
	await wait(0.4)
