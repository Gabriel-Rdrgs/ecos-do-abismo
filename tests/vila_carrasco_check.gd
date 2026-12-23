extends SceneTree

## Teste do Carrasco (mini-chefe da Vila Cerrada, sala V4 Porão do Coletor).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vila_carrasco_check.gd
## Confere:
## - o portão da arena começa aberto, o Carrasco dorme; o player entra, ele acorda e o portão fecha;
## - machado por cima: aviso segurado entre 0,4 e 1,2 s; só o machado e a varredura se aparam;
## - agarrão: colado por ~1,5 s, ele agarra (aviso laranja);
## - fase 2 na metade da vida: para um instante (PHASE: ajoelha e solta a corrente); arremessa o machado pela corrente (a ponta vai longe e volta);
## - ao cair: os dois portões abrem, a marca "carrasco_vencido", a Chave do Elevador aparece onde ele caiu;
##   pegar a chave libera o elevador (habilidade "chave_elevador") e marca o item em Objetos.
## Sem tipos do jogo (ver room_transition_check.gd).

const ROOM := "res://scenes/world/vila/vila_04_porao.tscn"
const DORMANT := 0
const WALK := 1
const CHOP_WINDUP := 3
const CHOP := 4
const SWEEP := 7
const GRAB_WINDUP := 9
const GRAB := 10
const CHAIN_WINDUP := 12
const CHAIN_OUT := 13
const PHASE := 19
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func fy(r: float) -> float: return 11.0 + 32.0 * r
func mx(c: int) -> float: return 32.0 * c + 16.0

func _run() -> void:
	root.get_node("GameManager").new_game()
	change_scene_to_file(ROOM)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	var boss: Node2D = current_scene.get_node("Carrasco")
	var gate: Node2D = current_scene.get_node("PortaoDaArena")
	var stone_gate: Node2D = current_scene.get_node("PortaoDaPedra")
	var key: Node2D = current_scene.get_node("Items/ChaveDoElevador")
	# sem dano nos testes de ritmo (o player não pode morrer no meio)
	for prop in ["chop_damage", "sweep_damage", "grab_damage", "chain_damage"]:
		boss.set(prop, 1)
	check(bool(gate.call("is_open")), "portão da arena começa aberto")
	check(int(boss.get("state")) == DORMANT, "Carrasco dorme (de costas)")
	check(not key.visible, "a chave está escondida enquanto ele vive")
	_place(p, 40)
	await wait(0.5)
	check(int(boss.get("state")) != DORMANT, "o player entra na arena: ele acorda")
	check(not bool(gate.call("is_open")), "o portão da arena fecha")
	_check_parryable(boss)
	await _check_reach_precision(p, boss)
	await _check_chop(p, boss)
	await _check_grab(p, boss)
	await _check_chain(p, boss)
	await _check_death(p, boss, gate, stone_gate, key)
	# voltando à sala: o que sobrou dele e a grade levantada continuam lá
	paused = false
	change_scene_to_file(current_scene.scene_file_path)
	await wait(0.6)
	check(current_scene.get_node_or_null("DespedidaDoCarrasco/RestosDoCarrasco") != null, "voltando: o capuz e o machado estão no chão")
	check(current_scene.get_node_or_null("Carrasco") == null, "voltando: ele não renasce")
	check(bool(current_scene.get_node("DecorBack/PortaoDaPedraProfundidade").get("visible")), "voltando: a grade da pedra continua levantada")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _place(p: Node2D, col: int) -> void:
	p.global_position = Vector2(mx(col), fy(20) - 28)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))

func _place_x(p: Node2D, x: float) -> void:
	p.global_position = Vector2(x, fy(20) - 28)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))

func _check_parryable(boss: Node2D) -> void:
	var saved: int = boss.get("state")
	var expect := {CHOP: true, SWEEP: true, GRAB: false, CHAIN_OUT: false}
	var ok := true
	for s: int in expect:
		boss.set("state", s)
		ok = ok and bool(boss.call("is_parryable")) == expect[s]
	boss.set("state", saved)
	check(ok, "aparáveis: machado e varredura; agarrão e corrente não")

func _check_reach_precision(p: Node2D, boss: Node2D) -> void:
	# Parado um pouco além do novo alcance, nenhum golpe acerta; dentro, acerta.
	var facing: int = int(boss.get("facing_direction"))
	var tests := [
		["ChopHitbox", CHOP, 40.0, 82.0, "machado por cima"],
		["SweepHitbox", SWEEP, 46.0, 90.0, "varredura baixa"],
		["GrabHitbox", GRAB, 34.0, 74.0, "agarrão"],
	]
	for t: Array in tests:
		var box := boss.get_node(String(t[0])) as Area2D
		var st: int = t[1]
		var inside_dx: float = t[2]
		var outside_dx: float = t[3]
		var label: String = t[4]
		# Fora do alcance
		boss.set("state", st)
		(p.get_node("InvulnerabilityTimer") as Timer).stop()
		_place_x(p, boss.global_position.x + outside_dx * facing)
		var hp_before: int = int(p.get("current_hp"))
		box.monitoring = true
		await physics_frame
		await physics_frame
		box.monitoring = false
		var hp_out: int = int(p.get("current_hp"))
		check(hp_out == hp_before, "%s: fora do novo alcance (%.0f px) não acerta" % [label, outside_dx])
		# Dentro do alcance
		(p.get_node("InvulnerabilityTimer") as Timer).stop()
		_place_x(p, boss.global_position.x + inside_dx * facing)
		hp_before = int(p.get("current_hp"))
		box.monitoring = true
		await physics_frame
		await physics_frame
		box.monitoring = false
		var hp_in: int = int(p.get("current_hp"))
		check(hp_in < hp_before, "%s: dentro do alcance (%.0f px) acerta" % [label, inside_dx])
		await wait(0.05)
	boss.set("state", WALK)
	(p.get_node("InvulnerabilityTimer") as Timer).stop()

