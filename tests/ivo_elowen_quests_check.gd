extends SceneTree

## Teste automático dos arcos expandidos de Ivo e Elowen (sistema_quests.md §§3.3–3.4):
## - M3: Escuta da Carteira da Elowen grava `carteira_elowen` ao terminar.
## - Santuário: Elowen reage a `carteira_elowen` (`elowen_carteira_elowen`).
## - K6: Elowen aparece diante do espelho após `elowen_agua_parada` com ElowenSilenceSpot; silêncio grava `elowen_espelho_silencio`.
## - C7: Elowen aparece no Mirante após `veloz_mao_dada` (`elowen_mirante`).
## - Ivo: sai da M5 após `rei_dos_esporos_vencido` -> aparece na M3 -> ao ouvir sobre a carteira da Elowen grava `ivo_no_santuario` -> muda-se para o Leitoril do Santuário ao lado da Elowen.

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

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")

	# 1. Diálogos existem
	for id: String in ["elowen_carteira_elowen", "elowen_espelho_espera", "elowen_espelho_silencio",
			"elowen_mirante", "elowen_ivo_no_santuario", "ivo_carteira_elowen", "ivo_santuario"]:
		check(DialogData.find(id) != null, "diálogo existe: " + id)

	# 2. M3: Escuta da carteira marca carteira_elowen; Ivo ainda não está na M3 antes do Rei
	var m3 := await _load("res://scenes/world/pantano/pantano_03_academia.tscn")
	var escuta := m3.get_node_or_null("Decor/Escuta_pantano_carteira_elowen")
	check(escuta != null and str(escuta.get("mark_flag")) == "carteira_elowen", "M3: carteira da Elowen tem mark_flag carteira_elowen")
	check(not bool(m3.get_node("Decor/LugarIvoAcademia").get("occupied")), "M3: Ivo não está na Academia antes do Rei")
	escuta.call("_on_heard")
	check(gm.call("has_flag", "carteira_elowen"), "ouvir a carteira da Elowen grava flag carteira_elowen")

	# 3. M5: Ivo começa na Torre antes do Rei e sai depois de rei_dos_esporos_vencido
	var m5 := await _load("res://scenes/world/pantano/pantano_05_torre.tscn")
	check(m5.get_node_or_null("Ivo") != null, "M5: Ivo está na Torre antes do Rei")
	gm.call("set_flag", "rei_dos_esporos_vencido")
	m5 = await _load("res://scenes/world/pantano/pantano_05_torre.tscn")
	check(m5.get_node_or_null("Ivo") == null, "M5: Ivo sai da Torre após a queda do Rei")

	# 4. M3 pós-Rei: Ivo aparece na Academia; convite com carteira_elowen grava ivo_no_santuario
	m3 = await _load("res://scenes/world/pantano/pantano_03_academia.tscn")
	var spot_ivo := m3.get_node("Decor/LugarIvoAcademia")
	check(bool(spot_ivo.get("occupied")), "M3: Ivo viaja para a Academia após a queda do Rei")
	var ivo_npc := spot_ivo.get_node_or_null("Ivo")
	check(ivo_npc != null and str(ivo_npc.call("pending_reaction")) == "ivo_carteira_elowen", "M3: Ivo reage à carteira da Elowen")
	if ivo_npc != null:
		ivo_npc.call("_on_talk_closed", "ivo_carteira_elowen")
	check(gm.call("has_flag", "ivo_no_santuario"), "contar sobre a carteira ao Ivo grava ivo_no_santuario")

	# 5. M3 após convite: Ivo sai da Academia e aparece no Santuário ao lado da Elowen
	m3 = await _load("res://scenes/world/pantano/pantano_03_academia.tscn")
	check(not bool(m3.get_node("Decor/LugarIvoAcademia").get("occupied")), "M3: Ivo sai da Academia após ir ao Santuário")
	var praca := await _load("res://scenes/world/santuario/santuario_02_praca.tscn")
	check(bool(praca.get_node("Decor/LugarIvo").get("occupied")), "Santuário: Ivo aparece no Leitoril ao lado da Elowen")
	var elowen := praca.get_node_or_null("Decor/LugarElowen/Elowen")
	check(elowen != null and str(elowen.call("pending_reaction")) == "elowen_carteira_elowen", "Santuário: Elowen reage à carteira")
	gm.call("set_flag", "elowen_carteira_elowen")
	check(elowen != null and str(elowen.call("pending_reaction")) == "elowen_ivo_no_santuario", "Santuário: Elowen reage à chegada do Ivo")

	# 6. K6: Elowen só aparece diante do espelho após elowen_agua_parada; silêncio grava elowen_espelho_silencio
	var k6 := await _load("res://scenes/world/cavernas/cavernas_06_espelhos.tscn")
	check(not bool(k6.get_node("Decor/LugarElowen").get("occupied")), "K6: Elowen não está nos Espelhos antes da Água Parada")
	gm.call("set_flag", "elowen_agua_parada")
	k6 = await _load("res://scenes/world/cavernas/cavernas_06_espelhos.tscn")
	var spot_k6 := k6.get_node("Decor/LugarElowen")
	check(bool(spot_k6.get("occupied")), "K6: Elowen viaja ao Salão dos Espelhos após Água Parada")
	var silence := spot_k6.get_node_or_null("SilencioEspelho")
	check(silence != null, "K6: ElowenSilenceSpot está montado diante do espelho")
	if silence != null:
		silence.call("complete_silence")
	check(gm.call("has_flag", "elowen_espelho_silencio"), "K6: silêncio ao lado da Elowen grava elowen_espelho_silencio")

	# 7. C7: Elowen só aparece no Mirante após veloz_mao_dada
	var c7 := await _load("res://scenes/world/vale/vale_07_mirante.tscn")
	check(not bool(c7.get_node("Decor/LugarElowenMirante").get("occupied")), "C7: Elowen não está no Mirante antes do Veloz parar")
	gm.call("set_flag", "veloz_mao_dada")
	c7 = await _load("res://scenes/world/vale/vale_07_mirante.tscn")
	var spot_c7 := c7.get_node("Decor/LugarElowenMirante")
	check(bool(spot_c7.get("occupied")), "C7: Elowen aparece no Mirante após o Veloz parar")
	var elowen_c7 := spot_c7.get_node_or_null("Elowen")
	check(elowen_c7 != null and str(elowen_c7.get("custom_dialog_id")) == "elowen_mirante", "C7: Elowen no Mirante usa diálogo próprio")

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
