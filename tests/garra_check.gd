extends SceneTree

## Teste da Garra (PlayerClaw), na arena do Cristal Vivo (K7), com teclas simuladas.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/garra_check.gd
## Confere:
## - sem a habilidade, encostar na parede lisa no ar não agarra;
## - com ela: agarra a parede lisa (de costas para ela) e escorrega devagar; parede comum não agarra;
## - a pose agarrada toca ao agarrar (quadros da linha "cling") e sai ao largar;
## - soltar para o outro lado larga; pulo da parede gasta a stamina do pulo, sobe e afasta da parede;
## - subida de verdade: segurando para a parede e pulando sempre que agarra, sai da arena pelo alto
##   (16 linhas de parede lisa + a chaminé) e chega às Criptas (K5);
## - no Salão das Ruínas, a torre lisa leva ao nicho do Fragmento de Memória.
## (O save do jogador é guardado antes e devolvido no fim.)

const K7 := "res://scenes/world/cavernas/cavernas_07_coracao.tscn"
const SALAO := "res://scenes/world/ruinas/ruinas_04_salao.tscn"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.garra_bak"
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func fy(r: float) -> float: return 11.0 + 32.0 * r

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	root.get_node("GameManager").new_game()
	await _check_k7()
	await _check_k1()
	await _check_k3()
	await _check_salao()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _open(scene: String) -> void:
	change_scene_to_file(scene)
	for i in 30:
		await physics_frame
	p = current_scene.get_node("Player")
	var enemies := current_scene.get_node_or_null("Enemies")
	if enemies != null:
		for e: Node in enemies.get_children():
			e.free()

func _put(pos: Vector2) -> void:
	_release_all()
	p.global_position = pos
	p.set("velocity", Vector2.ZERO)
	p.call("_set_stamina", float(p.get("max_stamina")))
	await physics_frame

func _release_all() -> void:
	for a: String in ["move_left", "move_right", "jump"]:
		Input.action_release(a)

func _claw() -> Node:
	return p.get("claw")

func _check_k7() -> void:
	await _open(K7)
	var wall_x := 56.0 * 32.0 # face esquerda da parede lisa da direita (col. 56)
	# sem a Garra
	await _put(Vector2(wall_x - 40.0, fy(8)))
	Input.action_press("move_right")
	await wait(0.6)
	check(not bool(_claw().get("is_clinging")) and float(p.get("velocity").y) > 200.0,
		"sem a Garra: encostar na parede lisa não agarra (cai)")
	_release_all()
	p.get("abilities").call("unlock", &"garra")
	# agarra e escorrega
	await _put(Vector2(wall_x - 40.0, fy(8)))
	Input.action_press("move_right")
	await wait(0.4)
	check(bool(_claw().get("is_clinging")), "com a Garra: agarra a parede lisa")
	check(int(p.get("facing_direction")) == -1, "agarrado, fica de costas para a parede")
	var anim: AnimationPlayer = p.get_node("AnimationPlayer")
	var sprite: Sprite2D = p.get_node("Sprite2D")
	check(anim.current_animation == "cling_loop" and sprite.frame in [115, 116] and sprite.flip_h,
		"pose agarrada: escorregando (%s, quadro %d), espelhada" % [anim.current_animation, sprite.frame])
	var y0: float = p.global_position.y
	await wait(0.5)
	var vy: float = p.get("velocity").y
	check(vy > 0.0 and vy <= 61.0 and p.global_position.y - y0 < 40.0, "escorrega devagar (%.0f px/s)" % vy)
	# soltar para o outro lado larga
	Input.action_release("move_right")
	Input.action_press("move_left")
	await wait(0.1)
	check(not bool(_claw().get("is_clinging")), "segurar para o outro lado larga a parede")
	check(anim.current_animation in ["jump", "fall"], "largou: volta à animação do ar (%s)" % anim.current_animation)
	_release_all()
	# parede comum (a da esquerda, col. -1) não agarra
	await _put(Vector2(40.0, fy(8)))
	Input.action_press("move_left")
	await wait(0.5)
	check(not bool(_claw().get("is_clinging")), "parede comum (não lisa) não agarra")
	_release_all()
	# pulo da parede
	await _put(Vector2(wall_x - 40.0, fy(8)))
	Input.action_press("move_right")
	await wait(0.3)
	var sta: float = p.get("current_stamina")
	var x0: float = p.global_position.x
	y0 = p.global_position.y
	await _tap_jump(2)
	check(absf(sta - float(p.get("current_stamina")) - float(p.get("jump_stamina_cost"))) < 0.6,
		"pulo da parede gasta a stamina do pulo")
	check(float(p.get("velocity").y) < -200.0 and p.global_position.x < x0, "pulo da parede: sobe e se afasta")
	Input.action_press("jump") # segura o pulo inteiro
	await wait(0.3)
	Input.action_release("jump")
	await wait(0.1)
	check(bool(_claw().get("is_clinging")) and p.global_position.y < y0 - 48.0,
		"segurando para a parede, agarra de novo mais acima (%.0f px)" % (y0 - p.global_position.y))
	# a subida inteira, do chão da arena até as Criptas
	await _put(Vector2(wall_x - 40.0, fy(16) - 28.0))
	Input.action_press("move_right")
	var arena := current_scene
	var t := 0.0
	var jumps := 0
	while t < 25.0 and current_scene == arena:
		if is_instance_valid(p) and p.is_inside_tree() and bool(_claw().get("is_clinging")) \
				and float(p.get("current_stamina")) >= float(p.get("jump_stamina_cost")):
			await _tap_jump(16)
			jumps += 1
			t += 16.0 / 60.0
		else:
			if is_instance_valid(p) and p.is_inside_tree() and p.is_on_floor() and jumps == 0:
				await _tap_jump() # do chão: pula na parede
				t += 2.0 / 60.0
			await physics_frame
			t += 1.0 / 60.0
	_release_all()
	await wait(1.0)
	check(current_scene != arena and str(current_scene.scene_file_path).ends_with("cavernas_05_criptas.tscn"),
		"subindo a parede lisa sai da arena pelo alto e chega às Criptas (%d pulos, %.1f s)" % [jumps, t])

