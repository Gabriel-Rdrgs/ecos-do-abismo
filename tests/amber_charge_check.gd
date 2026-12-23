extends SceneTree

## Teste automático da cura híbrida (diretrizes Hollow Knight, seção 5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/amber_charge_check.gd
## Confere:
## - a lasca cura 30% da vida máxima e leva ~0,9 s (antes de 0,8 s ainda não curou);
## - golpe de espada num inimigo enche a carga da próxima lasca com o dano causado; no boneco de treino não;
## - magia conta metade; parry dá 1 golpe leve de bônus;
## - 15 golpes leves da espada = 1 lasca (volta, sinal shard_recharged, carga zera); a HUD mostra o tubo;
## - com as lascas cheias nada acumula; descansar zera; a carga vai junto na troca de sala.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func press(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
	await physics_frame

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	var p: Node2D = current_scene.get_node("Player")
	var amber: Node = p.get("amber")
	var dummy: Node2D = null
	for e: Node in current_scene.get_node("Enemies").get_children():
		if e.name == "EnemyDummy":
			dummy = e
		else:
			e.queue_free()
	await wait(0.3)
	var max_hp: int = p.get("max_hp")
	var sword: int = 29 # FOR 12 × 1,5 + DES 11 (golpe leve da espada no começo)

	# 1) cura: 30% da vida, em ~0,9 s
	p.set("current_hp", 100)
	var shards: int = amber.get("current_shards")
	await press(&"heal")
	await wait(0.7)
	check(int(p.get("current_hp")) == 100, "aos 0,7 s ainda não curou (leva 0,9 s)")
	await wait(0.5)
	var healed := int(p.get("current_hp")) - 100
	check(healed == roundi(max_hp * 0.3), "cura 30%% da vida máxima: %d (vida %d)" % [healed, max_hp])
	check(int(amber.get("current_shards")) == shards - 1, "gastou uma lasca")
	await wait(0.4)

	# 2) golpe de espada num inimigo enche a carga; no boneco, não
	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	oco.set("max_hp", 99999)
	current_scene.add_child(oco)
	oco.set_physics_process(false) # parado: só um alvo
	oco.set("current_hp", 99999)
	p.set("facing_direction", 1)
	oco.global_position = p.global_position + Vector2(40, 0)
	if dummy != null:
		dummy.global_position = p.global_position + Vector2(-400, 0)
	await wait(0.3)
	await press(&"attack")
	await wait(0.6)
	check(is_equal_approx(float(amber.get("charge")), float(sword)), "golpe no Oco: carga = %d (dano do golpe; tem %.1f)" % [sword, float(amber.get("charge"))])
	var gauge: Control = current_scene.find_child("AmberChargeGauge", true, false)
	if gauge == null:
		gauge = root.find_child("AmberChargeGauge", true, false)
	check(gauge != null and gauge.modulate.a > 0.5 and absf(float(gauge.get("ratio")) - sword / (15.0 * sword)) < 0.01,
		"HUD: o tubo da carga aparece e mostra 1/15")
	if dummy != null:
		oco.global_position = p.global_position + Vector2(-400, 0)
		dummy.global_position = p.global_position + Vector2(40, 0)
		await wait(0.2)
		var before: float = amber.get("charge")
		await press(&"attack")
		await wait(0.6)
		check(is_equal_approx(float(amber.get("charge")), before), "golpe no boneco de treino não enche")
		dummy.global_position = p.global_position + Vector2(-400, 0)
		oco.global_position = p.global_position + Vector2(40, 0)
		await wait(0.2)

	# 3) magia conta metade
	var before_magic: float = amber.get("charge")
	var oco_hp: int = oco.get("current_hp")
	p.call("_set_mana", int(p.get("max_mana")))
	oco.global_position = p.global_position + Vector2(120, -10)
	await wait(0.2)
	await press(&"cast_spell")
	await wait(0.8)
	var spell_dmg := oco_hp - int(oco.get("current_hp"))
	check(spell_dmg > 0 and is_equal_approx(float(amber.get("charge")) - before_magic, spell_dmg * 0.5),
		"magia: conta metade (%d de dano, +%.1f)" % [spell_dmg, float(amber.get("charge")) - before_magic])

	# 4) parry: bônus de um golpe leve
	var before_parry: float = amber.get("charge")
	(p.get("parry") as Object).emit_signal("succeeded", oco)
	check(is_equal_approx(float(amber.get("charge")) - before_parry, float(sword)), "parry: +1 golpe leve de carga")

	# 5) 15 golpes leves = 1 lasca
	var count: int = amber.get("current_shards")
	var recharged := [0]
	amber.connect("shard_recharged", func() -> void: recharged[0] += 1)
	var needed: float = amber.call("charge_needed")
	check(is_equal_approx(needed, 15.0 * sword), "uma lasca pede 15 golpes leves (%.0f de dano)" % needed)
	var rest: float = needed - float(amber.get("charge"))
	amber.call("add_charge", rest + 5.0)
	check(int(amber.get("current_shards")) == count + 1 and recharged[0] == 1, "encheu: a lasca volta (%d → %d)" % [count, int(amber.get("current_shards"))])
	check(int(amber.get("current_shards")) == int(amber.get("max_shards")) and is_equal_approx(float(amber.get("charge")), 0.0),
		"com as lascas cheias a sobra some")
	amber.call("add_charge", 100.0)
	check(is_equal_approx(float(amber.get("charge")), 0.0), "lascas cheias: bater não acumula")
	check(gauge == null or gauge.modulate.a < 0.5, "HUD: sem lasca gasta, o tubo some")

	# 6) troca de sala leva a carga; descansar zera
	amber.call("set_current_shards", 1)
	amber.call("add_charge", 100.0)
	var data: Dictionary = gm.call("_player_data", p, true)
	check(is_equal_approx(float((data["vitals"] as Dictionary).get("amber_charge", -1.0)), 100.0), "a carga vai nos dados da troca de sala")
	amber.call("set_charge", 0.0)
	gm.call("_apply_player_data", p, data)
	check(is_equal_approx(float(amber.get("charge")), 100.0), "e volta na sala nova")
	p.call("rest")
	check(is_equal_approx(float(amber.get("charge")), 0.0) and int(amber.get("current_shards")) == int(amber.get("max_shards")),
		"descansar enche as lascas e zera a carga")

	print("FALHAS: %d" % fails)
	quit(fails)
