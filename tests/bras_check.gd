extends SceneTree

## Teste automático de Brás, o Invicto (npcs_interativos.md §1.3):
## - Item `preceitos_de_bras` existe no ItemCatalog e começa não possuído.
## - Praça do Santuário: Brás não aparece antes do 1º salvamento.
## - Vila V2, Cavernas K1 e Pântano M2: Brás está preso; resgatá-lo grava as flags e libera os Preceitos.
## - Ao voltar à sala de salvamento, Brás já partiu; na Praça do Santuário, ele aparece se gabando.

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

	var catalog := load("res://scripts/systems/item_catalog.gd")
	var item: Resource = catalog.call("find", "preceitos_de_bras")
	check(item != null and str(item.get("display_name")) == "Preceitos de Brás", "ItemCatalog tem Preceitos de Brás")
	check(item != null and not bool(item.call("owned_by_flags")), "Preceitos começa fora do inventário")

	# Antes do 1º salvamento, Brás não está na Praça
	var praca := await _load("res://scenes/world/santuario/santuario_02_praca.tscn")
	check(praca.get_node_or_null("BrasOInvicto") == null, "Santuário: Brás não aparece antes de ser salvo")

	# 1. Vila V2
	var v2 := await _load("res://scenes/world/vila/vila_02_ruas.tscn")
	var b_v2 := v2.get_node_or_null("BrasOInvicto")
	check(b_v2 != null and bool(b_v2.get("trapped")), "Vila V2: Brás está preso em cordas")
	if b_v2 != null:
		b_v2.call("rescue")
		await _close_dialogs()
	check(gm.call("has_flag", "bras_salvo_vila"), "Vila V2: flag bras_salvo_vila gravada")
	check(item != null and bool(item.call("owned_by_flags")), "Preceitos de Brás entrou no inventário")
	v2 = await _load("res://scenes/world/vila/vila_02_ruas.tscn")
	check(v2.get_node_or_null("BrasOInvicto") == null, "Vila V2: ao voltar, Brás já seguiu viagem")

	# 2. Cavernas K1 (2 golpes)
	var k1 := await _load("res://scenes/world/cavernas/cavernas_01_galeria.tscn")
	var b_k1 := k1.get_node_or_null("BrasOInvicto")
	check(b_k1 != null and bool(b_k1.get("trapped")) and int(b_k1.get("hits_left")) == 2, "Cavernas K1: Brás está preso no cristal (2 golpes)")
	if b_k1 != null:
		b_k1.call("rescue")
		await _close_dialogs()
	check(gm.call("has_flag", "bras_salvo_cavernas"), "Cavernas K1: flag bras_salvo_cavernas gravada")

	# 3. Pântano M2
	var m2 := await _load("res://scenes/world/pantano/pantano_02_charco.tscn")
	var b_m2 := m2.get_node_or_null("BrasOInvicto")
	check(b_m2 != null and bool(b_m2.get("trapped")), "Pântano M2: Brás está preso nas raízes")
	if b_m2 != null:
		b_m2.call("rescue")
		await _close_dialogs()
	check(gm.call("has_flag", "bras_salvo_pantano"), "Pântano M2: flag bras_salvo_pantano gravada")

	# 4. Praça do Santuário após os 3 salvamentos
	praca = await _load("res://scenes/world/santuario/santuario_02_praca.tscn")
	var b_san := praca.get_node_or_null("BrasOInvicto")
	check(b_san != null and not bool(b_san.get("trapped")), "Santuário: Brás aparece se gabando na Praça")

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