## K1: a chaminé lisa do canto esquerdo (cols. 0–3) sobe até o Fragmento de Memória (col. 8, linha -10).
func _check_k1() -> void:
	await _open("res://scenes/world/cavernas/cavernas_01_galeria.tscn")
	p.get("abilities").call("unlock", &"garra")
	var frag: Node2D = null
	for n: Node in current_scene.find_children("*", "", true, false):
		if n is Node2D and n.get_script() != null and str(n.get_script().resource_path).ends_with("memory_pickup.gd") \
				and absf((n as Node2D).global_position.x - 8.5 * 32.0) < 64.0:
			frag = n
	check(frag != null, "K1: o Fragmento do alto da chaminé existe")
	if frag == null:
		return
	await _put(Vector2(2.0 * 32.0, fy(10) - 28.0))
	Input.action_press("move_left") # sobe pela parede lisa da esquerda
	var t := 0.0
	while t < 15.0 and not (bool(_claw().get("is_clinging")) and p.global_position.y < fy(-7)):
		if (bool(_claw().get("is_clinging")) and float(p.get("current_stamina")) >= float(p.get("jump_stamina_cost"))) \
				or p.is_on_floor():
			await _tap_jump(16)
			t += 16.0 / 60.0
		await physics_frame
		t += 1.0 / 60.0
	Input.action_release("move_left")
	Input.action_press("move_right") # pula da parede para a direita, por cima da outra, e anda até o Fragmento
	await _tap_jump(16)
	var got := false
	for i in 120:
		if not frag.visible:
			got = true
			break
		await physics_frame
	_release_all()
	check(got, "K1: com a Garra, sobe a chaminé e pega o Fragmento lá em cima (%.1f s)" % t)

## Sobe segurando `dir` e pulando sempre que agarra (ou está no chão) até `done` ser verdade.
func _climb(dir: String, done: Callable, max_sec: float) -> bool:
	Input.action_press(dir)
	var t := 0.0
	while t < max_sec:
		if done.call():
			return true
		if (bool(_claw().get("is_clinging")) and float(p.get("current_stamina")) >= float(p.get("jump_stamina_cost"))) \
				or p.is_on_floor():
			await _tap_jump(16)
			t += 16.0 / 60.0
		await physics_frame
		t += 1.0 / 60.0
	return done.call()

