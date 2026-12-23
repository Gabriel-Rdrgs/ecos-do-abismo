extends "res://tests/santuario_route_check.gd"

## Teste automático do resto da família mágica (diretrizes HK, seção 13): Fôlego Arcano, Coração de Eco, Promessa do
## Parry, Sede Voraz e Eco Transbordante.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/magic_family_check.gd
## Confere os números de cada uma, que a Sede Voraz não soma com a Sede da Lâmina, e os lugares, com teclas
## simuladas: K6 (vigas + pulo com dash até o nicho; sem dash não chega), K8 (parede rachada) e a loja do Cálamo da Vila.

const CAV := "res://scenes/world/cavernas/"
const ALL: Array[String] = ["folego_arcano", "coracao_de_eco", "promessa_do_parry", "sede_voraz", "eco_transbordante",
	"sede_da_lamina"]
var mem: Node

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").call("new_game")
	change_scene_to_file("res://scenes/world/test_level.tscn")
	await _wait(1.0)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	mem = p.get("memories")
	for id in ALL:
		mem.call("learn", id)
	await _breath()
	await _heart()
	await _parry()
	await _voracious()
	await _overflow()
	await _heart_place()
	await _breath_place()
	_shop()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Só estas relíquias (e o Dardo, sempre) equipadas.
func _only(ids: Array[String]) -> void:
	for id: String in (mem.get("equipped") as Array).duplicate():
		if id != "dardo_de_eco":
			mem.call("unequip", id)
	for id in ids:
		check(mem.call("equip", id), "equipa %s" % id)

func _enemy(offset: float) -> Node2D:
	var e: Node2D = (load("res://scenes/enemy/enemy_basic.tscn") as PackedScene).instantiate()
	e.set("max_hp", 99999)
	current_scene.add_child(e)
	e.set_physics_process(false)
	e.global_position = (p as Node2D).global_position + Vector2(offset, 0)
	return e

func _press(action: StringName, sec: float) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
	await _wait(sec)

## Conjura o Dardo num inimigo; devolve o dano que ele fez.
func _cast() -> int:
	var e := _enemy(120.0)
	await physics_frame
	await physics_frame
	var hp := int(e.get("current_hp"))
	p.call("_set_mana", 100)
	p.get("magic").call("try_cast_spell")
	await _wait(1.0)
	var dealt := hp - int(e.get("current_hp"))
	e.queue_free()
	await physics_frame
	return dealt

## Um golpe leve num inimigo a `offset` px; devolve o dano dele.
func _hit(offset: float) -> int:
	var e := _enemy(offset)
	await physics_frame
	await physics_frame
	var hp := int(e.get("current_hp"))
	p.call("_set_stamina", 100.0)
	await _press(&"attack", 0.9)
	var dealt := hp - int(e.get("current_hp"))
	e.queue_free()
	await physics_frame
	return dealt

func _breath() -> void:
	_only([])
	p.call("_set_mana", 100)
	p.call("_set_stamina", 0.0)
	p.get("magic").call("try_cast_spell")
	check(int(p.get("current_mana")) == int(p.get("max_mana")), "sem o Fôlego: sem stamina a magia não sai")
	_only(["folego_arcano"])
	var before := int(p.get("current_mana"))
	p.call("_set_stamina", 0.0)
	p.get("magic").call("try_cast_spell")
	check(int(p.get("current_mana")) == before - 24, "Fôlego Arcano: sai com a stamina zerada (e gasta a mana normal)")
	await _wait(1.0)

func _heart() -> void:
	mem.set("extra_slots", 2)
	_only([])
	var spell := await _cast()
	var melee := await _hit(45.0)
	_only(["coracao_de_eco"])
	var spell2 := await _cast()
	var melee2 := await _hit(45.0)
	check(spell > 0 and spell2 == roundi(spell * 1.3), "Coração de Eco: magia +30%% (%d -> %d)" % [spell, spell2])
	check(melee > 0 and melee2 == roundi(melee * 0.9), "Coração de Eco: golpe -10%% (%d -> %d)" % [melee, melee2])
	p.call("_set_mana", 100)
	p.get("magic").call("try_cast_spell")
	var bolt: Node2D = null
	for n: Node in current_scene.get_children():
		if "caster_stats" in n:
			bolt = n
	check(bolt != null and is_equal_approx(bolt.scale.x, 1.25), "Coração de Eco: projétil 25% maior")
	await _wait(1.0)

