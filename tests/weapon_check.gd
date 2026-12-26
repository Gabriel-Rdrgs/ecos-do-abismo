extends SceneTree

## Teste do sistema de armas (WeaponData, PlayerWeapons, a tela "Arma" da Âncora).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/weapon_check.gd
## Confere:
## - a Espada Longa Cinzenta (data/weapons/espada_longa_cinzenta.tres) tem os números de sempre e o
##   CombatCalculator dá o mesmo com a espada e sem arma (null);
## - o player começa com a espada; o golpe leve gasta a stamina da arma e a hitbox tem o alcance dela;
## - uma arma de teste (um .tres temporário, como o chat C fará com as Lâminas): aprender não equipa;
##   equipar muda stamina, alcance, janela de parry e o dano pelo CombatCalculator;
## - save: guarda a arma e as conhecidas; save antigo (sem "weapons") fica com a espada;
## - Âncora: o menu tem "Arma"; a tela lista as armas conhecidas e escolher uma equipa.
## - Machado de Ásper (tabela 3.1/3.2 de planejamento_futuro.md): números; preparo de 0,22 s no golpe leve;
##   combo de 2 (o 2º com recuperação longa); armadura no preparo (golpe leve não empurra nem cancela, golpe
##   forte cancela); o pesado no chão solta a onda; parry que quebra mais postura; pogo mais alto;
## - V4: a parede rachada abre num golpe do Machado; a pedra diz "Olhar" com o Carrasco vivo e "Puxar" depois;
##   puxar ensina a arma (sem equipar), marca a história, mostra "NOVA ARMA"; na volta a pedra está vazia.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const SWORD := "res://data/weapons/espada_longa_cinzenta.tres"
const TEMP_ID := "_teste_weapon_check"
const TEMP := "res://data/weapons/_teste_weapon_check.tres"
const AXE := &"machado_de_asper"
const V4 := "res://scenes/world/vila/vila_04_porao.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_sword()
	_make_temp_weapon()
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	await _check_player_sword(p)
	await _check_equip(p)
	_check_save(p)
	await _check_anchor_menu(p)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP))
	_check_axe_numbers()
	await _check_axe_play(p)
	await _check_v4()
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _check_sword() -> void:
	var sword: Resource = load(SWORD)
	check(sword != null and sword.get("id") == &"espada_longa_cinzenta", "a espada existe como .tres")
	check(is_equal_approx(sword.get("stamina_cost"), 12.0), "espada: 12 de stamina por golpe")
	check(is_equal_approx(sword.get("active_time"), 0.15) and is_equal_approx(sword.get("recovery"), 0.30),
		"espada: golpe 0,15 s, recuperação 0,30 s")
	check(is_equal_approx(sword.get("heavy_stamina_cost"), 20.0) and is_equal_approx(sword.get("heavy_windup"), 0.28)
		and is_equal_approx(sword.get("heavy_active"), 0.16) and is_equal_approx(sword.get("heavy_recovery"), 0.42),
		"espada: pesado 20 de stamina, 0,28 / 0,16 / 0,42 s")
	check(sword.get("heavy_reach") == Vector2(1.5, 1.4) and sword.get("side_reach") == Vector2.ONE,
		"espada: alcance da cena, pesado 1,5 × 1,4")
	check(is_equal_approx(sword.get("pogo_velocity"), -400.0) and is_equal_approx(sword.get("parry_window"), 0.12),
		"espada: pogo -400, janela de parry 0,12 s")
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	var stats: Resource = load("res://scripts/player/player_stats.gd").new()
	stats.set("strength", 14)
	stats.set("dexterity", 9)
	var light: int = calc.call("calculate_physical_damage", stats)
	check(light == int(14 * 1.5 + 9), "sem arma = espada: FOR × 1,5 + DES (%d)" % light)
	check(light == int(calc.call("calculate_physical_damage", stats, sword)), "com a espada: o mesmo dano")
	check(int(calc.call("calculate_heavy_damage", stats, sword)) == int(light * 1.35), "pesado da espada: 1,35×")
	check(is_equal_approx(calc.call("calculate_posture_damage", false, sword), 12.0)
		and is_equal_approx(calc.call("calculate_posture_damage", true, sword), 30.0), "postura da espada: 12 / 30")

