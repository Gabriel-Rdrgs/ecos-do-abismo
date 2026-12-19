extends SceneTree

## Teste dos inimigos comuns das Cavernas de Cristal (Golem de Cristal, Eco Retido, Prisma Vigia).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_enemies_check.gd
## Confere:
## - Golem: o golpe sai e ele fica PRESO ~1,4 s; não é empurrado; golpe pesado pelas costas tira o dobro
##   de postura; dois quiques (pogo) seguidos o fazem sacudir;
## - Eco Retido: sem parry o eco do corte sai; parry (U de verdade) no corte verdadeiro desfaz o eco,
##   atordoa e não dá dano; dois golpes seguidos o fazem sumir (golpes passam);
## - Prisma Vigia: o feixe acerta o player mesmo aparando (não aparável); a magia do player volta (o
##   prisma não perde vida e o tiro refletido acerta o player); golpe leve tira metade, pesado o dobro.
## Sem tipos do jogo nos testes (ver room_transition_check.gd): estados pelo número.

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const GOLEM := "res://scenes/enemy/cavernas_golem.tscn"
const ECO := "res://scenes/enemy/cavernas_eco_retido.tscn"
const PRISMA := "res://scenes/enemy/cavernas_prisma.tscn"
const SPELL := "res://scenes/projectiles/eco_projectile.tscn"
# CavernasGolem.AiState
const G_SLAM := 4
const G_STUCK := 5
const G_SHAKE_WINDUP := 6
# CavernasEcoRetido.AiState
const E_WINDUP := 2
const E_FADE := 7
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
	await _check_golem(p)
	await _check_eco(p)
	await _check_prisma(p)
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

func _until(cond: Callable, max_sec: float) -> bool:
	var t := 0.0
	while t < max_sec:
		if cond.call():
			return true
		await physics_frame
		t += 1.0 / 60.0
	return false

