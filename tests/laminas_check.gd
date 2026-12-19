extends SceneTree

## Teste das Lâminas Gêmeas (data/weapons/laminas_gemeas.tres), a arma do Túmulo das Cavernas.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/laminas_check.gd
## Confere:
## - números: combo de 5, dano 0,55× da espada (FOR = DES), escala mais com Destreza, postura 0,35×,
##   preparo/recuperação 0,03/0,15 s, 7 de stamina, alcance curto, parry 0,14 s que quebra menos, pogo baixo;
## - jogando: a folha das Lâminas; os 5 cortes seguidos alternando as mãos (o 5º com a recuperação longa, o 6º
##   recomeça); o emblema da tela "Nova arma";
## - o pesado avança ~2 tiles (a espada fica no lugar);
## - o dash na recuperação corta a espera (a espada não);
## - o parry quebra menos postura (o inimigo recupera 30% do que o parry tirou);
## - Âncora: a tela "Arma" lista as Lâminas e escolher equipa.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const SWORD := "res://data/weapons/espada_longa_cinzenta.tres"
const BLADES := "res://data/weapons/laminas_gemeas.tres"
const ID := &"laminas_gemeas"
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
	_check_numbers()
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	current_scene.get_node("Memories").free() # o avanço não pode pegar um fragmento (a tela pausa o jogo)
	var p: Node2D = current_scene.get_node("Player")
	p.get("abilities").call("unlock", &"dash")
	await _check_lunge(p, false)
	await _check_dash_cancel(p, false)
	var weapons: Node = p.get_node("Weapons")
	check(bool(weapons.call("learn", ID)), "o eco aprende as Lâminas")
	check(weapons.get("current").get("id") == &"espada_longa_cinzenta", "aprender não equipa")
	await _check_anchor(p)
	check(weapons.get("current").get("id") == ID, "as Lâminas estão equipadas")
	check(is_equal_approx(p.get_node("Parry").get("window"), 0.14), "parry: janela das Lâminas (0,14 s)")
	await _check_combo(p)
	await _check_lunge(p, true)
	await _check_dash_cancel(p, true)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _check_numbers() -> void:
	var blades: Resource = load(BLADES)
	var sword: Resource = load(SWORD)
	check(blades != null and blades.get("id") == ID, "as Lâminas existem como .tres")
	check(int(blades.get("combo_length")) == 5 and is_equal_approx(blades.get("stamina_cost"), 7.0),
		"combo de 5, 7 de stamina por corte")
	check(is_equal_approx(blades.get("windup"), 0.03) and is_equal_approx(blades.get("recovery"), 0.15),
		"preparo 0,03 s, recuperação 0,15 s")
	check((blades.get("side_reach") as Vector2).x < 1.0, "alcance curto (menor que a espada)")
	check(float(blades.get("pogo_velocity")) > float(sword.get("pogo_velocity")), "pogo mais baixo que o da espada")
	check(float(blades.get("parry_window")) > float(sword.get("parry_window")), "janela de parry maior que a da espada")
	check(is_equal_approx(blades.get("heavy_lunge"), 64.0) and bool(blades.get("dash_cancels_recovery")),
		"pesado avança 64 px (2 tiles); o dash corta a recuperação")
	var calc: Script = load("res://scripts/systems/combat_calculator.gd")
	var stats: Resource = load("res://scripts/player/player_stats.gd").new()
	stats.set("strength", 10)
	stats.set("dexterity", 10)
	var ratio := float(calc.call("calculate_physical_damage", stats, blades)) / float(calc.call("calculate_physical_damage", stats, sword))
	check(absf(ratio - 0.55) < 0.06, "dano 0,55× a espada (FOR = DES; %.2f×)" % ratio)
	stats.set("dexterity", 20)
	var ratio_dex := float(calc.call("calculate_physical_damage", stats, blades)) / float(calc.call("calculate_physical_damage", stats, sword))
	check(ratio_dex > ratio, "escala mais com Destreza (%.2f×)" % ratio_dex)
	var posture := float(calc.call("calculate_posture_damage", false, blades)) / float(calc.call("calculate_posture_damage", false, sword))
	check(absf(posture - 0.35) < 0.01, "postura 0,35× a da espada")
	check(is_equal_approx(calc.call("calculate_parry_posture_refund", 100.0, 0.5, blades), 15.0)
		and is_zero_approx(calc.call("calculate_parry_posture_refund", 100.0, 0.5, sword)),
		"o parry quebra menos postura (devolve 30%: 15 de 50; a espada, 0)")
	check(ResourceLoader.exists("res://data/items/laminas_gemeas.tres"), "o item aparece no Inventário (data/items)")
	var emblem: Texture2D = blades.get("emblem")
	check(emblem != null and emblem.resource_path.ends_with("laminas_gemeas_emblema.png"), "o emblema da tela \"Nova arma\" (A2)")

