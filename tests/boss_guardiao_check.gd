extends SceneTree

## Teste automático do Guardião das Sombras (chefe da sala 8), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/boss_guardiao_check.gd
## Confere:
## - a folha guardiao_sheet (json) bate com as medidas do BossGuardiaoVisuals;
## - na arena, dorme ajoelhado olhando para a entrada, sem barra de vida; nota o player a 330 px mas só acorda
##   perto (wake_distance 300: levanta no PHASE_UP) e a grade da porta esquerda fecha;
## - perto: aviso do golpe largo (sem hitbox) -> golpe (hitbox ligada, machuca, arco do corte) -> lâmina cravada;
## - alcance: andar para trás durante o aviso NÃO escapa do golpe largo (ele chega e avança no golpe);
## - perto, sorteia golpe largo, golpe carregado e investida (todos saem; nunca o mesmo 3 vezes seguidas);
## - golpe carregado: aviso próprio (brilho e eco convergindo), solta a onda que corre pelo chão e machuca;
##   pular por cima da onda escapa;
## - longe: aviso da investida -> corre até passar do player -> freia;
## - player atrás dele: vira (animação de virar) antes de atacar;
## - anti-pogo: 2 quiques na cabeça em 2 s -> o próximo golpe é o corte ascendente (hitbox acima dele);
## - com 50% da vida: ajoelha (invulnerável, a vida para na metade), levanta na fase 2 (fumaça);
## - fase 2: passo de sombra (a poça persegue o player, trava perto dele e ele sai golpeando) e investida dupla;
## - morte: porta abre, marca "guardiao_vencido", barra some, o corpo sai da cena depois da animação.
## - música: a das Ruínas antes da luta; ao acordar, a fase 1; ao ajoelhar, a fase 2 entra no começo do
##   próximo compasso (6 s); na morte some, e depois de um silêncio volta a das Ruínas.
## Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const SHEET_JSON := "res://assets/sprites/enemy/guardiao_sheet.json"
const VISUALS := "res://scripts/enemy/boss_guardiao_visuals.gd"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
enum S {
	DORMANT, WALK, TURN,
	SWEEP_WINDUP, SWEEP, SWEEP_RECOVER, BACKHAND, BACKHAND_RECOVER,
	CHARGE_WINDUP, CHARGE, CHARGE_STOP,
	RISE_WINDUP, RISE, RISE_RECOVER,
	SINK, HIDDEN, EMERGE,
	PHASE_DOWN, PHASE_UP, DEAD,
	ENERGY_WINDUP, ENERGY,
}
const CLOSE_DEFAULT := Vector3(0.45, 0.2, 0.35)
const FAR_DEFAULT := Vector2(0.4, 0.6)
const FLOOR_Y := 139.0 # fy(4): chão da arena
var fails := 0
var p: CharacterBody2D
var b: CharacterBody2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_sheet()
	await _enter_arena()
	await _check_dormant_and_wake()
	await _check_sweep()
	await _check_sweep_reach()
	_check_close_choice()
	await _check_charge()
	await _check_turn()
	b.set("far_weights", FAR_DEFAULT)
	await _check_energy()
	await _check_anti_pogo()
	await _check_perch()
	await _check_phase_change()
	await _check_shadow_step()
	await _check_double_charge()
	await _check_death()
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _check_sheet() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SHEET_JSON))
	var vis: GDScript = load(VISUALS)
	var consts := vis.get_script_constant_map()
	var cell: Vector2i = consts["CELL"]
	check(int(meta["cell_w"]) == cell.x and int(meta["cell_h"]) == cell.y and int(meta["baseline_y"]) == consts["BASELINE_Y"],
		"Folha: célula e linha de base iguais às do visual")
	var rows: Dictionary = consts["ROWS"]
	var ok := rows.size() == (meta["rows"] as Dictionary).size()
	for row_name: String in meta["rows"]:
		var r: Dictionary = meta["rows"][row_name]
		var mine: Array = rows.get(StringName(row_name), [])
		ok = ok and mine.size() == 2 and mine[0] == int(r["row"]) and mine[1] == int(r["frames"])
	check(ok, "Folha: linhas e quadros do json iguais aos do visual (%d animações)" % rows.size())
	var anims: Dictionary = consts["ANIMS"]
	var used_ok := true
	for a: StringName in anims:
		var spec: Array = anims[a]
		for f: int in spec[1]:
			used_ok = used_ok and f < int(rows[spec[0]][1])
	check(used_ok, "Folha: toda animação usa só quadros que existem")
	var frames: SpriteFrames = vis.build_frames()
	check(frames.get_animation_names().size() == anims.size(), "Visual: SpriteFrames com todas as animações")