## K3: da viga da esquerda à alcova do Veio de Âmbar (passando pela viga de descanso da linha -24); da viga da
## direita até o alto (boca do Arquivo), descansando na viga da linha -38.
func _check_k3() -> void:
	await _open("res://scenes/world/cavernas/cavernas_03_poco.tscn")
	p.get("abilities").call("unlock", &"garra")
	# do degrau de pedra (cols. 6–7, linha 4) para a viga do batente da porta (cols. 0–5, linha 1)
	await _put(Vector2(7.0 * 32.0, fy(4) - 28.0))
	for i in 30:
		await physics_frame
	Input.action_press("move_left")
	Input.action_press("jump")
	for i in 26: # segura o pulo até o alto (soltar cedo corta a subida)
		await physics_frame
		if i == 13:
			Input.action_release("move_left") # já está em cima da viga: solta antes de encostar na parede
	Input.action_release("jump")
	var on_beam := false
	for i in 60:
		if p.is_on_floor():
			on_beam = absf(p.global_position.y - (fy(1) - 28.0)) < 4.0
			break
		await physics_frame
	check(on_beam, "K3: do degrau de pedra se sobe à viga ao lado da parede lisa da esquerda")
	var alcove := func() -> bool: return p.is_on_floor() and p.global_position.x < -32.0 and p.global_position.y < fy(-25)
	var ok: bool = await _climb("move_left", alcove, 20.0)
	_release_all()
	check(ok, "K3: com a Garra, sobe a parede lisa da esquerda até a alcova do Veio de Âmbar")
	await _put(Vector2(28.0 * 32.0, fy(0) - 28.0))
	var above_beam := func() -> bool: return p.global_position.y < fy(-38) - 40.0
	ok = await _climb("move_right", above_beam, 20.0)
	_release_all()
	var rested := false
	for i in 120: # larga a parede: cai na viga de descanso
		if p.is_on_floor():
			rested = absf(p.global_position.y - (fy(-38) - 28.0)) < 4.0
			break
		await physics_frame
	check(ok and rested, "K3: a viga da linha -38 dá para descansar no meio da subida")
	await wait(8.0) # a stamina volta em pé na viga
	var top := func() -> bool: return p.global_position.y < fy(-47)
	ok = await _climb("move_right", top, 20.0)
	_release_all()
	check(ok, "K3: da viga, sobe até o alto do Poço (boca do Arquivo)")

func _check_salao() -> void:
	await _open(SALAO)
	p.get("abilities").call("unlock", &"garra")
	var frag := current_scene.find_child("FragmentoDaGarra", true, false) as Node2D
	if frag == null:
		for n: Node in current_scene.find_children("*", "", true, false):
			if n is Node2D and n.get_script() != null and str(n.get_script().resource_path).ends_with("memory_pickup.gd") \
					and absf((n as Node2D).global_position.x - 92.0 * 32.0) < 6.0 * 32.0:
				frag = n
	check(frag != null, "Salão: o Fragmento do nicho existe")
	if frag == null:
		return
	# chão da passagem embaixo da torre: o player encosta na face esquerda lisa (col. 92) e sobe
	var start := Vector2(92.0 * 32.0 - 40.0, frag.global_position.y + 9.0 * 32.0)
	await _put(start)
	for i in 60:
		if p.is_on_floor():
			break
		await physics_frame
	Input.action_press("move_right")
	var t := 0.0
	var got := false
	while t < 12.0:
		if not is_instance_valid(frag) or not frag.is_inside_tree() or not frag.visible:
			got = true
			break
		if bool(_claw().get("is_clinging")) or p.is_on_floor():
			await _tap_jump(16)
			t += 16.0 / 60.0
		await physics_frame
		t += 1.0 / 60.0
	_release_all()
	check(got, "Salão: com a Garra, sobe a torre lisa e pega o Fragmento do nicho")

## Pulo segurado por `frames` quadros (toque curto = 2: soltar cedo corta a subida, como no pulo normal).
func _tap_jump(frames: int = 2) -> void:
	Input.action_press("jump")
	for i in frames:
		await physics_frame
	Input.action_release("jump")
