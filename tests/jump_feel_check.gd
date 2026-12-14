extends SceneTree

## Teste automático da resposta do pulo (sem abrir o jogo).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/jump_feel_check.gd
## Confere: toque rápido = pulo curto; segurar = pulo inteiro (mesma altura de antes, ~108 px);
## buffer (apertar pouco antes de tocar o chão pula ao tocar); tempo de coiote (pula logo depois
## de sair da beirada); e soltar o espaço não corta o quique do pogo.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(0.8)
	p = current_scene.get_node("Player")
	await wait(0.3)
	check(p.is_on_floor(), "começa no chão")

	var tap: float = await _jump_height(2)
	var full: float = await _jump_height(60)
	print("     toque: %.0f px, segurando: %.0f px" % [tap, full])
	check(tap > 20.0 and tap < 55.0, "toque rápido = pulo curto (%.0f px)" % tap)
	check(full > 100.0 and full < 115.0, "segurando = pulo inteiro (%.0f px)" % full)
	var mid: float = await _jump_height(12)
	check(mid > tap + 10.0 and mid < full - 10.0, "segurar um pouco = altura do meio (%.0f px)" % mid)

	# buffer: aperta caindo, pouco antes de tocar o chão
	await _refill()
	var floor_y := p.global_position.y
	p.global_position.y = floor_y - 20.0
	p.set("velocity", Vector2(0, 200))
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	var jumped := false
	for i in 20:
		await physics_frame
		if p.get("velocity").y < -300.0:
			jumped = true
			break
	Input.action_release("jump")
	check(jumped, "buffer: apertar logo antes de tocar o chão pula ao tocar")
	await wait(1.2)

	# coiote: tira o chão de baixo (teleporta para o ar sem pular) e aperta logo depois
	await _refill()
	p.global_position.y -= 6.0 # sai do chão "andando" (sem pulo)
	await physics_frame
	await physics_frame
	await physics_frame
	check(not p.is_on_floor(), "saiu do chão")
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	check(p.get("velocity").y < -300.0, "coiote: ainda pula logo depois de sair do chão")
	Input.action_release("jump")
	await wait(1.2)

	# coiote vencido: muito tempo no ar não pula
	await _refill()
	p.global_position.y -= 80.0
	await wait(0.2)
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	check(p.get("velocity").y > 0.0, "sem coiote depois de 0,2 s no ar")
	Input.action_release("jump")
	await wait(1.2)

	# pogo: soltar o espaço não corta o quique
	await _refill()
	p.global_position.y -= 120.0
	await physics_frame
	await physics_frame
	var fake_target := Area2D.new()
	p.get_node("Combat").call("_pogo", fake_target)
	fake_target.free()
	await physics_frame
	await physics_frame
	check(p.get("velocity").y < -350.0, "soltar o espaço não corta o pogo (vy %.0f)" % p.get("velocity").y)

	print("FALHAS: %d" % fails)
	quit(fails)

func _refill() -> void:
	await wait(0.6)
	p.call("_set_stamina", 999.0)

## Pula segurando o espaço por n quadros de física e mede a altura máxima.
func _jump_height(frames: int) -> float:
	await _refill()
	var start_y := p.global_position.y
	var top := start_y
	Input.action_press("jump")
	for i in 90:
		await physics_frame
		if i == frames:
			Input.action_release("jump")
		top = minf(top, p.global_position.y)
		if i > 5 and p.is_on_floor():
			break
	Input.action_release("jump")
	return start_y - top
