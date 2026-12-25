extends "res://tests/vale_route_check.gd"

## Sala C3 do Vale: a volta por dentro do peito, a costela que vira ponte, o Seguidor e o Cerco das costelas.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_peito_check.gd

const PEITO := "vale_03_peito.tscn"
const SUBIDA := [
	["walk", 2],
	["hop", "", 20, 0, 3, "viga 1"],
	["hop", "", 18, 0, 3, "viga 2"],
	["hop", "", 15, 0, 3, "viga 3"],
	["hop", "", 12, 0, 3, "esterno"],
	["walk", 37],
]

func _checks() -> void:
	await _way_and_bridge()
	await _follower()
	await _siege()

## A cena só troca no quadro seguinte: vindo da própria C3, sem esperar, o teste pegaria a sala velha.
func _enter_peito() -> void:
	await _enter_vale("vale_01_pe.tscn", "do_pantano")
	await _wait(0.3)
	await _enter_vale(PEITO, "porta_dir")
	await _wait(0.3)
	p = current_scene.get_node("Player")
	check(current_scene.scene_file_path.ends_with(PEITO), "entrou na C3")

func _clear_enemies() -> void:
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await _tick()

func _flag(id: String) -> bool:
	return bool(root.get_node("GameManager").call("has_flag", id))

func _way_and_bridge() -> void:
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	await _put(3, 14)
	check(await _exit("move_left", PEITO), "a porta da esquerda da C2 leva à C3")
	await _clear_enemies()
	await _walk_to(mx(56))
	await _walk_to(mx(50))
	await _until_floor()
	check(p.global_position.y > fy_(20), "o esterno partido: cai-se dentro do peito (%s)" % p.global_position)
	if not await _route("C3", SUBIDA):
		return
	var bridge: Node = current_scene.get_node("CostelaPonte")
	await _wait(0.2)
	check(bridge.get_node("Prompt").visible, "o aviso \"Soltar a costela\" aparece")
	await _route("C3", [["interact"]])
	await _wait(1.2)
	check(bool(bridge.get("is_down")) and _flag("vale_costela_ponte"), "[E] solta a costela, e fica no save")
	await _walk_to(mx(56))
	check(p.global_position.y < fy_(12), "a costela é ponte: cruza-se o vão andando (%s)" % p.global_position)
	check(await _exit("move_right", "vale_02_braco.tscn"), "e volta-se para a C2")
	check(await _exit("move_left", PEITO), "de novo na C3")
	await _wait(0.2)
	check(not (current_scene.get_node("CostelaPonte/Rib").get_child(0) as CollisionShape2D).disabled, "na volta a ponte continua no lugar")

func fy_(row: float) -> float:
	return 11.0 + 32.0 * row

func _follower() -> void:
	await _enter_peito()
	# _settle_room tira os inimigos da sala: um Seguidor novo, no lugar do dela
	var s: Node2D = load("res://scenes/enemy/vale_seguidor.tscn").instantiate()
	s.position = Vector2(mx(66), 11.0 + 32.0 * 22 - 26.0)
	current_scene.get_node("Enemies").add_child(s)
	await _put(74, 22)
	var hp: int = p.get("current_hp")
	s.call("set_facing", 1)
	for i in 240:
		await _tick()
		if int(s.get("ai_state")) == 2:
			break
	check(int(s.get("ai_state")) == 2, "o Seguidor vê o jogador e raspa o pé")
	var t := 0.0
	while int(s.get("ai_state")) == 2 and t < 2.0:
		await _tick()
		t += 1.0 / 60.0
	check(t > 0.45, "o aviso dura ~0,6 s (%.2f)" % t)
	for i in 240:
		await _tick()
		if bool(s.get("is_dizzy")):
			break
	check(bool(s.get("is_dizzy")), "corre até a parede, bate e fica tonto (%s)" % s.global_position)
	check(hp - int(p.get("current_hp")) == 120, "quem fica na frente leva 120 (%d)" % (hp - int(p.get("current_hp"))))
	await _wait(1.7)
	check(not bool(s.get("is_dizzy")), "1,5 s depois ele volta a si")

