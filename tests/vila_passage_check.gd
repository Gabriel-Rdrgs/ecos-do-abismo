extends SceneTree

## Teste automático da passagem Torre do Sino ↔ Vila Cerrada (aberta em 18/12, depois do merge da Vila).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vila_passage_check.gd
## Confere, andando de verdade (física e portas do jogo):
## - no andar da Vila (alto da Torre), andar para a esquerda leva à vila_01, na entrada da direita;
## - de lá, andar para a direita volta à Torre, no mesmo andar;
## - a 1ª entrada na Vila (área nova) marca `liriel_area_nova` só se a Cinza já foi entregue (Rito do Alívio).
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
const VILA_01 := "res://scenes/world/vila/vila_01_portoes.tscn"
## Um ponto do andar da Vila, perto da porta (fy(-49) = -1557: o chão; o player fica uns 30 px acima).
const NO_ANDAR_DA_VILA := Vector2(150, -1590)
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func walk(action: String, sec: float) -> void:
	Input.action_press(action)
	await wait(sec)
	Input.action_release(action)

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	gm.call("new_game")
	gm.call("set_flag", "liriel_cinza_entregue")
	change_scene_to_file(TORRE)
	await wait(1.0)
	var exit := current_scene.get_node_or_null("Exits/ParaEsquerda")
	check(exit != null and str(exit.get("target_scene")) == VILA_01 and str(exit.get("target_entry")) == "porta_dir",
		"a Torre tem a porta da esquerda para a vila_01 (entrada porta_dir)")
	(current_scene.get_node("Player") as Node2D).global_position = NO_ANDAR_DA_VILA
	await wait(0.5)
	await walk("move_left", 3.0)
	await wait(1.5)
	check(current_scene.scene_file_path == VILA_01, "andar para a esquerda no andar da Vila leva à Vila (%s)" % current_scene.scene_file_path)
	var p := current_scene.get_node("Player") as Node2D
	check(p.global_position.x > 2700.0, "chega pela porta da direita da vila_01 (x %.0f)" % p.global_position.x)
	check(bool(gm.call("has_flag", "liriel_area_nova")), "a Vila conta como área nova para o Rito do Alívio")
	await walk("move_right", 4.0)
	await wait(1.5)
	check(current_scene.scene_file_path == TORRE, "andar para a direita volta à Torre (%s)" % current_scene.scene_file_path)
	p = current_scene.get_node("Player") as Node2D
	check(p.global_position.y < -1500.0 and p.global_position.y > -1620.0,
		"volta no andar da Vila, no alto da Torre (y %.0f)" % p.global_position.y)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
