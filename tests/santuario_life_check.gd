extends SceneTree

## Teste automático da vida no ambiente do Santuário (só visual): velas e lampiões acesos (CandleFlames),
## mariposas (MothSwarm) e poeira nos fachos de luz (LightShaft.dust).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/santuario_life_check.gd
## Confere: a Fenda tem velas e lampião acesos, e a chama treme; as mariposas voam e se espalham quando o
## player chega perto; os fachos do Santuário têm poeira e os das Ruínas não; com a Liriel na Capela, as
## velas do altar ficam acesas.

const FENDA := "res://scenes/world/santuario/santuario_04_fenda.tscn"
const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const ESCADA := "res://scenes/world/santuario/santuario_01_escada.tscn"
const RUINAS := "res://scenes/world/ruinas/ruinas_00_leito.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(FENDA)
	await create_timer(0.5).timeout
	var flames := _all("candle_flames.gd")
	check(flames.size() >= 2, "Fenda: velas e lampião acesos (%d)" % flames.size())
	if not flames.is_empty():
		var f: Node = flames[0]
		var a: float = f.call("flicker", 0)
		await create_timer(0.13).timeout
		check(not is_equal_approx(a, float(f.call("flicker", 0))), "a chama treme")
	var swarms := _all("moth_swarm.gd")
	check(swarms.size() >= 2, "mariposas em volta das luzes (%d)" % swarms.size())
	if not swarms.is_empty():
		var m: Node2D = swarms[0]
		var p0: Vector2 = m.call("moth_position", 0)
		await create_timer(0.2).timeout
		check(p0 != m.call("moth_position", 0), "as mariposas voam")
		check(not m.call("is_scattered"), "longe do player, ficam perto da luz")
		var player: Node2D = current_scene.get_node("Player")
		player.global_position = m.global_position + Vector2(10, 20)
		await create_timer(0.5).timeout
		check(m.call("is_scattered"), "o player chega perto e elas se espalham")
		player.global_position = m.global_position + Vector2(800, 0)
		await create_timer(3.2).timeout
		check(not m.call("is_scattered"), "e depois voltam para a luz")

	change_scene_to_file(ESCADA)
	await create_timer(0.5).timeout
	var shafts := _all("light_shaft.gd")
	var dusty := shafts.filter(func(s: Node) -> bool: return s.get_node_or_null("Poeira") != null)
	check(not shafts.is_empty() and dusty.size() == shafts.size(), "Santuário: poeira nos fachos de luz (%d)" % dusty.size())

	change_scene_to_file(RUINAS)
	await create_timer(0.5).timeout
	var ruin_dust := _all("light_shaft.gd").filter(func(s: Node) -> bool: return s.get_node_or_null("Poeira") != null)
	check(ruin_dust.is_empty(), "Ruínas: fachos sem poeira (não mudaram)")

	change_scene_to_file(PRACA)
	await create_timer(0.5).timeout
	var altar := current_scene.find_children("VelasDoAltar", "", true, false)
	check(altar.size() == 1, "com a Liriel na Capela, as velas do altar acendem")
	print("FALHAS: %d" % fails)
	quit(fails)

func _all(script_file: String) -> Array[Node]:
	var out: Array[Node] = []
	for n: Node in current_scene.find_children("*", "", true, false):
		var s := n.get_script() as Script
		if s != null and s.resource_path.ends_with(script_file):
			out.append(n)
	return out