func _enter_arena() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", &"porta_esq")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + "ruinas_08_arena.tscn")
	for i in 30:
		await physics_frame
	p = current_scene.get_node("Player")
	b = current_scene.get_node("Guardiao")
	for i in 240:
		if not bool(p.get("transition").get("is_active")):
			break
		await physics_frame
	await wait(0.2)

func _put_player(x: float, y: float = FLOOR_Y - 28.0) -> void:
	p.global_position = Vector2(x, y)
	p.velocity = Vector2.ZERO

func _hp() -> int:
	return int(p.get("current_hp"))

func _heal() -> void:
	p.set("current_hp", int(p.get("max_hp")))

## Espera até o chefe entrar no estado `s` (ou estourar `limit` s). Devolve o tempo que levou.
func _until(s: int, limit: float) -> float:
	var t := 0.0
	while int(b.get("state")) != s and t < limit:
		await physics_frame
		t += 1.0 / 60.0
	return t

func _boxes_on() -> Array:
	var on := []
	for n: String in ["SweepHitbox", "BackhandHitbox", "ChargeHitbox", "RiseHitbox"]:
		if bool(b.get_node(n).get("monitoring")):
			on.append(n)
	return on

func _check_dormant_and_wake() -> void:
	var bar: CanvasLayer = b.get_node("HealthBar")
	check(int(b.get("state")) == S.DORMANT, "Dorme até o player chegar")
	check(int(b.get("facing_direction")) == -1, "Parado, olha para a entrada (esquerda)")
	check(not bar.visible, "Barra de vida escondida antes de acordar")
	check(absf(b.global_position.y - FLOOR_Y) < 2.0, "Pés no chão da arena (y=%.0f)" % b.global_position.y)
	var audio: Node = root.get_node("AudioManager")
	check(audio.call("music_id") == &"ruinas", "Antes da luta: música das Ruínas (%s)" % audio.call("music_id"))
	var gate: Node = current_scene.get_node_or_null("GradeDaArena")
	check(gate != null and bool(gate.call("is_open")), "Grade da porta esquerda aberta antes da luta")
	_put_player(b.global_position.x - 330.0)
	await wait(0.3)
	check(int(b.get("state")) == S.DORMANT, "A 330 px ele já notou, mas continua ajoelhado (dá para vê-lo)")
	_put_player(b.global_position.x - 250.0)
	await wait(0.3)
	check(int(b.get("state")) == S.PHASE_UP, "A 250 px acorda: levanta do joelho (PHASE_UP)")
	check(gate != null and not bool(gate.call("is_open")), "Ao acordar, a grade fecha a porta da esquerda")
	check(audio.call("music_id") == &"guardiao_1", "Ao acordar: música do chefe, fase 1")
	check(bar.visible, "Barra de vida aparece ao acordar")

