extends SceneTree

## Teste automático das lajes penduradas (`HangingSlab`), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/hanging_slab_check.gd
## Usa o Salão dos Colossos (Área 4): a laje 1 de duas correntes (colunas 10-14, linha -6) e a de uma
## corrente (colunas 18-20, linha -5). Confere: correntes presas no teto; a fixa afunda e segura o player;
## a de uma corrente vira, derruba e volta. Sem tipos do jogo (ver room_transition_check.gd).

const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout

func fy(r: float) -> float: return 11.0 + 32.0 * r
func py(r: float) -> float: return fy(r) - 28.0

func _initialize() -> void:
	_run.call_deferred()

## A laje cuja origem (meio do topo) está na linha `r` e entre as colunas c0..c1.
func _slab_at(r: int, c0: int, c1: int) -> Node2D:
	for s: Node in current_scene.get_node("Slabs").get_children():
		var n := s as Node2D
		if absf(n.position.y - fy(r)) < 1.0 and n.position.x > c0 * 32.0 and n.position.x < (c1 + 1) * 32.0:
			return n
	return null

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	change_scene_to_file("res://scenes/world/ruinas/ruinas_04_salao.tscn")
	await wait(0.6)
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var p: CharacterBody2D = current_scene.get_node("Player")

	var fixed := _slab_at(-6, 10, 14)
	var tippy := _slab_at(-5, 18, 20)
	check(fixed != null and int(fixed.get("chain_count")) == 2 and int(fixed.get("width_tiles")) == 5,
		"gerador: '=====' vira laje de 2 correntes e 5 de largura")
	check(tippy != null and int(tippy.get("chain_count")) == 1 and int(tippy.get("width_tiles")) == 3,
		"gerador: '~~~' vira laje de 1 corrente e 3 de largura")
	if fixed == null or tippy == null:
		_finish(had_save)
		return
	# a laje 3 (colunas 23-27) não tem nada em cima: as correntes vão até o teto (linhas -20..-19, acaba em fy(-18))
	var third := _slab_at(-7, 23, 27)
	var ceiling := fy(-18) - third.global_position.y
	var tops: Array = third.get("_chain_tops")
	check(tops.size() == 2 and absf(float(tops[0]) - ceiling) < 2.0 and absf(float(tops[1]) - ceiling) < 2.0,
		"correntes presas no teto (%s, esperado %.0f)" % [tops, ceiling])
	# a laje 1 fica sob a laje comprida da memória: as correntes se prendem nela
	var tops1: Array = fixed.get("_chain_tops")
	check(tops1.size() == 2 and float(tops1[0]) > -300.0, "correntes presas na viga de cima (%s)" % [tops1])

	# 1) duas correntes: afunda ao receber o player e o segura
	var pivot: Node2D = fixed.get_node("Pivot")
	p.global_position = Vector2(fixed.global_position.x, py(-6) - 120.0)
	p.velocity = Vector2.ZERO
	var max_dip := 0.0
	for i in 60:
		await physics_frame
		max_dip = maxf(max_dip, pivot.position.y)
	check(max_dip > 1.5, "laje fixa: afunda ao pousar (%.1f px)" % max_dip)
	await wait(1.0)
	check(p.is_on_floor() and absf(p.global_position.y - py(-6)) < 2.0 and is_zero_approx(pivot.position.y),
		"laje fixa: segura o player e volta ao lugar (%s)" % p.global_position)

	# 2) uma corrente: pousa, treme, vira e derruba; depois volta
	var tpivot: Node2D = tippy.get_node("Pivot")
	p.global_position = Vector2(tippy.global_position.x + 20.0, py(-5) - 60.0)
	p.velocity = Vector2.ZERO
	await wait(0.4)
	check(p.is_on_floor() and absf(p.global_position.y - py(-5)) < 3.0, "laje instável: dá para pousar")
	check(absf(tpivot.rotation) < 0.01, "laje instável: ainda não virou (aviso de %.2f s)" % float(tippy.get("tip_delay")))
	await wait(0.8)
	check(tpivot.rotation > 0.8, "laje instável: vira para o lado do player (%.2f rad)" % tpivot.rotation)
	await wait(0.4)
	check(p.global_position.y > py(-5) + 80.0, "laje instável: o player cai (%s)" % p.global_position)
	await wait(2.6)
	check(absf(tpivot.rotation) < 0.01, "laje instável: volta ao lugar")
	var shape: CollisionShape2D = tippy.get_node("Pivot/Body").get_child(0)
	check(not shape.disabled, "laje instável: volta a ser sólida")
	_finish(had_save)

func _finish(had_save: bool) -> void:
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)
