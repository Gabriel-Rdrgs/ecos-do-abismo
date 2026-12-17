extends SceneTree

## Teste automático dos sinos que tocam (BellRing, scripts/world/bell_ring.gd).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/bell_check.gd
## Confere: na Fenda, o sino caído treme e toca quando o player o golpeia de lado (sem curar, sem dar Eco,
## sem o som de pedra), e volta ao lugar; o golpe para baixo quica nele (pogo). Na Torre, a sineta e o sino
## grande balançam para o lado contrário do golpe e param na posição de descanso.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const FENDA := "res://scenes/world/santuario/santuario_04_fenda.tscn"
const TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(s: float) -> void:
	await create_timer(s).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(FENDA)
	await wait(0.6)
	var rings := _rings()
	check(rings.size() == 1, "Fenda: o sino caído toca quando acertado (%d)" % rings.size())
	if rings.is_empty():
		return _end()
	var ring: Node = rings[0]
	var bell: Node2D = ring.get_parent()
	var rest := bell.position
	p = current_scene.get_node("Player")
	var eco_before: int = p.get("eco")
	var rang := [0]
	ring.connect("rang", func() -> void: rang[0] += 1)
	# golpe de lado: o player em pé no chão, à esquerda, virado para o sino
	p.global_position = bell.global_position + Vector2(-34, -4)
	await wait(0.4)
	p.set("facing_direction", 1)
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await wait(0.08)
	check(rang[0] == 1, "a espada acerta o sino e ele toca")
	check(_playing("sino_caido") and not _playing("hit_stone"), "toca o som do sino (e não o de pedra)")
	check(bell.position != rest or ring.call("is_moving"), "o sino treme")
	await wait(0.6)
	check(bell.position == rest, "e volta ao lugar")
	check(p.get("eco") == eco_before, "não dá Eco nem conta como inimigo")
	# pogo: de cima, golpe para baixo
	var bounced := [false]
	p.get_node("Combat").connect("pogo_bounced", func(_pt: Vector2, _pr: bool) -> void: bounced[0] = true)
	await wait(0.5)
	p.global_position = bell.global_position + Vector2(0, -70)
	p.set("velocity", Vector2(0, 100))
	await physics_frame
	await physics_frame
	Input.action_press("move_down")
	Input.action_press("attack")
	await physics_frame
	await physics_frame
	Input.action_release("attack")
	await wait(0.2)
	Input.action_release("move_down")
	check(bounced[0] and rang[0] == 2, "o golpe para baixo quica no sino (e ele toca de novo)")

	change_scene_to_file(TORRE)
	await wait(0.6)
	rings = _rings()
	check(rings.size() == 2, "Torre: a sineta e o sino grande tocam (%d)" % rings.size())
	for r: Node in rings:
		var b: Node2D = r.get_parent()
		var hb: Area2D = b.get_node("HurtBox")
		check(hb.collision_layer == 8 and hb.is_in_group(&"pogo_obstacle"), "%s: acerto de espada e magia (Layer 8)" % b.name)
		hb.call("take_damage", 10, b.global_position + Vector2(-50, 0)) # golpe vindo da esquerda
		await wait(0.25)
		check(b.rotation < 0.0, "%s: balança para o lado contrário do golpe (%.2f rad)" % [b.name, b.rotation])
		await wait(9.0)
		check(is_equal_approx(b.rotation, 0.0) and not r.call("is_moving"), "%s: e para em repouso" % b.name)
	_end()

func _rings() -> Array[Node]:
	var out: Array[Node] = []
	for n: Node in current_scene.find_children("BellRing", "", true, false):
		out.append(n)
	return out

func _playing(file_prefix: String) -> bool:
	for n: Node in root.get_node("AudioManager").get_children():
		if n is AudioStreamPlayer2D and n.playing and n.stream != null and n.stream.resource_path.get_file().begins_with(file_prefix):
			return true
	return false

func _end() -> void:
	print("FALHAS: %d" % fails)
	quit(fails)
