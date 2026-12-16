extends SceneTree

## Teste automático do elevador de uma viagem (MovingPlatform, elevador da Torre do Santuário, S5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/elevator_check.gd
## Confere: preso pela trava, subir nele não faz nada; destravado, subir nele basta para partir; ao chegar,
## não volta sozinho com o player em cima; descer e subir de novo faz voltar; o painel chama de longe.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file(TORRE)
	await create_timer(0.6).timeout
	var lift: Node2D = current_scene.get_node("ElevadorDaTorre")
	var player: CharacterBody2D = current_scene.get_node("Player")
	var top: Area2D = current_scene.get_node("PainelDeCima")
	var bottom: Area2D = current_scene.get_node("PainelDeBaixo")

	await _stand_on(player, lift)
	await create_timer(1.2).timeout
	check(int(lift.get("stop")) == 0 and not lift.get("is_moving"), "preso pela trava: subir nele não faz nada")

	await _step_off(player, lift)
	top.call("use") # destravar
	await create_timer(0.8).timeout
	await _stand_on(player, lift, 12)
	check(not lift.get("is_moving"), "não parte no mesmo instante (afunda e espera)")
	await _wait_arrival(lift)
	check(int(lift.get("stop")) == 1, "destravado: basta subir para ele descer")
	await create_timer(1.5).timeout
	check(int(lift.get("stop")) == 1 and not lift.get("is_moving"), "chegou com o player em cima: não volta sozinho")

	await _step_off(player, lift)
	await _stand_on(player, lift)
	await _wait_arrival(lift)
	check(int(lift.get("stop")) == 0, "sair e subir de novo: ele volta")

	await _step_off(player, lift)
	check(bottom.call("use"), "o painel de baixo chama o elevador")
	await _wait_arrival(lift)
	check(int(lift.get("stop")) == 1, "e ele vem")
	print("FALHAS: %d" % fails)
	quit(fails)

func _stand_on(player: CharacterBody2D, lift: Node2D, frames: int = 40) -> void:
	player.velocity = Vector2.ZERO
	player.global_position = lift.global_position + Vector2(0, -40)
	for i in frames:
		await physics_frame

func _step_off(player: CharacterBody2D, lift: Node2D) -> void:
	player.global_position = lift.global_position + Vector2(-140, -40)
	for i in 30:
		await physics_frame

func _wait_arrival(lift: Node2D) -> void:
	for i in 60:
		await physics_frame
	for i in 1200:
		if not lift.get("is_moving"):
			return
		await physics_frame