func _foes() -> Array[Node]:
	var list: Array[Node] = []
	for e: Node in current_scene.get_node("Enemies").get_children():
		if str(e.name).begins_with("EcoDoSino") and not bool(e.get("is_dead")):
			list.append(e)
	return list

func _siege() -> void:
	await _enter_peito()
	await _clear_enemies()
	var siege: Node = current_scene.get_node("CercoDasCostelas")
	var audio := root.get_node("AudioManager")
	var eco0: int = p.get("eco")
	var amber0: int = p.get("amber").get("raw")
	await _put(76, 22)
	await _wait(0.5)
	check(not bool(siege.get("running")), "andar pela sala não começa o Cerco")
	await _walk_to(mx(82) - 6.0)
	await _wait(0.2)
	check(bool(siege.get("running")), "tocar no Veio começa o Cerco")
	check(int(p.get("amber").get("raw")) == amber0, "o Veio ainda não é pego")
	check(bool(audio.call("is_music_hushed")) and bool(current_scene.get_node("Coracao").get("racing")), "a música some e o coração dispara")
	check(siege.has_node("Costelas"), "as costelas fecham a passagem")
	await _put(70, 22)
	p.get_node("HurtBox").set_deferred("monitorable", false) # o teste só olha as ondas
	await _wait(1.6)
	for w in 3:
		for i in 200:
			await _tick()
			if not _foes().is_empty():
				break
		var foes := _foes()
		check(foes.size() == [3, 3, 2][w], "onda %d: %d inimigos" % [w + 1, foes.size()])
		var near := INF
		for e: Node2D in foes:
			near = minf(near, absf(e.global_position.x - p.global_position.x))
			check(e.global_position.x > 56 * 32.0 and e.global_position.x < 84 * 32.0, "  %s nasce entre as costelas" % e.name)
		check(near >= 120.0, "  a 4 tiles ou mais do jogador (%.0f px)" % near)
		var most := 0
		var crows := 0
		for i in 240:
			await _tick()
			most = maxi(most, int(siege.call("attackers")))
			var diving := 0
			for e: Node in _foes():
				diving += int(e.has_method("_start_dive") and int(e.get("ai_state")) == 2)
			crows = maxi(crows, diving)
		check(most > 0 and most <= 2, "  no máximo 2 atacam ao mesmo tempo (%d)" % most)
		check(crows <= 1, "  as Gralhas não mergulham juntas (%d)" % crows)
		for e: Node in _foes():
			e.call("die_by_hazard")
		await _wait(1.0)
	await _wait(1.2)
	check(not bool(siege.get("running")) and _flag("cerco_vale_vencido"), "vencido, e fica no save")
	check(int(p.get("eco")) - eco0 == 500, "+500 de Eco, e só isso (%d)" % (int(p.get("eco")) - eco0))
	check(not siege.has_node("Costelas") and not bool(audio.call("is_music_hushed")), "as costelas se abrem e a música volta")
	await _walk_to(mx(82) - 6.0)
	await _wait(0.6)
	check(int(p.get("amber").get("raw")) == amber0 + 1, "agora o Veio é pego")
	# morrer no meio recomeça: a sala nova não está em Cerco
	await _enter_peito()
	await _clear_enemies()
	await _put(76, 22)
	await _walk_to(mx(82) - 6.0)
	await _wait(0.3)
	check(bool(current_scene.get_node("CercoDasCostelas").get("running")), "jogo novo: começa de novo")
	change_scene_to_file(VALE + PEITO)
	await _settle_room()
	check(not bool(current_scene.get_node("CercoDasCostelas").get("running")) and not bool(audio.call("is_music_hushed")), "saiu no meio: volta ao começo, com música")
