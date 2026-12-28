extends SceneTree

## Teste do Pulo Duplo (PlayerDoubleJump) e das falas do Ivo (NpcVoice).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/pulo_duplo_check.gd
## Confere:
## - sem a habilidade `"pulo_duplo"`, apertar pulo no ar não pula;
## - com ela: 2º pulo no ar funciona com força `jump_velocity`, gasta `jump_stamina_cost` e emite `double_jumped`;
## - não dá 3º pulo no ar;
## - soltar o botão na subida do 2º pulo corta a velocidade (altura variável);
## - pousar no chão, fazer pogo (`combat.pogo_bounced`) e agarrar parede (`claw.clung`) devolvem o 2º pulo;
## - dash no ar não devolve o 2º pulo;
## - a habilidade persiste no save (`SaveManager`);
## - as 6 falas de voz do Ivo estão registradas e carregam no `NpcVoice`.

const ROOM := "res://scenes/world/pantano/pantano_01_margem.tscn"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.pulo_duplo_bak"

var fails := 0
var p: Node2D
var dj_count := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)

	# 0. Voz do Ivo
	var npc_voice: Script = load("res://scripts/systems/npc_voice.gd")
	var ivo_clips: Array = npc_voice.call("clips", "ivo")
	check(ivo_clips.size() == 6, "NpcVoice carrega os 6 clipes do Ivo (%d)" % ivo_clips.size())
	var keepers: Dictionary = npc_voice.get("KEEPERS")
	var voices: Dictionary = npc_voice.get("VOICES")
	check(keepers.get("Ivo", "") == "ivo" and voices.get("ivo", "") == "ivo",
		"NpcVoice mapeia 'Ivo' (KEEPERS e VOICES) para a voz 'ivo'")

	root.get_node("GameManager").new_game()
	await _open(ROOM)
	var dj: Node = p.get("double_jump")
	dj.connect("double_jumped", func() -> void: dj_count += 1)

	# 1. Sem a habilidade: pular no ar não funciona
	await _put_on_floor()
	await _press_jump(4)
	await _step(18) # no ar, caindo ou perto do topo
	Input.action_release("jump")
	await _step(2)
	var vy_before: float = p.get("velocity").y
	dj_count = 0
	await _press_jump(2)
	check(dj_count == 0 and float(p.get("velocity").y) > vy_before - 50.0,
		"sem pulo_duplo: apertar pulo no ar não executa 2º salto (dj=%d, vy=%.0f)" % [dj_count, float(p.get("velocity").y)])

	# 2. Com a habilidade: 2º pulo no ar + custo de stamina + sinal + sem 3º pulo
	p.get("abilities").call("unlock", &"pulo_duplo")
	await _put_on_floor()
	await _press_jump(4)
	await _step(18) # no ar
	Input.action_release("jump")
	await _step(2)
	var sta_before: float = float(p.get("current_stamina"))
	var jump_vel: float = float(p.get("jump_velocity"))
	var jump_cost: float = float(p.get("jump_stamina_cost"))
	dj_count = 0
	Input.action_press("jump")
	await _step(2)
	var vy_after_dj: float = float(p.get("velocity").y)
	var sta_after_dj: float = float(p.get("current_stamina"))
	check(dj_count == 1, "com pulo_duplo: executa o 2º salto no ar (dj=%d)" % dj_count)
	check(vy_after_dj <= jump_vel + 40.0,
		"2º salto usa a mesma força jump_velocity (vy=%.0f, esperado ~%.0f)" % [vy_after_dj, jump_vel])
	check(is_equal_approx(sta_before - sta_after_dj, jump_cost),
		"2º salto gasta jump_stamina_cost (gastou %.1f, esperado %.1f)" % [sta_before - sta_after_dj, jump_cost])
	check(not bool(dj.get("has_air_jump")), "após 2º salto, has_air_jump fica false")

	# 3. Altura variável no 2º salto: soltar o botão corta a subida
	Input.action_release("jump")
	await _step(2)
	check(float(p.get("velocity").y) > vy_after_dj * 0.75,
		"soltar o botão no 2º salto corta a subida (vy=%.0f vs %.0f)" % [float(p.get("velocity").y), vy_after_dj])

	# 4. Não há 3º salto
	await _step(4)
	await _press_jump(2)
	check(dj_count == 1, "não permite 3º salto no ar (dj=%d)" % dj_count)

	# 5. Dash no ar não devolve o 2º salto
	p.get("abilities").call("unlock", &"dash")
	p.call("_set_stamina", float(p.get("max_stamina")))
	Input.action_press("move_right")
	Input.action_press("dash")
	await _step(3)
	Input.action_release("dash")
	Input.action_release("move_right")
	await _step(10)
	check(not bool(dj.get("has_air_jump")), "dash no ar não devolve o 2º salto")

	# 6. Pogo devolve o 2º salto
	p.get("combat").emit_signal("pogo_bounced", p.global_position, true)
	check(bool(dj.get("has_air_jump")), "pogo (combat.pogo_bounced) devolve o 2º salto")

	# 7. Usa o 2º salto devolvido pelo pogo e confere que Garra devolve de novo
	p.call("_set_stamina", float(p.get("max_stamina")))
	await _press_jump(2)
	check(dj_count == 2 and not bool(dj.get("has_air_jump")),
		"após pogo, consegue dar novo 2º salto no ar (dj=%d)" % dj_count)
	p.get("claw").emit_signal("clung", 1)
	check(bool(dj.get("has_air_jump")), "Garra (claw.clung) devolve o 2º salto")

	# 8. Pousar no chão devolve o 2º salto
	dj.set("has_air_jump", false)
	await _put_on_floor()
	check(bool(dj.get("has_air_jump")), "pousar no chão devolve o 2º salto")

	# 8b. Cancelamentos imediatos estilo Hollow Knight (dash ↔ pulo duplo e dash ↔ ataque leve)
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.get("dash").call("restore")
	await _press_jump(4)
	await _step(8) # no ar
	Input.action_release("jump")
	await _step(1)
	# Dash no ar -> Pulo duplo no meio do dash cancela o dash na hora
	Input.action_press("move_right")
	Input.action_press("dash")
	await _step(2)
	Input.action_release("dash")
	check(bool(p.get("is_dashing")), "no ar, dash começa ativo")
	var dj_before := dj_count
	Input.action_press("jump")
	await _step(2)
	Input.action_release("jump")
	Input.action_release("move_right")
	check(not bool(p.get("is_dashing")) and dj_count == dj_before + 1,
		"pulo duplo no meio do dash cancela o dash imediatamente (dashing=%s, dj=%d)" % [str(p.get("is_dashing")), dj_count])

	# Pulo duplo -> Dash no meio da subida cancela o pulo e sai reto (vy == 0)
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.get("dash").call("restore")
	Input.action_press("move_right")
	Input.action_press("dash")
	await _step(2)
	Input.action_release("dash")
	Input.action_release("move_right")
	check(bool(p.get("is_dashing")) and is_equal_approx(float(p.get("velocity").y), 0.0),
		"dash no meio do pulo duplo cancela a subida e voa reto (dashing=%s, vy=%.1f)" % [str(p.get("is_dashing")), float(p.get("velocity").y)])

	# Dash -> Golpe leve cancela o dash na hora
	Input.action_press("attack")
	await _step(2)
	Input.action_release("attack")
	check(not bool(p.get("is_dashing")) and bool(p.get("is_attacking")),
		"ataque no meio do dash cancela o dash imediatamente (dashing=%s, attacking=%s)" % [str(p.get("is_dashing")), str(p.get("is_attacking"))])

	# Golpe leve -> Dash cancela o golpe leve na hora
	p.call("_set_stamina", float(p.get("max_stamina")))
	p.get("dash").call("restore")
	Input.action_press("dash")
	await _step(2)
	Input.action_release("dash")
	check(bool(p.get("is_dashing")) and not bool(p.get("is_attacking")),
		"dash no meio do golpe leve cancela o golpe imediatamente (dashing=%s, attacking=%s)" % [str(p.get("is_dashing")), str(p.get("is_attacking"))])
	await _put_on_floor()

	# 9. Persistência no save
	var gm: Node = root.get_node("GameManager")
	var sm: Node = root.get_node("SaveManager")
	gm.call("save_progress")
	var loaded: Dictionary = sm.call("load_game")
	var player_data: Dictionary = loaded.get("player", {})
	var saved_abilities: Array = player_data.get("abilities", [])
	check(saved_abilities.has("pulo_duplo"), "habilidade pulo_duplo persiste no save (%s)" % str(saved_abilities))

	sm.call("delete_save")
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _open(scene: String) -> void:
	change_scene_to_file(scene)
	for i in 25:
		await physics_frame
	p = current_scene.get_node("Player")
	var enemies := current_scene.get_node_or_null("Enemies")
	if enemies != null:
		for e: Node in enemies.get_children():
			e.free()

func _put_on_floor() -> void:
	for a: String in ["move_left", "move_right", "jump", "dash"]:
		Input.action_release(a)
	p.global_position = Vector2(220.0, 260.0)
	p.set("velocity", Vector2.ZERO)
	p.call("_set_stamina", float(p.get("max_stamina")))
	for i in 45:
		await physics_frame
		if p.call("is_on_floor"):
			break
	await _step(3)

func _press_jump(frames: int) -> void:
	Input.action_press("jump")
	await _step(frames)
	Input.action_release("jump")

func _step(frames: int) -> void:
	for i in frames:
		await physics_frame
