extends SceneTree

## Teste dos inimigos comuns do Pântano da Podridão (Fungo Cuspidor, Sapo Saltador, Aluno Enlouquecido, Folhas Soltas).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/pantano_enemies_check.gd
## Confere (docs/01_game_design/inimigos_pantano.md, 8):
## - Fungo: cospe quem ele vê; o cuspe NÃO é aparável e deixa uma poça; de perto fecha o chapéu: golpe de frente
##   tira metade, de cima o normal, e o pesado abre;
## - Sapo: a língua NÃO é aparável, agarra e prende o player e solta depois; errou, fica presa e o golpe nela tira o
##   dobro de postura; de longe salta e pousa mais perto;
## - Aluno: a lição acerta quem fica; parry na estocada atordoa na hora, sem dano; três estocadas no vazio, vira a página;
##   de longe solta uma faísca do livro (61, aparável);
## - Folhas: acordam com o player perto e mergulham; aparada, vira pó; com a área expirando, voltam ao lugar e dormem.
## - Primeira da Turma: a régua acerta; aparada, tira 1/4 da postura e nada de dano; de longe joga a página (74, não
##   aparável); o mesmo golpe três vezes é devolvido (sem dano nela, 74 no player); golpes variados passam; abaixo da
##   metade larga o livro, perde a regra, o aviso cresce 0,1 s e tropeça depois do avanço; vencida, grava a marca.
## Sem tipos do jogo nos testes (ver room_transition_check.gd): estados pelo número.

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const FUNGO := "res://scenes/enemy/pantano_fungo.tscn"
const SAPO := "res://scenes/enemy/pantano_sapo.tscn"
const ALUNO := "res://scenes/enemy/pantano_aluno.tscn"
const FOLHAS := "res://scenes/enemy/pantano_folhas.tscn"
const PRIMEIRA := "res://scenes/enemy/pantano_primeira.tscn"
const PAGINA := "res://scripts/projectiles/pantano_pagina.gd"
# PantanoFungo.AiState
const F_CLOSED := 4
const F_OPENING := 5
# PantanoSapo.AiState
const S_JUMP := 2
const S_SAC := 4
const S_GRAB := 6
const S_STUCK := 7
# PantanoAluno.AiState
const A_TAP1 := 2
const A_GAP := 4
const A_PAGE := 7
const A_CAST := 8
# PantanoFolha.AiState
const L_SLEEP := 0
const L_DIVE := 4
const L_SETTLE := 7
# PantanoPrimeira.AiState
const P_RULER_WINDUP := 2
const P_PAGE_THROW := 5
const P_CHARGE := 7
const P_RECOVER := 8
const P_COUNTER := 9
const P_DROP_BOOK := 10
const P_TRIP := 11
# PantanoBreath.Phase
const EXHALE := 2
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
	await _check_fungo(p)
	await _check_sapo(p)
	await _check_aluno(p)
	await _check_folhas(p)
	await _check_primeira(p)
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
	p.get_node("Transition").call("release")

## O chão embaixo de x (para pôr quem não tem gravidade, como as Folhas).
func _floor_at(x: float, from_y: float) -> float:
	var space := (current_scene as Node2D).get_world_2d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, from_y - 40), Vector2(x, from_y + 200), 16))
	return float(hit["position"].y) if not hit.is_empty() else from_y + 20.0

func _until(cond: Callable, max_sec: float) -> bool:
	var t := 0.0
	while t < max_sec:
		if cond.call():
			return true
		await physics_frame
		t += 1.0 / 60.0
	return false

func _clear_sparks() -> void:
	for spark in _nodes_of("res://scripts/projectiles/pantano_aluno_faisca.gd"):
		spark.queue_free()

func _nodes_of(script_path: String) -> Array:
	var out := []
	for c in current_scene.get_children():
		if c.get_script() != null and (c.get_script() as Script).resource_path == script_path:
			out.append(c)
	return out