func _check_sweep() -> void:
	_heal()
	b.set("close_weights", Vector3(1, 0, 0)) # este trecho testa só o golpe largo
	await _until(S.WALK, 3.0)
	_put_player(b.global_position.x - 70.0)
	var t := await _until(S.SWEEP_WINDUP, 2.0)
	check(t < 2.0, "Perto: começa o aviso do golpe largo (%.2f s)" % t)
	check(_boxes_on().is_empty(), "Aviso do golpe largo sem hitbox ligada")
	var hp := _hp()
	t = await _until(S.SWEEP, 1.5)
	check(t > 0.5 and t < 0.85, "O aviso dura ~0,65 s (%.2f s)" % t)
	await physics_frame
	await physics_frame
	check("SweepHitbox" in _boxes_on() or _hp() < hp, "Golpe: a hitbox do golpe largo liga")
	check(bool(b.get_node("Visual/SlashArc").visible), "Golpe: o arco do corte aparece")
	await _until(S.SWEEP_RECOVER, 1.0)
	await wait(0.1)
	check(_hp() < hp, "O golpe largo machuca quem fica perto (%d -> %d)" % [hp, _hp()])
	check(_boxes_on().is_empty(), "Lâmina cravada: hitbox desligada")
	var rec := await _until(S.WALK, 2.0)
	check(rec > 0.45, "Fica parado um instante depois do golpe (janela de castigo: %.2f s)" % rec)

## Andar para trás no aviso não basta: ele vai chegando e o golpe avança e alcança longe.
func _check_sweep_reach() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	b.global_position.x = 900.0
	b.call("set_facing", -1)
	_put_player(b.global_position.x - 150.0)
	b.set("_think_left", 0.0)
	await _until(S.SWEEP_WINDUP, 1.0)
	var hp := _hp()
	var x0 := b.global_position.x
	Input.action_press("move_left") # foge andando para trás o aviso inteiro
	await _until(S.SWEEP_RECOVER, 2.0)
	Input.action_release("move_left")
	await wait(0.05)
	var gap := b.global_position.x - p.global_position.x
	check(x0 - b.global_position.x > 60.0, "Golpe largo avança (andou %.0f px entre aviso e golpe)" % (x0 - b.global_position.x))
	check(_hp() < hp, "Andar para trás no aviso não escapa do golpe largo (distância no fim: %.0f px)" % gap)
	await _until(S.WALK, 2.0)
	# ...mas pular na hora certa passa por cima da lâmina (o golpe é rente ao chão)
	_heal()
	b.set("_think_left", 99.0) # não ataca enquanto o teste espera
	await wait(0.7) # acaba a invulnerabilidade do golpe anterior
	await _until(S.WALK, 3.0)
	_put_player(b.global_position.x + 120.0 * float(int(b.get("facing_direction")))) # na frente dele
	b.set("_think_left", 0.0)
	await _until(S.SWEEP_WINDUP, 1.0)
	var ahead := int(b.get("facing_direction")) * (p.global_position.x - b.global_position.x)
	check(ahead > 0.0 and ahead < 140.0, "(no aviso, o player está na frente dele, a %.0f px)" % ahead)
	var timer := b.get_node("StateTimer") as Timer
	while timer.time_left > 0.18:
		await physics_frame
	hp = _hp()
	Input.action_press("jump")
	await _until(S.SWEEP_RECOVER, 1.0)
	Input.action_release("jump")
	check(_hp() == hp, "Pular na hora do golpe largo passa por cima da lâmina (%d -> %d)" % [hp, _hp()])
	b.set("close_weights", CLOSE_DEFAULT)
	await _until(S.WALK, 2.0)

## Perto, sorteia entre golpe largo, golpe carregado e investida, sem repetir o mesmo 3 vezes.
func _check_close_choice() -> void:
	var picks: Array[int] = []
	for i in 60:
		b.call("_choose_attack", 100.0)
		picks.append(int(b.get("state")))
	var sweeps := picks.count(S.SWEEP_WINDUP)
	var charges := picks.count(S.CHARGE_WINDUP)
	var energies := picks.count(S.ENERGY_WINDUP)
	var run := 1
	var longest := 1
	for i in range(1, picks.size()):
		run = run + 1 if picks[i] == picks[i - 1] else 1
		longest = maxi(longest, run)
	check(sweeps > 8 and charges > 8 and energies > 4 and sweeps + charges + energies == 60,
		"Perto: sorteia golpe largo (%d), carregado (%d) e investida (%d)" % [sweeps, energies, charges])
	check(longest <= 2, "Nunca o mesmo golpe 3 vezes seguidas (maior sequência: %d)" % longest)
	b.get_node("StateTimer").stop()
	b.call("_back_to_walk", 0.5)

