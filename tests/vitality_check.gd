extends "res://tests/vila_route_check.gd"

## Vida nova (diretrizes HK, seção 9; Fase 6). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vitality_check.gd
## Confere:
## - fórmula: Vigor rende +20 até 20, +10 até 35, +4 depois; cada 4 Estilhaços de Casca = +40;
## - loja da Liriel: o estilhaço custa 800, vende uma vez só e a marca vai para o save;
## - os lugares, com teclas simuladas: Vila V1 (parede rachada na muralha), Cavernas K6 (só com dash; sem ele não
##   alcança) e Ruínas sala 1 (só com a Garra; o pulo + dash não alcança o nicho);
## - o quarto fecha a casca: vida máxima +40, cheia, e tudo volta igual do save.

const STATS := "res://scripts/player/player_stats.gd"

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	_formula()
	root.get_node("GameManager").new_game()
	await _shop()
	await _vila()
	await _espelhos()
	await _despertar()
	_save_roundtrip()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _formula() -> void:
	var stats: Resource = (load(STATS) as GDScript).new()
	for pair: Array in [[9, 280], [12, 340], [20, 500], [21, 510], [35, 650], [36, 654], [60, 750]]:
		stats.set("vigor", pair[0])
		check(stats.call("get_max_hp") == pair[1], "Vigor %d: %d de vida (%d)" % [pair[0], pair[1], stats.call("get_max_hp")])
	stats.set("vigor", 12)
	for pair: Array in [[3, 340], [4, 380], [7, 380], [16, 500]]:
		stats.set("shell_shards", pair[0])
		check(stats.call("get_max_hp") == pair[1], "%d estilhaços: %d de vida" % pair)
	# a vida esperada de cada faixa (seção 4.2) sai da mesma conta
	var tiers: Array = [[12, 0, 340], [16, 4, 460], [22, 8, 600], [28, 16, 740]]
	for t: Array in tiers:
		stats.set("vigor", t[0])
		stats.set("shell_shards", t[1])
		check(stats.call("get_max_hp") == t[2], "faixa com Vigor %d e %d estilhaços: %d" % t)

func _shards() -> int:
	return int(p.get("stats").get("shell_shards"))

func _shop() -> void:
	await _open("res://scenes/world/santuario/santuario_02_praca.tscn")
	var gm := root.get_node("GameManager")
	var shop: GDScript = load("res://scripts/systems/shop.gd")
	var item: Resource = null
	for it: Resource in load("res://data/shops/liriel.tres").get("stock"):
		if it.get("item_id") == "estilhaco_de_casca":
			item = it
	check(item != null and int(item.get("price")) == 800, "Liriel vende o estilhaço por 800")
	p.call("_set_eco", 799)
	check(not bool(shop.call("buy", item, p)) and _shards() == 0, "com 799 de Eco não compra")
	p.call("_set_eco", 1700)
	check(bool(shop.call("buy", item, p)) and _shards() == 1 and int(p.get("eco")) == 900, "compra: 1 estilhaço, sobram 900")
	check(not bool(shop.call("buy", item, p)) and _shards() == 1 and int(p.get("eco")) == 900, "vende uma vez só")
	check(gm.has_flag("estilhaco_liriel") and int(p.get("max_hp")) == 340, "1 de 4: a vida ainda é 340")
	# a tela da loja mostra o item sem erro
	var screen: Node = (load("res://scripts/ui/shop_screen.gd") as GDScript).new()
	check(screen != null, "a tela da loja carrega")
	screen.free()

## Abre a sala sem inimigos, levando o player como numa troca de sala de verdade.
func _open(scene: String) -> void:
	var gm := root.get_node("GameManager")
	if is_instance_valid(p) and p.is_inside_tree():
		gm.set("_carried_player", gm.call("_player_data", p, false))
	change_scene_to_file(scene)
	await _wait(0.1)
	await _settle_room()

func _put(c: float, floor_row: float) -> void:
	_release_all()
	p.global_position = Vector2(c * 32.0 + 16.0, fy(floor_row) - 28.0)
	p.velocity = Vector2.ZERO
	await _wait(0.7) # a recarga do dash também

## Segura a direção até pegar o estilhaço da sala (ou acabar o tempo).
func _grab(action: String, sec: float) -> bool:
	var before := _shards()
	Input.action_press(action)
	for i in int(sec * 60.0):
		await _tick()
		if _shards() > before:
			break
	_release_all()
	return _shards() == before + 1

