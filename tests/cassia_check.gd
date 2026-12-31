extends SceneTree

## Teste automático do duelo-teste de Cássia, a Que Voltou Antes (Cavernas K8 Descida; npcs_interativos.md §1.1):
## - Cássia existe na K8, começa DORMANT e Eco Transbordante começa escondido.
## - Ao acordar, entra em CHASE.
## - Ao cair para <= 50% HP, para a luta (YIELD), grava `cassia_teste_cavernas` e libera Eco Transbordante.
## - Ao voltar à K8 depois, Cássia não aparece mais.

var fails: int = 0

func _init() -> void:
	call_deferred("_run")

func check(ok: bool, msg: String) -> void:
	if ok:
		print("OK   " + msg)
	else:
		print("FAIL " + msg)
		fails += 1

func _load(path: String) -> Node:
	change_scene_to_file(path)
	await process_frame
	await process_frame
	return current_scene

func _close_dialogs() -> void:
	for n: Node in root.get_children():
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("dialog_box.gd"):
			n.queue_free()
	paused = false
	await process_frame

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")

	var k8 := await _load("res://scenes/world/cavernas/cavernas_08_descida.tscn")
	var cassia := k8.get_node_or_null("Cassia")
	var prize := k8.get_node_or_null("Items/EcoTransbordante")
	check(cassia != null, "K8: Cássia existe no fundo da Descida")
	check(cassia != null and int(cassia.get("ai_state")) == 0, "K8: Cássia começa DORMANT")
	check(prize != null and not bool(prize.get("visible")), "K8: Eco Transbordante começa escondido")

	if cassia != null:
		var p: Node = gm.call("current_player")
		cassia.call("wake_up", p)
		check(int(cassia.get("ai_state")) == 1, "Cássia acorda em CHASE")
		var hurt := cassia.get_node("HurtBox")
		hurt.call("take_damage", 380, Vector2(cassia.global_position.x - 40, cassia.global_position.y), 20.0)
		await _close_dialogs()
		check(gm.call("has_flag", "cassia_teste_cavernas"), "aos 50% HP, Cássia para a luta e grava cassia_teste_cavernas")
		await create_timer(0.75).timeout
		check(prize != null and bool(prize.get("visible")), "Eco Transbordante aparece após o teste da Cássia")

	k8 = await _load("res://scenes/world/cavernas/cavernas_08_descida.tscn")
	check(k8.get_node_or_null("Cassia") == null, "K8: ao voltar após o teste, Cássia já partiu")
	var prize2 := k8.get_node_or_null("Items/EcoTransbordante")
	check(prize2 != null and bool(prize2.get("visible")), "K8: Eco Transbordante continua disponível se ainda não foi pego")

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
