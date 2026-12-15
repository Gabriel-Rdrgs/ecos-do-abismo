extends SceneTree

## Teste automático das mecânicas da fase (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/mechanics_check.gd
## Confere: o Dash começa travado, é ganho na Galeria (sala 6), vai junto para outra sala e
## volta ao continuar o save; a parede rachada quebra no 3º golpe e continua aberta ao voltar;
## a porta de um lado só não abre pelo lado errado, abre pelo certo e continua aberta ao voltar.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const RUINAS := "res://scenes/world/ruinas/"
const TEST_LEVEL := "res://scenes/world/test_level.tscn"
var fails := 0
var gm: Node

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	gm = root.get_node("GameManager")
	gm.new_game()
	await _check_dash()
	gm.new_game()
	await _check_breakable_wall()
	gm.new_game()
	await _check_one_way_door()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _load(scene: String) -> Node:
	change_scene_to_file(scene)
	await wait(0.8)
	return current_scene.get_node("Player")

func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
	var release := InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)

func _check_dash() -> void:
	var p: Node = await _load(RUINAS + "ruinas_07_ancora_colosso.tscn")
	check(not p.get("abilities").has(&"dash"), "jogo novo: sem Dash")
	await _press("dash")
	check(not bool(p.get("is_dashing")), "sem Dash, Shift não faz nada")

	p = await _load(RUINAS + "ruinas_09_visao.tscn") # o Dash fica depois do chefe
	var pickup: Node2D = current_scene.get_node("Items/DashColossoVeloz")
	p.global_position = pickup.global_position
	await wait(0.4)
	check(p.get("abilities").has(&"dash"), "tocar a estátua do Colosso Veloz dá o Dash")
	# cerimônia + tela de nova habilidade (jogo pausado): espera abrir e fecha
	await wait(2.2)
	for n: Node in current_scene.get_children():
		if n.has_signal("closed") and n.has_method("close"):
			n.call("close")
	await wait(1.0)
	check(not paused, "a tela de nova habilidade fecha e o jogo volta")
	check(not is_instance_valid(pickup) or pickup.is_queued_for_deletion(), "o item some")

	# atravessa para a sala 7 pela porta: o Dash vai junto
	gm.change_room(RUINAS + "ruinas_07_ancora_colosso.tscn", &"porta_esq", 1)
	await wait(2.0)
	p = current_scene.get_node("Player")
	check(p.get("abilities").has(&"dash"), "o Dash vai junto para a outra sala")
	await wait(0.6) # termina de entrar andando
	await _press("dash")
	check(bool(p.get("is_dashing")), "com o Dash, Shift avança")

	# continuar o save: o Dash volta e a estátua não reaparece
	gm.continue_game()
	await wait(1.2)
	p = current_scene.get_node("Player")
	check(p.get("abilities").has(&"dash"), "continuar o save: o Dash está lá")
	p = await _load(RUINAS + "ruinas_09_visao.tscn")
	check(not current_scene.has_node("Items/DashColossoVeloz"), "a estátua não dá o Dash de novo")

func _check_breakable_wall() -> void:
	await _load(TEST_LEVEL)
	var wall: Node = current_scene.get_node("ParedeRachada")
	var terrain: TileMapLayer = current_scene.get_node("Terrain")
	var cell := Vector2i(45, 5)
	check(terrain.get_cell_source_id(cell) != -1, "parede fechada no começo")
	var hurt_box: Node = wall.get_node("HurtBox")
	hurt_box.take_damage(10)
	hurt_box.take_damage(10)
	await physics_frame
	check(terrain.get_cell_source_id(cell) != -1, "dois golpes: ainda fechada")
	var damage_art: Sprite2D = wall.get_node_or_null("Dano")
	check(damage_art != null and (damage_art.texture as AtlasTexture).region.position.x > 200.0,
		"dois golpes: mostra o quadro 3 da folha (parede partindo)")
	hurt_box.take_damage(10)
	await physics_frame
	check(terrain.get_cell_source_id(cell) == -1, "terceiro golpe: a parede abre")
	var debris: Node = current_scene.find_child("WallDebris", true, false)
	check(debris != null and debris.get_node_or_null("Colapso") != null, "a parede desmorona (folha do asset)")
	check(debris != null and int(debris.call("collapse_frame")) == 0, "folha do colapso: começa partindo")
	await wait(0.8)
	check(debris != null and int(debris.call("collapse_frame")) == 3, "folha do colapso: termina no entulho")
	await wait(2.0)
	check(not is_instance_valid(debris), "o entulho some sozinho")
	await _load(TEST_LEVEL)
	terrain = current_scene.get_node("Terrain")
	check(terrain.get_cell_source_id(cell) == -1, "voltando à sala: continua aberta")

func _check_one_way_door() -> void:
	var p: Node = await _load(TEST_LEVEL)
	await wait(2.0) # o spawn da cena de teste fica em cima de uma memória: espera a cerimônia acabar
	check(not paused, "cena de teste: a cerimônia da memória acaba e o jogo volta")
	for item: Node in current_scene.find_children("*", "Area2D", true, false):
		var path: String = item.get_script().resource_path if item.get_script() else ""
		if path.ends_with("memory_pickup.gd") or path.ends_with("amber_vein.gd"):
			item.queue_free() # pegar item pausa o jogo (cerimônia): aqui só importa a porta
	var door: Node2D = current_scene.get_node("PortaDeUmLado")
	var floor_y := door.global_position.y + 36.0 # centro do player em pé
	p.global_position = Vector2(door.global_position.x + 52.0, floor_y) # lado direito: o errado
	await wait(0.4)
	check(door.get_node("Prompt").visible and not door.get_node("Prompt/Key").visible, "lado errado: \"Não abre deste lado\"")
	await _press("interact")
	await wait(0.2)
	check(is_instance_valid(door) and not bool(door.get("_opening")), "lado errado: E não abre")
	p.global_position = Vector2(door.global_position.x - 52.0, floor_y) # lado esquerdo: o certo
	await wait(0.4)
	check(door.get_node("Prompt/Key").visible, "lado certo: [E] Abrir")
	await _press("interact")
	await wait(1.0)
	check(not is_instance_valid(door), "lado certo: a porta abre")
	await _load(TEST_LEVEL)
	check(not current_scene.has_node("PortaDeUmLado"), "voltando à sala: continua aberta")
