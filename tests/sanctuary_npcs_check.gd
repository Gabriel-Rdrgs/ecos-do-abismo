extends SceneTree

## Teste automático de Liriel e Elowen (scripts/npc/talking_npc.gd) na praça do Santuário.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/sanctuary_npcs_check.gd
## Confere, para cada uma: está no lugar dela (Capela / Leitoril) parada (rezando / lendo); com o player perto
## "nota" e fica em pé falando, com a placa "Falar"; a 1ª conversa é o encontro (marcado, vai para o save),
## a 2ª é uma conversa curta; quando o player se afasta volta a ficar parada.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const NPCS := {"liriel": ["rezando", "levanta", "falando"], "elowen": ["lendo", "fecha", "falando"]}
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	var player: Node2D = current_scene.get_node("Player")
	for id: String in NPCS:
		await _check_npc(id, NPCS[id], player, gm)
	var data: Dictionary = gm.call("_build_save_data", player)
	check((data.get("story_flags", []) as Array).has("liriel_encontro")
		and (data.get("story_flags", []) as Array).has("elowen_encontro"), "os dois encontros vão para o save")
	_end()

func _check_npc(id: String, anims: Array, player: Node2D, gm: Node) -> void:
	var npc := _npc(id)
	check(npc != null, "%s está no lugar dela na praça" % id)
	if npc == null:
		return
	player.global_position = npc.global_position + Vector2(400, -20)
	await create_timer(0.3).timeout
	check(npc.get("anim") == anims[0], "%s, sozinha: %s" % [id, anims[0]])
	player.global_position = npc.global_position + Vector2(40, -20)
	await create_timer(0.15).timeout
	check(npc.get("anim") == anims[1], "%s: o player chega perto e ela nota (%s)" % [id, anims[1]])
	await create_timer(1.2).timeout
	check(npc.get("anim") == anims[2] and npc.call("can_talk"), "%s: em pé, falando, dá para conversar" % id)
	check(npc.get_node("Prompt").visible, "%s: a placa \"Falar\" aparece" % id)
	check(npc.get_node("Sprite2D").flip_h == false, "%s: virada para o player (à direita)" % id)
	npc.call("talk")
	var box: Node = _box()
	check(box != null and box.get("data").get("id") == id + "_encontro", "%s: a 1ª conversa é o encontro" % id)
	if box != null:
		box.call("close")
	await create_timer(0.3).timeout
	check(gm.call("has_flag", id + "_encontro"), "%s: o encontro fica marcado" % id)
	npc.call("talk")
	var menu := current_scene.get_node_or_null("NpcMenu")
	if str(npc.get("shop_id")) != "": # com loja: Conversar / Comprar / Sair
		check(menu != null, "%s: com loja, falar abre o menu" % id)
		if menu != null:
			menu.call("_choose", &"talk")
	else:
		check(menu == null, "%s: sem loja, sem menu" % id)
	box = _box()
	check(box != null and box.get("data").get("id") == id + "_conversa_1", "%s: depois, conversa curta" % id)
	if box != null:
		box.call("close")
	await create_timer(0.3).timeout
	player.global_position = npc.global_position + Vector2(400, -20)
	await create_timer(1.5).timeout
	check(npc.get("anim") == anims[0], "%s: o player vai embora e ela volta a %s" % [id, anims[0]])

func _box() -> Node:
	return current_scene.get_node_or_null("DialogBox")

func _npc(id: String) -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == id and n.has_method("can_talk"):
			return n as Node2D
	return null

func _end() -> void:
	print("FALHAS: %d" % fails)
	quit(fails)
