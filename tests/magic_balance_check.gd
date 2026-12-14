extends SceneTree

## Teste automático do equilíbrio da magia (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/magic_balance_check.gd
## Confere: mana máxima pela fórmula, custo do Dardo de Eco, quantos disparos cabem na mana cheia
## (com a tecla de verdade, respeitando o intervalo entre magias) e o alcance dos projéteis.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	await _check_mana_and_casts()
	await _check_range("res://scenes/projectiles/eco_projectile.tscn", 280.0)
	await _check_range("res://scenes/projectiles/lanca_cristalina.tscn", 360.0)
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _check_mana_and_casts() -> void:
	change_scene_to_file("res://scenes/world/ruinas/ruinas_01_despertar.tscn")
	await wait(0.8)
	var p: Node = current_scene.get_node("Player")
	var stats = p.get("stats")
	var expected: int = 20 + (int(stats.intelligence) + int(stats.faith)) * 4
	check(int(p.get("max_mana")) == expected, "mana máxima = 20 + (INT + FÉ) x 4 = %d (%d)" % [expected, p.get("max_mana")])
	var cost: int = int(p.get("memories").active_spell().mana_cost)
	check(cost == 24, "Dardo de Eco custa 24 (%d)" % cost)
	var casts := 0
	for i in 10:
		var before: int = int(p.get("current_mana"))
		Input.action_press("cast_spell")
		await physics_frame
		await physics_frame
		Input.action_release("cast_spell")
		await wait(0.6) # mais que o intervalo entre magias (0,5 s)
		if int(p.get("current_mana")) < before:
			casts += 1
		p.call("_set_stamina", p.get("max_stamina")) # só a mana limita aqui
	var by_formula: int = expected / cost
	check(casts == by_formula, "com a mana cheia saem %d dardos (%d)" % [by_formula, casts])

## Lança o projétil no vazio (longe do cenário) e mede quanto ele anda até sumir.
func _check_range(scene_path: String, expected: float) -> void:
	var projectile: Node2D = load(scene_path).instantiate()
	projectile.set("direction", 1)
	projectile.position = Vector2(0, -20000)
	current_scene.add_child(projectile)
	var start := projectile.global_position.x
	var last := start
	while is_instance_valid(projectile) and not projectile.is_queued_for_deletion():
		last = projectile.global_position.x
		await physics_frame
	var travelled := last - start
	check(absf(travelled - expected) < 20.0, "%s anda ~%d px (%d)" % [scene_path.get_file(), int(expected), int(travelled)])
