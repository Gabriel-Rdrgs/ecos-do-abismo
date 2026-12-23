extends SceneTree

## Registro de jogo (PlayLog): tempo por sala, mortes e lutas de chefe. Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/play_log_check.gd
## Confere: o relógio corre na sala e com o jogo pausado, e para sem comandos; morte e luta de chefe de verdade
## entram na conta; tudo volta igual do save; save antigo fica marcado como incompleto; o relatório é gravado e apagado.

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.play_log_check_bak"
const ARENA := "res://scenes/world/cavernas/cavernas_02_mina.tscn"
const ROOM := "res://scenes/world/ruinas/ruinas_01_despertar.tscn"

var fails := 0
var gm: Node
var sm: Node
var pl: Node

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SaveManager")
	pl = gm.get("play_log")
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	sm.set("current_slot", 1)
	gm.call("new_game")
	await _in_room()
	await _boss_fight()
	_save_and_report()
	_idle()
	sm.call("delete_save", 1)
	check(not FileAccess.file_exists(sm.call("report_path", 1)), "apagar o save apaga o relatório")
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout

func _in_room() -> void:
	check(float(pl.get("total")) == 0.0, "jogo novo: começa do zero")
	change_scene_to_file(ROOM)
	await _wait(1.0)
	var before: float = pl.get("total")
	check(before > 0.0 and pl.get("arrivals").has("Ruínas Cinzentas"), "o relógio corre na sala, e a área foi anotada")
	paused = true
	await _wait(0.5)
	paused = false
	check(float(pl.get("total")) > before + 0.3, "menu aberto também é tempo de jogo")
	before = pl.get("total")
	Engine.time_scale = 0.25
	await create_timer(0.5, true, false, true).timeout
	Engine.time_scale = 1.0
	check(float(pl.get("total")) > before + 0.35, "a câmera lenta não encurta o relógio")

func _boss_fight() -> void:
	change_scene_to_file(ARENA)
	await _wait(1.0)
	var boss: Node = current_scene.find_child("Lapidario*", true, false)
	boss.emit_signal(&"awakened")
	await _wait(0.4)
	(gm.call("current_player") as Node).call("take_damage", 99999)
	await _wait(0.2)
	var b: Dictionary = pl.get("bosses").get("Lapidário", {})
	check(b.get("attempts") == 1 and b.get("deaths") == 1 and float(b.get("time", 0.0)) > 0.2, "1ª luta: 1 tentativa, 1 morte (%s)" % str(b))
	var d: Array = pl.get("deaths")
	check(d.size() == 1 and d[0]["boss"] == "Lapidário" and d[0]["room"] == ARENA, "a morte guarda a sala e o chefe")
	check(pl.get("rooms")[ARENA]["deaths"] == 1, "a sala conta a morte")
	await _wait(3.5)
	change_scene_to_file(ARENA)
	await _wait(1.0)
	boss = current_scene.find_child("Lapidario*", true, false)
	boss.emit_signal(&"awakened")
	await _wait(0.2)
	boss.emit_signal(&"died")
	await _wait(0.2)
	b = pl.get("bosses")["Lapidário"]
	check(b["attempts"] == 2 and b["deaths"] == 1 and float(b["won_at"]) > 0.0, "2ª luta: vencido na 2ª tentativa (%s)" % str(b))
	var fought: float = b["time"]
	await _wait(0.3)
	check(is_equal_approx(fought, b["time"]), "vencido, o tempo de luta para")

func _save_and_report() -> void:
	gm.call("save_progress")
	var text := FileAccess.get_file_as_string(sm.call("report_path", 1))
	print(text)
	check(text.contains("Lapidário: 2 tentativas, 1 morte,") and text.contains("Mortes: 1") and not text.contains("INCOMPLETO"), "o relatório foi gravado ao lado do save")
	check(float(sm.call("slot_summary", 1)["play_time"]) > 1.0, "o cartão do save sabe o tempo")
	var data: Dictionary = sm.call("load_game", 1)
	var before := str(pl.call("report"))
	pl.call("reset")
	pl.call("from_dict", data["play_log"])
	check(str(pl.call("report")) == before, "volta igual do save")
	data.erase("play_log")
	gm.call("_reset_state")
	gm.call("_load_save_state", data)
	check(not pl.get("complete") and str(pl.call("report")).contains("INCOMPLETO"), "save antigo: abre, marcado como incompleto")

func _idle() -> void:
	pl.call("reset")
	pl.call("enter_room", ROOM)
	for i in 300:
		pl.call("tick", 1.0)
	check(is_equal_approx(pl.get("total"), 120.0), "sem comandos por 2 min, o relógio para (%s)" % str(pl.get("total")))
	pl.call("_input", InputEventKey.new())
	pl.call("tick", 1.0)
	check(is_equal_approx(pl.get("total"), 121.0), "um comando, e ele volta a correr")
	var noise := InputEventJoypadMotion.new()
	noise.axis_value = 0.1
	for i in 300:
		pl.call("_input", noise)
		pl.call("tick", 1.0)
	check(float(pl.get("total")) < 245.0, "o tremor do analógico não conta como comando")
	var lib: GDScript = load("res://scripts/systems/play_log.gd")
	check(lib.call("clock", 3725.0) == "1:02:05" and lib.call("short_clock", 3725.0) == "1h02" and lib.call("short_clock", 300.0) == "5 min", "formato do relógio")