## Uma arma com números bem diferentes, salva como .tres (como o chat C fará com as Lâminas).
func _make_temp_weapon() -> void:
	var w: Resource = load("res://scripts/systems/weapon_data.gd").new()
	w.set("id", StringName(TEMP_ID))
	w.set("display_name", "Arma de Teste")
	w.set("damage_multiplier", 2.0)
	w.set("posture", 30.0)
	w.set("stamina_cost", 20.0)
	w.set("side_reach", Vector2(1.5, 1.0))
	w.set("parry_window", 0.10)
	w.set("pogo_velocity", -300.0)
	ResourceSaver.save(w, TEMP)

func _check_player_sword(p: Node2D) -> void:
	var weapons: Node = p.get_node("Weapons")
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta", "o player começa com a espada")
	check((weapons.get("known") as Array).size() == 1, "só conhece a espada")
	check(is_equal_approx(p.get_node("Parry").get("window"), 0.12), "parry: janela da espada (0,12 s)")
	var sta: float = p.get("current_stamina")
	await _press("attack")
	check(absf(sta - float(p.get("current_stamina")) - 12.0) < 0.6, "golpe leve gasta 12 (a espada)")
	await wait(0.6)

func _check_equip(p: Node2D) -> void:
	var weapons: Node = p.get_node("Weapons")
	var shape: CollisionShape2D = p.get_node("AttackArea/CollisionShape2D")
	await _press("attack")
	var sword_size: Vector2 = (shape.shape as RectangleShape2D).size
	await wait(0.6)
	check(not bool(weapons.call("equip", StringName(TEMP_ID))), "não equipa arma que o eco não conhece")
	check(bool(weapons.call("learn", StringName(TEMP_ID))), "aprende a forma da arma de teste")
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta", "aprender não equipa")
	check(not bool(weapons.call("learn", &"nao_existe")), "arma sem .tres não é aprendida")
	check(bool(weapons.call("equip", StringName(TEMP_ID))), "equipa a arma de teste")
	check(is_equal_approx(p.get_node("Parry").get("window"), 0.10), "parry: janela da arma nova (0,10 s)")
	var sta: float = p.get("current_stamina")
	await _press("attack")
	check(absf(sta - float(p.get("current_stamina")) - 20.0) < 0.6, "golpe leve gasta 20 (a arma nova)")
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	check(is_equal_approx(size.x, sword_size.x * 1.5), "alcance da arma nova (%.0f → %.0f)" % [sword_size.x, size.x])
	await wait(0.6)
	var combat: Node = p.get_node("Combat")
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	var stats: Resource = p.get("stats")
	check(int(calc.call("calculate_physical_damage", stats, combat.get("weapon")))
		== int(calc.call("calculate_physical_damage", stats) * 2.0), "dano pela arma (2× a espada)")

func _check_save(p: Node2D) -> void:
	var gm: Node = root.get_node("GameManager")
	var data: Dictionary = gm.call("_player_data", p, false)
	var w: Dictionary = data.get("weapons", {})
	check(str(w.get("equipped")) == TEMP_ID and (w.get("known") as Array).size() == 2,
		"save: arma equipada e as duas conhecidas")
	var weapons: Node = p.get_node("Weapons")
	weapons.call("from_dict", {})
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta" and (weapons.get("known") as Array).size() == 1,
		"save antigo (sem armas): a espada")
	weapons.call("from_dict", {"equipped": "sumiu", "known": ["sumiu", TEMP_ID]})
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta" and (weapons.get("known") as Array).size() == 2,
		"save com arma que não existe mais: ignora e volta à espada")
	weapons.call("from_dict", w)
	check(weapons.get("current").get("id") == StringName(TEMP_ID), "carregar o save devolve a arma")
	weapons.call("equip", &"espada_longa_cinzenta")