# ---------------------------------------------------------------- Fungo
func _check_fungo(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var f := _spawn(FUNGO, p.global_position + Vector2(-200, 10))
	var balls: Array = []
	f.connect("spat", func(ball: Node2D) -> void: balls.append(ball))
	var hp0: int = p.get("current_hp")
	var spat: bool = await _until(func() -> bool: return balls.size() > 0, 4.0)
	check(spat, "Fungo: vê o player e cospe")
	if spat:
		var ball: Node2D = balls[0]
		await _until(func() -> bool: return not is_instance_valid(ball) or ball.global_position.distance_to(p.global_position + Vector2(0, -20)) < 34.0, 2.0)
		await _press("parry")
		await wait(0.3)
	check(int(p.get("current_hp")) < hp0, "Fungo: o cuspe não é aparável (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	check(_nodes_of("res://scripts/projectiles/pantano_nuvem.gd").size() > 0, "Fungo: o cuspe estoura numa poça de esporos")
	# de perto: fecha o chapéu
	_reset(p)
	p.global_position = f.global_position + Vector2(40, -10)
	var closed: bool = await _until(func() -> bool: return int(f.get("ai_state")) == F_CLOSED, 1.5)
	check(closed, "Fungo: com o player perto, fecha o chapéu")
	var hb: Area2D = f.get_node("HurtBox")
	var a: int = f.get("current_hp")
	hb.call("take_damage", 20, f.global_position + Vector2(40, -10), 0.0, false)
	var front: int = a - int(f.get("current_hp"))
	a = f.get("current_hp")
	hb.call("take_damage", 20, f.global_position + Vector2(0, -70), 0.0, false)
	var above: int = a - int(f.get("current_hp"))
	check(front * 2 <= above + 1 and front > 0, "Fungo: fechado, de frente tira metade e de cima o normal (%d x %d)" % [front, above])
	hb.call("take_damage", 1, f.global_position + Vector2(40, -10), 4.0, true)
	check(int(f.get("ai_state")) == F_OPENING, "Fungo: o pesado abre o chapéu")
	f.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Sapo
func _check_sapo(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var s := _spawn(SAPO, p.global_position + Vector2(-80, 10))
	var caught: Array = []
	s.connect("tongue_resolved", func(c: bool) -> void: caught.append(c))
	var hp0: int = p.get("current_hp")
	# aperta o parry na hora da língua: pega mesmo assim
	await _until(func() -> bool: return int(s.get("ai_state")) == S_SAC and (s.get_node("StateTimer") as Timer).time_left < 0.06, 4.0)
	await _press("parry")
	await _until(func() -> bool: return caught.size() > 0, 1.0)
	check(caught == [true], "Sapo: a língua pega quem está na frente (%s)" % [caught])
	check(int(p.get("current_hp")) < hp0, "Sapo: a língua não é aparável (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	await wait(0.1)
	check(int(s.get("ai_state")) == S_GRAB and bool(p.get_node("Transition").get("is_active")), "Sapo: o agarrão prende o player")
	await wait(1.0)
	check(not bool(p.get_node("Transition").get("is_active")), "Sapo: solta depois de ~0,8 s")
	# errou: a língua fica presa; golpe nela tira o dobro de postura
	p.global_position = Vector2(400, 205) # longe (à direita da sala de teste há espinhos)
	await wait(0.6)
	s.call("_start", S_SAC, 0.05)
	var stuck: bool = await _until(func() -> bool: return int(s.get("ai_state")) == S_STUCK, 1.0)
	check(stuck, "Sapo: língua no vazio fica presa no chão")
	await physics_frame
	var posture: Node = s.get_node("Posture")
	var before: float = posture.get("current")
	(s.get_node("TongueHurtBox") as Area2D).call("take_damage", 1, s.global_position + Vector2(-60, -10), 5.0, false)
	var on_tongue: float = before - float(posture.get("current"))
	check(absf(on_tongue - 10.0) < 0.5, "Sapo: golpe na língua presa tira o dobro de postura (%.0f)" % on_tongue)
	# de longe: salta e pousa mais perto
	await wait(1.6)
	_reset(p)
	s.global_position = p.global_position + Vector2(-170, 10)
	var d0: float = absf(s.global_position.x - p.global_position.x)
	var jumped: bool = await _until(func() -> bool: return int(s.get("ai_state")) == S_JUMP, 3.0)
	check(jumped, "Sapo: de longe, salta")
	await _until(func() -> bool: return int(s.get("ai_state")) != S_JUMP, 2.0)
	check(absf(s.global_position.x - p.global_position.x) < d0 - 60.0, "Sapo: pousa mais perto do player")
	p.get_node("Transition").call("release")
	s.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Aluno
func _check_aluno(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var a := _spawn(ALUNO, p.global_position + Vector2(-56, 10))
	var hp0: int = p.get("current_hp")
	# sem parry: a lição acerta
	await _until(func() -> bool: return int(a.get("ai_state")) == A_TAP1, 3.0)
	await wait(0.8)
	check(int(p.get("current_hp")) < hp0, "Aluno: batida, batida, estocada: acerta quem fica (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	# parry na estocada: atordoa, sem dano
	await wait(1.2)
	_clear_sparks()
	a.queue_free()
	await wait(0.2)
	_reset(p)
	await _until(func() -> bool: return bool(p.call("is_on_floor")), 1.0)
	p.call("face", -1) # o parry vale de frente para o golpe
	a = _spawn(ALUNO, p.global_position + Vector2(-56, 0))
	var gap := await _until(func() -> bool:
		return int(a.get("ai_state")) == A_GAP and (a.get_node("StateTimer") as Timer).time_left < 0.08, 4.0)
	check(gap, "Aluno: a estocada chega para o parry")
	var hp1: int = p.get("current_hp")
	p.call("face", -1)
	await _press("parry")
	await wait(0.4)
	check(bool(a.get("is_stunned")), "Aluno: parry na estocada atordoa na hora")
	check(int(p.get("current_hp")) == hp1, "Aluno: aparado, sem dano")
	await wait(2.0)
	# três estocadas no vazio: vira a página
	var paged := false
	for i in 4:
		_reset(p)
		await wait(0.15)
		var close := Vector2(a.global_position.x + 50.0 * float(a.get("facing_direction")), p.global_position.y)
		var tapped := false
		var tap_wait := 0.0
		while tap_wait < 4.0:
			p.global_position = close
			p.set("velocity", Vector2.ZERO)
			if int(a.get("ai_state")) == A_TAP1:
				tapped = true
				break
			await physics_frame
			tap_wait += 1.0 / 60.0
		if not tapped:
			continue
		var away := Vector2(a.global_position.x - 140.0 * float(a.get("facing_direction")), p.global_position.y)
		var miss_wait := 0.0
		while miss_wait < 2.2:
			p.global_position = away
			p.set("velocity", Vector2.ZERO)
			if int(a.get("ai_state")) == A_PAGE:
				paged = true
				break
			await physics_frame
			miss_wait += 1.0 / 60.0
		if paged:
			break
	check(paged and int(a.get("misses")) == 0, "Aluno: três estocadas no vazio, vira a página")
	# de longe: faísca do livro, 61, e o parry apaga
	_reset(p)
	await wait(0.2)
	a.global_position = Vector2(p.global_position.x - 170.0, p.global_position.y)
	var casted := await _until(func() -> bool: return int(a.get("ai_state")) == A_CAST, 3.0)
	check(casted, "Aluno: de longe, abre o livro para a faísca")
	var hp2: int = int(p.get("current_hp"))
	await wait(1.5)
	var lost: int = hp2 - int(p.get("current_hp"))
	check(lost == 61, "Aluno: a faísca tira o golpe de longe, 61 (tirou %d)" % lost)
	_clear_sparks()
	_reset(p)
	await _until(func() -> bool: return bool(p.call("is_on_floor")), 1.0)
	p.call("face", -1)
	a.global_position = Vector2(p.global_position.x - 170.0, p.global_position.y)
	await _until(func() -> bool: return int(a.get("ai_state")) == A_CAST, 3.0)
	var spark: Node2D = null
	var saw_spark := false
	for _i in 80:
		p.call("face", -1)
		spark = null
		for node in _nodes_of("res://scripts/projectiles/pantano_aluno_faisca.gd"):
			if is_instance_valid(node):
				spark = node
				break
		if spark != null:
			saw_spark = true
			if spark.global_position.distance_to(p.global_position) < 36.0:
				break
		await physics_frame
	var hp3: int = int(p.get("current_hp"))
	await _press("parry")
	await wait(0.4)
	# A faísca aparada some: o que importa é ela ter saído e a vida não ter caído.
	check(saw_spark and int(p.get("current_hp")) == hp3, "Aluno: parry na faísca, sem dano")
	a.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Folhas
func _check_folhas(p: Node2D) -> void:
	_reset(p)
	p.global_position = Vector2(500, 205)
	await wait(0.3)
	var x := 760.0
	var g := _spawn(FOLHAS, Vector2(x, _floor_at(x, 205)))
	var leaves: Array = []
	for c in g.get_children():
		if c.has_signal("ai_state_changed"):
			leaves.append(c)
	await wait(0.3)
	check(leaves.size() == 3 and leaves.all(func(l: Node) -> bool: return int(l.get("ai_state")) == L_SLEEP), "Folhas: três, dormindo no chão")
	_reset(p)
	p.global_position = Vector2(x + 120, 205)
	var hp0: int = p.get("current_hp")
	var dived: bool = await _until(func() -> bool: return leaves.any(func(l) -> bool: return is_instance_valid(l) and int(l.get("ai_state")) == L_DIVE), 4.0)
	check(dived, "Folhas: com o player perto, acordam e mergulham")
	await wait(1.4)
	check(int(p.get("current_hp")) < hp0, "Folhas: o mergulho acerta quem fica parado")
	var leaf: Node = leaves[0]
	leaf.call("receive_parry")
	check(bool(leaf.get("is_dead")), "Folhas: aparada, vira pó")
	_reset(p) # (os mergulhos seguidos podem ter matado o player, e a tela de morte desacelera o tempo)
	g.call("_on_phase_changed", EXHALE)
	await wait(4.0) # quem estava no fim do mergulho volta de longe
	# (sem tipo no parâmetro: a folha aparada já foi apagada, e um objeto apagado não entra num parâmetro `Node`)
	var rest := leaves.filter(func(l) -> bool: return is_instance_valid(l) and not bool(l.get("is_dead")))
	check(not rest.is_empty() and rest.all(func(l) -> bool: return int(l.get("ai_state")) == L_SLEEP), "Folhas: com a área expirando, voltam ao lugar e dormem")
	g.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Primeira da Turma
## Um golpe do jogador direto na HurtBox dela, do tipo pedido (a direção do golpe fica na arma do player).
func _hit_primeira(e: Node2D, p: Node2D, kind: String) -> void:
	p.get_node("Combat").set("attack_direction", Vector2i.UP if kind == "cima" else Vector2i(1, 0))
	var parts := { 1: 20 } if kind == "magia" else { 0: 20 }
	e.call("_on_hit", parts, p.global_position, 2.0, kind == "pesado")

func _check_primeira(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var e := _spawn(PRIMEIRA, p.global_position + Vector2(-56, 10))
	var hp0: int = p.get("current_hp")
	# a régua acerta quem fica
	await _until(func() -> bool: return int(e.get("ai_state")) == P_RULER_WINDUP, 3.0)
	await wait(0.7)
	check(int(p.get("current_hp")) < hp0, "Primeira: a régua acerta quem fica (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	# aparada: sem dano, 1/4 da postura, e ela se recompõe
	await wait(0.8)
	_reset(p)
	e.global_position = p.global_position + Vector2(-56, 10)
	await _until(func() -> bool: return int(e.get("ai_state")) == P_RULER_WINDUP and (e.get_node("StateTimer") as Timer).time_left < 0.08, 4.0)
	var hp1: int = p.get("current_hp")
	p.call("face", 1 if e.global_position.x > p.global_position.x else -1) # o parry vale de frente para o golpe
	await _press("parry")
	await wait(0.3)
	var posture: Node = e.get_node("Posture")
	check(int(p.get("current_hp")) == hp1, "Primeira: régua aparada, sem dano")
	check(not bool(e.get("is_stunned")) and absf(float(posture.get("current")) - 110.0 * 0.75) < 6.0,
		"Primeira: o parry tira 1/4 da postura (%.0f de 110)" % float(posture.get("current")))
	check(int(e.get("ai_state")) == P_RECOVER, "Primeira: aparada, recua e se recompõe")
	# de longe, a página (74, a borda laranja: não se apara)
	await wait(0.8)
	_reset(p)
	e.global_position = p.global_position + Vector2(-220, 10)
	var thrown := await _until(func() -> bool: return int(e.get("ai_state")) == P_PAGE_THROW, 4.0)
	var pages := _nodes_of(PAGINA)
	check(thrown and pages.size() > 0 and int(pages[0].get("damage")) == 74, "Primeira: de longe joga a página (74)")
	var hp2: int = p.get("current_hp")
	await wait(1.2)
	check(int(p.get("current_hp")) < hp2, "Primeira: a página acerta quem fica")
	# a regra: o mesmo golpe três vezes é devolvido
	await wait(0.6)
	_reset(p)
	e.global_position = p.global_position + Vector2(-40, 10)
	posture.set("current", 110.0)
	var hp_e: int = e.get("current_hp")
	_hit_primeira(e, p, "leve")
	_hit_primeira(e, p, "leve")
	var hp_e2: int = e.get("current_hp")
	var hp_p: int = p.get("current_hp")
	_hit_primeira(e, p, "leve")
	check(hp_e2 < hp_e and int(e.get("current_hp")) == hp_e2, "Primeira: o 3º golpe leve igual é aparado (sem dano nela)")
	check(int(p.get("current_hp")) < hp_p and int(e.get("ai_state")) == P_COUNTER, "Primeira: e devolvido (%d -> %d)" % [hp_p, int(p.get("current_hp"))])
	var hp_e3: int = e.get("current_hp")
	var counters := [0]
	e.connect("countered", func(_k: StringName) -> void: counters[0] += 1)
	for k: String in ["leve", "pesado", "leve", "cima", "magia", "magia", "cima"]:
		_hit_primeira(e, p, k)
		posture.set("current", 110.0)
	check(counters[0] == 0 and int(e.get("current_hp")) < hp_e3, "Primeira: golpes variados passam todos (%d -> %d)" % [hp_e3, int(e.get("current_hp"))])
	check(int(e.get("streak")) == 1, "Primeira: a marca de giz conta o golpe atual (1)")
	# abaixo da metade: larga o livro e perde a regra
	await wait(0.6)
	e.call("_on_hurt", int(e.get("current_hp")) - 250, Vector2.INF)
	check(not bool(e.get("has_book")) and int(e.get("ai_state")) == P_DROP_BOOK, "Primeira: abaixo da metade, larga o livro")
	var hp_e4: int = e.get("current_hp")
	for i in 3:
		_hit_primeira(e, p, "leve")
		posture.set("current", 110.0)
	check(int(e.get("current_hp")) <= hp_e4 - 3 * 10, "Primeira: sem o livro, o golpe repetido entra")
	# o aviso cresce 0,1 s e, depois do avanço, tropeça
	_reset(p)
	e.global_position = p.global_position + Vector2(-50, 10)
	await _until(func() -> bool: return int(e.get("ai_state")) == P_RULER_WINDUP, 4.0)
	check(absf((e.get_node("StateTimer") as Timer).wait_time - 0.55) < 0.01, "Primeira: sem o livro, o aviso da régua dura 0,55 s")
	await wait(1.4)
	_reset(p)
	e.global_position = p.global_position + Vector2(-115, 10)
	var tripped := await _until(func() -> bool: return int(e.get("ai_state")) == P_TRIP, 5.0)
	check(tripped, "Primeira: sem o livro, tropeça depois do avanço")
	# o prêmio: a Lição Decorada alarga o parry em 40% e tira 15% do golpe da arma
	var mem: Node = p.get_node("Memories")
	var w0: float = p.get_node("Parry").get("window")
	mem.call("learn", "licao_decorada")
	var equipped: bool = mem.call("equip", "licao_decorada", true)
	check(equipped and absf(float(p.get_node("Parry").get("window")) - w0 * 1.4) < 0.001 and int(mem.call("melee_damage", 100)) == 85,
		"Lição Decorada: parry %.3f -> %.3f s; golpe 100 -> %d" % [w0, float(p.get_node("Parry").get("window")), int(mem.call("melee_damage", 100))])
	mem.call("unequip", "licao_decorada")
	# vencida: grava a marca
	e.call("_on_hurt", 9999, Vector2.INF)
	check(bool(root.get_node("GameManager").call("has_flag", "primeira_da_turma_vencida")), "Primeira: vencida, grava primeira_da_turma_vencida")
	await wait(0.3)
	e.queue_free()
