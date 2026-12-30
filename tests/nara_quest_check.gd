extends SceneTree

## Teste automático do arco da Nara (Cavernas de Cristal: K4 Laboratório ↔ K3 Poço Cristalino).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/nara_quest_check.gd
## Confere:
##   1. Player encosta na Nara em K4 → prompt "Falar" aparece (collision_mask = 1).
##   2. 1ª conversa: nara_encontro → grava "nara_encontro".
##   3. 2ª conversa antes do cristal: nara_espera (aprofundamento + dica).
##   4. Player encosta no CristalNara em K3 → prompt "Pegar" aparece → coleta grava "nara_cristal_pego" e esconde o cristal.
##   5. Volta à K4 → prompt "Entregar cristal" → nara_desfecho grava "nara_desfecho" e dá +250 Eco uma única vez.
##   6. Conversa seguinte: nara_depois, sem dar Eco extra (não é farm).
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const K1 := "res://scenes/world/cavernas/cavernas_01_galeria.tscn"
const K3 := "res://scenes/world/cavernas/cavernas_03_poco.tscn"
const K4 := "res://scenes/world/cavernas/cavernas_04_laboratorio.tscn"
const K5 := "res://scenes/world/cavernas/cavernas_05_criptas.tscn"
const K6 := "res://scenes/world/cavernas/cavernas_06_espelhos.tscn"
const SAVE := "user://save.json"
const BACKUP := "user://save_nara_test_backup.json"

var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(s: float) -> void:
	await create_timer(s, true).timeout

func _initialize() -> void:
	_run.call_deferred()

func _close_dialog() -> void:
	if current_scene == null:
		return
	for c: Node in current_scene.get_children():
		if c.get_script() != null and String(c.get_script().resource_path).ends_with("dialog_box.gd"):
			c.call("close")
			await wait(0.35)
			return

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	var gm := root.get_node("GameManager")
	gm.call("new_game")

	# 1. K4: encontro com Nara (aproximação física + body_entered)
	change_scene_to_file(K4)
	await wait(0.5)
	var nara := current_scene.get_node_or_null("Nara") as Node2D
	var p := current_scene.get_node_or_null("Player") as Node2D
	check(nara != null and p != null, "K4 tem Nara e Player")
	if nara == null or p == null:
		return _finish(had_save)
	p.global_position = nara.global_position + Vector2(20, -20)
	await wait(0.2)
	var prompt: Node = nara.get_node_or_null("Prompt")
	check(prompt != null and bool(prompt.get("visible")), "K4: aproximar da Nara mostra o prompt")
	check(String(nara.call("prompt_verb")) == "Falar", "K4: verbo inicial é 'Falar'")
	check(String(nara.call("current_dialog_id")) == "nara_encontro", "K4: 1ª conversa é nara_encontro")
	nara.call("talk")
	await wait(0.15)
	await _close_dialog()
	await wait(0.15)
	check(bool(gm.call("has_flag", "nara_encontro")), "K4: flag nara_encontro gravada")

	# 2. Aprofundamento antes do cristal e dos ecos
	check(String(nara.call("current_dialog_id")) == "nara_espera", "K4: 2ª conversa é nara_espera")
	nara.call("talk")
	await wait(0.15)
	await _close_dialog()
	await wait(0.15)

	# 3. K3: Cristal Gentil da Nara (sozinho na K3, sem Diapasão da Marta)
	change_scene_to_file(K3)
	await wait(0.5)
	check(current_scene.get_node_or_null("Items/DiapasaoDaMarta") == null, "K3 não tem mais o DiapasaoDaMarta")
	var crystal := current_scene.get_node_or_null("CristalNara") as Node2D
	p = current_scene.get_node_or_null("Player") as Node2D
	check(crystal != null and p != null, "K3 tem CristalNara e Player")
	if crystal == null or p == null:
		return _finish(had_save)
	p.global_position = crystal.global_position + Vector2(0, -16)
	await wait(0.2)
	var c_prompt: Node = crystal.get_node_or_null("Prompt")
	check(c_prompt != null and bool(c_prompt.get("visible")), "K3: aproximar do CristalNara mostra o prompt")
	crystal.call("collect")
	await wait(0.15)
	await _close_dialog()
	await wait(0.15)
	check(bool(gm.call("has_flag", "nara_cristal_pego")), "K3: flag nara_cristal_pego gravada")
	check(not bool(crystal.get("visible")), "K3: cristal some após coleta")

	# 4. Volta a K4 só com o cristal gentil (sem quebrar os 3 ecos): ainda falta silenciar os ecos
	change_scene_to_file(K4)
	await wait(0.5)
	nara = current_scene.get_node_or_null("Nara") as Node2D
	check(String(nara.call("prompt_verb")) == "Falar", "K4: sem quebrar os 3 ecos, ainda não entrega o cristal")
	check(String(nara.call("current_dialog_id")) == "nara_falta_ecos", "K4: conversa intermediária é nara_falta_ecos")

	# 5. Quebra os 3 Cristais Dissonantes espalhados em K1, K5 e K6
	for spec: Array in [[K1, "CristalDissonante1", "nara_eco_1"], [K5, "CristalDissonante2", "nara_eco_2"], [K6, "CristalDissonante3", "nara_eco_3"]]:
		change_scene_to_file(String(spec[0]))
		await wait(0.5)
		var echo := current_scene.get_node_or_null(String(spec[1])) as Node2D
		check(echo != null, "%s tem %s" % [String(spec[0]).get_file(), String(spec[1])])
		if echo != null:
			echo.call("break_echo")
			await wait(0.1)
			check(bool(gm.call("has_flag", String(spec[2]))), "flag %s gravada" % String(spec[2]))

	# 6. Volta a K4: com os 3 ecos silenciados + cristal gentil -> desfecho + 250 Eco
	change_scene_to_file(K4)
	await wait(0.5)
	nara = current_scene.get_node_or_null("Nara") as Node2D
	p = current_scene.get_node_or_null("Player") as Node2D
	p.global_position = nara.global_position + Vector2(20, -20)
	await wait(0.2)
	check(String(nara.call("prompt_verb")) == "Entregar cristal", "K4: verbo muda para 'Entregar cristal'")
	check(String(nara.call("current_dialog_id")) == "nara_desfecho", "K4: conversa muda para nara_desfecho")
	var eco_before: int = int(p.get("eco"))
	nara.call("talk")
	await wait(0.15)
	await _close_dialog()
	await wait(0.15)
	check(bool(gm.call("has_flag", "nara_desfecho")), "K4: flag nara_desfecho gravada")
	var eco_after: int = int(p.get("eco"))
	check(eco_after - eco_before == 250, "K4: recompensa única de +250 Eco (%d)" % (eco_after - eco_before))

	# 7. Depois do desfecho: nara_depois e sem farm
	check(String(nara.call("prompt_verb")) == "Falar", "K4: verbo volta para 'Falar'")
	check(String(nara.call("current_dialog_id")) == "nara_depois", "K4: conversa final é nara_depois")
	nara.call("talk")
	await wait(0.15)
	await _close_dialog()
	await wait(0.15)
	check(int(p.get("eco")) == eco_after, "K4: falar de novo não dá Eco extra (não é farm)")
	_finish(had_save)

func _finish(had_save: bool) -> void:
	root.get_node("SaveManager").call("delete_save")
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
