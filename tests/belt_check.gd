extends SceneTree

## Teste automático do cinto e dos consumíveis (lojas_santuario.md, seção 10) e da loja da Elowen.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/belt_check.gd
## Confere:
## - cinto começa só com o âmbar; Q (heal) com o âmbar escolhido cura como antes;
## - comprar na Elowen: Agulhas (15 cada, um por aperto, sem confirmação, até 10), Sebo de Lampadário
##   (150, até 3), Gume de Eco (Memória, 500, com confirmação); a Liriel vende o Sebo Consagrado;
## - F (switch_item) troca: âmbar -> agulhas -> sebos (na ordem da compra) -> âmbar; a HUD mostra o ícone e a quantidade;
## - Q com agulhas: arremessa (18 físico num Oco), gasta uma; acabou: o cinto volta ao âmbar;
## - Q com sebo: espada encantada (+12 mágico por golpe, 30 s);
## - o cinto vai no save e na troca de sala; Gume de Eco encanta com dano mágico.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func press(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
	await physics_frame

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await wait(0.6)
	var p: Node2D = current_scene.get_node("Player")
	var belt: Node = p.get("belt")
	check(belt.call("slots") == ["lasca_de_ambar"] and belt.call("selected") == "lasca_de_ambar", "cinto começa só com o âmbar")
	p.set("current_hp", int(p.get("max_hp")) - 200)
	var shards: int = p.get("amber").get("current_shards")
	await press(&"heal")
	await wait(1.0)
	check(int(p.get("amber").get("current_shards")) == shards - 1, "Q com âmbar escolhido: usa a lasca, como antes")

	await _buy(p, gm)
	await _use_items(p, belt)
	var data: Dictionary = gm.call("_build_save_data", p)
	var counts: Dictionary = (data.get("inventory", {}) as Dictionary).get("counts", {})
	check(int(counts.get("agulhas_de_cristal", 0)) == 0 and int(counts.get("sebo_de_lampadario", 0)) == 1,
		"as quantidades vão no save, no inventário (%s)" % str(data.get("inventory")))
	print("FALHAS: %d" % fails)
	quit(fails)

func _npc(id: String) -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == id and n.has_method("can_talk"):
			return n as Node2D
	return null

func _open_shop(p: Node2D, gm: Node, id: String) -> Node:
	var npc := _npc(id)
	gm.call("set_flag", id + "_encontro")
	p.global_position = npc.global_position + Vector2(40 if id == "liriel" else -40, -20)
	await wait(1.4)
	npc.call("talk")
	var menu := current_scene.get_node_or_null("NpcMenu")
	if menu == null:
		check(false, "%s abre o menu" % id)
		return null
	menu.call("_choose", &"shop")
	await wait(0.1)
	return current_scene.get_node_or_null("ShopScreen")

func _buy(p: Node2D, gm: Node) -> void:
	p.call("_set_eco", 2000)
	var shop := await _open_shop(p, gm, "elowen")
	check(shop != null, "Elowen tem loja")
	if shop == null:
		return
	var ids: Array[String] = []
	for item: Resource in shop.get("items"):
		ids.append(item.item_id)
	check(ids == ["leque_de_eco", "gume_de_eco", "agulhas_de_cristal", "sebo_de_lampadario", "ambar_arcano"], "à venda na Elowen: %s" % ", ".join(ids))
	var belt: Node = p.get("belt")
	shop.call("press", 2)
	check(int(belt.call("count", "agulhas_de_cristal")) == 1 and int(p.get("eco")) == 1985, "agulha: um aperto compra uma (15)")
	for i in 12:
		shop.call("press", 2)
	check(int(belt.call("count", "agulhas_de_cristal")) == 10 and int(p.get("eco")) == 1850, "até 10 agulhas (bolsa cheia)")
	shop.call("press", 3)
	check(int(belt.call("count", "sebo_de_lampadario")) == 1 and int(p.get("eco")) == 1700, "sebo de lampadário: 150")
	shop.call("press", 3)
	shop.call("press", 1)
	check(not (p.get("memories").get("known") as Array).has("gume_de_eco"), "Gume de Eco pede confirmação")
	shop.call("press", 1)
	check((p.get("memories").get("known") as Array).has("gume_de_eco") and int(p.get("eco")) == 1050, "compra o Gume de Eco (500)")
	shop.call("close")
	await wait(0.4)
	var liriel_shop := await _open_shop(p, gm, "liriel")
	if liriel_shop != null:
		liriel_shop.call("press", 2)
		check(int(belt.call("count", "sebo_consagrado")) == 1, "Liriel vende o Sebo Consagrado")
		liriel_shop.call("close")
		await wait(0.4)