func _check_charge() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	# afasta o chefe para o lado direito da arena e põe o player longe à esquerda
	b.set("far_weights", Vector2(0, 1)) # este trecho testa só a investida
	b.set("_repeat", 0) # o sorteio anterior pode ter deixado a investida "repetida demais"
	b.global_position.x = 1150.0
	b.call("set_facing", -1)
	_put_player(500.0)
	b.set("_think_left", 0.0)
	var t := await _until(S.CHARGE_WINDUP, 2.0)
	check(t < 2.0, "Longe: aviso da investida (%.2f s)" % t)
	t = await _until(S.CHARGE, 1.5)
	check(t > 0.5, "Aviso da investida dura ~0,6 s (%.2f s)" % t)
	var x0 := b.global_position.x
	await wait(0.2)
	check(b.global_position.x < x0 - 40.0, "Investida corre na direção do player")
	t = await _until(S.CHARGE_STOP, 2.5)
	check(t < 2.5 and b.global_position.x < p.global_position.x, "Passa do player e freia (x=%.0f, player %.0f)" % [b.global_position.x, p.global_position.x])
	check(not ("ChargeHitbox" in _boxes_on()), "Freando, a investida não machuca mais")

## Golpe carregado: aviso próprio e a onda de energia que corre pelo chão.
func _check_energy() -> void:
	b.set("far_weights", Vector2(1, 0))
	b.set("_think_left", 99.0)
	await _until(S.WALK, 3.0)
	await wait(0.7)
	_heal()
	b.global_position.x = 1150.0
	b.call("set_facing", -1)
	_put_player(600.0)
	b.set("_think_left", 0.0)
	var t := await _until(S.ENERGY_WINDUP, 1.5)
	check(t < 1.5, "Longe: golpe carregado (%.2f s)" % t)
	await wait(0.2)
	check(bool(b.get_node("Visual/EnergyGather").get("emitting")), "Aviso do carregado: eco convergindo na glaive")
	check(_boxes_on().is_empty(), "Aviso do carregado sem hitbox")
	var x0 := b.global_position.x
	t = await _until(S.ENERGY, 1.5)
	check(t > 0.6, "Aviso do carregado mais longo que o do golpe comum (%.2f s)" % (t + 0.2))
	check(absf(b.global_position.x - x0) < 1.0, "No aviso do carregado ele fica parado")
	await physics_frame
	var waves := _waves()
	check(waves.size() == 1, "Solta uma onda de energia")
	var hp := _hp()
	if waves.size() == 1:
		var wx := (waves[0] as Node2D).global_position.x
		await wait(0.3)
		check((waves[0] as Node2D).global_position.x < wx - 60.0, "A onda corre na direção do player")
	await wait(3.0)
	check(_hp() < hp, "A onda machuca quem fica parado (%d -> %d)" % [hp, _hp()])
	check(waves.size() == 1 and not is_instance_valid(waves[0]), "A onda some (parede ou fim do alcance)")
	# pular por cima da onda
	await _until(S.WALK, 2.0)
	b.set("_think_left", 99.0)
	await wait(0.7)
	_heal()
	b.global_position.x = 1150.0
	b.call("set_facing", -1)
	_put_player(700.0)
	b.set("_think_left", 0.0)
	await _until(S.ENERGY, 2.5)
	await physics_frame
	hp = _hp()
	waves = _waves()
	var jumped := false
	for i in 180:
		await physics_frame
		if waves.is_empty() or not is_instance_valid(waves[0]):
			break
		if not jumped and (waves[0] as Node2D).global_position.x - p.global_position.x < 90.0:
			Input.action_press("jump")
			jumped = true
	Input.action_release("jump")
	check(jumped and _hp() == hp, "Pular por cima da onda escapa (%d -> %d)" % [hp, _hp()])
	b.set("far_weights", FAR_DEFAULT)
	await _until(S.WALK, 2.0)

