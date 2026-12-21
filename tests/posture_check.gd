extends SceneTree

## Teste automático da postura e do golpe de misericórdia (combate_v2.md, seção 2).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/posture_check.gd
## Confere:
## - CombatCalculator: postura do golpe leve/pesado; dano × 1,5 atordoado e × 2,5 na misericórdia;
## - Oco: golpes tiram postura (barrinha aparece), ela volta depois de ~2 s sem apanhar; zerou =
##   atordoado (para o ataque), leva +50% e o golpe pesado é golpe de misericórdia (acaba o atordoamento);
##   o atordoamento acaba sozinho em 1,5 s;
## - golpe pesado do player de verdade tira 30 de postura;
## - Mariposa atordoada para no ar;
## - Chefe: cambaleia (STAGGER) e volta a andar; a faixa da barra dele mostra a postura;
##   troca de fase cancela o atordoamento; ajoelhado na troca de fase não perde postura.
## - Cena do golpe de misericórdia (golpe pesado com o atordoado perto): player preso e invulnerável,
##   câmera aproxima, inimigo posto na frente, dano no impacto, cai e levanta; pode matar;
##   Mariposa no ar também; no chefe, se a cena o leva à troca de fase, ele não "cai e levanta".
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
const MOTH := "res://scenes/enemy/enemy_moth.tscn"
const BOSS := "res://scenes/enemy/boss_guardiao.tscn"
const OCO_RECOVER := 4 # EnemyBasic.AiState.RECOVER
const OCO_WINDUP := 2
const MOTH_RECOVER := 3 # EnemyMoth.AiState.RECOVER
const BOSS_WALK := 1
const BOSS_PHASE_DOWN := 17
const BOSS_STAGGER := 22
var fails := 0
var _mercy := 0
var _stunned := 0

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
		e.queue_free() # os inimigos do nível atrapalhariam
	await wait(0.2)
	await _check_oco(p)
	await _check_player_heavy(p)
	await _check_moth(p)
	await _check_boss(p)
	await _check_mercy_scene(p)
	await _check_mercy_moth(p)
	await _check_mercy_boss(p)
	print("FALHAS: %d" % fails)
	quit(fails)

func _check_calculator() -> void:
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	check(is_equal_approx(calc.call("calculate_posture_damage", false), 12.0), "postura do golpe leve = 12")
	check(is_equal_approx(calc.call("calculate_posture_damage", true), 30.0), "postura do golpe pesado = 30 (2,5×)")
	check(calc.call("calculate_stagger_damage", 20, false, true) == 20, "fora do atordoamento o dano não muda")
	check(calc.call("calculate_stagger_damage", 20, true, false) == 30, "atordoado: +50%")
	check(calc.call("calculate_stagger_damage", 52, true, true) == 130, "golpe de misericórdia: pesado × 2,5")

## Inimigo longe do player (no chão do nível de teste, que vai de x≈0 a x≈1900) (não persegue nem ataca durante o teste).
func _spawn(path: String, pos: Vector2) -> Node2D:
	var e: Node2D = load(path).instantiate()
	current_scene.add_child(e)
	e.global_position = pos
	e.set("max_hp", 2000)
	e.set("current_hp", 2000)
	return e