func _parry() -> void:
	_only(["promessa_do_parry"])
	for equipped: bool in [true, false]:
		if not equipped:
			_only([])
		p.call("_set_mana", 20)
		p.call("_set_stamina", 100.0)
		var e := _enemy(40.0)
		var parry: Node = p.get("parry")
		check(bool(parry.call("try_start")), "começa o parry")
		check(bool(parry.call("_try_deflect", e)), "apara o golpe")
		check(int(p.get("current_mana")) == (30 if equipped else 20), "Promessa do Parry %s: mana %d" % [
			"equipada" if equipped else "guardada", int(p.get("current_mana"))])
		e.queue_free()
		await _wait(1.0)

func _voracious() -> void:
	mem.set("extra_slots", 5)
	_only(["sede_voraz"])
	p.call("_set_mana", 0)
	await _hit(45.0)
	check(int(p.get("current_mana")) == 7, "Sede Voraz: 7 de mana no golpe leve (%d)" % int(p.get("current_mana")))
	_only(["sede_voraz", "sede_da_lamina"])
	p.call("_set_mana", 0)
	await _hit(45.0)
	check(int(p.get("current_mana")) == 7, "com a Sede da Lâmina junto continua 7 (não somam)")

func _overflow() -> void:
	_only(["eco_transbordante"])
	p.call("_set_mana", int(p.get("max_mana")))
	var far := await _hit(125.0)
	p.call("_set_mana", int(p.get("max_mana")) - 1)
	check(far > 0 and await _hit(125.0) == 0, "Eco Transbordante: a onda acerta longe só com a mana cheia (%d)" % far)
	var melee := await _hit(45.0)
	p.call("_set_mana", int(p.get("max_mana")))
	var both := await _hit(45.0)
	check(far == roundi(melee * 0.35) and both >= melee, "a onda faz 35%% do golpe (%d de %d; juntos %d)" % [far, melee, both])

func _room(scene: String, c: float, floor_row: int, dash: bool) -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(CAV + scene)
	await _wait(0.8)
	p = current_scene.get_node("Player")
	mem = p.get("memories")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	if dash:
		p.get("abilities").call("unlock", &"dash")
	(p as Node2D).global_position = Vector2(32.0 * c, 11.0 + 32.0 * floor_row - 30.0)
	await _wait(0.4)

func _heart_place() -> void:
	await _room("cavernas_06_espelhos.tscn", 70, 14, true)
	await _route("K6", [
		["hop", "", 11, 69, 71, "viga 1"],
		["hop", "move_left", 8, 65, 67, "viga 2"],
		["hop", "move_right", 5, 69, 71, "viga 3"],
		["hop", "move_left", 3, 62, 65, "viga 4"],
		["miss", "move_left", 4, 50, 55, "só com o pulo não chega ao nicho"],
	])
	await _room("cavernas_06_espelhos.tscn", 64, 3, true)
	_release_all()
	await _wait(0.3)
	var pos: Vector2 = await _dash_left(63)
	check(_landed(pos, 4, 50, 55), "K6: pulo + dash chega ao nicho (%s)" % pos)
	Input.action_press(&"move_left")
	for i in 30:
		await _wait(0.1)
		if (mem.get("known") as Array).has("coracao_de_eco"):
			break
	Input.action_release(&"move_left")
	check((mem.get("known") as Array).has("coracao_de_eco"), "K6: pega o Coração de Eco")

## Da ponta da viga: pulo e, perto do alto, o dash.
func _dash_left(from: int) -> Vector2:
	Input.action_press(&"move_left")
	while (p as Node2D).global_position.x > 32.0 * from - 26.0:
		await physics_frame
	Input.action_press(&"jump")
	for i in 60:
		await physics_frame
		if i > 3 and (p as Node2D).get("velocity").y > -40.0:
			break
	Input.action_press(&"dash")
	for i in 20:
		await physics_frame
	Input.action_release(&"dash")
	await _until_floor()
	Input.action_release(&"jump")
	Input.action_release(&"move_left")
	return (p as Node2D).global_position

func _breath_place() -> void:
	await _room("cavernas_08_descida.tscn", 25, 25, false)
	Input.action_press(&"move_right")
	await _wait(0.6)
	check((p as Node2D).global_position.x < 32.0 * 28, "K8: a parede rachada fecha o nicho")
	Input.action_release(&"move_right")
	for i in 3:
		p.call("_set_stamina", 100.0)
		await _press(&"attack", 0.6)
	Input.action_press(&"move_right")
	for i in 30:
		await _wait(0.1)
		if (mem.get("known") as Array).has("folego_arcano"):
			break
	Input.action_release(&"move_right")
	check((mem.get("known") as Array).has("folego_arcano"), "K8: três golpes abrem e o Fôlego Arcano está lá")

func _shop() -> void:
	var found := false
	for item: Resource in load("res://data/shops/calamo_vila.tres").get("stock"):
		if item.get("item_id") == "promessa_do_parry":
			found = int(item.get("price")) == 400
	check(found, "Promessa do Parry: 400 de Eco no Cálamo da Vila")
