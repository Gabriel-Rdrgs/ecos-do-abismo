extends SceneTree

## Teste automático do Desafio do Sino (scripts/world/bell_challenge.gd), Torre do Santuário.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/bell_challenge_check.gd
## Confere: a 1ª badalada solta 3 ondas (uma de cada vez, só depois da anterior cair); os ecos do desafio
## não dão Eco; no fim, +recompensa e a marca no save; a 2ª badalada não solta mais nada.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(s: float) -> void:
	await create_timer(s).timeout

func _initialize() -> void:
	_run.call_deferred()

func _spawned() -> Array[Node]:
	var list: Array[Node] = []
	for e: Node in current_scene.get_node("Enemies").get_children():
		if String(e.name).begins_with("EcoDoSino") and not e.get("is_dead"):
			list.append(e)
	return list

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(TORRE)
	await wait(0.6)
	var ch := current_scene.get_node_or_null("DesafioDoSino")
	check(ch != null, "a Torre tem o Desafio do Sino")
	if ch == null:
		return _end()
	var ring := ch.get_node_or_null(ch.get("bell_path"))
	check(ring != null and ring.has_signal("rang"), "ligado ao sino grande")
	var p := current_scene.get_node("Player")
	var eco0: int = p.get("eco")
	ring.call("ring")
	check(ch.get("running"), "a 1ª badalada começa o desafio")
	await wait(float(ch.get("first_delay")) + 0.3)
	var sizes: Array[int] = []
	for w in 3:
		var foes := _spawned()
		sizes.append(foes.size())
		check(foes.size() > 0 and int(ch.get("wave")) == w, "onda %d: %d ecos" % [w + 1, foes.size()])
		ring.call("ring") # tocar de novo no meio não muda nada
		for e: Node in foes:
			var ep: Vector2 = (e as Node2D).global_position
			check(ep.y < -1800.0 and ep.x > 0.0 and ep.x < 1600.0, "  %s surge na câmara do sino (%v)" % [e.name, ep])
			e.call("die_by_hazard")
		await wait(float(ch.get("wave_gap")) + 0.4)
	check(sizes == [2, 3, 4], "ondas de 2, 3 e 4 (%s)" % [sizes])
	check(not ch.get("running"), "o desafio acabou")
	check(gm.call("has_flag", "desafio_sino_concluido"), "a marca vai para o save")
	check(int(p.get("eco")) - eco0 == int(ch.get("reward")),
		"só a recompensa conta: +%d Eco (esperado %d)" % [int(p.get("eco")) - eco0, int(ch.get("reward"))])
	ring.call("ring")
	await wait(float(ch.get("first_delay")) + 0.5)
	check(not ch.get("running") and _spawned().is_empty(), "a 2ª vez o sino só toca (não é farm)")
	_end()

func _end() -> void:
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