func _check_oco(p: Node2D) -> void:
	var o := _spawn(OCO, Vector2(1300, 190))
	await wait(0.5)
	var post: Node = o.get_node("Posture")
	var hb: Area2D = o.get_node("HurtBox")
	var bar: Node2D = o.get_node("PostureBar")
	o.connect("mercy_struck", func() -> void: _mercy += 1)
	o.connect("stunned", func() -> void: _stunned += 1)
	check(is_equal_approx(post.get("current"), 40.0), "Oco começa com 40 de postura")
	check(bar.modulate.a < 0.01, "barrinha escondida com a postura cheia")
	for i in 3:
		hb.call("take_damage", 10, Vector2.INF, 12.0, false)
	check(is_equal_approx(post.get("current"), 4.0), "3 golpes leves: 40 → 4 (%.1f)" % post.get("current"))
	check(not bool(o.get("is_stunned")), "ainda não atordoado")
	await wait(0.3)
	check(bar.modulate.a > 0.9, "barrinha aparece com a postura danificada")
	await wait(1.6)
	check(post.get("current") < 5.0, "não volta antes de ~2 s sem apanhar (%.1f)" % post.get("current"))
	await wait(0.6)
	check(post.get("current") > 8.0, "depois volta sozinha (%.1f)" % post.get("current"))

	# quebra no meio do aviso de ataque: o golpe é cancelado
	o.call("_start_windup")
	check(int(o.get("ai_state")) == OCO_WINDUP, "Oco preparando o golpe")
	var hp0: int = o.get("current_hp")
	hb.call("take_damage", 10, Vector2.INF, 100.0, false)
	await physics_frame
	check(bool(o.get("is_stunned")) and _stunned == 1, "postura zerada: atordoado (sinal stunned)")
	check(int(o.get("ai_state")) == OCO_RECOVER, "atordoado: o aviso é cancelado (pose de recuperação)")
	check((o.get_node("StateTimer") as Timer).is_stopped(), "atordoado: o golpe não sai (StateTimer parado)")
	check(not (o.get_node("AttackHitbox") as Area2D).monitoring, "atordoado: hitbox do ataque desligada")
	check(hp0 - int(o.get("current_hp")) == 10, "o golpe que quebra ainda dá o dano normal")
	hp0 = o.get("current_hp")
	hb.call("take_damage", 10, Vector2.INF, 12.0, false)
	check(hp0 - int(o.get("current_hp")) == 15, "atordoado leva +50%% (10 → %d)" % (hp0 - int(o.get("current_hp"))))
	check(bool(o.get("is_stunned")), "golpe leve não acaba o atordoamento")
	hp0 = o.get("current_hp")
	hb.call("take_damage", 20, Vector2.INF, 30.0, true)
	check(hp0 - int(o.get("current_hp")) == 50, "golpe pesado = misericórdia: 20 × 2,5 = %d" % (hp0 - int(o.get("current_hp"))))
	check(_mercy == 1, "sinal mercy_struck")
	check(not bool(o.get("is_stunned")) and is_equal_approx(post.get("current"), 40.0), "misericórdia acaba o atordoamento e a postura volta cheia")
	check(int(o.get("ai_state")) != OCO_RECOVER, "e o Oco volta a agir")

	# o atordoamento acaba sozinho
	hb.call("take_damage", 1, Vector2.INF, 100.0, false)
	await wait(1.3)
	check(bool(o.get("is_stunned")), "ainda atordoado em 1,3 s")
	await wait(0.4)
	check(not bool(o.get("is_stunned")), "atordoamento acaba em ~1,5 s")
	o.queue_free()

## O golpe pesado do player de verdade tira 30 de postura de um Oco na frente dele.
func _check_player_heavy(p: Node2D) -> void:
	var o := _spawn(OCO, p.global_position + Vector2(40 * int(p.get("facing_direction")), -10))
	# sem ver o player: se ele atacasse, o golpe pesado seria cancelado no preparo
	o.get_node("DetectionArea").set_deferred("monitoring", false)
	await wait(0.4)
	var post: Node = o.get_node("Posture")
	var before: float = post.get("current")
	Input.action_press("heavy_attack")
	await physics_frame
	await physics_frame
	Input.action_release("heavy_attack")
	await wait(0.6)
	check(is_equal_approx(before - float(post.get("current")), 30.0),
		"golpe pesado do player tira 30 de postura (%.1f → %.1f)" % [before, post.get("current")])
	o.queue_free()
	await wait(0.6)

func _check_moth(p: Node2D) -> void:
	var m := _spawn(MOTH, Vector2(700, 80))
	m.set("_home", m.global_position)
	await wait(0.3)
	var y0 := m.global_position.y
	(m.get_node("HurtBox") as Area2D).call("take_damage", 1, Vector2.INF, 100.0, false)
	await physics_frame
	check(bool(m.get("is_stunned")) and int(m.get("ai_state")) == MOTH_RECOVER, "Mariposa atordoada (RECOVER)")
	await wait(0.6)
	check(absf(m.global_position.y - y0) < 12.0, "atordoada fica parada no ar (y %.0f → %.0f)" % [y0, m.global_position.y])
	await wait(1.1)
	check(not bool(m.get("is_stunned")), "Mariposa volta depois do atordoamento")
	m.queue_free()

