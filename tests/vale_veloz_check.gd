extends "res://tests/vale_route_check.gd"

## Eco do Colosso Veloz (Vale, C4) e a Investida. Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_veloz_check.gd
## PART=luta ou PART=fim roda só uma metade.

const AWAY := 1
const STEP_WARN := 2
const SWEEP_WARN := 5
const PALM_WARN := 8
const PALM_STUCK := 11
const STONES := 12
const SHRINK := 13
const STAND := 14
const RUN_WARN := 15
const RUN := 16
const RUN_REST := 18
const CRASH := 19
const PUNCH_WARN := 20
const PUNCH_REST := 22
const SKID_RUN := 23
const SKID_REST := 26

var b: Node2D

func _checks() -> void:
	var part := OS.get_environment("PART")
	if part != "fim":
		await _open()
		await _giant()
		await _small()
	if part != "luta":
		await _ending()
		await _charge()

func _open() -> void:
	await _enter_vale("vale_04_leito.tscn", "porta_dir")
	await _wait(0.4)
	b = current_scene.get_node("Veloz")
	var gate: Node = current_scene.get_node("PortaoDaPista")
	check(int(b.get("state")) == 0 and bool(gate.call("is_open")), "na antessala ele dorme e o portão está aberto")
	await _walk_to(mx(45))
	await _wait(0.2)
	check(int(b.get("state")) == AWAY and not bool(gate.call("is_open")), "entrando na pista: ele passa correndo e o portão fecha")
	check(bool(current_scene.get_node("Foreground/Ventania").get("_calm")), "a ventania para durante a luta")
	check(not b.get_node("HurtBox").monitorable, "fora da pista não há onde bater nele")

func _state(value: int, seconds: float) -> bool:
	for i in int(seconds * 60.0):
		if int(b.get("state")) == value:
			return true
		await _tick()
	return int(b.get("state")) == value

## Deixa o jogador parado em `col` e lança um golpe do gigante; devolve o dano levado até ele sair da pista.
func _attack(name: String, value: int, col: float, small: bool = false, returns: bool = false) -> int:
	b.get("state_timer").stop()
	b.call("_end_strike")
	p.global_position = Vector2(mx(col), py(16))
	p.velocity = Vector2.ZERO
	p.call("heal", 9999)
	await _wait(0.75) # passam os i-frames do golpe anterior
	b.get("state_timer").stop()
	var hp := int(p.get("current_hp"))
	b.call(name, value, returns) if small else b.call(name, value)
	var began := int(b.get("state"))
	for i in 400:
		await _tick()
		if int(b.get("state")) != began and int(b.get("state")) in ([STAND] if small else [AWAY]):
			break
	return hp - int(p.get("current_hp"))

func _giant() -> void:
	p.get("stats").set("vigor", 30)
	p.call("apply_stats")
	check(await _state(AWAY, 0.1), "um instante de respiro antes do primeiro golpe")
	var lost := await _attack("begin_attack", STEP_WARN, 26)
	check(lost == 160, "três passos: quem fica parado leva 160, uma vez (%d)" % lost)
	var targets: Array = b.get("step_targets")
	check(absf(absf(targets[1] - targets[0]) - 150.0) < 1.0, "entre um pé e o outro cabe o Vagante")
	lost = await _attack("begin_attack", SWEEP_WARN, 26)
	check(lost == 106, "mão que varre: 106 (%d)" % lost)
	lost = await _attack("begin_attack", PALM_WARN, 26)
	check(lost == 133, "palma: 133 (%d)" % lost)
	await _attack("begin_attack", STONES, 26)
	var stones := get_nodes_in_group(&"vale_pedra_arena")
	check(stones.size() == 1, "as pedras: uma por vez")
	b.get("state_timer").stop()
	p.call("heal", 9999)
	var hp := int(p.get("current_hp"))
	await _wait(2.6)
	check(hp - int(p.get("current_hp")) == 86, "a pedra tira 86 e não devolve a lugar nenhum (%d)" % (hp - int(p.get("current_hp"))))
	# a mão que varre se pula
	p.global_position = Vector2(mx(26), py(16))
	await _wait(0.8)
	hp = int(p.get("current_hp"))
	b.call("begin_attack", SWEEP_WARN)
	await _state(6, 2.0)
	while absf(b.global_position.x - p.global_position.x) > 215.0:
		await _tick()
	Input.action_press("jump")
	await _wait(1.0)
	Input.action_release("jump")
	check(hp == int(p.get("current_hp")), "pulando na hora, a mão passa por baixo (%d)" % (hp - int(p.get("current_hp"))))
	# palma aparada: a mão fica presa 3 s
	await _state(AWAY, 3.0)
	b.get("state_timer").stop()
	b.call("begin_attack", PALM_WARN)
	await _state(9, 3.0)
	b.get("state_timer").stop()
	b.call("receive_parry")
	check(int(b.get("state")) == PALM_STUCK and absf(float(b.get("state_timer").time_left) - 3.0) < 0.1, "aparar a palma prende a mão por 3 s")
	await _tick()
	await _tick()
	check(bool(b.get_node("HurtBox").monitorable), "presa, dá para bater nela")
	# metade da vida
	b.get_node("HurtBox").call("take_damage", 5000, p.global_position, 0.0)
	check(int(b.get("current_hp")) == 720, "nenhum golpe pula a segunda fase (vida %d)" % int(b.get("current_hp")))
	check(await _state(SHRINK, 0.5) and int(b.get("phase")) == 2, "na metade, ele encolhe")
	check(absf(b.global_position.x - p.global_position.x) > 200.0, "longe do jogador")
	check(await _state(STAND, 3.4), "e fica do seu tamanho")

