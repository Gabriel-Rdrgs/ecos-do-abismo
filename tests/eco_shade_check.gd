extends SceneTree

## Teste automático da Sombra do Eco (diretrizes HK, seção 6; Fase 3).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/eco_shade_check.gd
## Confere:
## - a folha sombra_sheet (json) bate com as medidas do EcoShadeVisuals; a faixa de cada área;
## - morrer deixa a Sombra no último chão seguro, com o Eco; a mana máxima cai para 2/3 e a barra fica rachada;
## - ela dorme até o jogador chegar a ~250 px; desperta com vida de 4 golpes leves (3 não bastam);
## - o Corte de Cinza fere (50% do comum da faixa); o parry desfaz o golpe e a atordoa;
## - vencida: devolve o Eco e a mana máxima (a mana atual não enche);
## - descansar não tira a Sombra; morrer de novo troca a Sombra (o Eco dela se perde) e nasce mesmo com 0 de Eco.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const SHEET_JSON := "res://assets/sprites/enemy/sombra_sheet.json"
const VISUALS := "res://scripts/enemy/eco_shade_visuals.gd"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
# EcoShade.State
const DORMANT := 0
const WAKE := 1
const FLOAT := 2
const SLASH_WINDUP := 3
const PARRIED := 8
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func gm() -> Node:
	return root.get_node("GameManager")

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	_check_sheet()
	_check_tiers()
	gm().new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	for e in current_scene.get_node("Enemies").get_children():
		e.queue_free() # os inimigos do nível atrapalhariam
	await wait(0.2)
	await _check_death_and_fight()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.copy_absolute(BACKUP, SAVE)
		DirAccess.remove_absolute(BACKUP)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _check_sheet() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHEET_JSON))
	var consts: Dictionary = (load(VISUALS) as GDScript).get_script_constant_map()
	check(consts["CELL"] == Vector2i(int(meta["cell_w"]), int(meta["cell_h"])) \
		and consts["BASELINE_Y"] == int(meta["baseline_y"]), "folha da Sombra: medidas iguais ao json")
	var rows: Dictionary = consts["ROWS"]
	var ok := true
	for name: String in meta["rows"]:
		var r: Dictionary = meta["rows"][name]
		ok = ok and rows.has(StringName(name)) and rows[StringName(name)] == [int(r["row"]), int(r["frames"])]
	check(ok, "folha da Sombra: linhas iguais ao json")

func _check_tiers() -> void:
	var tiers: GDScript = load("res://scripts/systems/difficulty_tiers.gd")
	check(tiers.call("tier_of_scene", "res://scenes/world/ruinas/ruinas_05_corredor.tscn") == 0
		and tiers.call("tier_of_scene", "res://scenes/world/vila/vila_01.tscn") == 1
		and tiers.call("tier_of_scene", "res://scenes/world/test_level.tscn") == 0, "faixa da área pela pasta da sala")

func _shade() -> Node:
	for n in current_scene.get_children():
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("eco_shade.gd") \
				and not n.is_queued_for_deletion():
			return n
	return null

func _player() -> Node2D:
	return gm().call("current_player")

func _hud_mana_locked() -> bool:
	for n in current_scene.find_children("ManaBar", "", true, false):
		return bool(n.call("is_locked"))
	return false

