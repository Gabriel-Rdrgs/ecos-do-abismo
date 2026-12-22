extends SceneTree

## Teste da Última Vigília (elite da Vila, sala V5 Ponte Partida).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vila_vigilia_check.gd
## Confere: de vigia até o player chegar; se vira e luta; corte segurado (0,4–1,2 s) que acerta e se apara;
## lanterna: três chamas para a frente, nenhuma atrás; não cai da ponte; acende a lâmina na metade da vida e o corte
## passa a deixar fogo; longe, volta ao posto; vencido: marca, prêmio à vista só depois, e não volta à sala.
## Sem tipos do jogo (ver room_transition_check.gd).

const ROOM := "res://scenes/world/vila/vila_05_ponte.tscn"
const WATCH := 0
const TURN := 1
const WALK := 2
const CUT_WINDUP := 3
const CUT := 4
const LANTERN_WINDUP := 5
const LANTERN := 6
const IGNITE := 7
var fails := 0
var p: Node2D
var e: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func mx(c: int) -> float: return 32.0 * c + 16.0
func fy(r: float) -> float: return 11.0 + 32.0 * r

func _place(x: float) -> void:
	p.global_position = Vector2(x, fy(9) - 28)
	p.set("velocity", Vector2.ZERO)
	p.set("current_hp", int(p.get("max_hp")))

## Espera ele entrar no estado (ou `limit` s); devolve os segundos que levou, -1 = não entrou.
func _until(state: int, limit: float) -> float:
	var t := 0.0
	while t < limit:
		if int(e.get("ai_state")) == state:
			return t
		await physics_frame
		t += 1.0 / 60.0
	return -1.0

func _fires() -> Array[Node]:
	var out: Array[Node] = []
	for n in e.get_parent().get_children():
		if n.has_method("is_burning") and not n.is_queued_for_deletion():
			out.append(n)
	return out

func _clear_fires() -> void:
	for f in _fires():
		f.free()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(ROOM)
	await wait(1.0)
	p = current_scene.get_node("Player")
	p.set_physics_process(false) # o player é um boneco posto nos lugares
	e = current_scene.get_node("Enemies/UltimaVigilia")
	var prize: Node2D = current_scene.get_node("Items/OlharFaminto")
	var home := e.global_position.x
	check(int(e.get("ai_state")) == WATCH and int(e.get("facing_direction")) == -1, "de vigia, virado para a quebra")
	check(not prize.visible, "o prêmio não aparece antes da luta")
	check(bool(e.call("is_on_floor")), "está de pé no chão")

	_place(home + 200)
	check(await _until(TURN, 1.0) >= 0.0, "o player chega perto: ele se vira")
	check(await _until(WALK, 1.5) >= 0.0 and int(e.get("facing_direction")) in [-1, 1], "e vai para a luta")

	# corte segurado: mede três avisos e o dano
	var holds: Array[float] = []
	for i in 3:
		(e.get_node("LanternCooldown") as Timer).start(30.0)
		_place(e.global_position.x + 50)
		await _until(CUT_WINDUP, 3.0)
		holds.append(await _until(CUT, 2.0))
		await wait(0.1)
	check(holds.min() >= 0.35 and holds.max() <= 1.3, "o aviso do corte dura de 0,4 a 1,2 s (%s)" % [holds])
	check(int(p.get("current_hp")) < int(p.get("max_hp")), "parado na frente, o corte acerta (%s)" % p.get("current_hp"))

	# lanterna: fogo só para a frente
	await _until(WALK, 2.0)
	_clear_fires()
	(e.get_node("LanternCooldown") as Timer).stop()
	_place(e.global_position.x + 160)
	var warned := await _until(LANTERN_WINDUP, 2.0)
	var warn := await _until(LANTERN, 2.0)
	check(warned >= 0.0 and warn >= 0.6, "ergue a lanterna, com aviso (%.2f s)" % warn)
	await wait(0.4)
	var fires := _fires()
	var dir := int(e.get("facing_direction"))
	check(fires.size() == 3, "três chamas (%d)" % fires.size())
	var ahead := true
	for f: Node2D in fires:
		ahead = ahead and (f.global_position.x - e.global_position.x) * dir > 30.0 and absf(f.global_position.y - fy(9)) < 3.0
	check(ahead, "todas à frente dele, no chão da ponte")
	_clear_fires()

	# beirada: do outro lado da quebra, ele para
	_place(mx(22))
	await wait(3.0)
	check(e.global_position.x > mx(23) and e.global_position.y < fy(9), "não cai da ponte atrás do player")
	e.call("_on_hurt", 1, Vector2(e.global_position.x + 20, e.global_position.y))
	await wait(0.4)
	check(e.global_position.y < fy(9), "nem empurrado")

	# metade da vida
	_place(home + 220)
	(e.get_node("LanternCooldown") as Timer).start(30.0)
	e.set("current_hp", 220)
	check(await _until(IGNITE, 4.0) >= 0.0, "na metade da vida, para e acende a lâmina")
	await wait(1.1)
	check(bool(e.get("is_lit")), "a lâmina fica acesa")
	_clear_fires()
	_place(e.global_position.x + 50)
	await _until(CUT, 4.0)
	await wait(0.3)
	check(_fires().size() == 1, "o corte aceso deixa fogo no chão")

	# parry: metade da postura; o segundo atordoa
	e.call("receive_parry")
	check(not bool(e.get("is_stunned")), "um parry não quebra a postura")
	e.call("receive_parry")
	check(bool(e.get("is_stunned")), "o segundo atordoa")
	await wait(2.0)

	# foge: volta ao posto
	_place(home + 900)
	check(await _until(WATCH, 12.0) >= 0.0 and absf(e.global_position.x - home) < 12.0, "o player vai embora: volta ao posto")

	# morte e prêmio
	e.call("_on_hurt", 9999, Vector2.INF)
	await wait(1.0)
	check(bool(gm.call("has_flag", "vigilia_vencida")), "vencida: marca na história")
	check(not prize.visible, "a luz ainda não apagou: o prêmio espera")
	await wait(4.4)
	check(prize.visible and absf(prize.global_position.x - home) < 40.0, "o Olhar Faminto aparece onde ele caiu")
	check(not is_instance_valid(e), "o corpo some")
	change_scene_to_file("res://scenes/world/vila/vila_01_portoes.tscn")
	await wait(0.6)
	change_scene_to_file(ROOM)
	await wait(1.0)
	check(not current_scene.has_node("Enemies/UltimaVigilia"), "não volta à sala")
	prize = current_scene.get_node("Items/OlharFaminto")
	check(prize.visible and bool(prize.get("monitoring")), "o prêmio esquecido espera na sala")
	p = current_scene.get_node("Player")
	p.global_position = prize.global_position
	await wait(0.5)
	check(bool(gm.call("has_flag", "olhar_faminto")), "dá para pegar")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
