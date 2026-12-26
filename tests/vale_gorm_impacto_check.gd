extends "res://tests/vale_route_check.gd"

## Gorm, o Quebra-Pedra (C5) e a Técnica Impacto (quebra os 3 pisos rachados da garganta e o bolso da Lasca na C6).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_gorm_impacto_check.gd

func _checks() -> void:
	await _gorm_and_throat()
	await _c6_echo_shard_floor()

## Carrega e solta a Técnica Impacto (segura golpe pesado no chão até carregar e solta).
func _do_impact() -> void:
	Input.action_press("heavy_attack")
	await _wait(0.85)
	Input.action_release("heavy_attack")
	await _wait(0.65)

func _gorm_and_throat() -> void:
	await _enter_vale("vale_05_rosto.tscn", "da_c2")
	var gorm := current_scene.get_node_or_null("Gorm")
	check(gorm != null, "C5: Gorm está na boca do Colosso")
	check(not bool(p.get_node("Abilities").call("has", &"impacto")), "player começa sem a técnica Impacto")
	# Sem a técnica, segurar golpe pesado sobre o piso rachado NÃO o quebra
	await _put(34, 10)
	await _do_impact()
	var f10 := current_scene.get_node("PisoRachado10")
	check(not bool(f10.call("is_broken")), "sem a técnica Impacto, o piso rachado não quebra")
	# Gorm ensina a técnica Impacto (sem custo de Eco)
	gorm.call("teach_impact", p)
	check(bool(p.get_node("Abilities").call("has", &"impacto")), "Gorm ensina a técnica Impacto")
	check(bool(root.get_node("GameManager").call("has_flag", "gorm_ensinou_impacto")), "marca gorm_ensinou_impacto salva")
	# Quebra os 3 pisos rachados da garganta em sequência (linhas 10, 14 e 18)
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	for r: int in [10, 14, 18]:
		await _put(34, r)
		await _do_impact()
		var fl := current_scene.get_node("PisoRachado%d" % r)
		check(bool(fl.call("is_broken")) and terrain.get_cell_source_id(Vector2i(34, r)) == -1,
			"Impacto quebra o piso rachado da linha %d e apaga o chão" % r)
	# Voltando à C5 sem zerar o save, o 1º piso continua aberto
	var gm := root.get_node("GameManager")
	gm.set("_pending_entry", &"da_c2")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(VALE + "vale_05_rosto.tscn")
	await _settle_room()
	var t2 := current_scene.get_node("Terrain") as TileMapLayer
	check(t2.get_cell_source_id(Vector2i(34, 10)) == -1, "piso quebrado continua aberto no save ao voltar à C5")

func _c6_echo_shard_floor() -> void:
	await _enter_vale("vale_06_ombro.tscn", "porta_esq")
	p.get_node("Abilities").call("unlock", &"impacto")
	await _put(13, 14)
	await _do_impact()
	var fl := current_scene.get_node("PisoRachado14")
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(bool(fl.call("is_broken")) and terrain.get_cell_source_id(Vector2i(13, 14)) == -1,
		"C6: Impacto abre o piso rachado do bolso da Lasca de Eco")