func _check_death_and_fight() -> void:
	var p := _player()
	var full: int = p.call("full_max_mana")
	# morre longe do renascimento, com 50 de Eco
	p.global_position = Vector2(1500, 200)
	await wait(0.6)
	var ground: Vector2 = p.get("last_grounded_position")
	p.call("_set_eco", 50)
	p.call("kill")
	await physics_frame
	var shade := _shade()
	check(shade != null, "morrer deixa a Sombra do Eco na sala")
	if shade == null:
		return
	check(shade.global_position.distance_to(ground + Vector2(0, 22)) < 2.0,
		"ela nasce no último chão seguro (%s, chão %s)" % [shade.global_position, ground])
	check(gm().get("has_lost_eco") and int(gm().get("lost_eco")) == 50, "ela guarda o Eco (50)")
	await wait(2.6) # renasce na sala
	p = _player()
	check(not bool(p.get("is_dead")), "renasceu")
	check(int(p.get("max_mana")) == full * 2 / 3 and int(p.get("current_mana")) == full * 2 / 3,
		"mana máxima em 2/3 (%d de %d)" % [int(p.get("max_mana")), full])
	check(_hud_mana_locked(), "HUD: o último terço da mana fica rachado")
	check(int(shade.get("state")) == DORMANT, "longe dela, a Sombra dorme")

	# descansar não a tira
	gm().call("rest_at", p, p.global_position)
	check(gm().get("has_lost_eco") and is_instance_valid(shade), "descansar não tira a Sombra")
	check(int(p.get("max_mana")) == full * 2 / 3, "descansando, a mana continua travada")

	# chega perto: desperta, vida = 4 leves
	p.global_position = Vector2(shade.global_position.x - 200, 200)
	await wait(0.3)
	check(int(shade.get("state")) == WAKE, "a 200 px ela desperta")
	var light: int = CombatCalculator.calculate_physical_damage(p.get("stats"), p.get("weapons").get("current"))
	var hp: int = shade.get("max_hp")
	check(hp > 3 * light and hp <= 4 * light, "vida de 4 golpes leves (%d; leve %d)" % [hp, light])
	await wait(1.2)
	check(int(shade.get("state")) >= FLOAT, "depois de despertar, ela age (flutua ou ataca: estado %d)" % int(shade.get("state")))

	# o Corte de Cinza fere: põe o jogador colado e espera o aviso + golpe
	p.global_position = Vector2(shade.global_position.x - 40, 200)
	shade.call("set_facing", -1)
	var hp0: int = p.get("current_hp")
	var dmg: int = shade.call("strike_damage")
	check(dmg == roundi(340.0 / 7.0 * 0.5), "dano: 50%% do golpe comum da F1 (%d)" % dmg)
	await _until(func() -> bool: return int(p.get("current_hp")) < hp0, 3.0)
	check(int(p.get("current_hp")) < hp0, "o golpe dela fere o jogador (%d → %d)" % [hp0, int(p.get("current_hp"))])
	p.set("current_hp", p.get("max_hp"))

	# parry: desfaz o golpe e atordoa
	await _until(func() -> bool: return int(shade.get("state")) == SLASH_WINDUP, 4.0)
	shade.call("receive_parry")
	check(int(shade.get("state")) == PARRIED, "parry: ela fica atordoada")
	check(not bool((shade.get_node("SlashHitbox") as Area2D).monitoring), "parry: o golpe dela se desfaz")

	# vencida: 4 leves
	p.set("current_mana", 3)
	var hb: Area2D = shade.get_node("HurtBox")
	for i in 4:
		hb.call("take_damage", light, p.global_position, 0.0, false)
		await wait(0.05)
	check(bool(shade.get("is_dead")), "4 golpes leves a vencem")
	await wait(0.1)
	check(not gm().get("has_lost_eco") and int(p.get("eco")) == 50, "vencida: o Eco volta (%d)" % int(p.get("eco")))
	check(int(p.get("max_mana")) == full and int(p.get("current_mana")) == 3,
		"a mana máxima volta, a atual não enche (%d/%d)" % [int(p.get("current_mana")), int(p.get("max_mana"))])
	check(not _hud_mana_locked(), "HUD: a barra de mana volta inteira")

	# morrer duas vezes: a Sombra antiga some com o Eco dela; a nova nasce mesmo com 0 de Eco
	await wait(1.6)
	p.global_position = Vector2(1300, 200)
	await wait(0.5)
	p.call("_set_eco", 30)
	p.call("kill")
	await wait(2.6)
	var first := _shade()
	p = _player()
	p.global_position = Vector2(400, 200)
	await wait(0.5)
	p.call("kill")
	await physics_frame
	await physics_frame
	var second := _shade()
	check(second != null and second != first and not is_instance_valid(first) or (first != null and first.is_queued_for_deletion()),
		"morrer de novo troca a Sombra")
	check(gm().get("has_lost_eco") and int(gm().get("lost_eco")) == 0, "a nova nasce com 0 de Eco (os 30 se perderam)")
	await wait(2.6)

func _until(cond: Callable, timeout: float) -> void:
	var t := 0.0
	while t < timeout and not cond.call():
		await physics_frame
		t += 1.0 / 60.0
