extends SceneTree

## Teste automático das marcas da Lira (roteiro_subtexto.md, 3.8, arco do Cálamo, etapas 1 e 2).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/lira_marks_check.gd
## Confere:
## - a 1ª marca está na sala 9 das Ruínas e a 2ª no fundo da Fenda Leste (Santuário); "Olhar" marca a história;
## - na Fenda, a zona da marca não encosta na da lápide (as duas usam E);
## - o Cálamo só fala da 1ª marca depois do aprofundamento E da marca achada; a 2ª só depois da 1ª;
## - as anotações das marcas no mapa dele só aparecem depois da conversa;
## - achar a marca antes do arco não perde nada: a conversa vem quando o aprofundamento é ouvido.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const SALA9 := "res://scenes/world/ruinas/ruinas_09_visao.tscn"
const FENDA := "res://scenes/world/santuario/santuario_04_fenda.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	gm.call("new_game")
	var talks: Resource = load("res://scripts/systems/npc_talks.gd").call("find", "calamo")
	var maps: GDScript = load("res://scripts/systems/cartographer_maps.gd")

	# --- 1ª marca, achada ANTES do arco (o jogador passa pela sala 9 no fim das Ruínas) ---
	change_scene_to_file(SALA9)
	await wait(0.8)
	var mark1 := current_scene.find_child("MarcaDaLira", true, false)
	check(mark1 != null and mark1.get("flag_id") == "lira_marca_1", "sala 9: a 1ª marca da Lira")
	if mark1 != null:
		mark1.call("look")
		check(gm.call("has_flag", "lira_marca_1"), "Olhar a marca: marca a história")

	for i in [1, 2, 3]:
		gm.call("set_flag", "calamo_conversa_%d" % i)
	gm.call("set_flag", "guardiao_vencido")
	check(talks.call("next") == "calamo_fase1_1", "achada a marca, o aprofundamento ainda vem antes")
	talks.call("heard", "calamo_fase1_1")
	check(talks.call("next") != "calamo_marca_1", "só uma conversa do aprofundamento: a marca espera")
	talks.call("heard", "calamo_fase1_2")
	check(talks.call("next") == "calamo_marca_1", "aprofundamento ouvido + marca achada: o Cálamo fala da 1ª marca")

	gm.call("set_flag", "mapa_ruinas")
	gm.call("set_flag", "mapa_santuario")
	check(not _has_note(maps, "Ela passou daqui."), "antes da conversa, a nota da marca não está no mapa")
	talks.call("heard", "calamo_marca_1")
	check(_has_note(maps, "Ela passou daqui."), "depois da conversa, a 1ª marca está no mapa dele")

	# --- 2ª marca ---
	check(talks.call("next") != "calamo_marca_2", "sem a 2ª marca, nada da Fenda")
	change_scene_to_file(FENDA)
	await wait(0.8)
	var mark2 := current_scene.find_child("MarcaDaLira", true, false) as Node2D
	check(mark2 != null and mark2.get("flag_id") == "lira_marca_2", "Fenda: a 2ª marca da Lira")
	var stone := current_scene.find_child("Lapide_estela_fenda", true, false) as Node2D
	if mark2 != null and stone != null:
		var mark_left: float = mark2.global_position.x - float(mark2.get("zone_width")) / 2.0
		check(mark_left > stone.global_position.x + 36.0, "a zona da marca não encosta na da lápide (%.0f > %.0f)" % [mark_left, stone.global_position.x + 36.0])
	if mark2 != null:
		mark2.call("look")
	check(talks.call("next") == "calamo_marca_2", "a 2ª marca achada: o Cálamo fala da Fenda")
	talks.call("heard", "calamo_marca_2")
	check(_has_note(maps, "Ela foi mais um pouco."), "a 2ª marca está no mapa dele")
	for id in ["calamo_marca_1", "calamo_marca_2"]:
		check(ResourceLoader.exists("res://data/dialog/%s.tres" % id), "a conversa %s existe" % id)

	print("FALHAS: %d" % fails)
	quit(fails)

func _has_note(maps: GDScript, start: String) -> bool:
	for n: Dictionary in maps.call("notes"):
		if str(n["text"]).begins_with(start):
			return true
	return false
