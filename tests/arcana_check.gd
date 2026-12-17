extends SceneTree

## Teste automático das arcanas da Elowen (lojas_santuario.md, seção 4).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/arcana_check.gd
## Confere:
## - Leque de Eco: um cast solta 3 dardos (para cima, reto, para baixo); de perto os três acertam o Oco;
## - Dardo Errante: lançado reto, faz a curva e acerta um Oco que está acima da linha;
## - o Dardo Errante só aparece na loja depois do pergaminho; o pergaminho está na Torre do Sino (saiu da Fenda) e marca a
##   história ao ser pego; a Elowen comenta o pergaminho uma vez e depois volta ao menu.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const FENDA := "res://scenes/world/santuario/santuario_04_fenda.tscn"
const TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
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
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	for e in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.2)
	await _check_fan(p)
	await _check_homing(p)
	await _check_scroll(gm)
	print("FALHAS: %d" % fails)
	quit(fails)

func _equip(p: Node2D, id: String) -> void:
	var stats: Resource = p.get("stats")
	stats.set("intelligence", 16)
	var mem: Node = p.get("memories")
	mem.call("learn", id)
	for e: String in (mem.get("equipped") as Array).duplicate():
		mem.call("unequip", e)
	check(bool(mem.call("equip", id)), "equipa %s" % id)
	p.call("_set_mana", 200)

func _projectiles() -> Array[Node]:
	var list: Array[Node] = []
	for n in current_scene.get_children():
		if n is Area2D and n.get("heading") != null:
			list.append(n)
	return list

func _check_fan(p: Node2D) -> void:
	_equip(p, "leque_de_eco")
	p.set("facing_direction", 1)
	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	current_scene.get_node("Enemies").add_child(oco)
	oco.global_position = p.global_position + Vector2(70, -6)
	await wait(0.4)
	var hp: int = oco.get("current_hp")
	p.get("magic").call("try_cast_spell")
	var darts := _projectiles()
	check(darts.size() == 3, "Leque: 3 dardos de uma vez (%d)" % darts.size())
	if darts.size() == 3:
		var ys: Array[float] = []
		for d in darts:
			ys.append((d.get("heading") as Vector2).y)
		ys.sort()
		check(ys[0] < -0.1 and absf(ys[1]) < 0.01 and ys[2] > 0.1, "abertos: para cima, reto, para baixo (%s)" % str(ys))
	await wait(0.5)
	var lost := hp - int(oco.get("current_hp"))
	var one: int = load("res://scripts/systems/combat_calculator.gd").call("calculate_spell_damage", p.get("stats"), 22, 0.5, 0.0)
	check(lost == one * 3, "de perto os três acertam: %d (3 × %d)" % [lost, one])
	oco.queue_free()
	await wait(0.6)

func _check_homing(p: Node2D) -> void:
	_equip(p, "dardo_errante")
	p.set("facing_direction", 1)
	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	current_scene.get_node("Enemies").add_child(oco)
	oco.global_position = p.global_position + Vector2(200, -60) # acima da linha do dardo
	oco.set_physics_process(false) # parado no ar: só o dardo se mexe
	await wait(0.3)
	var hp: int = oco.get("current_hp")
	p.get("magic").call("try_cast_spell")
	await wait(0.1)
	var darts := _projectiles()
	check(darts.size() == 1, "Dardo Errante: um dardo")
	await wait(1.2)
	check(int(oco.get("current_hp")) < hp, "faz a curva e acerta o Oco fora da linha (-%d)" % (hp - int(oco.get("current_hp"))))
	oco.queue_free()
	await wait(0.3)

func _check_scroll(gm: Node) -> void:
	var shop_res: Resource = load("res://data/shops/elowen.tres")
	var ids: Array[String] = []
	for item: Resource in shop_res.call("visible_stock"):
		ids.append(item.item_id)
	check(ids.has("leque_de_eco") and not ids.has("dardo_errante"), "sem o pergaminho: Leque sim, Dardo Errante não")

	change_scene_to_file(FENDA)
	await wait(0.8)
	check(current_scene.find_child("PergaminhoDardoErrante", true, false) == null, "o pergaminho não fica mais na Fenda")
	change_scene_to_file(TORRE)
	await wait(0.8)
	var scroll := current_scene.find_child("PergaminhoDardoErrante", true, false) as Node2D
	check(scroll != null, "o pergaminho está na Torre do Sino (lance D)")
	if scroll == null:
		return
	var p: Node2D = current_scene.get_node("Player")
	p.global_position = scroll.global_position + Vector2(0, -4)
	await wait(1.6)
	check(gm.call("has_flag", "pergaminho_dardo_errante"), "pegar o pergaminho marca a história")
	ids.clear()
	for item: Resource in shop_res.call("visible_stock"):
		ids.append(item.item_id)
	check(ids.has("dardo_errante"), "com o pergaminho: Dardo Errante na loja")

	change_scene_to_file(PRACA)
	await wait(0.8)
	p = current_scene.get_node("Player")
	var elowen: Node2D
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == "elowen" and n.has_method("can_talk"):
			elowen = n
	gm.call("set_flag", "elowen_encontro")
	p.global_position = elowen.global_position + Vector2(-40, -20)
	await wait(1.4)
	elowen.call("talk")
	var box := current_scene.get_node_or_null("DialogBox")
	check(box != null and box.get("data").get("id") == "elowen_pergaminho_dardo_errante", "Elowen comenta o pergaminho")
	if box != null:
		box.call("close")
	await wait(0.4)
	elowen.call("talk")
	check(current_scene.get_node_or_null("NpcMenu") != null, "depois do comentário, volta ao menu de sempre")
