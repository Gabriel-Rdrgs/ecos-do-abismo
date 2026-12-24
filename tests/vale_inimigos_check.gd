extends "res://tests/vale_route_check.gd"

## Os inimigos do Vale dos Colossos (inimigos_vale.md): Gralha de Cal, Carniceiro de Pedra, Seguidor e Eco de Colosso.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_inimigos_check.gd

const SCENES := ["vale_gralha", "vale_carniceiro", "vale_seguidor", "vale_eco_colosso"]

func _checks() -> void:
	await _enter_vale("vale_02_braco.tscn", "porta_dir")
	await _wait(0.3)
	p = current_scene.get_node("Player")
	_sheets()
	await _scavenger()
	await _memory()
	await _crows()
	await _crows_hear_the_run()

func _add(scene: String, at: Vector2) -> Node2D:
	var e: Node2D = load("res://scenes/enemy/%s.tscn" % scene).instantiate()
	e.position = at
	current_scene.get_node("Enemies").add_child(e)
	return e

func _clear() -> void:
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.free()
	await _tick()

func _full() -> int:
	p.set("current_hp", p.get("max_hp"))
	return int(p.get("current_hp"))

## Toda animação só usa quadros que existem na folha.
func _sheets() -> void:
	for scene: String in SCENES:
		var e := _add(scene, Vector2(mx(28), py(14) - 200.0))
		var sprite: Sprite2D = e.get_node("Visual/Sprite2D")
		var player: AnimationPlayer = e.get_node("Visual/AnimationPlayer")
		var image := sprite.texture.get_image()
		var cell := Vector2i(image.get_width() / sprite.hframes, image.get_height() / sprite.vframes)
		var empty := ""
		for anim_name in player.get_animation_list():
			var a := player.get_animation(anim_name)
			for k in a.track_get_key_count(0):
				var f := int(a.track_get_key_value(0, k))
				var region := Rect2i(Vector2i(f % sprite.hframes, f / sprite.hframes) * cell, cell)
				if f >= sprite.hframes * sprite.vframes or image.get_region(region).get_used_rect().size.x < 20:
					empty += " %s:%d" % [anim_name, f]
		check(empty == "", "%s: toda animação tem desenho%s" % [scene, empty])
		e.free()

func _wait_state(e: Node, prop: String, value: int, seconds: float) -> bool:
	for i in int(seconds * 60.0):
		if int(e.get(prop)) == value:
			return true
		await _tick()
	return false

func _scavenger() -> void:
	await _clear()
	await _put(30, 14)
	var e := _add("vale_carniceiro", Vector2(mx(25), py(14) - 26.0))
	var hp := _full()
	check(await _wait_state(e, "ai_state", 2, 4.0), "Carniceiro: nota, chega perto e avisa")
	# as três mordidas sem reagir (o jogador fica no lugar, sem invencibilidade)
	var log_: Array = []
	var last := -1
	var growl := 0.0
	for i in 240:
		p.global_position.x = e.global_position.x + 52.0 * float(e.get("facing_direction"))
		p.set("velocity", Vector2.ZERO)
		p.call("set_invulnerable", false) if p.has_method("set_invulnerable") else null
		await _tick()
		if bool(e.get("is_growling")):
			growl += 1.0 / 60.0
		var now := int(e.get("ai_state"))
		if now == 3 and last != 3:
			log_.append(int(e.get("bite")))
		last = now
		if now == 4 and not bool(e.get("is_growling")):
			break
	check(log_ == [0, 1, 2], "três mordidas, na ordem (%s)" % [log_])
	check(absf(growl - 0.7) < 0.12, "0,7 s rosnando antes da terceira (%.2f)" % growl)
	var lost := hp - int(p.get("current_hp"))
	check(lost in [84 + 120, 84 + 84 + 120], "dano 84, 84 e 120 (perdeu %d)" % lost)
	# parry
	var posture: Node = e.get_node("Posture")
	e.call("_start_windup")
	e.call("receive_parry")
	check(not bool(e.get("is_stunned")) and float(posture.get("current")) < 60.0, "aparar a primeira só tira postura (%s)" % posture.get("current"))
	posture.set("current", 60.0)
	e.set("bite", 2)
	e.call("_begin_bite")
	e.call("receive_parry")
	check(bool(e.get("is_stunned")), "aparar a terceira atordoa na hora")

