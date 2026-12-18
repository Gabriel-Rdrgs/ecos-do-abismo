extends SceneTree
## Ventania da Vila (VilaWindGust): a rajada começa sozinha, solta pó/areia/nuvem, acaba e agenda a próxima.
## Também confere que só as salas abertas têm ventania e que a neblina da Vila está reduzida.
## godot --headless --path . -s res://tests/vila_wind_check.gd

var fails := 0

func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FALHOU ") + msg)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var front: Node = (load("res://scenes/world/vila/vila_foreground.tscn") as PackedScene).instantiate()
	root.add_child(front)
	var gust: Node = front.get_node_or_null("Ventania")
	check(gust != null, "a frente das salas abertas tem a Ventania")
	if gust != null:
		gust.set("duration", 0.3)
		gust.set("gap_min", 0.5)
		gust.set("gap_max", 0.5)
		(gust.get("_next") as Timer).start(0.2)
		var started := [false]
		var ended := [false]
		gust.connect("gust_started", func() -> void: started[0] = true)
		gust.connect("gust_ended", func() -> void: ended[0] = true)
		await create_timer(0.35).timeout
		check(started[0] and gust.call("is_gusting"), "a rajada começa sozinha (Timer)")
		var emitting := 0
		for c: Node in gust.get_children():
			if c is CPUParticles2D and (c as CPUParticles2D).emitting:
				emitting += 1
		check(emitting == 3, "durante a rajada, pó, areia e nuvem saem juntos (%d)" % emitting)
		await create_timer(0.4).timeout
		check(ended[0] and not gust.call("is_gusting"), "a rajada acaba depois de `duration`")
		check(not (gust.get("_next") as Timer).is_stopped(), "e a próxima já fica agendada")
	check(float(front.get("fog_amount")) <= 0.5, "neblina da frente reduzida (%.2f)" % float(front.get("fog_amount")))
	front.queue_free()
	for scene in ["vila_capela_foreground", "vila_porao_foreground"]:
		var inside: Node = (load("res://scenes/world/vila/%s.tscn" % scene) as PackedScene).instantiate()
		check(inside.get_node_or_null("Ventania") == null, "%s: sem ventania (lugar fechado)" % scene)
		inside.free()
	for scene in ["vila_backdrop", "vila_capela_backdrop", "vila_porao_backdrop"]:
		var back: Node = (load("res://scenes/world/vila/%s.tscn" % scene) as PackedScene).instantiate()
		check(float(back.get("fog_amount")) <= 0.5, "%s: neblina reduzida (%.2f)" % [scene, float(back.get("fog_amount"))])
		back.free()
	print("FALHAS: %d" % fails)
	quit(fails)