func _check_anchor_menu(p: Node2D) -> void:
	var menu: Node = current_scene.get_node("RestMenu")
	menu.call("open", p)
	await wait(0.6)
	var button: Button = menu.get_node("Root/Main/WeaponButton")
	check(button != null and button.visible and button.text == "Arma", "Âncora: o menu tem \"Arma\"")
	check(button.get_index() == (menu.get_node("Root/Main/MemoryButton") as Button).get_index() + 1,
		"\"Arma\" fica logo abaixo de Memórias")
	button.pressed.emit()
	await wait(0.3)
	var panel: Control = menu.get_node("Root/WeaponPanel")
	check(panel.visible, "a tela de armas abre")
	var row: Button = panel.get_node("List/" + TEMP_ID) if panel.has_node("List/" + TEMP_ID) else null
	if row == null:
		row = panel.find_child(TEMP_ID, true, false) as Button
	check(row != null, "a tela lista a arma conhecida")
	if row != null:
		row.pressed.emit()
		await wait(0.1)
	check(p.get_node("Weapons").get("current").get("id") == StringName(TEMP_ID), "escolher na tela equipa a arma")
	var save: Dictionary = root.get_node("SaveManager").load_game()
	var saved: Dictionary = (save.get("player", {}) as Dictionary).get("weapons", {})
	check(str(saved.get("equipped")) == TEMP_ID, "a troca na Âncora salva o jogo")
	menu.call("close")
	await wait(0.6)
	p.get_node("Weapons").call("equip", &"espada_longa_cinzenta")

func _check_axe_numbers() -> void:
	var axe: Resource = load("res://data/weapons/machado_de_asper.tres")
	var sword: Resource = load(SWORD)
	check(axe != null, "o Machado de Ásper existe como .tres")
	check(is_equal_approx(axe.get("stamina_cost"), 22.0) and is_equal_approx(axe.get("heavy_stamina_cost"), 34.0)
		and is_equal_approx(axe.get("windup"), 0.22) and is_equal_approx(axe.get("down_windup"), 0.06)
		and is_equal_approx(axe.get("combo_end_recovery"), 0.55) and int(axe.get("combo_length")) == 2,
		"machado: 22/34 de stamina, preparo 0,22 s, combo de 2, recuperação 0,55 s")
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	var stats: Resource = load("res://scripts/player/player_stats.gd").new()
	stats.set("strength", 10)
	stats.set("dexterity", 10)
	var ratio := float(calc.call("calculate_physical_damage", stats, axe)) / float(calc.call("calculate_physical_damage", stats, sword))
	check(absf(ratio - 1.45) < 0.05, "machado: 1,45× o dano da espada (FOR = DES; %.2f×)" % ratio)
	stats.set("strength", 20)
	var ratio_str := float(calc.call("calculate_physical_damage", stats, axe)) / float(calc.call("calculate_physical_damage", stats, sword))
	check(ratio_str > ratio, "machado escala mais com Força (%.2f×)" % ratio_str)
	check(is_equal_approx(calc.call("calculate_posture_damage", false, axe), 24.0), "machado: 2× a postura da espada (24)")
	var mercy_sword: int = calc.call("calculate_mercy_damage", stats, sword)
	var mercy_axe: int = calc.call("calculate_mercy_damage", stats, axe)
	check(mercy_axe > mercy_sword and mercy_axe < int(mercy_sword * 1.5),
		"misericórdia do machado (2,0×) mais forte que a da espada sem dobrar (%d vs %d)" % [mercy_axe, mercy_sword])
	var sebo_sword: int = calc.call("calculate_enchant_bonus", stats, 30, 0.0, 12, 1, sword)
	var sebo_axe: int = calc.call("calculate_enchant_bonus", stats, 43, 0.0, 12, 1, axe)
	check(sebo_sword == 12 and sebo_axe == 16,
		"sebo escala com enchant_flat_scale (espada %d, machado %d)" % [sebo_sword, sebo_axe])
	check(float(calc.call("calculate_parry_bonus_posture", 100.0, 0.34, axe)) > 0.0
		and is_zero_approx(calc.call("calculate_parry_bonus_posture", 100.0, 0.34, sword)), "parry do machado tira postura a mais")
	check(float(axe.get("pogo_velocity")) < float(sword.get("pogo_velocity")) and float(axe.get("parry_window")) < 0.12,
		"machado: pogo mais alto, janela de parry menor")
	# os sons da arma existem no AudioManager e têm os arquivos
	var sounds: Dictionary = load("res://scripts/autoload/audio_manager.gd").get("SOUNDS")
	var sfx_ok := true
	for key: String in ["sfx_swing", "sfx_hit", "sfx_heavy_swing", "sfx_heavy_hit"]:
		for w: Resource in [axe, sword]:
			var id: StringName = w.get(key)
			if not sounds.has(id):
				sfx_ok = false
				continue
			for f: String in (sounds[id] as Dictionary)["files"]:
				sfx_ok = sfx_ok and ResourceLoader.exists("res://assets/audio/sfx/" + f + ".wav")
	check(sfx_ok and axe.get("sfx_swing") == &"axe_swing", "machado: sons próprios (e a espada continua com os dela)")
	check(bool(axe.get("mercy_lift")), "machado: a misericórdia contra inimigo grande tem o salto")

