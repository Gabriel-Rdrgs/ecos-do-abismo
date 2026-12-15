extends SceneTree

## Teste automático do Guardião das Sombras (chefe da sala 8), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/boss_guardiao_check.gd
## Confere:
## - a folha guardiao_sheet (json) bate com as medidas do BossGuardiaoVisuals;
## - na arena, dorme olhando para a entrada, sem barra de vida; acorda quando o player chega;
## - perto: aviso do golpe largo (sem hitbox) -> golpe (hitbox ligada, machuca) -> lâmina cravada;
## - longe: aviso da investida -> corre até passar do player -> freia;
## - player atrás dele: vira (animação de virar) antes de atacar;
## - anti-pogo: 2 quiques na cabeça em 2 s -> o próximo golpe é o corte ascendente (hitbox acima dele);
## - com 50% da vida: ajoelha (invulnerável, a vida para na metade), levanta na fase 2 (fumaça);
## - fase 2: passo de sombra (some, sai atrás do player);
## - morte: porta abre, barra some, o corpo sai da cena depois da animação.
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
}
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
	await _check_charge()
	await _check_turn()
	await _check_anti_pogo()
	await _check_phase_change()
	await _check_shadow_step()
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
	_put_player(b.global_position.x - 330.0)
	await wait(0.3)
	check(int(b.get("state")) != S.DORMANT, "Acorda quando o player entra na arena")
	check(bar.visible, "Barra de vida aparece ao acordar")

func _check_sweep() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	_put_player(b.global_position.x - 70.0)
	var t := await _until(S.SWEEP_WINDUP, 2.0)
	check(t < 2.0, "Perto: começa o aviso do golpe largo (%.2f s)" % t)
	check(_boxes_on().is_empty(), "Aviso do golpe largo sem hitbox ligada")
	var hp := _hp()
	t = await _until(S.SWEEP, 1.5)
	check(t > 0.6 and t < 1.0, "O aviso dura ~0,8 s (%.2f s)" % t)
	await physics_frame
	await physics_frame
	check("SweepHitbox" in _boxes_on() or _hp() < hp, "Golpe: a hitbox do golpe largo liga")
	await _until(S.SWEEP_RECOVER, 1.0)
	await wait(0.1)
	check(_hp() < hp, "O golpe largo machuca quem fica perto (%d -> %d)" % [hp, _hp()])
	check(_boxes_on().is_empty(), "Lâmina cravada: hitbox desligada")
	var rec := await _until(S.WALK, 2.0)
	check(rec > 0.8, "Fica parado ~1 s depois do golpe (janela de castigo: %.2f s)" % rec)

func _check_charge() -> void:
	_heal()
	await _until(S.WALK, 3.0)
	# afasta o chefe para o lado direito da arena e põe o player longe à esquerda
	b.global_position.x = 1150.0
	b.call("set_facing", -1)
	_put_player(500.0)
	var t := await _until(S.CHARGE_WINDUP, 2.0)
	check(t < 2.0, "Longe: aviso da investida (%.2f s)" % t)
	t = await _until(S.CHARGE, 1.5)
	check(t > 0.7, "Aviso da investida dura ~0,9 s (%.2f s)" % t)
	var x0 := b.global_position.x
	await wait(0.2)
	check(b.global_position.x < x0 - 40.0, "Investida corre na direção do player")
	t = await _until(S.CHARGE_STOP, 2.5)
	check(t < 2.5 and b.global_position.x < p.global_position.x, "Passa do player e freia (x=%.0f, player %.0f)" % [b.global_position.x, p.global_position.x])
	check(not ("ChargeHitbox" in _boxes_on()), "Freando, a investida não machuca mais")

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
	check(t > 0.45 and t < 0.75, "Aviso do corte ascendente dura ~0,6 s (%.2f s)" % t)
	var shape := b.get_node("RiseHitbox/CollisionShape2D") as Node2D
	check(shape.global_position.y < b.global_position.y - 100.0, "Hitbox do corte ascendente fica acima da cabeça")
	await _until(S.WALK, 2.0)

func _check_phase_change() -> void:
	var hurt: Node = b.get_node("HurtBox")
	var max_hp := int(b.get("max_hp"))
	hurt.call("take_damage", max_hp, Vector2.INF) # golpe enorme: não pode pular a fase 2
	await physics_frame
	check(int(b.get("current_hp")) == max_hp / 2, "Na fase 1 a vida para na metade (%d)" % int(b.get("current_hp")))
	check(int(b.get("state")) == S.PHASE_DOWN, "Com 50%: ajoelha (troca de fase)")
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
	await physics_frame
	var dx := b.global_position.x - p.global_position.x
	check(absf(dx) < 110.0, "A poça aparece perto do player (dx=%.0f)" % dx)
	check(not bool(b.get_node("HurtBox").get("monitorable")), "Dentro da poça não dá para acertá-lo")
	t = await _until(S.EMERGE, 1.2)
	check(t > 0.5, "A poça avisa antes de ele sair (%.2f s)" % t)
	await _until(S.WALK, 1.5)
	check(bool(b.get_node("HurtBox").get("monitorable")), "Depois de sair, volta a levar dano")

func _check_death() -> void:
	var gate_before := current_scene.has_node("BossGate")
	b.get_node("HurtBox").call("take_damage", 9999, Vector2.INF)
	await physics_frame
	check(gate_before and bool(b.get("is_dead")), "Morre na fase 2")
	await wait(0.2)
	check(not current_scene.has_node("BossGate"), "A porta da arena abre")
	check(_boxes_on().is_empty(), "Morto: nenhuma hitbox ligada")
	await wait(5.0)
	check(not current_scene.has_node("Guardiao"), "Depois da animação de morte, o corpo sai da cena")