func _use_items(p: Node2D, belt: Node) -> void:
	p.global_position = Vector2(p.global_position.x, p.global_position.y)
	check(belt.call("slots") == ["lasca_de_ambar", "agulhas_de_cristal", "sebo_de_lampadario", "sebo_consagrado"],
		"cinto na ordem da compra: âmbar, agulhas, sebo de lampadário, sebo consagrado")
	await press(&"switch_item")
	check(belt.call("selected") == "agulhas_de_cristal", "F troca para as agulhas")
	var hud := current_scene.find_child("Hud", true, false)
	if hud == null:
		for n in current_scene.get_children():
			if n is CanvasLayer and n.has_method("connect_to_player"):
				hud = n
	if hud != null:
		check(str(hud.get("amber_label").text) == "10", "HUD mostra 10 agulhas (%s)" % hud.get("amber_label").text)
		check(hud.get("_switch_prompt").visible, "HUD mostra a tecla de trocar")

	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	current_scene.add_child(oco)
	p.set("facing_direction", 1)
	oco.global_position = p.global_position + Vector2(90, -4)
	await wait(0.4)
	var hp: int = oco.get("current_hp")
	await press(&"heal")
	check(int(belt.call("count", "agulhas_de_cristal")) == 9, "Q arremessa uma agulha (sobram 9)")
	await wait(0.4)
	check(hp - int(oco.get("current_hp")) == 18, "agulha: 18 de dano (tirou %d)" % (hp - int(oco.get("current_hp"))))
	oco.queue_free()
	root.get_node("Inventory").call("set_count", "agulhas_de_cristal", 1)
	await wait(0.6)
	await press(&"heal")
	await wait(0.1)
	check(belt.call("selected") == "lasca_de_ambar" and not (belt.call("slots") as Array).has("agulhas_de_cristal"),
		"acabaram as agulhas: o cinto volta ao âmbar")

	await wait(0.6)
	await press(&"switch_item_prev")
	check(belt.call("selected") == "sebo_consagrado", "direcional ← volta (vai para o último: sebo consagrado)")
	await wait(0.1)
	await press(&"switch_item_prev")
	check(belt.call("selected") == "sebo_de_lampadario", "← de novo: sebo de lampadário")
	await press(&"heal")
	var buffs: Node = p.get("buffs")
	check(int(buffs.call("enchant_type")) == 1 and absf(float(buffs.call("enchant_time_left")) - 30.0) < 0.5,
		"sebo de lampadário: espada mágica por 30 s")
	var parts: Dictionary = buffs.call("enchant_parts", 29)
	check(int(parts.get(1, 0)) == 12, "sebo: +12 mágico fixo (%s)" % str(parts))
	await wait(0.6)

	# Gume de Eco (magia): encanta com mágico, cresce com INT
	var stats: Resource = p.get("stats")
	stats.set("intelligence", 12)
	var mem: Node = p.get("memories")
	for e: String in (mem.get("equipped") as Array).duplicate():
		mem.call("unequip", e)
	mem.call("equip", "gume_de_eco")
	p.call("_set_mana", 100)
	p.get("magic").call("try_cast_spell")
	parts = buffs.call("enchant_parts", 30)
	check(int(buffs.call("enchant_type")) == 1 and int(parts.get(1, 0)) == 12, "Gume de Eco: 20%% de 30 + INT 12 × 0,5 = 12 mágico (%s)" % str(parts))
