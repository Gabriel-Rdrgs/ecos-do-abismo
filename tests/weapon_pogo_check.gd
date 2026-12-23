extends SceneTree

## Teste automático: os desafios de pogo se passam com TODAS as armas (dev, 22/12: ninguém fica travado pela arma).
## Como rodar (na raiz do projeto; --fixed-fps faz o jogo correr mais rápido que o relógio):
##     godot --headless --fixed-fps 60 --path . -s res://tests/weapon_pogo_check.gd
## Em cada desafio um robô corre, pula e aperta S + J um certo tempo ANTES de os pés encostarem no alvo
## (a "antecedência"). O teste varre esse tempo e guarda os que passam sem dano: é a folga que o jogador tem.
## Confere: toda arma passa em todo desafio, com folga de pelo menos MIN_WINDOW, e há uma faixa de
## tempo de aperto que serve para todas (trocar de arma não obriga a reaprender o pogo). Só uma arma: acrescente `-- machado_de_asper`.
## Sem tipos do jogo (ver room_transition_check.gd).

## Rápido (~1 min): uma arma por processo, com `--fixed-fps 60` (varia até 0,03 s do tempo real). A folga comum às três
## armas só sai rodando todas juntas.
const WEAPONS := ["espada_longa_cinzenta", "laminas_gemeas", "machado_de_asper"]
const LEADS := [0.02, 0.05, 0.08, 0.11, 0.14, 0.17, 0.2, 0.23, 0.26, 0.29, 0.32, 0.35]
const STEP := 0.03
## De quantos px antes da beira ele pula (o jogador também escolhe).
const TAKEOFFS := [4.0, 24.0, 48.0]
const MIN_WINDOW := 0.12
## sala, nome, direção, coluna de onde pula, linha do chão de onde pula, alvo (colunas de..até e y do topo), coluna
## onde o alvo acaba (já é chão), linha do chão de chegada, dash depois do quique
const CASES := [
	["ruinas/ruinas_03_limiar", "sala 3: fosso", 1, 12, 6, 13, 20, 203, 20, 6, false],
	["ruinas/ruinas_05_corredor", "sala 5: galeria", 1, 49, -9, 50, 57, -309, 57, -9, false],
	["ruinas/ruinas_07_ancora_colosso", "sala 7: fosso 1", 1, 13, 0, 14, 21, 11, 21, 0, false],
	["ruinas/ruinas_07_ancora_colosso", "sala 7: fosso 2, sobe ao bloco", 1, 29, 0, 30, 36, 11, 36, -2, false],
	["vila/vila_05_ponte", "ponte: espinhos de 8", -1, 256, 9, 248, 256, 267, 247, 9, true],
	["vila/vila_05_ponte", "ponte: espinhos de 8 (volta)", 1, 247, 9, 248, 256, 267, 256, 9, true],
	["vila/vila_05_ponte", "ponte: 1º sino", -1, 214, 9, 208, 211, 243, 204, 9, true],
	["vila/vila_05_ponte", "ponte: 2º sino (volta)", 1, 190, 9, 195, 198, 243, 201, 9, true],
	["vila/vila_05_ponte", "ponte: sino alto", -1, 165, 8, 159, 162, 243, 154, 9, true],
	["vila/vila_05_ponte", "ponte: sino do vão de 7", -1, 78, 9, 73, 76, 243, 70, 9, false],
	["vila/vila_05_ponte", "ponte: sino do vão de 7 (volta)", 1, 70, 9, 73, 76, 243, 78, 9, false],
]
var fails := 0
var p: CharacterBody2D
var bounced := false

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _tick() -> void:
	await physics_frame

func _release() -> void:
	for a in ["move_left", "move_right", "move_down", "jump", "attack", "dash"]:
		Input.action_release(a)

func _open(room: String, weapon: String) -> void:
	change_scene_to_file("res://scenes/world/%s.tscn" % room)
	for i in 60:
		await _tick()
	p = current_scene.get_node("Player")
	for e in get_nodes_in_group("enemies"): # só o pogo interessa aqui
		e.queue_free()
	p.get("abilities").call("unlock", &"dash")
	p.get_node("Weapons").call("learn", StringName(weapon))
	p.get_node("Weapons").call("equip", StringName(weapon))
	p.get_node("Combat").connect("pogo_bounced", func(_a: Vector2, _b: bool) -> void: bounced = true)
	for i in 10:
		await _tick()