func _vila() -> void:
	await _open(VILA + "vila_01_portoes.tscn")
	await _put(59.5, 6)
	check(not await _grab("move_left", 0.6), "V1: a parede rachada tapa o nicho")
	for i in 5:
		await _tap("attack")
		await _wait(0.5)
	check(await _grab("move_left", 1.5), "V1: quebrada a parede, o estilhaço está na muralha")
	await _wait(2.0)
	check(not paused, "V1: depois da cerimônia o jogo volta")
	check(_shards() == 2, "2 de 4")

func _espelhos() -> void:
	await _open("res://scenes/world/cavernas/cavernas_06_espelhos.tscn")
	p.get("abilities").call("unlock", &"dash")
	await _put(20.3, 5)
	Input.action_press("move_left")
	Input.action_press("jump")
	for i in 30:
		await _tick()
	Input.action_release("jump")
	var pos: Vector2 = await _until_floor()
	check(not _landed(pos, 5, 0, 13), "K6: só com o pulo não chega à prateleira (%s)" % pos)
	await _put(20.3, 5)
	pos = await _dash_jump_left()
	check(_landed(pos, 5, 6, 13), "K6: pulo + dash da viga chega à ponta livre (%s)" % pos)
	await _walk_to(6.6 * 32.0)
	var hp: int = p.get("current_hp")
	Input.action_press("move_left")
	Input.action_press("jump")
	for i in 20:
		await _tick()
	Input.action_release("jump")
	check(await _grab("move_left", 1.5) and int(p.get("current_hp")) == hp, "K6: pula os cristais cortantes e pega o estilhaço")
	await _wait(2.0)

func _despertar() -> void:
	await _open("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	check(int(p.get("max_hp")) == 340 and _shards() == 3, "3 de 4: a vida ainda é 340")
	var top := INF
	p.get("abilities").call("unlock", &"dash")
	await _put(60, 4)
	Input.action_press("move_right")
	Input.action_press("jump")
	for i in 45:
		if i == 26:
			Input.action_press("dash")
		await _tick()
		top = minf(top, p.global_position.y)
	_release_all()
	check(top > fy(-8), "sala 1: sem a Garra o nicho fica longe (chegou à linha %.1f; o nicho é na -10)" % ((top - 11.0) / 32.0))
	if not current_scene.scene_file_path.ends_with("ruinas_01_despertar.tscn"):
		await _open("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	p.get("abilities").call("unlock", &"garra")
	await _put(60, 4)
	p.set("current_hp", 100)
	Input.action_press("move_right")
	Input.action_press("jump")
	for i in 26:
		await _tick()
	Input.action_release("jump")
	var got := false
	for i in 900:
		await _tick()
		if not is_instance_valid(p) or not p.is_inside_tree():
			break
		if _shards() == 4:
			got = true
			break
		if bool(p.get("claw").get("is_clinging")) and float(p.get("current_stamina")) >= float(p.get("jump_stamina_cost")):
			Input.action_press("jump")
			for k in 16:
				await _tick()
			Input.action_release("jump")
	_release_all()
	check(got, "sala 1: com a Garra sobe a parede lisa e pega o estilhaço do nicho")
	if not got:
		return
	check(int(p.get("max_hp")) == 380 and int(p.get("current_hp")) == 380, "4 de 4: vida máxima 380 e cheia (%d/%d)" % [p.get("current_hp"), p.get("max_hp")])
	await _wait(0.2)
	for i in 120:
		await _tick()
		if p.has_node("ShellShardCeremony"):
			break
	check(p.has_node("ShellShardCeremony"), "a cerimônia dos quatro pedaços aparece")
	await _wait(1.0)
	check(str(current_scene.get_node("RestMenu").get("banner_text").text) == "Casca Inteira", "letreiro: Casca Inteira")
	await _wait(2.5)
	check(not p.has_node("ShellShardCeremony"), "a cerimônia some sozinha")

func _save_roundtrip() -> void:
	var data: Dictionary = root.get_node("SaveManager").call("load_game")
	var stats: Resource = (load(STATS) as GDScript).new()
	stats.call("from_dict", data["player"]["stats"])
	check(stats.get("shell_shards") == 4 and stats.call("get_max_hp") == 380, "o save guarda os 4 estilhaços (380 de vida)")
	var taken := (data["collected_items"] as Array).filter(func(k: Variant) -> bool: return str(k).contains("EstilhacoDeCasca"))
	check(taken.size() == 3, "e os três lugares já pegos (%s)" % [taken])
	stats.call("from_dict", {"vigor": 12, "shell_shards": 0})
	check(stats.call("get_max_hp") == 340, "save antigo, sem estilhaços: 340")