func _waves() -> Array:
	var out := []
	for n: Node in current_scene.get_children():
		if n.name.begins_with("GuardiaoWave") or (n.get_script() != null and (n.get_script() as Script).resource_path.ends_with("guardiao_wave.gd")):
			out.append(n)
	return out

func _check_turn() -> void:
	# o chefe acabou de frear de costas para o player: precisa virar antes de atacar
	await _until(S.WALK, 2.5)
	var before := int(b.get("facing_direction"))
	var t := await _until(S.TURN, 1.0)
	check(t < 1.0, "Player atrás dele: vira (animação de virar)")
	await _until(S.WALK, 1.0)
	check(int(b.get("facing_direction")) == -before, "Depois de virar, olha para o player")

func _check_anti_pogo() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	_put_player(b.global_position.x + float(b.get("facing_direction")) * 300.0)
	b.set("_think_left", 99.0) # segura o próximo golpe enquanto o teste monta a cena
	var head: Vector2 = b.global_position + Vector2(0, -92)
	var combat: Node = p.get("combat")
	combat.emit_signal("pogo_bounced", head, true)
	check(not bool(b.get("rise_pending")), "1 quique na cabeça: ainda não")
	combat.emit_signal("pogo_bounced", head + Vector2(6, 0), false)
	check(bool(b.get("rise_pending")), "2 quiques na cabeça em 2 s: o próximo golpe é o corte ascendente")
	_put_player(b.global_position.x + float(b.get("facing_direction")) * 50.0)
	b.set("_think_left", 0.0)
	var t := await _until(S.RISE_WINDUP, 1.5)
	check(t < 1.5, "Corte ascendente no lugar do golpe largo (%.2f s)" % t)
	t = await _until(S.RISE, 1.0)
	check(t > 0.38 and t < 0.65, "Aviso do corte ascendente dura ~0,5 s (%.2f s)" % t)
	var shape := b.get_node("RiseHitbox/CollisionShape2D") as Node2D
	check(shape.global_position.y < b.global_position.y - 100.0, "Hitbox do corte ascendente fica acima da cabeça")
	await _until(S.WALK, 2.0)

## Player parado numa plataforma (fora do alcance): depois de ~1 s o chefe vai até embaixo e corta para cima.
func _check_perch() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	var plat_x := 288.0 # laje da esquerda (colunas 7–10), topo em y 43
	b.global_position.x = 700.0
	_put_player(plat_x, 43.0 - 28.0)
	for i in 10:
		await physics_frame
	check(bool(p.call("is_on_floor")) and bool(b.call("is_player_perched")), "Player em cima da laje: o chefe percebe")
	var hp := _hp()
	var t := await _until(S.RISE_WINDUP, 5.0)
	check(t < 5.0, "Vai até embaixo da laje e prepara o corte ascendente (%.2f s)" % t)
	check(absf(b.global_position.x - plat_x) < 40.0, "Corta de baixo do player (dx=%.0f)" % (b.global_position.x - plat_x))
	await _until(S.RISE_RECOVER, 1.5)
	await physics_frame
	check(_hp() < hp, "O corte ascendente alcança quem está na laje (%d -> %d)" % [hp, _hp()])
	await _until(S.WALK, 2.0)