func _check_axe_play(p: Node2D) -> void:
	var weapons: Node = p.get_node("Weapons")
	var combat: Node = p.get_node("Combat")
	var area: Area2D = p.get_node("AttackArea")
	weapons.call("learn", AXE)
	weapons.call("equip", AXE)
	p.call("restore_vitals", 9999, 9999.0, 9999)
	var sta: float = p.get("current_stamina")
	await _press("attack")
	check(bool(combat.get("is_light_windup")) and not area.monitoring, "machado: o golpe leve tem preparo")
	check(absf(sta - float(p.get("current_stamina")) - 22.0) < 0.6, "machado: golpe leve gasta 22")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	check(anim.current_animation == "axe_attack", "machado: animação do 1º golpe (%s)" % anim.current_animation)
	var sprite: Sprite2D = p.get_node("Sprite2D")
	check(sprite.texture.resource_path.ends_with("ecovagante_machado_sheet.png") and sprite.vframes == 21,
		"machado: a folha do machado (21 linhas)")
	# armadura: golpe leve no preparo tira vida mas não cancela nem empurra
	var hp: int = p.get("current_hp")
	(p.get_node("HurtBox") as Area2D).call("take_damage", 30, p.global_position + Vector2(40, 0))
	await physics_frame
	check(int(p.get("current_hp")) < hp, "armadura: o golpe leve tira vida")
	check(bool(combat.get("is_light_windup")) and not bool(p.get("is_knocked_back")), "armadura: não cancela nem empurra")
	# espera a lâmina sair (por quadros: o hitstop da armadura pausa o preparo e o relógio do teste não)
	var waited := 0
	while not area.monitoring and waited < 60:
		await process_frame
		waited += 1
	check(area.monitoring, "depois do preparo a lâmina sai")
	await wait(1.4) # passa a janela do combo: o próximo recomeça
	# combo: o 2º golpe logo depois tem a recuperação longa
	await _press("attack")
	check(int(combat.get("combo_index")) == 0, "1º golpe do combo")
	await wait(0.22 + 0.18 + 0.4)
	await _press("attack")
	check(int(combat.get("combo_index")) == 1, "2º golpe do combo")
	check(anim.current_animation == "axe_attack_2", "2º golpe com a animação dele (%s)" % anim.current_animation)
	await wait(0.25)
	check(is_equal_approx((p.get_node("AttackCooldownTimer") as Timer).wait_time, 0.55), "o 2º golpe tem recuperação 0,55 s")
	await wait(1.0)
	# golpe forte (chefe) no preparo cancela
	await wait(0.2) # passa a invulnerabilidade
	await _press("attack")
	(p.get_node("HurtBox") as Area2D).call("take_damage", 60, p.global_position + Vector2(40, 0))
	await physics_frame
	check(not bool(combat.get("is_light_windup")), "golpe forte no preparo cancela (armadura só aguenta golpe leve)")
	await wait(1.2)
	# pesado no chão: a onda
	check(p.is_on_floor(), "no chão para o pesado")
	await _press("heavy_attack")
	await wait(0.5)
	var wave := false
	for child: Node in p.get_parent().get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("heavy_ground_wave.gd"):
			wave = true
	check(wave, "o pesado do machado no chão solta a onda")
	await wait(1.0)