func _memory() -> void:
	await _clear()
	await _put(30, 14)
	var e := _add("vale_eco_colosso", Vector2(mx(28), py(14) - 26.0))
	await _wait(1.5)
	check(int(e.get("state")) == 0, "Eco de Colosso: não ataca quem passa")
	var hp := _full()
	e.get_node("HurtBox").call("take_damage", 10, p.global_position, 5.0)
	check(await _wait_state(e, "state", 1, 1.0), "um golpe o acorda: ergue o punho")
	var t := 0.0
	while int(e.get("state")) == 1 and t < 2.0:
		if t > 0.3 and t < 0.33:
			e.get_node("HurtBox").call("take_damage", 5, p.global_position, 5.0)
		await _tick()
		t += 1.0 / 60.0
	check(absf(t - 0.9) < 0.1, "0,9 s de aviso, e golpe leve não interrompe (%.2f)" % t)
	await _wait(0.3)
	check(hp - int(p.get("current_hp")) == 133, "o braço tira 133 (%d)" % (hp - int(p.get("current_hp"))))
	# o tremor, para quem está longe do braço
	check(await _wait_state(e, "state", 0, 3.0), "volta ao gesto")
	await _put(33, 14)
	hp = _full()
	await _wait_state(e, "state", 2, 3.0)
	await _wait(1.0)
	check(hp - int(p.get("current_hp")) == 80, "o tremor corre no chão e tira 80 (%d)" % (hp - int(p.get("current_hp"))))
	await _put(52, 14)
	await _wait(3.0)
	check(int(e.get("state")) == 0 and not bool(e.get("awake")), "quem se afasta é esquecido")
	e.call("die_by_hazard")
	await _wait(1.0)
	check(is_instance_valid(e) and str(e.get_node("Visual/AnimationPlayer").get("current_animation")) == "death", "ao morrer, termina o gesto")

func _crows() -> void:
	await _clear()
	await _put(34, 14)
	_full()
	var flock: Array[Node2D] = []
	for i in 3:
		flock.append(_add("vale_gralha", Vector2(mx(30 + i), py(14) - 18.0)))
	check(flock.all(func(c: Node) -> bool: return bool(c.get("perched"))), "Gralhas: começam pousadas")
	check(flock[0].get_node_or_null("Posture") == null, "sem postura")
	p.get_node("HurtBox").set_deferred("monitorable", false)
	var warned: Array[float] = []
	var before := [0, 0, 0]
	var most := 0
	var t := 0.0
	for i in 420:
		await _tick()
		t += 1.0 / 60.0
		var diving := 0
		for j in 3:
			var now := int(flock[j].get("ai_state"))
			if now == 1 and before[j] != 1:
				warned.append(t)
			diving += int(now == 2)
			before[j] = now
		most = maxi(most, diving)
	p.get_node("HurtBox").set_deferred("monitorable", true)
	var gap := INF
	for i in range(1, warned.size()):
		gap = minf(gap, warned[i] - warned[i - 1])
	check(warned.size() >= 3, "veem o jogador e mergulham (%d avisos)" % warned.size())
	check(most == 1 and gap > 0.5, "nunca duas juntas (máximo %d, menor intervalo %.2f s)" % [most, gap])
	flock[0].call("die_by_hazard")
	await _wait(1.2)
	check(is_instance_valid(flock[0]) and str(flock[0].get_node("Visual/AnimationPlayer").get("assigned_animation")) == "crumble", "morta, cai e se quebra no chão")

func _crows_hear_the_run() -> void:
	await _enter_vale("vale_01_pe.tscn", "do_pantano")
	await _wait(0.4)
	p = current_scene.get_node("Player")
	await _clear()
	var print_: Node2D = current_scene.find_children("Pegada*", "", true, false)[0]
	p.global_position.x = print_.global_position.x - 400.0
	var perch := print_.global_position + Vector2(480.0, -200.0)
	var crow := _add("vale_gralha", perch)
	await _wait(0.3)
	check(bool(crow.get("perched")), "longe, continua pousada")
	print_.call("_call_run")
	await _wait(0.8)
	check(not bool(crow.get("perched")) and crow.global_position.y < perch.y - 30.0, "a pegada foi pisada: levanta voo antes de o gigante passar")
	await _wait(6.5)
	check(bool(crow.get("perched")) and crow.global_position.distance_to(perch) < 2.0, "e volta a pousar no mesmo lugar")