func _check_phase_change() -> void:
	var hurt: Node = b.get_node("HurtBox")
	var max_hp := int(b.get("max_hp"))
	hurt.call("take_damage", max_hp, Vector2.INF) # golpe enorme: não pode pular a fase 2
	await physics_frame
	check(int(b.get("current_hp")) == max_hp / 2, "Na fase 1 a vida para na metade (%d)" % int(b.get("current_hp")))
	check(int(b.get("state")) == S.PHASE_DOWN, "Com 50%: ajoelha (troca de fase)")
	var audio: Node = root.get_node("AudioManager")
	check(audio.call("music_id") == &"guardiao_1", "Ajoelhando: a fase 1 continua até o fim do compasso")
	_watch_phase2_music(2.2857 - fposmod(float(audio.call("music_position")) - 0.621, 2.2857)) # roda em paralelo
	check(_boxes_on().is_empty(), "Troca de fase: nenhuma hitbox ligada")
	hurt.call("take_damage", 50, Vector2.INF)
	await physics_frame
	check(int(b.get("current_hp")) == max_hp / 2, "Ajoelhado: invulnerável")
	var bar: Node = b.get_node("HealthBar")
	check(absf(float(bar.call("ratio")) - 0.5) < 0.02, "Barra de vida na metade")
	await _until(S.WALK, 4.0)
	check(int(b.get("phase")) == 2, "Levanta na fase 2")
	check(bool(b.get_node("Visual/Smoke").get("emitting")), "Fase 2: fumaça saindo da armadura")


func _check_shadow_step() -> void:
	_heal()
	b.set("_far_decisions", int(b.get("shadow_every")) - 1) # a próxima decisão "longe" é o passo de sombra
	b.set("_think_left", 0.0)
	_put_player(b.global_position.x - float(b.get("facing_direction")) * -400.0)
	var t := await _until(S.SINK, 3.0)
	check(t < 3.0, "Fase 2, longe: afunda na sombra (%.2f s)" % t)
	await _until(S.HIDDEN, 1.0)
	await wait(0.1)
	check(not bool(b.get_node("HurtBox").get("monitorable")), "Dentro da poça não dá para acertá-lo")
	_put_player(p.global_position.x + 60.0) # o player se mexe: a poça vai atrás
	while int(b.get("state")) == S.HIDDEN:
		await physics_frame
	var dx := b.global_position.x - p.global_position.x
	check(absf(dx) < 110.0, "A poça persegue e trava perto do player (dx=%.0f)" % dx)
	check(int(b.get("facing_direction")) == (1 if dx < 0.0 else -1), "Sai da poça olhando para o player")
	var hp := _hp()
	t = await _until(S.SWEEP, 1.0)
	check(t < 0.6, "Sai da poça já golpeando (%.2f s)" % t)
	await _until(S.SWEEP_RECOVER, 1.0)
	await physics_frame
	check(_hp() < hp, "O golpe da saída acerta quem ficou parado (%d -> %d)" % [hp, _hp()])
	await _until(S.WALK, 1.5)
	check(bool(b.get_node("HurtBox").get("monitorable")), "Depois de sair, volta a levar dano")

## Fase 2: depois de frear, vira e investe de novo (aviso mais curto).
func _check_double_charge() -> void:
	_heal()
	b.set("double_charge_chance", 1.0)
	b.set("far_weights", Vector2(0, 1))
	b.global_position.x = 1150.0
	b.call("set_facing", -1)
	_put_player(500.0)
	b.set("_think_left", 0.0)
	b.set("_far_decisions", 0)
	await _until(S.CHARGE, 3.0)
	await _until(S.CHARGE_STOP, 3.0)
	var t := await _until(S.CHARGE_WINDUP, 1.5)
	check(t < 1.5, "Fase 2: investida dupla (vira e avisa de novo depois de frear)")
	check(int(b.get("facing_direction")) == (1 if p.global_position.x > b.global_position.x else -1), "A 2ª investida mira o player")
	await _until(S.CHARGE_STOP, 3.0)
	t = await _until(S.WALK, 2.0)
	check(t < 2.0, "Depois da 2ª investida volta a andar (não encadeia uma 3ª)")
	b.set("double_charge_chance", 0.5)
	b.set("far_weights", FAR_DEFAULT)

