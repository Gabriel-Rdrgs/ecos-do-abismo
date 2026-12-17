extends SceneTree

## Teste automático das conversas por fase (NpcTalks; roteiro_subtexto.md, seção 3).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/npc_talks_check.gd
## Confere:
## - toda conversa das fases de Liriel, Elowen e Cálamo existe em data/dialog/;
## - fase 0: as conversas curtas na ordem; ouvidas as três, abre a fase 1 (aprofundamento), que vem primeiro;
## - depois de ouvir tudo, a roda junta as duas fases; uma fase com replaces_previous tira as antigas;
## - na praça: falar com a Liriel e fechar a caixa marca a conversa como ouvida (e isso vai para o save);
## - o Cálamo também usa as fases.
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
	check(int(liriel.call("phase")) == 1, "ouvidas as três: abre a fase 1 (aprofundamento)")
	check(liriel.call("next") == "liriel_fase1_1", "a conversa nova vem primeiro")
	liriel.call("heard", "liriel_fase1_1")
	liriel.call("heard", "liriel_fase1_2")
	var seen := {}
	for i in 10:
		seen[liriel.call("next")] = true
	check(seen.size() == 5, "tudo ouvido: a roda junta as duas fases (%d conversas)" % seen.size())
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
	check(calamo.call("next") == "calamo_fase1_1", "Cálamo: ouvidas as três, vem o aprofundamento")
	print("FALHAS: %d" % fails)
	quit(fails)

func _npc(id: String) -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == id and n.has_method("can_talk"):
			return n as Node2D
	return null
