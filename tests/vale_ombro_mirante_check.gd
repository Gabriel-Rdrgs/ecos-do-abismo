extends "res://tests/vale_route_check.gd"

## Salas C6 (Ombro) e C7 (Mirante), laje-atalho C6 -> C1 e ligação C7 <-> Ponte Partida (V5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_ombro_mirante_check.gd

func _checks() -> void:
	await _c6_contents_and_slab()
	await _c7_and_ponte_loop()

func _c6_contents_and_slab() -> void:
	# Verifica inimigos na cena empacotada (antes de _settle_room limpar inimigos)
	var packed: Node = load(VALE + "vale_06_ombro.tscn").instantiate()
	check(packed.has_node("Enemies/Seguidor1"), "C6: Seguidor está no caminho de cima")
	check(packed.get_node("Enemies").get_child_count() == 4, "C6: 1 Seguidor + 3 Gralhas no caminho de cima")
	packed.free()

	await _enter_vale("vale_06_ombro.tscn", "porta_esq")
	check(current_scene.has_node("PisoRachado14"), "C6: piso rachado do bolso da Lasca existe")
	check(current_scene.has_node("Items/LascaDeEcoVale"), "C6: Lasca de Eco está no bolso")
	check(current_scene.has_node("OSedento") and current_scene.has_node("Items/SedeDaLamina") and current_scene.has_node("PremioDoSedento"),
		"C6: cova da clavícula tem O Sedento e o prêmio Sede da Lâmina")
	var slab := current_scene.get_node_or_null("LajeDoOmbro")
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(slab != null and not bool(slab.call("is_opened")), "C6: laje-atalho começa fechada")
	check(terrain.get_cell_source_id(Vector2i(69, 14)) != -1, "C6: tiles da laje são sólidos antes de empurrar")
	# Empurra a laje
	slab.call("push", p)
	await _wait(0.1)
	check(bool(slab.call("is_opened")) and terrain.get_cell_source_id(Vector2i(69, 14)) == -1,
		"C6: empurrar a laje abre o poço para a C1")
	check(bool(root.get_node("GameManager").call("has_flag", "vale_laje_ombro")),
		"C6: marca vale_laje_ombro salva")
	# Cai pelo poço aberto (col. 69, linha 18) e chega na C1 com a escada formada
	p.global_position = Vector2(mx(69), fy(18))
	p.velocity = Vector2(0, 300)
	for i in 120:
		if current_scene != null and current_scene.name == "Vale01Pe":
			break
		await _tick()
	await _settle_room()
	check(current_scene.name == "Vale01Pe", "queda pela laje da C6 leva à C1 (Pé do Colosso)")
	var t_c1 := current_scene.get_node("Terrain") as TileMapLayer
	check(t_c1.get_cell_source_id(Vector2i(24, 4)) != -1 and t_c1.get_cell_source_id(Vector2i(35, 8)) != -1,
		"C1: laje caída vira escada de pedra até a boca do ombro")

func _c7_and_ponte_loop() -> void:
	var packed7: Node = load(VALE + "vale_07_mirante.tscn").instantiate()
	check(packed7.get_node("Enemies").get_child_count() == 0, "C7: Mirante não tem inimigos (sala de respiro)")
	packed7.free()

	await _enter_vale("vale_07_mirante.tscn", "porta_esq")
	check(current_scene.has_node("Items/FragmentoDeMemoria1"), "C7: Fragmento de Memória no beiral de baixo")
	check(current_scene.has_node("Pegada16") and current_scene.has_node("Pegada41"), "C7: pegadas do vão de 10 existem")
	# Saída direita da C7 leva à Ponte Partida (Vila V5)
	p.global_position = Vector2(mx(73), py(10))
	p.velocity = Vector2(200, 0)
	for i in 120:
		if current_scene != null and current_scene.name == "Vila05Ponte":
			break
		await _tick()
	await _settle_room()
	check(current_scene.name == "Vila05Ponte", "C7 (Mirante) liga direto à Ponte Partida (Vila V5)")
	# Saída esquerda da Ponte Partida (V5) devolve à C7 (Mirante)
	p.global_position = Vector2(-44, py(9))
	p.velocity = Vector2(-200, 0)
	for i in 120:
		if current_scene != null and current_scene.name == "Vale07Mirante":
			break
		await _tick()
	await _settle_room()
	check(current_scene.name == "Vale07Mirante", "Ponte Partida (V5) devolve à C7 (Mirante)")
