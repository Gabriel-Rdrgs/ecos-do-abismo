extends SceneTree

## Teste automático do Cálamo, o Cartógrafo (scenes/npc/calamo.tscn).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/calamo_check.gd
## Confere: ele aparece na banca da praça do Santuário; no 1º encontro está desenhando e leva um susto
## quando o player chega perto (marca "calamo_met", que vai para o save); já conhecido, espera em pé e
## gesticula com o player perto.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	var calamo := _calamo()
	check(calamo != null, "o Cálamo está na banca da praça")
	if calamo == null:
		return _end()
	var player: Node2D = current_scene.get_node("Player")
	check(calamo.get("anim") == "desenhando", "1º encontro: sentado desenhando")
	player.global_position = calamo.global_position + Vector2(-40, -20)
	await create_timer(0.3).timeout
	check(calamo.get("anim") == "susto", "o player chega perto: ele leva um susto")
	check(gm.call("has_flag", "calamo_met"), "o encontro fica marcado")
	await create_timer(1.0).timeout
	check(calamo.get("_frame") == 2, "e fica em pé, abraçado na prancheta")
	var data: Dictionary = gm.call("_build_save_data", player)
	check((data.get("story_flags", []) as Array).has("calamo_met"), "o encontro vai para o save")

	# volta à sala: já conhecido, espera em pé
	change_scene_to_file(PRACA)
	await create_timer(0.6).timeout
	calamo = _calamo()
	check(calamo.get("anim") == "falando" and calamo.get("_frame") == 0, "já conhecido: em pé, parado")
	player = current_scene.get_node("Player")
	player.global_position = calamo.global_position + Vector2(-40, -20)
	await create_timer(1.2).timeout
	check(calamo.get("_frame") > 0, "com o player perto, gesticula")
	_end()

func _calamo() -> Node2D:
	var found := current_scene.find_children("Calamo", "", true, false)
	return found[0] as Node2D if not found.is_empty() else null

func _end() -> void:
	print("FALHAS: %d" % fails)
	quit(fails)
