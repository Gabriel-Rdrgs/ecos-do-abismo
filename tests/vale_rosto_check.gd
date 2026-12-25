extends "res://tests/vale_route_check.gd"

## Sala C5 (Rosto de Pedra): ligação pela chaminé C2 <-> C5, andaime, garganta, Garra e Âncora escondida na orelha.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_rosto_check.gd

func _checks() -> void:
	await _chimney_roundtrip()
	await _scaffold_and_throat()
	await _hidden_ear_anchor()

func _unlock_vale() -> void:
	var ab: Node = p.get_node("Abilities")
	for id: StringName in [&"dash", &"garra"]:
		if not ab.call("has", id):
			ab.call("unlock", id)

func _chimney_roundtrip() -> void:
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	_unlock_vale()
	check(current_scene.has_node("Exits/Subida"), "C2: chaminé para a C5 está aberta")
	# Sobe pela chaminé (col. 9, linha -6) e troca para a C5
	p.global_position = Vector2(mx(9), fy(-6))
	p.velocity = Vector2(0, -200)
	for i in 120:
		if current_scene != null and current_scene.name == "Vale05Rosto":
			break
		await _tick()
	await _settle_room()
	await _until_floor()
	check(current_scene.name == "Vale05Rosto", "chaminé da C2 leva à C5 (Rosto de Pedra)")
	check(p.is_on_floor() and p.global_position.y > fy(18),
		"chegando na C5 pela chaminé, pousa no chão da base (y=%.1f)" % p.global_position.y)
	# Caindo pelo buraco (col. 9, linha 22) volta para a C2
	p.global_position = Vector2(mx(9), fy(25))
	p.velocity = Vector2(0, 300)
	for i in 120:
		if current_scene != null and current_scene.name == "Vale02Braco":
			break
		await _tick()
	await _settle_room()
	check(current_scene.name == "Vale02Braco", "queda da C5 devolve à C2 pela chaminé")

func _scaffold_and_throat() -> void:
	var packed: Node = load(VALE + "vale_05_rosto.tscn").instantiate()
	check(packed.has_node("Enemies/EcoDeColosso1"), "C5: Eco de Colosso está no fundo da garganta")
	packed.free()
	await _enter_vale("vale_05_rosto.tscn", "da_c2")
	_unlock_vale()
	# Andaime apoiado + boca do Gorm + pisos rachados + porta de um lado só
	check(current_scene.has_node("DecorBack/AndaimePosteEsq") and current_scene.has_node("DecorBack/AndaimePosteDir"),
		"C5: andaime tem postes de apoio até o chão")
	check(current_scene.has_node("Decor/LugarGorm") and current_scene.has_node("Decor/LugarTita"),
		"C5: lugares do Gorm e do Titã marcados")
	for r: int in [10, 14, 18]:
		check(current_scene.has_node("PisoRachado%d" % r), "C5: piso rachado da linha %d existe" % r)
	var door := current_scene.get_node_or_null("PortaTrancada1")
	check(door != null and int(door.get("open_side")) == 1, "C5: porta da garganta abre só por dentro (direita)")
	# Parede lisa no nariz (col. 24) e na dobra da orelha (col. 36)
	var smooth := current_scene.get_node_or_null("ParedeLisa")
	check(smooth != null and bool(smooth.call("is_smooth", Vector2(mx(24), fy(0)))), "C5: parede lisa no nariz (Garra)")
	check(smooth != null and bool(smooth.call("is_smooth", Vector2(mx(36), fy(-22)))), "C5: parede lisa na dobra da orelha (Garra)")

func _hidden_ear_anchor() -> void:
	var wall := current_scene.get_node_or_null("ParedeRachada1")
	var anchor := current_scene.get_node_or_null("Checkpoint") as Node2D
	check(wall != null and wall.has_node("SecretVeil"), "C5: parede falsa da orelha esconde o ouvido com véu")
	check(anchor != null, "C5: Âncora escondida existe dentro do ouvido")
	# Quebra a parede falsa da dobra da orelha (col. 39, ao lado de col. 40, virado para a direita)
	await _put(39, -17)
	p.call("face", 1)
	for hit in 5:
		if not is_instance_valid(wall) or bool(wall.get("_broken")):
			break
		Input.action_press("attack")
		await _wait(0.08)
		Input.action_release("attack")
		await _wait(0.35)
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	check(terrain.get_cell_source_id(Vector2i(40, -19)) == -1, "C5: parede falsa quebra e abre o ouvido")
	# Anda até a Âncora escondida dentro do ouvido
	await _walk_to(anchor.global_position.x)
	check(absf(p.global_position.x - anchor.global_position.x) < 40.0,
		"C5: player entra no ouvido e alcança a Âncora escondida (dx=%.1f)" % absf(p.global_position.x - anchor.global_position.x))
