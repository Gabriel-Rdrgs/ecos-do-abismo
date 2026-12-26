extends "res://tests/vale_route_check.gd"

## Verifica o Titã Remanescente (C5 Rosto de Pedra):
## - começa com o olho fechado antes de dar a mão ao Eco do Colosso Veloz (`veloz_mao_dada`);
## - desperta quando `veloz_mao_dada` está marcada;
## - concede +2 de Força permanente (`tita_bencao_str`) uma única vez e persiste ao voltar na sala.
## Rode: godot --headless --path . -s res://tests/vale_tita_check.gd

func _checks() -> void:
	await _enter_vale("vale_05_rosto.tscn", "da_c2")
	var gm := root.get_node("GameManager")
	var tita := current_scene.get_node_or_null("TitaRemanescente")
	check(tita != null, "C5: TitaRemanescente está na cena")
	if tita == null:
		return

	var base_str: int = int(p.get("stats").get("strength"))
	check(not bool(tita.call("is_awake")), "Titã começa adormecido antes do Veloz parar")
	check(not bool(tita.call("has_blessed")), "bênção do Titã ainda não foi entregue")

	# Interagir dormindo abre diálogo de observação sem dar Força
	tita.call("interact", p)
	await _wait(0.08)
	var box := get_first_node_in_group("dialog_box")
	if box != null:
		box.queue_free()
		await _wait(0.05)
	check(int(p.get("stats").get("strength")) == base_str and not bool(tita.call("has_blessed")),
		"interagir com o olho fechado não entrega +2 de Força")

	# Despertar ao marcar veloz_mao_dada
	gm.call("set_flag", "veloz_mao_dada")
	await _wait(0.08)
	check(bool(tita.call("is_awake")), "Titã desperta após veloz_mao_dada")

	# Conceder bênção (+2 STR, uma única vez)
	tita.call("grant_blessing", p)
	await _wait(0.08)
	var after_str: int = int(p.get("stats").get("strength"))
	check(after_str == base_str + 2, "bênção do Titã soma +2 de Força (%d -> %d)" % [base_str, after_str])
	check(bool(gm.call("has_flag", "tita_bencao_str")), "marca tita_bencao_str salva")

	tita.call("grant_blessing", p)
	await _wait(0.05)
	check(int(p.get("stats").get("strength")) == base_str + 2, "chamar bênção de novo não soma Força duplicada")

	# Voltar à C5 levando os dados do jogador (como numa viagem real entre salas)
	gm.set("_carried_player", gm.call("_player_data", p, true))
	gm.set("_pending_entry", &"da_c2")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(VALE + "vale_05_rosto.tscn")
	await _settle_room()
	var tita2 := current_scene.get_node_or_null("TitaRemanescente")
	check(tita2 != null and bool(tita2.call("is_awake")) and bool(tita2.call("has_blessed")),
		"ao voltar à C5, Titã continua desperto com a bênção registrada")
	check(int(p.get("stats").get("strength")) == base_str + 2,
		"ao voltar à C5, o +2 de Força continua preservado no jogador")