func _small() -> void:
	var lost := await _attack("begin_small_attack", PUNCH_WARN, b.global_position.x / 32.0 - 2.0, true)
	check(lost == 120, "punho: 120 (%d)" % lost)
	lost = await _attack("begin_small_attack", SKID_RUN, 26, true)
	check(lost == 106, "freada: 106 (%d)" % lost)
	lost = await _attack("begin_small_attack", RUN_WARN, 26, true)
	check(lost == 133, "arrancada: 133 (%d)" % lost)
	# perto do joelho, ele bate e fica tonto
	b.get("state_timer").stop()
	b.global_position.x = mx(20)
	p.global_position = Vector2(mx(8), py(16))
	p.call("heal", 9999)
	await _wait(0.8)
	b.call("begin_small_attack", RUN_WARN, false)
	check(await _state(CRASH, 3.0) and absf(b.global_position.x - 148.0) < 3.0, "atraído para o joelho, ele bate (x %.0f)" % b.global_position.x)
	await _wait(1.2)
	check(int(b.get("state")) == CRASH, "e fica tonto 1,5 s")
	# ida e volta
	b.get("state_timer").stop()
	b.global_position.x = mx(20)
	p.global_position = Vector2(mx(28), py(16))
	b.call("begin_small_attack", RUN_WARN, true)
	var runs := 0
	var last := 0
	for i in 400:
		await _tick()
		var now := int(b.get("state"))
		if now == RUN and last != RUN:
			runs += 1
		last = now
		if now in [RUN_REST, CRASH]:
			break
	check(runs == 2, "ida e volta: corre duas vezes (%d)" % runs)
	check(not b.is_in_group(&"stunned_enemies"), "sem golpe de misericórdia")
	b.get_node("Posture").call("take", 999.0)
	await _tick()
	check(bool(b.get("is_stunned")) and not b.is_in_group(&"stunned_enemies"), "nem atordoado")