# ---------------------------------------------------------------- Golem
func _check_golem(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var g := _spawn(GOLEM, p.global_position + Vector2(50, 20))
	g.call("set_facing", -1)
	var hp0: int = p.get("current_hp")
	var slammed: bool = await _until(func() -> bool: return int(g.get("ai_state")) == G_SLAM, 3.0)
	check(slammed, "Golem: jogador na frente, a maça desce")
	await wait(0.2)
	check(int(g.get("ai_state")) == G_STUCK, "Golem: depois do golpe fica preso")
	check(int(p.get("current_hp")) < hp0, "Golem: o golpe acerta quem ficou colado (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	await wait(1.0)
	check(int(g.get("ai_state")) == G_STUCK, "Golem: ainda preso 1,2 s depois do golpe")
	await wait(0.4)
	check(int(g.get("ai_state")) != G_STUCK, "Golem: solta a maça depois de ~1,4 s")
	# afasta o player para o resto não ser atrapalhado pelos golpes
	p.global_position = Vector2(500, 205)
	g.global_position = Vector2(1200, g.global_position.y)
	await wait(0.3)
	var hb: Area2D = g.get_node("HurtBox")
	hb.call("take_damage", 5, g.global_position + Vector2(-30, -20), 0.0, false)
	check(not bool(g.get("is_knocked_back")), "Golem: o golpe não o empurra")
	var posture: Node = g.get_node("Posture")
	g.call("set_facing", 1)
	var before: float = posture.get("current")
	hb.call("take_damage", 1, g.global_position + Vector2(-30, -20), 10.0, true) # pelas costas
	var behind: float = before - float(posture.get("current"))
	g.call("set_facing", -1)
	before = posture.get("current")
	hb.call("take_damage", 1, g.global_position + Vector2(-30, -20), 10.0, true) # de frente
	var front: float = before - float(posture.get("current"))
	check(absf(behind - 2.0 * front) < 0.5, "Golem: pesado pelas costas tira o dobro de postura (%.0f x %.0f)" % [behind, front])
	hb.call("take_damage", 1, g.global_position + Vector2(0, -90), 1.0, false)
	hb.call("take_damage", 1, g.global_position + Vector2(0, -90), 1.0, false)
	await physics_frame
	check(int(g.get("ai_state")) == G_SHAKE_WINDUP, "Golem: dois quiques seguidos em cima, ele sacode")
	g.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Eco Retido
func _check_eco(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var e := _spawn(ECO, p.global_position + Vector2(44, 0))
	var echoes: Array = []
	e.connect("echo_resolved", func(happened: bool) -> void: echoes.append(happened))
	# 1) sem parry: o eco sai
	await _until(func() -> bool: return echoes.size() > 0, 3.0)
	check(echoes == [true], "Eco Retido: sem parry, o eco repete o corte")
	await wait(1.0)
	# 2) parry no corte verdadeiro
	_reset(p)
	e.global_position = p.global_position + Vector2(44, -6)
	echoes.clear()
	var hp0: int = p.get("current_hp")
	await _until(func() -> bool: return int(e.get("ai_state")) == E_WINDUP \
		and (e.get_node("StateTimer") as Timer).time_left < 0.06, 4.0)
	await _press("parry")
	await wait(0.6)
	check(echoes == [false], "Eco Retido: parry no corte verdadeiro desfaz o eco (%s)" % [echoes])
	check(bool(e.get("is_stunned")), "Eco Retido: parry no corte verdadeiro atordoa")
	check(int(p.get("current_hp")) == hp0, "Eco Retido: aparado, sem dano")
	await wait(2.0)
	# 3) dois golpes seguidos: some (golpes passam)
	p.global_position = Vector2(500, 205)
	await wait(0.2)
	var hb: Area2D = e.get_node("HurtBox")
	var hp_e: int = e.get("current_hp")
	hb.call("take_damage", 5, e.global_position + Vector2(-20, 0), 0.0, false)
	await wait(0.1)
	hb.call("take_damage", 5, e.global_position + Vector2(-20, 0), 0.0, false)
	await wait(0.1)
	check(int(e.get("ai_state")) == E_FADE and not hb.monitorable, "Eco Retido: dois golpes seguidos e ele some")
	var hp_faded: int = e.get("current_hp")
	check(hp_faded < hp_e and hp_faded > hp_e - 10, "Eco Retido: resiste a dano físico (%d -> %d)" % [hp_e, hp_faded])
	hb.call("take_damage", 5, e.global_position + Vector2(-20, 0), 0.0, false)
	check(int(e.get("current_hp")) == hp_faded, "Eco Retido: sumido, não toma dano")
	e.queue_free()
	await wait(0.3)

# ---------------------------------------------------------------- Prisma
func _check_prisma(p: Node2D) -> void:
	_reset(p)
	await wait(0.2)
	var pr := _spawn(PRISMA, p.global_position + Vector2(-220, 20)) # à esquerda (à direita há espinhos)
	var shots := [0]
	pr.connect("beam_fired", func() -> void: shots[0] += 1)
	var hp0: int = p.get("current_hp")
	# aperta o parry bem na hora do disparo: o feixe entra mesmo assim
	await _until(func() -> bool: return (pr.get_node("StateTimer") as Timer).time_left < 0.06 \
		and int(pr.get("ai_state")) == 1, 3.0)
	await _press("parry")
	await wait(0.2)
	check(shots[0] == 1, "Prisma: carregou e disparou o feixe")
	check(int(p.get("current_hp")) < hp0, "Prisma: o feixe não é aparável (%d -> %d)" % [hp0, int(p.get("current_hp"))])
	# magia volta
	await wait(0.8)
	_reset(p)
	await wait(0.1)
	var hp_p: int = pr.get("current_hp")
	var hp1: int = p.get("current_hp")
	var spell: Node2D = load(SPELL).instantiate()
	spell.set("direction", -1)
	spell.set("caster_stats", p.get("stats"))
	current_scene.add_child(spell)
	spell.global_position = p.global_position + Vector2(-40, -24)
	var reflected: bool = await _until(func() -> bool: return current_scene.has_node("TiroRefletido"), 1.0)
	check(reflected, "Prisma: a magia bate e volta")
	await wait(0.6)
	check(int(pr.get("current_hp")) == hp_p, "Prisma: a magia não tira vida dele")
	check(int(p.get("current_hp")) < hp1, "Prisma: a magia devolvida acerta o player")
	# leve 0,5x, pesado 2x
	p.global_position = Vector2(950, 205)
	var hb: Area2D = pr.get_node("HurtBox")
	var from := pr.global_position + Vector2(-30, -20)
	var a: int = pr.get("current_hp")
	hb.call("take_damage", 10, from, 0.0, false)
	var light: int = a - int(pr.get("current_hp"))
	a = pr.get("current_hp")
	hb.call("take_damage", 10, from, 0.0, true)
	var heavy: int = a - int(pr.get("current_hp"))
	check(light == 5 and heavy == 20, "Prisma: leve tira metade, pesado o dobro (%d, %d)" % [light, heavy])
	pr.queue_free()