func _check_combo(p: Node2D) -> void:
	var combat: Node = p.get_node("Combat")
	var cooldown: Timer = p.get_node("AttackCooldownTimer")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	var sprite: Sprite2D = p.get_node("Sprite2D")
	check(sprite.texture.resource_path.ends_with("ecovagante_laminas_sheet.png") and sprite.vframes == 21,
		"a folha das Lâminas (21 linhas)")
	p.call("restore_vitals", 9999, 9999.0, 9999)
	await wait(1.0)
	var anims: Array[String] = []
	for i in 5:
		var sta: float = p.get("current_stamina")
		await _press("attack")
		if i == 0:
			check(absf(sta - float(p.get("current_stamina")) - 7.0) < 0.6, "corte gasta 7")
		check(int(combat.get("combo_index")) == i, "corte %d do combo" % (i + 1))
		await wait(0.06) # passa o preparo
		anims.append(anim.current_animation)
		if i == 4:
			check(is_equal_approx(cooldown.wait_time, 0.35), "o 5º corte tem a recuperação longa (0,35 s)")
		await _until_ready(p)
	check(anims == ["blades_attack", "blades_attack_2", "blades_attack", "blades_attack_2", "blades_attack"],
		"os cortes alternam as mãos (%s)" % ", ".join(anims))
	await _press("attack")
	check(int(combat.get("combo_index")) == 0, "depois do 5º, o combo recomeça")
	await wait(1.0)

func _check_lunge(p: Node2D, blades: bool) -> void:
	await _stand(p)
	var x0: float = p.global_position.x
	await _press("heavy_attack")
	await wait(0.8)
	var dx: float = p.global_position.x - x0
	if blades:
		check(dx > 44.0 and dx < 90.0, "Lâminas: o pesado avança ~2 tiles (%.0f px)" % dx)
	else:
		check(absf(dx) < 8.0, "espada: o pesado fica no lugar (%.0f px)" % dx)
	await wait(0.6)

func _check_dash_cancel(p: Node2D, blades: bool) -> void:
	await _stand(p)
	var cooldown: Timer = p.get_node("AttackCooldownTimer")
	await _press("attack")
	var w: Resource = p.get_node("Weapons").get("current")
	await wait(float(w.get("windup")) + float(w.get("active_time")) + 0.05) # a lâmina recolheu: recuperação
	check(not cooldown.is_stopped(), "%s: na recuperação do golpe" % ("Lâminas" if blades else "espada"))
	await _press("dash")
	if blades:
		check(cooldown.is_stopped() and bool(p.get("can_attack")), "Lâminas: o dash corta a recuperação")
	else:
		check(not cooldown.is_stopped(), "espada: o dash não corta a recuperação")
	await wait(1.0)

func _check_anchor(p: Node2D) -> void:
	var menu: Node = current_scene.get_node("RestMenu")
	menu.call("open", p)
	await wait(0.6)
	(menu.get_node("Root/Main/WeaponButton") as Button).pressed.emit()
	await wait(0.3)
	var panel: Control = menu.get_node("Root/WeaponPanel")
	var row := panel.find_child(String(ID), true, false) as Button
	check(row != null, "Âncora: a tela \"Arma\" lista as Lâminas")
	if row != null:
		row.pressed.emit()
		await wait(0.1)
	menu.call("close")
	await wait(0.6)

## Player cheio, parado no chão, olhando para a direita.
func _stand(p: Node2D) -> void:
	p.call("restore_vitals", 9999, 9999.0, 9999)
	p.call("face", 1)
	p.set("velocity", Vector2.ZERO)
	var t := 0.0
	while not p.is_on_floor() and t < 2.0:
		await physics_frame
		t += 1.0 / 60.0
	await wait(0.2)

func _until_ready(p: Node2D) -> void:
	var t := 0.0
	while not bool(p.get("can_attack")) and t < 2.0:
		await physics_frame
		t += 1.0 / 60.0

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