## Mede, sem segurar o resto do teste, quando a música da fase 2 entra.
func _watch_phase2_music(bar_wait: float) -> void:
	var audio: Node = root.get_node("AudioManager")
	var t0 := Time.get_ticks_msec() / 1000.0
	while audio.call("music_id") != &"guardiao_2" and Time.get_ticks_msec() / 1000.0 - t0 < 7.0:
		await process_frame
	var elapsed := Time.get_ticks_msec() / 1000.0 - t0
	# na virada exata do compasso (esperado ~2,29 s, entrou em ~0 s, ou o contrário) também vale
	var diff := absf(elapsed - bar_wait)
	diff = minf(diff, absf(diff - 2.2857))
	check(audio.call("music_id") == &"guardiao_2" and diff < 0.3,
		"Fase 2 (a parte cheia) entra no próximo compasso (%.2f s; esperado %.2f s)" % [elapsed, bar_wait])

func _check_death() -> void:
	var gate_before := current_scene.has_node("BossGate")
	b.get_node("HurtBox").call("take_damage", 9999, Vector2.INF)
	await physics_frame
	check(gate_before and bool(b.get("is_dead")), "Morre na fase 2")
	await wait(0.2)
	check(not current_scene.has_node("BossGate"), "A porta da arena abre")
	check(bool(root.get_node("GameManager").call("has_flag", "guardiao_vencido")), "Vencer grava a marca guardiao_vencido")
	check(_boxes_on().is_empty(), "Morto: nenhuma hitbox ligada")
	var audio: Node = root.get_node("AudioManager")
	check(audio.call("music_id") == &"", "Morte: a música do chefe some")
	check(audio.call("ambience_id") == &"", "Morte: o vento da sala também se cala")
	var statue_path := "Decor/EstatuaDoGuardiao"
	var died_x := b.global_position.x
	await wait(2.4)
	check(current_scene.has_node(statue_path) and not bool((b.get_node("Visual") as CanvasItem).visible), "Ele se ajoelha: a estátua toma o lugar do corpo")
	check(not paused and p.is_physics_processing(), "Cena da estátua: o jogador continua solto")
	var statue: Node2D = current_scene.get_node(statue_path)
	check(not bool(statue.call("is_stone")), "A pedra ainda não subiu")
	await wait(2.6)
	check(not current_scene.has_node("Guardiao"), "Depois da animação de morte, o corpo sai da cena")
	check(audio.call("music_id") == &"", "Silêncio depois da luta")
	await wait(1.8)
	check(bool(statue.call("is_stone")), "Ele virou pedra")
	check(absf(statue.global_position.x - clampf(died_x, 110.0, 1170.0)) < 2.0, "A estátua fica onde ele caiu (longe das portas)")
	await wait(5.2)
	var lore: Area2D = current_scene.get_node("Decor/GlaiveDoGuardiao")
	check(lore.monitoring and absf(lore.global_position.x - statue.global_position.x) < 1.0, "O texto (Ler) fica na estátua")
	check(not current_scene.has_node("Decor/Escuro"), "A sala clareou de novo")
	check(audio.call("ambience_id") == &"ruinas", "O vento volta")
	check(audio.call("music_id") == &"ruinas", "Depois do silêncio, volta a música das Ruínas")
	var x := statue.position.x
	change_scene_to_file(DIR + "ruinas_08_arena.tscn")
	await wait(0.8)
	check(current_scene.has_node(statue_path) and bool(current_scene.get_node(statue_path).call("is_stone")) \
		and absf((current_scene.get_node(statue_path) as Node2D).position.x - x) < 1.0, "Voltando à arena: a estátua está lá, no mesmo lugar")