func _ending() -> void:
	await _enter_vale("vale_04_leito.tscn", "porta_dir")
	await _wait(0.3)
	b = current_scene.get_node("Veloz")
	var gm := root.get_node("GameManager")
	check(not current_scene.get_node("Items/FragmentoDaChama6").visible, "o Fragmento VI não aparece antes")
	await _walk_to(mx(44))
	var hurt: Node = b.get_node("HurtBox")
	b.set("_shrink_pending", true)
	b.call("_leave")
	await _state(STAND, 4.0)
	b.set("current_hp", 1)
	hurt.call("take_damage", 50, p.global_position, 0.0)
	await _wait(0.2)
	check(bool(b.get("is_dead")) and gm.call("has_flag", "colosso_veloz_vencido"), "vencido: a vitória é salva na hora")
	var end: Node = current_scene.get_node("DespedidaDoVeloz")
	await _wait(5.0)
	check(end.has_node("Mao") and not bool(current_scene.get_node("PortaoDaPista").call("is_open")), "ele ajoelha e estende a mão; o portão espera")
	# saiu e voltou: ele ainda espera
	change_scene_to_file(VALE + "vale_04_leito.tscn")
	await _wait(0.3)
	await _settle_room()
	end = current_scene.get_node("DespedidaDoVeloz")
	check(not current_scene.has_node("Veloz") and end.has_node("Mao"), "voltando à sala, ele continua ajoelhado")
	p.global_position = Vector2((end.get_node("Mao") as Node2D).global_position.x, py(16))
	await _wait(0.4)
	check(end.get_node("Prompt").visible, "aparece \"Segurar a mão\"")
	await _tap("interact")
	await _wait(0.2)
	check(p.get("abilities").call("has", &"investida") and gm.call("has_flag", "veloz_mao_dada"), "segurar a mão dá a Investida")
	for i in 900:
		if paused:
			break
		await _tick()
	await create_timer(2.4, true).timeout
	await _tap("attack")
	await create_timer(1.0, true).timeout
	check(not paused, "a tela da habilidade fecha")
	await _wait(4.0)
	check(not bool(current_scene.get_node("Foreground/Ventania").get("_calm")), "a ventania volta")
	check(end.has_node("DegrauDoJoelho") and current_scene.get_node("Items/FragmentoDaChama6").visible, "o degrau cai e o Fragmento aparece")
	await _walk_to(mx(8))
	await _hop("move_left", 14, 4, 5)
	await _hop("move_left", 12, 0, 3)
	await _wait(1.0)
	check(gm.call("has_flag", "fragmento_chama_6"), "sobe-se no joelho e se pega o Fragmento VI (%s)" % p.global_position)

func _hold_charge(seconds: float) -> void:
	Input.action_press("move_down")
	await _tick()
	Input.action_press("dash")
	await _wait(seconds)
	Input.action_release("dash")
	Input.action_release("move_down")
	await _tick()

func _charge() -> void:
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	p.get("abilities").call("unlock", &"garra")
	# sem a habilidade, baixo + dash é o dash de sempre
	await _put(36, 14)
	p.call("face", 1)
	Input.action_press("move_down")
	await _tick()
	Input.action_press("dash")
	await _tick()
	await _tick()
	check(bool(p.get("is_dashing")), "sem a Investida, baixo + dash é o dash comum")
	_release_all()
	await _wait(1.2)
	p.get("abilities").call("unlock", &"investida")
	await _put(34, 14)
	p.call("face", 1)
	var x: float = p.global_position.x
	var sta := float(p.get("current_stamina"))
	await _hold_charge(0.3)
	await _wait(0.2)
	check(absf(p.global_position.x - x) < 2.0 and float(p.get("current_stamina")) >= sta - 0.1, "soltar cedo não faz nada e não gasta")
	await _put(38, 14)
	p.call("face", 1)
	await _wait(0.3)
	x = p.global_position.x
	await _hold_charge(0.7)
	check(bool(p.get("is_dashing")), "carregada, corre com os i-frames do dash")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	check(anim.current_animation == "charge_run" and p.get_node("Sprite2D").frame in [134, 135], "com a pose da Investida (%s)" % anim.current_animation)
	var low: float = p.global_position.y
	for i in 90:
		await _tick()
		low = maxf(low, p.global_position.y)
		if not bool(p.get("is_dashing")):
			break
	var ran: float = (p.global_position.x - x) / 32.0
	check(p.global_position.x > 50 * 32.0 and low < py(14) + 3.0, "cruza o vão de 10 sem cair e sem pegada (%s, %.0f)" % [p.global_position, low])
	await _tick()
	check(anim.current_animation == "charge_stop", "e freia no fim (%s)" % anim.current_animation)
	await _wait(0.4)
	check(anim.current_animation == "idle" and not p.get_node("Visuals").call("is_scripted"), "depois volta ao normal (%s)" % anim.current_animation)
	check(absf(ran - 18.0) < 0.8, "corre 18 tiles (%.1f)" % ran)
	# atravessa um inimigo
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.free()
	var foe: Node2D = load("res://scenes/enemy/vale_carniceiro.tscn").instantiate()
	foe.position = Vector2(mx(28), py(14) + 2.0)
	current_scene.get_node("Enemies").add_child(foe)
	await _put(34, 14)
	p.call("face", -1)
	p.get_node("HurtBox").set_deferred("monitorable", false)
	await _wait(1.0)
	var full := int(foe.get("current_hp"))
	await _hold_charge(0.7)
	await _wait(0.9)
	check(int(foe.get("current_hp")) < full, "um golpe pesado em quem está na frente (%d de %d)" % [int(foe.get("current_hp")), full])
	check(p.global_position.x < 27 * 32.0, "e atravessa (%s)" % p.global_position)