func _check_boss(p: Node2D) -> void:
	var b: Node2D = load(BOSS).instantiate()
	current_scene.add_child(b)
	b.global_position = Vector2(1300, 180)
	await wait(0.5)
	var post: Node = b.get_node("Posture")
	var hb: Area2D = b.get_node("HurtBox")
	var bar: Node = b.get_node("HealthBar")
	check(is_equal_approx(post.get("max_posture"), 160.0), "chefe tem muita postura (160)")
	# ele começa ajoelhado e, ao acordar, levanta do joelho (PHASE_UP, wake_time): nesse tempo ignora golpes
	b.call("_awaken")
	await wait(float(b.get("wake_time")) + 0.2)
	hb.call("take_damage", 1, Vector2.INF, 30.0, true) # tira 30
	await wait(0.2)
	check(is_equal_approx(bar.call("posture_ratio"), 130.0 / 160.0), "faixa de postura do chefe mostra 130/160 (%.2f)" % bar.call("posture_ratio"))
	hb.call("take_damage", 1, Vector2.INF, 200.0, false)
	await physics_frame
	check(int(b.get("state")) == BOSS_STAGGER, "postura zerada: chefe cambaleia (STAGGER)")
	await wait(1.2)
	check(int(b.get("state")) == BOSS_WALK and not bool(b.get("is_stunned")), "atordoamento curto (1 s): volta a andar")

	# troca de fase com ele atordoado: a fase manda
	b.set("current_hp", int(b.get("max_hp")) / 2 + 10)
	hb.call("take_damage", 1, Vector2.INF, 200.0, false)
	await physics_frame
	check(bool(b.get("is_stunned")), "atordoado de novo")
	hb.call("take_damage", 40, Vector2.INF, 30.0, true)
	await physics_frame
	check(int(b.get("state")) == BOSS_PHASE_DOWN and not bool(b.get("is_stunned")), "troca de fase cancela o atordoamento")
	var before: float = post.get("current")
	hb.call("take_damage", 5, Vector2.INF, 50.0, false)
	check(is_equal_approx(post.get("current"), before), "ajoelhado na troca de fase não perde postura")
	b.queue_free()

func _press_heavy() -> void:
	Input.action_press("heavy_attack")
	await physics_frame
	await physics_frame
	Input.action_release("heavy_attack")

## Inimigo atordoado na frente do player (sem ver o player, para não atacar).
func _stunned_in_front(p: Node2D, path: String, dx: float, dy: float = -10.0) -> Node2D:
	var e := _spawn(path, p.global_position + Vector2(dx * int(p.get("facing_direction")), dy))
	e.get_node("DetectionArea").set_deferred("monitoring", false)
	if path == MOTH:
		e.set("_home", e.global_position)
	await wait(0.4)
	(e.get_node("HurtBox") as Area2D).call("take_damage", 1, Vector2.INF, 500.0, false)
	await physics_frame
	return e

