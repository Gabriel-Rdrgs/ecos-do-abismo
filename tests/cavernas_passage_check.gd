extends SceneTree

## Teste automático da passagem Fenda Leste (Santuário S4) ↔ Galeria das Cavernas (K1), aberta em 19/12,
## depois do merge das Cavernas.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_passage_check.gd
## Confere, andando de verdade (física e portas do jogo):
## - no chão da Fenda, depois do vão, andar para a direita leva à cavernas_01, na entrada da esquerda;
## - de lá, andar para a esquerda volta à Fenda, perto da porta da direita;
## - a 1ª entrada nas Cavernas (área nova) marca `liriel_area_nova` se a Cinza já foi entregue (Rito do Alívio).
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const FENDA := "res://scenes/world/santuario/santuario_04_fenda.tscn"
const GALERIA := "res://scenes/world/cavernas/cavernas_01_galeria.tscn"
## Um ponto do chão da Fenda, depois do vão (fy(8) = 267: o chão; o player fica uns 30 px acima).
const DEPOIS_DO_VAO := Vector2(2880, 235)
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
	change_scene_to_file(FENDA)
	await wait(1.0)
	var exit := current_scene.get_node_or_null("Exits/ParaDireita")
	check(exit != null and str(exit.get("target_scene")) == GALERIA and str(exit.get("target_entry")) == "porta_esq",
		"a Fenda tem a porta da direita para a cavernas_01 (entrada porta_esq)")
	(current_scene.get_node("Player") as Node2D).global_position = DEPOIS_DO_VAO
	await wait(0.5)
	await walk("move_right", 3.0)
	await wait(1.5)
	check(current_scene.scene_file_path == GALERIA, "andar para a direita na Fenda leva às Cavernas (%s)" % current_scene.scene_file_path)
	var p := current_scene.get_node("Player") as Node2D
	check(p.global_position.x < 400.0, "chega pela porta da esquerda da cavernas_01 (x %.0f)" % p.global_position.x)
	check(bool(gm.call("has_flag", "liriel_area_nova")), "as Cavernas contam como área nova para o Rito do Alívio")
	await walk("move_left", 3.0)
	await wait(1.5)
	check(current_scene.scene_file_path == FENDA, "andar para a esquerda volta à Fenda (%s)" % current_scene.scene_file_path)
	p = current_scene.get_node("Player") as Node2D
	check(p.global_position.x > 2700.0 and p.global_position.y < 300.0,
		"volta pela porta da direita da Fenda, no chão (%.0f, %.0f)" % [p.global_position.x, p.global_position.y])
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
