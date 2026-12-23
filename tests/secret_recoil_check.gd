extends SceneTree

## Silêncio nos segredos (diretrizes HK, 10.4), recuo do golpe no ar (1.13) e a Alcova do Colosso (1.5 e 1.17).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/secret_recoil_check.gd
## Sem tipos do jogo (ver room_transition_check.gd).

const RUI := "res://scenes/world/ruinas/"
var fails := 0
var gm: Node
var audio: Node
var p: CharacterBody2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _open(scene: String) -> void:
	change_scene_to_file(scene)
	await wait(0.7)
	p = current_scene.get_node("Player")

func _run() -> void:
	gm = root.get_node("GameManager")
	audio = root.get_node("AudioManager")
	gm.call("new_game")
	await _hush()
	await _recoil()
	await _alcove()
	print("FALHAS: %d" % fails)
	quit(fails)

func _hush() -> void:
	# toda câmara secreta tem o silêncio dela
	var secrets := 0
	var missing: Array[String] = []
	for area in ["ruinas", "vila", "cavernas"]:
		for file in DirAccess.get_files_at("res://scenes/world/%s/" % area):
			if not file.ends_with(".tscn") or not file.split("_")[1].is_valid_int():
				continue
			var text := FileAccess.get_file_as_string("res://scenes/world/%s/%s" % [area, file])
			secrets += text.count("\nsecret_rect = Rect2i(")
	check(secrets >= 14, "câmaras secretas nas salas: %d" % secrets)
	await _open(RUI + "ruinas_02_escadaria.tscn")
	var zones := current_scene.find_children("Hush*", "Area2D", true, false)
	if zones.is_empty():
		missing.append("ruinas_02")
	check(missing.is_empty(), "a câmara da Escadaria tem a zona de silêncio")
	if zones.is_empty():
		return
	var zone := zones[0] as Node2D
	check(not bool(audio.call("is_music_hushed")), "fora do segredo a música toca")
	p.set_physics_process(false)
	p.global_position = zone.global_position
	await wait(0.3)
	check(bool(audio.call("is_music_hushed")), "dentro do segredo a música se cala")
	var id: StringName = audio.call("music_id")
	await wait(1.4)
	check(float(audio.get("_hush")) < 0.02, "some por inteiro")
	p.global_position += Vector2(-600, 0)
	await wait(0.3)
	check(not bool(audio.call("is_music_hushed")) and audio.call("music_id") == id, "na saída a mesma música volta")
	p.global_position = zone.global_position
	await wait(0.3)
	await _open(RUI + "ruinas_03_limiar.tscn")
	check(not bool(audio.call("is_music_hushed")), "trocar de sala lá de dentro também devolve a música")
	await wait(2.4)

## Golpe de lado num boneco parado no ar; devolve quanto o player andou na horizontal (sem apertar direção).
func _air_hit(on_floor: bool) -> float:
	var foe: Node2D = (load("res://scenes/enemy/EnemyDummy.tscn") as PackedScene).instantiate()
	current_scene.add_child(foe)
	foe.set_physics_process(false)
	if not on_floor:
		p.global_position.y -= 160.0
		p.velocity = Vector2.ZERO
	foe.global_position = p.global_position + Vector2(44.0 * int(p.get("facing_direction")), 20)
	await physics_frame
	await physics_frame
	var x := p.global_position.x
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await wait(0.4)
	var moved := (p.global_position.x - x) * int(p.get("facing_direction"))
	foe.queue_free()
	await wait(0.8)
	return moved

func _recoil() -> void:
	await _open("res://scenes/world/test_level.tscn")
	await wait(0.6)
	var ground := await _air_hit(true)
	check(absf(ground) < 1.0, "golpe no chão: não recua (%.1f px)" % ground)
	var air := await _air_hit(false)
	check(air < -5.0 and air > -20.0, "golpe no ar que acerta: recua um pouco (%.1f px)" % air)
	p.get_node("Combat").set("air_recoil_speed", 0.0)
	var off := await _air_hit(false)
	check(absf(off) < 1.0, "com 0 no Inspector, desliga (%.1f px)" % off)

func _alcove() -> void:
	await _open(RUI + "ruinas_04_salao.tscn")
	var lock := current_scene.get_node_or_null("TravaCristal")
	var prize := current_scene.get_node_or_null("Items/FragmentoDaAlcova") as Node2D
	check(lock != null and str(lock.get("kind")) == "cristal", "sala 4: o cristal grosso da Investida fecha a alcova")
	check(prize != null, "e o Fragmento de Memória está à vista lá dentro")
	if prize == null:
		return
	# a alcova é fechada: enchendo o ar a partir do prêmio não se chega à sala
	var terrain := current_scene.get_node("Terrain") as TileMapLayer
	var start := terrain.local_to_map(terrain.to_local(prize.global_position))
	var open: Array[Vector2i] = [start]
	var i := 0
	while i < open.size() and open.size() < 200:
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var c := open[i] + d
			if terrain.get_cell_source_id(c) == -1 and not open.has(c):
				open.append(c)
		i += 1
	check(open.size() == 15, "fechada por todos os lados (%d tiles de ar)" % open.size())
	check((current_scene.get_node("Items/FragmentoDeMemoria2") as Node2D).position.x > 2900.0, "o Fragmento da Garra continua com o número dele (saves)")
