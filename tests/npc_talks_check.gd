extends SceneTree

## Teste automático das conversas por fase (NpcTalks; roteiro_subtexto.md, seção 3).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/npc_talks_check.gd
## Confere:
## - toda conversa das fases de Liriel, Elowen e Cálamo existe em data/dialog/;
## - fase 0: as conversas curtas na ordem; o aprofundamento (fase 1) só abre com as três E o marco de cada um
##   (Liriel: ouviu o Cálamo falar da irmã; Elowen: o pergaminho; Cálamo: o Guardião vencido), e vem primeiro;
## - vencer o Guardião grava a marca "guardiao_vencido"; save antigo (só a porta da arena) ganha a marca ao carregar;
## - depois de ouvir tudo, a roda junta as duas fases; uma fase com replaces_previous tira as antigas;
## - na praça: falar com a Liriel e fechar a caixa marca a conversa como ouvida (e isso vai para o save);
## - o Cálamo também usa as fases;
## - Elowen: o pedido fica fora da roda (espera o Pântano); a marca dá o frasco, a água parada (StillWater) enche;
## - na praça: com a água, falar com a Elowen abre a reação (elowen_agua_parada) antes do menu.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const TALKS := "res://scripts/systems/npc_talks.gd"
const PHASE := "res://scripts/systems/talk_phase.gd"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	gm.call("new_game")
	var talks_script: GDScript = load(TALKS)

	# --- Dados ---
	var missing: Array[String] = []
	for npc in ["liriel", "elowen", "calamo"]:
		var t: Resource = talks_script.call("find", npc)
		check(t != null and (t.get("phases") as Array).size() >= 2, "%s: tem fases (encontro e aprofundamento)" % npc)
		if t == null:
			continue
		for p: Resource in t.get("phases"):
			for id: String in p.get("talks"):
				if not ResourceLoader.exists("res://data/dialog/%s.tres" % id):
					missing.append(id)
	check(missing.is_empty(), "toda conversa das fases existe em data/dialog/ %s" % [missing])

	# --- Regras (Liriel) ---
	var liriel: Resource = talks_script.call("find", "liriel")
	check(int(liriel.call("phase")) == 0 and liriel.call("next") == "liriel_conversa_1", "jogo novo: fase 0, a 1ª conversa curta")
	liriel.call("heard", "liriel_conversa_1")
	check(liriel.call("next") == "liriel_conversa_2", "ouvida a 1ª, vem a 2ª")
	liriel.call("heard", "liriel_conversa_2")
	liriel.call("heard", "liriel_conversa_3")
	check(int(liriel.call("phase")) == 0, "ouvidas as três, sem o marco: ainda a fase 0")
	gm.call("set_flag", "calamo_fase1_1")
	check(int(liriel.call("phase")) == 1, "ouvidas as três e o Cálamo falou da irmã: abre a fase 1")
	check(liriel.call("next") == "liriel_fase1_1", "a conversa nova vem primeiro")
	liriel.call("heard", "liriel_fase1_1")
	liriel.call("heard", "liriel_fase1_2")
	# arco da Liriel, etapa 1 (roteiro 3.8): ouvido o aprofundamento, ela entrega a cinza
	check(liriel.call("next") == "liriel_cinza_entregue", "aprofundamento ouvido: a Liriel entrega a cinza")
	liriel.call("heard", "liriel_cinza_entregue")
	liriel.call("heard", "liriel_cinza_1")
	liriel.call("heard", "liriel_cinza_2")
	var seen := {}
	for i in 10:
		seen[liriel.call("next")] = true
	check(seen.size() == 4 and not seen.has("liriel_conversa_1"), "tudo ouvido: a roda da cinza guardada tira as do encontro (%d conversas)" % seen.size())
	liriel.call("heard", "item_que_nao_e_conversa")
	check(not gm.call("has_flag", "item_que_nao_e_conversa"), "heard() só marca conversas do NPC")

	var custom: Resource = talks_script.new()
	custom.set("npc_id", "teste")
	var p0: Resource = load(PHASE).new()
	p0.set("talks", PackedStringArray(["velha"]))
	var p1: Resource = load(PHASE).new()
	p1.set("requires", PackedStringArray(["marca_teste"]))
	p1.set("talks", PackedStringArray(["nova"]))
	p1.set("replaces_previous", true)
	(custom.get("phases") as Array).append(p0) # o array tipado do recurso (sem citar a classe aqui)
	(custom.get("phases") as Array).append(p1)
	check(custom.call("pool") == ["velha"], "sem a marca, só a fase 0")
	gm.call("set_flag", "marca_teste")
	check(custom.call("pool") == ["nova"], "fase com replaces_previous tira as conversas antigas")

	# --- Na praça ---
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	var player: Node2D = current_scene.get_node("Player")
	var npc := _npc("liriel")
	check(npc != null, "Liriel na praça")
	if npc != null:
		gm.call("set_flag", "liriel_encontro")
		gm.call("set_flag", "calamo_fase1_1")
		player.global_position = npc.global_position + Vector2(40, -20)
		await create_timer(1.5).timeout
		for expected in ["liriel_conversa_1", "liriel_conversa_2", "liriel_conversa_3", "liriel_fase1_1"]:
			npc.call("open_dialog")
			var box := current_scene.get_node_or_null("DialogBox")
			check(box != null and box.get("data").get("id") == expected, "Conversar: %s" % expected)
			if box != null:
				box.call("close")
			await create_timer(0.3).timeout
		var data: Dictionary = gm.call("_build_save_data", player)
		check((data.get("story_flags", []) as Array).has("liriel_conversa_3"), "conversas ouvidas vão para o save")

	var calamo: Resource = talks_script.call("find", "calamo")
	gm.call("set_flag", "calamo_conversa_1")
	gm.call("set_flag", "calamo_conversa_2")
	gm.call("set_flag", "calamo_conversa_3")
	check(int(calamo.call("phase")) == 0, "Cálamo: só as três conversas não bastam")
	gm.call("set_flag", "guardiao_vencido")
	check(int(calamo.call("phase")) == 1, "Cálamo: ouvidas as três e o Guardião vencido, abre o aprofundamento")

	var elowen: Resource = talks_script.call("find", "elowen")
	for i in [1, 2, 3]:
		gm.call("set_flag", "elowen_conversa_%d" % i)
	check(int(elowen.call("phase")) == 0, "Elowen: sem o pergaminho, ainda a fase 0")
	gm.call("set_flag", "elowen_pergaminho_dardo_errante")
	check(int(elowen.call("phase")) == 1, "Elowen: com o pergaminho entregue, abre a fase 1")

	# --- Elowen: o pedido do frasco e a água parada (roteiro, 3.8, etapas 1 e 2) ---
	# O pedido espera o Pântano existir (dev, 17/12): as falas e os itens já existem, fora da roda.
	var item_script: GDScript = load("res://scripts/systems/item_data.gd")
	var empty_flask: Resource = item_script.call("find", "frasco_de_cristal")
	var full_flask: Resource = item_script.call("find", "frasco_com_agua")
	elowen.call("heard", "elowen_fase1_1")
	elowen.call("heard", "elowen_fase1_2")
	var pool_now := {}
	for i in 12:
		pool_now[elowen.call("next")] = true
	check(not pool_now.has("elowen_pedido_frasco"), "Elowen: o pedido do frasco fica fora da roda até o Pântano existir")
	check(not empty_flask.call("owned_by_flags"), "sem o pedido, nada de frasco")
	gm.call("set_flag", "elowen_pedido_frasco") # como se a conversa do pedido tivesse sido ouvida
	check(empty_flask.call("owned_by_flags") and not full_flask.call("owned_by_flags"), "o pedido dá o Frasco de Cristal (vazio)")
	var water: Node = load("res://scenes/world/still_water.tscn").instantiate()
	root.add_child(water)
	check(bool(water.call("can_fill")), "com o frasco vazio, a água parada pode encher")
	water.call("fill")
	check(gm.call("has_flag", "agua_parada") and not bool(water.call("can_fill")), "Encher: marca a água e não enche de novo")
	check(full_flask.call("owned_by_flags") and not empty_flask.call("owned_by_flags"), "o frasco vazio vira o Frasco com Água Parada")
	water.queue_free()
	gm.call("set_flag", "elowen_encontro")
	var elowen_npc: Node = load("res://scenes/npc/elowen.tscn").instantiate()
	current_scene.add_child(elowen_npc)
	await create_timer(0.2).timeout
	elowen_npc.call("talk")
	var reaction_box := current_scene.get_node_or_null("DialogBox")
	check(reaction_box != null and reaction_box.get("data").get("id") == "elowen_agua_parada",
		"com a água, falar com a Elowen abre a reação antes do menu")
	if reaction_box != null:
		reaction_box.call("close")
	await create_timer(0.3).timeout
	check(gm.call("has_flag", "elowen_agua_parada"), "fechar a reação marca a entrega")
	elowen_npc.queue_free()
	check(not full_flask.call("owned_by_flags"), "entregue: o frasco fica com a Elowen")

	# --- A marca do Guardião ---
	var boss_script: GDScript = load("res://scripts/enemy/boss_guardiao.gd")
	check(boss_script.get_script_constant_map().get("DEFEATED_FLAG") == "guardiao_vencido", "o Guardião tem a marca DEFEATED_FLAG")
	gm.call("new_game")
	var gate_key: String = gm.get("GUARDIAN_GATE_KEY")
	var old_save := {"scene": PRACA, "collected_items": [gate_key], "story_flags": []}
	gm.call("_load_save_state", old_save)
	check(gm.call("has_flag", "guardiao_vencido"), "save antigo com a porta da arena: ganha a marca ao carregar")
	print("FALHAS: %d" % fails)
	quit(fails)

func _npc(id: String) -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == id and n.has_method("can_talk"):
			return n as Node2D
	return null