func _check_mercy_scene(p: Node2D) -> void:
	var cam: Camera2D = current_scene.get_node("GameCamera")
	var zoom0 := cam.zoom
	var mercy: Node = p.get_node("Mercy")
	var o := await _stunned_in_front(p, OCO, 50.0)
	check(bool(o.get("is_stunned")), "cena: Oco atordoado na frente")
	var hp0: int = o.get("current_hp")
	await _press_heavy()
	check(bool(mercy.get("is_active")), "golpe pesado perto do atordoado começa a cena")
	check(bool(o.get("in_mercy")) and not bool(o.get("is_stunned")), "inimigo preso na cena (atordoamento acabou)")
	var gap := (o.global_position.x - p.global_position.x) * int(p.get("facing_direction"))
	check(absf(gap - float(o.get("mercy_distance"))) < 3.0, "inimigo posto na frente do player (%.0f px)" % gap)
	check(not bool(p.get_node("Combat").get("is_heavy_windup")), "não sai o golpe pesado comum")
	var php: int = p.get("current_hp")
	p.call("take_damage", 50)
	check(int(p.get("current_hp")) == php, "player invulnerável na cena")
	await wait(0.2)
	check(cam.zoom.x > zoom0.x * 1.1, "câmera aproxima (%.2f -> %.2f)" % [zoom0.x, cam.zoom.x])
	check(int(o.get("current_hp")) == hp0, "antes do impacto, sem dano")
	await wait(0.25)
	var dmg := hp0 - int(o.get("current_hp"))
	var stats: Resource = p.get("stats")
	var expected: int = load("res://scripts/systems/combat_calculator.gd").call("calculate_mercy_damage", stats)
	check(dmg == expected, "impacto: dano do golpe de misericórdia (%d, esperado %d)" % [dmg, expected])
	await wait(0.8)
	check(not bool(mercy.get("is_active")) and bool(p.get("can_attack")), "fim da cena: player livre")
	check(bool(o.get("is_knocked_down")), "inimigo vivo fica caído")
	await wait(0.3)
	check(absf(cam.zoom.x - zoom0.x) < 0.01, "câmera volta ao zoom normal")
	await wait(1.4)
	check(not bool(o.get("is_knocked_down")) and int(o.get("ai_state")) != OCO_RECOVER, "levanta e volta a agir")
	o.queue_free()
	# a cena pode matar
	o = await _stunned_in_front(p, OCO, 50.0)
	o.set("current_hp", 40)
	await _press_heavy()
	await wait(0.6)
	check(bool(o.get("is_dead")), "golpe de misericórdia mata o Oco ferido")
	await wait(1.0)
	check(not bool(mercy.get("is_active")), "cena acaba mesmo com o inimigo morto")
	# longe demais: golpe pesado comum
	o = await _stunned_in_front(p, OCO, 140.0)
	await _press_heavy()
	check(not bool(mercy.get("is_active")) and bool(p.get_node("Combat").get("is_heavy_windup")), "atordoado longe: golpe pesado comum")
	o.queue_free()
	await wait(1.0)

func _check_mercy_moth(p: Node2D) -> void:
	var mercy: Node = p.get_node("Mercy")
	var m := await _stunned_in_front(p, MOTH, 40.0, -70.0)
	await _press_heavy()
	check(bool(mercy.get("is_active")) and bool(m.get("in_mercy")), "Mariposa atordoada no ar: cena começa")
	check(absf(m.global_position.y - (p.global_position.y - 36.0)) < 3.0, "Mariposa posta na altura do peito do player")
	await wait(0.9)
	check(m.global_position.y > p.global_position.y - 30.0, "depois do golpe ela cai (y %.0f, player %.0f)" % [m.global_position.y, p.global_position.y])
	await wait(1.6)
	check(not bool(m.get("is_knocked_down")), "Mariposa levanta voo")
	m.queue_free()
	await wait(0.3)

func _check_mercy_boss(p: Node2D) -> void:
	var mercy: Node = p.get_node("Mercy")
	var b: Node2D = load(BOSS).instantiate()
	current_scene.add_child(b)
	b.global_position = p.global_position + Vector2(70 * int(p.get("facing_direction")), -10)
	await wait(0.4)
	b.call("_awaken")
	await wait(float(b.get("wake_time")) + 0.2) # levanta do joelho (ignora golpes nesse tempo)
	b.global_position = p.global_position + Vector2(70 * int(p.get("facing_direction")), -10)
	b.set("current_hp", int(b.get("max_hp")) / 2 + 20)
	(b.get_node("HurtBox") as Area2D).call("take_damage", 1, Vector2.INF, 500.0, false)
	await physics_frame
	check(int(b.get("state")) == BOSS_STAGGER, "chefe cambaleando")
	await _press_heavy()
	check(bool(mercy.get("is_active")), "golpe de misericórdia no chefe")
	await wait(0.6)
	check(int(b.get("state")) == BOSS_PHASE_DOWN, "a cena leva o chefe à troca de fase")
	await wait(1.0)
	check(not bool(b.get("is_knocked_down")), "na troca de fase ele não cai e levanta (a fase cuida)")
	b.queue_free()