func _check_v4() -> void:
	root.get_node("GameManager").call("change_room", V4, &"do_porao", 0)
	await wait(2.0)
	var p: Node2D = current_scene.get_node("Player")
	var weapons: Node = p.get_node("Weapons")
	check(weapons.get("current").get("id") == AXE, "a arma passa de sala")
	p.call("restore_vitals", 9999, 9999.0, 9999)
	# parede rachada (col. 64, linhas 17–19): um golpe
	var wall: Node = current_scene.get_node("ParedeRachada1")
	p.global_position = Vector2(64 * 32 - 22, 11 + 32 * 20 - 28)
	p.call("face", 1)
	await wait(0.3)
	await _press("attack")
	await wait(0.6)
	check(not is_instance_valid(wall) or bool(wall.get("_broken")), "machado: parede rachada abre num golpe")
	# a pedra: Olhar com o Carrasco vivo
	var stone: Node = current_scene.get_node("PedraDoMachado")
	var gm: Node = root.get_node("GameManager")
	check(str(stone.call("verb")) == "Olhar", "pedra: \"Olhar\" com o Carrasco vivo")
	weapons.call("from_dict", {}) # como quem chega aqui só com a espada
	var sprite: Sprite2D = p.get_node("Sprite2D")
	check(sprite.texture.resource_path.ends_with("ecovagante_sheet.png") and sprite.vframes == 23,
		"de volta à espada: a folha da espada (23 linhas)")
	var boss: Node = current_scene.get_node("Carrasco")
	(boss.get_node("HurtBox") as Area2D).call("take_damage", 5000, Vector2.INF)
	await wait(0.5)
	check(str(stone.call("verb")) == "Puxar", "pedra: \"Puxar\" depois do Carrasco")
	p.global_position = (stone as Node2D).global_position + Vector2(20, -28)
	await wait(0.3)
	stone.call("use")
	await wait(2.5)
	check(bool(weapons.call("knows", AXE)), "puxar: o eco aprende o machado")
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta", "puxar não equipa (a troca é na Âncora)")
	check(bool(gm.call("has_flag", "machado_de_asper")), "puxar: marca machado_de_asper na história")
	var screen: Node = null
	for child: Node in current_scene.get_children():
		if child is CanvasLayer and child.get_script() != null and str(child.get_script().resource_path).ends_with("ability_get_screen.gd"):
			screen = child
	check(screen != null and str((screen.get("_kicker") as Label).text) == "NOVA ARMA", "tela de \"NOVA ARMA\"")
	check(screen != null and (screen.get("_emblem") as TextureRect).texture.resource_path.ends_with("machado_asper_emblema.png"),
		"a tela mostra o emblema do machado")
	var item: Resource = load("res://scripts/systems/item_catalog.gd").call("find", "machado_de_asper")
	check(item != null and bool(root.get_node("Inventory").call("owns", "machado_de_asper")), "o machado aparece em Objetos")
	if screen != null:
		screen.call("close")
	await wait(1.0)
	var save: Dictionary = root.get_node("SaveManager").load_game()
	var known: Array = ((save.get("player", {}) as Dictionary).get("weapons", {}) as Dictionary).get("known", [])
	check(known.has("machado_de_asper"), "o save guarda o machado")
	# na volta, a pedra está vazia
	change_scene_to_file(V4)
	await wait(1.2)
	stone = current_scene.get_node("PedraDoMachado")
	check(str(stone.call("verb")) == "Olhar" and (stone.get_node("Stone") as Sprite2D).texture.resource_path.ends_with("pedra_vazia.png"),
		"na volta a pedra está vazia (só \"Olhar\")")

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