## Tempo (s) até os pés chegarem a `top`, na queda atual.
func _time_to(top: float) -> float:
	var d := top - (p.global_position.y + 28.0)
	var g: float = p.get("gravity")
	if p.is_on_floor() or p.velocity.y * p.velocity.y + 2.0 * g * d < 0.0:
		return INF
	if d <= 0.0 and p.velocity.y >= 0.0:
		return 0.0
	return (-p.velocity.y + sqrt(p.velocity.y * p.velocity.y + 2.0 * g * d)) / g

func _attempt(c: Array, lead: float, back: float) -> bool:
	var dir: int = c[2]
	var move := "move_right" if dir > 0 else "move_left"
	var edge: float = (c[3] + (1 if dir > 0 else 0)) * 32.0
	_release()
	for i in (190 if c[7] == 243 else 50): # a volta ao chão seguro e a laje que cede da tentativa anterior
		await _tick()
	p.global_position = Vector2(edge - dir * (60.0 + back), 11.0 + 32.0 * c[4] - 28.0)
	p.velocity = Vector2.ZERO
	for i in 45:
		await _tick()
	p.set("current_hp", p.get("max_hp"))
	p.call("_set_stamina", p.get("max_stamina"))
	var hp: int = p.get("current_hp")
	Input.action_press(move)
	for i in 40: # corre até a beira
		await _tick()
		if (edge - p.global_position.x) * dir < back:
			break
	Input.action_press("jump")
	var air := 0
	var cool := 0
	var dashed := false
	bounced = false
	var x0: float = c[5] * 32.0 - 12.0
	var x1: float = c[6] * 32.0 + 12.0
	for i in 260:
		await _tick()
		cool -= 1
		if cool == 2:
			Input.action_release("attack")
			Input.action_release("dash")
		if int(p.get("current_hp")) < hp:
			return false
		if air > 0 and p.velocity.y >= 0.0:
			Input.action_release("jump")
		if not p.is_on_floor():
			air += 1
		elif air > 3:
			return (p.global_position.x - (c[8] * 32.0 + (0.0 if dir > 0 else 32.0))) * dir > -10.0
		if p.global_position.y > 32.0 * (c[9] + 4):
			return false
		var ahead: float = p.global_position.x + p.velocity.x * lead
		if cool <= 0 and p.get("can_attack") and _time_to(c[7]) <= lead and ahead > x0 and ahead < x1 and not dashed:
			Input.action_press("move_down")
			Input.action_press("attack")
			cool = 5
		elif bounced and c[10] and not dashed and p.velocity.y >= -60.0 and p.velocity.y < 60.0 and not p.get("is_attacking"):
			Input.action_release("move_down")
			Input.action_press("dash")
			dashed = true
			cool = 5
	return false

func _run() -> void:
	var weapons: Array = WEAPONS
	if not OS.get_cmdline_user_args().is_empty():
		weapons = [OS.get_cmdline_user_args()[0]]
	var shared: Dictionary = {} # desafio -> antecedências que servem para todas as armas
	for weapon: String in weapons:
		root.get_node("GameManager").call("new_game")
		var room := ""
		for c: Array in CASES:
			if c[0] != room:
				room = c[0]
				await _open(room, weapon)
			var good: Array = []
			for lead: float in LEADS:
				for back: float in TAKEOFFS:
					if await _attempt(c, lead, back):
						good.append(lead)
						break
			_release()
			shared[c[1]] = good if not shared.has(c[1]) else shared[c[1]].filter(func(l: float) -> bool: return good.has(l))
			check(good.size() * STEP >= MIN_WINDOW, "%s | %s: folga %.2f s %s" % [weapon, c[1], good.size() * STEP, good])
	for title: String in shared:
		check(shared[title].size() * STEP >= MIN_WINDOW, "%s: o mesmo aperto serve para todas as armas em %.2f s" % [title, shared[title].size() * STEP])
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