func _check_chop(p: Node2D, boss: Node2D) -> void:
	var lo := 99.0
	var hi := 0.0
	for i in 200:
		var t: float = boss.call("roll_windup", 0.8)
		lo = minf(lo, t)
		hi = maxf(hi, t)
	check(lo >= 0.4 - 0.001 and hi <= 1.2 + 0.001 and hi - lo > 0.5, "machado: aviso segurado entre 0,4 e 1,2 s (%.2f–%.2f)" % [lo, hi])
	boss.set("sweep_chance", 0.0)
	var seen := false
	for i in 300:
		var facing: int = int(boss.get("facing_direction"))
		_place_x(p, boss.global_position.x + 52.0 * facing)
		if int(boss.get("state")) == CHOP_WINDUP:
			var t: float = (boss.get_node("StateTimer") as Timer).wait_time
			seen = t >= 0.4 - 0.001 and t <= 1.2 + 0.001
			break
		await physics_frame
	check(seen, "de perto, ele levanta o machado e segura")
	await wait(2.0)

func _check_grab(p: Node2D, boss: Node2D) -> void:
	var saved_chop: float = float(boss.get("chop_range"))
	var saved_sweep: float = float(boss.get("sweep_range"))
	boss.set("chop_range", 0.0) # só o agarrão sobra de perto
	boss.set("sweep_range", 0.0)
	var grabbed := false
	for i in 300:
		var facing: int = int(boss.get("facing_direction"))
		_place_x(p, boss.global_position.x + 36.0 * facing)
		if int(boss.get("state")) == GRAB_WINDUP:
			grabbed = true
			break
		await physics_frame
	check(grabbed, "colado nele, vem o agarrão")
	await wait(1.5)
	boss.set("chop_range", saved_chop)
	boss.set("sweep_range", saved_sweep)

func _check_chain(p: Node2D, boss: Node2D) -> void:
	var hp: int = boss.get("max_hp")
	(boss.get_node("HurtBox") as Area2D).call("take_damage", hp / 2 + 5, Vector2.INF)
	await wait(0.2)
	check(int(boss.get("phase")) == 2, "metade da vida: fase 2")
	check(int(boss.get("state")) == PHASE, "na troca de fase ele para (ajoelha e solta a corrente)")
	var frame: int = (boss.get_node("Visual/Sprite2D") as Sprite2D).frame
	check(frame >= 14 * 6 and frame < 15 * 6, "o visual toca a linha da fase (quadro %d)" % frame)
	var thrown := false
	var reach := 0.0
	for i in 400:
		var bx := int(boss.global_position.x / 32.0)
		_place(p, clampi(bx + 8 if bx < 30 else bx - 8, 9, 48))
		if int(boss.get("state")) == CHAIN_OUT:
			thrown = true
		reach = maxf(reach, float(boss.get("chain_length")))
		if thrown and reach > 150.0:
			break
		await physics_frame
	check(thrown, "fase 2: de longe, arremessa o machado pela corrente")
	check(reach > 150.0, "a corrente vai longe (%.0f px)" % reach)
	await wait(1.5)

func _check_death(p: Node2D, boss: Node2D, gate: Node2D, stone_gate: Node2D, key: Node2D) -> void:
	var gm: Node = root.get_node("GameManager")
	(boss.get_node("HurtBox") as Area2D).call("take_damage", 5000, Vector2.INF)
	await wait(0.3)
	check(bool(boss.get("is_dead")), "o Carrasco cai")
	check(bool(gm.call("has_flag", "carrasco_vencido")), "marca carrasco_vencido na história (na hora: sair no meio da cena não perde a vitória)")
	# a cena da morte: a corrente se arrasta e para; só depois a grade sobe
	await wait(6.4)
	check(is_instance_valid(gate) and is_instance_valid(stone_gate), "as grades esperam a corrente parar")
	check(float(current_scene.get_node("DespedidaDoCarrasco").get("_chain").get("head")) > 200.0, "a corrente se arrastou pelo chão")
	check(not key.visible, "a chave também espera")
	await wait(5.4)
	check(not is_instance_valid(gate) and not is_instance_valid(stone_gate), "os dois portões abrem")
	check(is_instance_valid(boss), "o capuz e o machado dele ficam no chão")
	check(current_scene.get_node_or_null("Escuro") == null or float(current_scene.get_node("Escuro").get("color").a) < 0.4, "o porão clareia de novo")
	check(key.visible and bool(key.get("monitoring")), "a Chave do Elevador aparece onde ele caiu")
	var player_abilities: Node = p.get_node("Abilities")
	p.global_position = key.global_position + Vector2(0, 12)
	await wait(0.5)
	check(bool(player_abilities.call("has", &"chave_elevador")), "pegar a chave liga o elevador (habilidade)")
	check(bool(gm.call("has_flag", "chave_elevador")), "a chave aparece em Objetos (marca do item)")
	await wait(3.0) # a tela de "nova habilidade"
