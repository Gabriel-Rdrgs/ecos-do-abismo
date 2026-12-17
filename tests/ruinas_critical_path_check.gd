extends SceneTree

## Teste de rota de PONTA A PONTA das Ruínas Cinzentas (salas 0–9), sem abrir o jogo.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/ruinas_critical_path_check.gd
##
## Diferente do ruinas_v2_route_check (que põe o player na beirada de cada pulo), aqui o player
## NUNCA é teletransportado: ele anda, pula, quica e quebra paredes com teclas simuladas, como um
## jogador, e passa pelas portas de verdade (RoomExit -> GameManager.change_room).
##   1. Rota crítica: do "Novo jogo" (sala 0, depois da intro: o despertar) até o Dash (sala 9),
##      sala atrás de sala, passando pela visão da sala 9. Sem Dash até a sala 9 (como no jogo).
##   2. Caminhos opcionais: cada um começa na porta de entrada da sala e anda até a recompensa.
## Se alguma sala virar beco sem saída, o passo que não chega aparece como FAIL.
## Os inimigos são tirados (o teste confere o caminho, não a luta); o chefe é derrotado direto.
## O save é guardado antes e devolvido no fim. Sem tipos do jogo (ver room_transition_check.gd).

const DIR := "res://scenes/world/ruinas/"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.teste_bak"
const ARRIVAL_ENTRY := 1 # GameManager.Arrival.ENTRY
var fails := 0
var p: Node
var room_ok := true

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1
		room_ok = false

## Topo da linha r e centro do player em pé nela; meio da coluna c.
func fy(r: float) -> float: return 11.0 + 32.0 * r
func py(r: float) -> float: return fy(r) - 28.0
func mx(c: float) -> float: return 32.0 * c + 16.0

func _initialize() -> void:
	_run.call_deferred()

# ---------------------------------------------------------------- rotas
# Passos (colunas e linhas do mapa ASCII; a linha é a do TOPO do chão onde se pisa):
#   ["walk", c]                    anda até o meio da coluna c (cair de uma beirada no caminho é normal)
#   ["edge", c]                    anda até a beirada direita da coluna c (12 px antes), para pulos longos
#   ["hop", dir, r, c0, c1, nome]  pula segurando dir até ficar acima do destino; confere o pouso
#   ["dash", r, c0, c1, nome]      corre 0,1 s para a direita, pula e dá o dash no alto do pulo
#   ["pogo", c, r, c0, c1, nome]   pula para a direita e, caindo depois da coluna c, golpe para baixo
#   ["land", r, c0, c1, nome]      espera pousar (depois de cair de uma beirada) e confere
#   ["strike", dir, n]             n golpes virado para dir (parede rachada)
#   ["interact"]                   aperta E (porta de um lado só)
#   ["got", nó, nome]              o item (Items/<nó>) foi pego
#   ["boss"]                       derrota o chefe (o teste é do caminho, não da luta)
#   ["exit", dir, cena]            segue para dir até a sala trocar para `cena`
#   ["wake"]                       sala 0: o despertar prende o player; J apressa e o controle volta
#   ["vision"]                     sala 9: anda até a visão; ela toca (J passa os quadros) e o jogo volta

const R0 := [
	["wake"],
	["walk", 30],
	["exit", "move_right", "ruinas_01_despertar.tscn"],
]
const R1 := [
	["walk", 12],
	["hop", "move_right", 5, 16, 27, "chão -> rampa"],
	["walk", 26],
	["hop", "move_right", 2, 28, 41, "degrau alto"],
	["walk", 48],
	["land", 4, 42, 49, "desce do degrau"],
	["hop", "move_right", 4, 53, 60, "fosso dos espinhos"],
	["exit", "move_right", "ruinas_02_escadaria.tscn"], # o buraco do fim: queda sem volta
]
const R2_A := [ # do poço do teto até o andar do meio (onde fica a parede rachada)
	["land", -20, 0, 15, "cai no 1º patamar"],
	["walk", 20],
	["land", -13, 17, 41, "patamar do 1º Oco"],
	["walk", 43],
	["land", -4, 31, 47, "andar do meio"],
]
const R2_B := [
	["walk", 29],
	["land", 4, 0, 47, "fundo"],
	["exit", "move_right", "ruinas_03_limiar.tscn"],
]
const R2_OPT := [
	["walk", 47],
	["strike", "move_right", 4],
	["walk", 50],
	["got", "FragmentoDeMemoria1", "Fragmento de Memória atrás da parede rachada"],
]
const R3 := [
	["walk", 12],
	["pogo", 15.5, 6, 20, 24, "fosso de espinhos com o golpe para baixo"],
	["walk", 23],
	["hop", "move_right", 3, 25, 26, "1ª coluna"],
	["hop", "move_right", 0, 29, 30, "2ª coluna"],
	["hop", "move_right", -3, 33, 34, "laje de uma corrente"],
	["hop", "move_right", -6, 37, 47, "torre da saída"],
	["exit", "move_right", "ruinas_04_salao.tscn"],
]
const R4 := [
	["walk", 6],
	["hop", "move_right", -6, 10, 14, "laje 1"],
	["walk", 14],
	["hop", "move_right", -5, 18, 20, "laje 2 (uma corrente)"],
	["hop", "move_right", -7, 23, 26, "laje 3"],
	["walk", 26],
	["hop", "move_right", -6, 29, 31, "cabeça do 1º colosso"],
	["walk", 31],
	["hop", "move_right", -5, 35, 37, "laje 4 (uma corrente)"],
	["walk", 37], # da laje que vira se pula correndo até a beirada, antes de ela girar
	["hop", "move_right", -6, 41, 45, "laje 5"],
	["walk", 45],
	["hop", "move_right", -5, 49, 51, "laje 6 (uma corrente)"],
	["walk", 51],
	["hop", "move_right", -6, 56, 58, "cabeça do 2º colosso"],
	["walk", 58],
	["hop", "move_right", -5, 61, 64, "laje 7"],
	["walk", 64],
	["hop", "move_right", -5, 68, 72, "laje 8"],
	["walk", 72],
	["hop", "move_right", -5, 76, 78, "laje 9 (uma corrente)"],
	["walk", 78],
	["hop", "move_right", -4, 80, 95, "sacada da saída"],
	["exit", "move_right", "ruinas_05_corredor.tscn"],
]
const R4_OPT := [
	["walk", 3],
	["hop", "move_left", -9, 0, 2, "laje curta do desvio"],
	["hop", "", -12, 0, 2, "beiral do desvio"],
	["hop", "move_right", -15, 5, 15, "laje da memória"],
	["walk", 14],
	["got", "FragmentoDeMemoria1", "Fragmento de Memória no desvio alto"],
]
const R5_A := [ # da entrada até o 2º pilar (onde começa a subida opcional)
	["walk", 8],
	["hop", "move_right", 0, 13, 22, "1º vão da ponte"],
	["walk", 21],
	["hop", "move_right", -1, 25, 28, "laje fixa"],
	["walk", 27],
	["hop", "move_right", 0, 32, 48, "2º vão (o do Oco)"],
]
const R5_B := [
	["walk", 47],
	["hop", "move_right", -2, 51, 53, "laje que vira"],
	["hop", "move_right", -1, 56, 59, "laje fixa"],
	["walk", 58],
	["hop", "move_right", 0, 63, 70, "3º vão"],
	["edge", 70],
	["hop", "move_right", -2, 74, 76, "laje que vira"],
	["hop", "move_right", -1, 79, 95, "patamar da saída"],
	["exit", "move_right", "ruinas_06_galeria.tscn"], # sem coluna no caminho: anda até a porta
]
const R5_OPT := [ # subida pelas correntes, galeria de cima, Fôlego do Colosso e descida no patamar
	["walk", 47],
	["hop", "move_left", -3, 44, 46, "subida: laje que vira"],
	["hop", "move_left", -6, 37, 43, "subida: laje fixa"],
	["walk", 40],
	["hop", "", -9, 38, 42, "subida: alçapão da galeria"],
	["walk", 48],
	["pogo", 51.5, -9, 57, 67, "galeria: fosso de espinhos com o golpe para baixo"],
	["walk", 67],
	["strike", "move_right", 4],
	["walk", 76],
	["got", "FolegoDoColosso", "Fôlego do Colosso atrás da parede rachada"],
	["walk", 90],
	["land", -1, 86, 95, "galeria: o buraco do fim desce no patamar da saída"],
	["exit", "move_right", "ruinas_06_galeria.tscn"],
]
const R6_A := [ # do chão até o andar 2
	["walk", 41],
	["hop", "", 3, 40, 43, "chão -> beiral"],
	["hop", "", 0, 40, 43, "beiral -> beiral"],
	["hop", "move_left", -3, 24, 37, "beiral -> andar 1"],
	["walk", 25],
	["hop", "move_left", -4, 18, 21, "laje sobre o buraco"],
	["hop", "move_left", -3, 0, 15, "andar 1 (esquerda)"],
	["walk", 2],
	["hop", "", -6, 0, 3, "andar 1 -> beiral"],
	["hop", "", -9, 0, 3, "beiral -> beiral"],
	["walk", 3],
	["hop", "move_right", -12, 6, 17, "beiral -> andar 2"],
	["walk", 17],
	["hop", "move_right", -12, 22, 43, "andar 2: pula o fosso de espinhos"],
]
const R6_B := [
	["walk", 41],
	["hop", "", -15, 40, 43, "andar 2 -> beiral"],
	["hop", "", -18, 40, 43, "beiral -> beiral"],
	["walk", 40],
	["hop", "move_left", -21, 22, 37, "beiral -> andar 3"],
	["walk", 23],
	["hop", "move_left", -22, 16, 18, "laje que vira"],
	["hop", "move_left", -21, 0, 13, "andar 3 (esquerda)"],
	["walk", 2],
	["hop", "", -24, 0, 3, "andar 3 -> beiral"],
	["hop", "", -27, 0, 3, "beiral -> beiral"],
	["walk", 3],
	["hop", "move_right", -30, 6, 20, "beiral -> topo"],
	["exit", "move_right", "ruinas_07_ancora_colosso.tscn"],
]
const R6_SECRET := [ # parede rachada no fim do andar 2 -> nicho da Lança Cristalina
	["walk", 43],
	["strike", "move_right", 3],
	["walk", 47],
	["got", "LancaCristalina", "Lança Cristalina no nicho secreto do andar 2"],
]
const R7_A := [ # da porta até o chão da Âncora
	["walk", 1],
	["hop", "move_right", -3, 3, 4, "degrau de pedra"],
	["walk", 7],
	["land", 0, 5, 13, "chão da Âncora"],
]
const R7_B := [
	["walk", 12],
	["pogo", 15.5, 0, 21, 29, "fosso 1: pogo nos espinhos"],
	["walk", 25],
	["got", "VeioDeAmbar", "Veio de Âmbar depois do 1º fosso"],
	["walk", 28],
	["pogo", 31.5, -2, 36, 44, "fosso 2: o pogo sobe ao bloco alto"],
	["walk", 44],
	["hop", "move_right", -1, 46, 47, "laje que vira"],
	["edge", 47],
	["pogo", 50.5, -1, 55, 59, "fosso 3: da laje que vira, pogo até o bloco"],
]
const R7_C := [
	["walk", 58],
	["hop", "move_right", -1, 63, 69, "pula o poço do atalho"],
	["exit", "move_right", "ruinas_08_arena.tscn"],
]
const R7_DOWN := [ # poço no último patamar -> câmara de baixo
	["walk", 61],
	["land", 0, 61, 62, "poço: viga do meio"],
	["walk", 60],
	["land", 3, 60, 61, "poço: viga de baixo"],
	["walk", 63],
	["land", 6, 60, 68, "câmara de baixo do poço"],
]
const R7_SHORTCUT := [ # o atalho: câmara -> passagem -> porta trancada da sala 3
	["exit", "move_right", "ruinas_03_limiar.tscn"],
	["walk", 3],
	["interact"],
	["walk", 6],
	["got_door", "PortaTrancada1", "atalho 7 -> 3: a porta trancada abre por trás"],
]
const R7_WATER := [ # túnel baixo para a esquerda: sem Dash cai no buraco e volta por baixo; com Dash, a água
	["walk", 52],
	["edge_left", 50],
	["hop", "move_left", 10, 46, 49, "sem Dash: o teto corta o pulo e ele cai no buraco"],
	["walk", 51],
	["hop", "", 8, 50, 52, "fundo do buraco: 1º beiral de volta"],
	["hop", "", 6, 50, 52, "fundo do buraco: 2º beiral, de volta ao túnel"],
	["unlock_dash"],
	["walk", 52],
	["edge_left", 50],
	["dash", 6, 40, 45, "pulo + Dash passa o buraco", "move_left"],
	["walk", 38],
	["interact"],
	["flag", "agua_parada", "água parada: com o frasco, Encher marca a história"],
]
const R8 := [
	["boss"],
	["exit", "move_right", "ruinas_09_visao.tscn"],
]
const R9 := [
	["vision"],
	["walk", 12],
	["hop", "move_right", 2, 14, 16, "pedestal"],
	["got", "DashColossoVeloz", "Dash na estátua do pedestal (recompensa do chefe)"],
]

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _critical_path()
	await _optional_paths()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

## Rota crítica: "Novo jogo" e as dez salas, sem nunca pôr o player em outro lugar.
func _critical_path() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	change_scene_to_file(DIR + "ruinas_00_leito.tscn")
	await _settle_room()
	var rooms := [["0 Leito de Cinzas", R0], ["1 Despertar", R1], ["2 Escadaria", R2_A + R2_B], ["3 Limiar", R3], ["4 Salão", R4],
		["5 Ponte", R5_A + R5_B], ["6 Poço", R6_A + R6_B], ["7 Âncora do Colosso", R7_A + R7_B + R7_C],
		["8 Arena", R8], ["9 Visão", R9]]
	for room: Array in rooms:
		var name: String = room[0]
		check(not bool(p.get("abilities").call("has", &"dash")), "Rota crítica %s: sem dash (ele só vem na sala 9)" % name)
		await _play("Rota crítica " + name, room[1])
		if not room_ok:
			print("     (a rota crítica parou aqui)")
			return

## Cada caminho opcional, da porta de entrada da sala até a recompensa.
func _optional_paths() -> void:
	var runs := [
		["Opcional 2 (Fragmento)", "ruinas_02_escadaria.tscn", "queda", false, R2_A + R2_OPT],
		["Opcional 4 (Fragmento)", "ruinas_04_salao.tscn", "porta_esq", false, R4_OPT],
		["Opcional 5 (Fôlego do Colosso)", "ruinas_05_corredor.tscn", "porta_esq", false, R5_A + R5_OPT],
		["Opcional 6 (Lança Cristalina)", "ruinas_06_galeria.tscn", "porta_esq", false, R6_A + R6_SECRET],
		["Opcional 7 (atalho para a sala 3)", "ruinas_07_ancora_colosso.tscn", "porta_esq", false,
			R7_A + R7_B + R7_DOWN + R7_SHORTCUT],
		["Opcional 7 (água parada da Elowen)", "ruinas_07_ancora_colosso.tscn", "porta_esq", false,
			R7_A + R7_B + R7_DOWN + R7_WATER],
	]
	for run: Array in runs:
		await _enter(run[1], run[2], run[3])
		root.get_node("GameManager").call("set_flag", "elowen_pedido_frasco") # o frasco da Elowen (água parada)
		await _play(run[0], run[4])

## Abre a sala como se o player tivesse acabado de passar pela porta `entry` (jogo novo).
func _enter(scene: String, entry: String, with_dash: bool) -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", StringName(entry))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(DIR + scene)
	await _settle_room()
	if with_dash:
		p.get("abilities").call("unlock", &"dash") # salas depois da 6: o Dash já foi ganho

## Espera a sala nova montar e o player terminar de entrar andando; tira os inimigos.
func _settle_room() -> void:
	for i in 30:
		await physics_frame
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	for i in 240:
		if not bool(p.get("transition").get("is_active")):
			break
		await _tick()
	await _wait(0.2)

func _play(label: String, steps: Array) -> void:
	room_ok = true
	for s: Array in steps:
		match s[0]:
			"walk":
				await _walk_to(mx(s[1]))
			"edge":
				await _walk_to((s[1] + 1) * 32.0 - 12.0)
			"edge_left":
				await _walk_to(s[1] * 32.0 + 12.0)
			"unlock_dash":
				p.get("abilities").call("unlock", &"dash")
			"flag":
				await _wait(0.3)
				check(bool(root.get_node("GameManager").call("has_flag", s[1])), "%s: %s" % [label, s[2]])
			"hop":
				var pos := await _hop(s[1], s[2], s[3], s[4])
				check(_landed(pos, s[2], s[3], s[4]), "%s: %s (%s)" % [label, s[5], pos])
			"dash":
				var pos := await _dash_jump(s[5] if s.size() > 5 else "move_right")
				check(_landed(pos, s[1], s[2], s[3]), "%s: %s (%s)" % [label, s[4], pos])
			"pogo":
				var pos := await _pogo(s[1])
				check(_landed(pos, s[2], s[3], s[4]), "%s: %s (%s)" % [label, s[5], pos])
			"land":
				var pos := await _until_floor()
				check(_landed(pos, s[1], s[2], s[3]), "%s: %s (%s)" % [label, s[4], pos])
			"strike":
				await _strike(s[1], s[2])
			"interact":
				await _tap("interact")
				await _wait(1.0)
			"got":
				await _wait(0.3)
				for i in 600: # a cerimônia do item pausa o jogo; _tick fecha as telas
					if not paused:
						break
					await _tick()
				await _wait(0.5)
				check(not current_scene.has_node("Items/" + s[1]), "%s: %s" % [label, s[2]])
			"got_door":
				var door: Node = current_scene.get_node_or_null(s[1])
				check(door == null or bool(door.get("_opening")), "%s: %s" % [label, s[2]])
			"boss":
				current_scene.get_node("Guardiao").call("_die")
				await _wait(0.5)
				check(not current_scene.has_node("BossGate"), "%s: a porta abre com o chefe derrotado" % label)
			"wake":
				check(bool(p.get("transition").get("is_active")), "%s: o despertar prende o player" % label)
				await _wait(1.2)
				await _tap("attack") # apressa
				await _wait(0.3)
				check(not bool(p.get("transition").get("is_active")), "%s: J apressa o despertar e o controle volta" % label)
				check(not current_scene.has_node("Despertar") or not bool(current_scene.get_node("Despertar").call("is_running")),
					"%s: o despertar terminou" % label)
			"vision":
				await _vision(label)
			"exit":
				var ok := await _exit(s[1], s[2])
				check(ok, "%s: chega à porta e passa para %s (parou em %s)" % [label, s[2], p.global_position])
		if not room_ok:
			_release_all()
			return
	_release_all()

## Sala 9: anda para a direita até a visão começar; ela pausa o jogo e o _tick aperta J (passa os
## quadros); no fim o jogo volta e o player se levanta.
func _vision(label: String) -> void:
	await _until_floor()
	Input.action_press("move_right")
	for i in 400:
		await _tick()
		if bool(p.get("transition").get("is_active")):
			break
	Input.action_release("move_right")
	var area: Node = current_scene.get_node_or_null("Visao")
	check(area != null and bool(area.call("has_started")), "%s: a visão começa ao entrar na sala" % label)
	var saw := false
	for i in 4800:
		await _tick()
		for child: Node in current_scene.get_children():
			if child.has_method("shot_index"):
				saw = true
		if saw and not paused and not bool(p.get("transition").get("is_active")):
			break
	check(saw, "%s: a cutscene da visão aparece" % label)
	check(not paused and not bool(p.get("transition").get("is_active")), "%s: depois da visão o jogo volta e o controle também" % label)

# ---------------------------------------------------------------- movimentos (só teclas)

## Um quadro de física. Se uma cerimônia (item pego) pausou o jogo, aperta J para seguir.
var _paused_frames := 0
func _tick() -> void:
	await physics_frame
	if paused:
		_paused_frames += 1
		if _paused_frames % 30 == 0:
			_send("attack")
	else:
		_paused_frames = 0

func _wait(sec: float) -> void:
	var frames := int(sec * 60.0)
	for i in frames:
		await _tick()

## Toque numa ação como evento (as telas de cerimônia leem eventos, não o estado do Input).
func _send(action: String) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = pressed
		Input.parse_input_event(ev)

func _tap(action: String) -> void:
	Input.action_press(action)
	_send(action)
	await _tick()
	await _tick()
	Input.action_release(action)

func _release_all() -> void:
	for a in ["move_left", "move_right", "move_down", "move_up", "jump", "attack", "dash", "interact"]:
		Input.action_release(a)

func _until_floor() -> Vector2:
	for i in 300:
		await _tick()
		if p.is_on_floor():
			break
	await _wait(0.1)
	return p.global_position

## Anda até x (segurando a direção). Cair de uma beirada no caminho é normal; parar encostado num
## obstáculo por ~1 s é falha (beco sem saída).
func _walk_to(x: float) -> void:
	await _until_floor()
	var dir := "move_right" if x > p.global_position.x else "move_left"
	var sign := 1.0 if dir == "move_right" else -1.0
	Input.action_press(dir)
	var last_x: float = p.global_position.x
	var stuck := 0
	for i in 1800:
		await _tick()
		if (p.global_position.x - x) * sign >= -2.0:
			break
		stuck = stuck + 1 if absf(p.global_position.x - last_x) < 0.5 and not paused else 0
		last_x = p.global_position.x
		if stuck > 60:
			check(false, "anda até x=%d: travou em %s (beco sem saída?)" % [x, p.global_position])
			break
	Input.action_release(dir)
	await _until_floor()

## Pulo inteiro (segurando o botão) guiado no ar: segura `dir` até ficar acima do destino (linha
## `row`, colunas c0..c1) e solta. Como um jogador, mira o meio do destino (no máximo 1,5 tile depois
## da borda por onde chega), não a quina. Devolve onde pousou.
func _hop(dir: String, row: float, c0: float, c1: float) -> Vector2:
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	var holding := dir != ""
	var airborne := false
	var landing := Vector2.INF
	var middle := (c0 + c1 + 1) * 16.0
	var aim: float = minf(middle, c0 * 32.0 + 48.0) if dir == "move_right" else maxf(middle, (c1 + 1) * 32.0 - 48.0)
	var frames := 0
	while frames < 120:
		await _tick()
		if paused:
			continue # cerimônia de item no meio do pulo: o tempo do jogo parou
		frames += 1
		var x: float = p.global_position.x
		var inside: bool = x >= aim if dir == "move_right" else x <= aim
		if holding and inside and p.global_position.y + 28.0 < fy(row):
			Input.action_release(dir)
			holding = false
		if not p.is_on_floor():
			airborne = true
		elif airborne:
			landing = p.global_position
			break
	if holding:
		Input.action_release(dir)
	Input.action_release("jump")
	return landing if landing != Vector2.INF else p.global_position

## Corre 0,1 s para a direita (o pulo sai no tempo de coiote, como quem pula no último instante),
## pula e dá o dash quando a subida perde força. Devolve onde pousou.
func _dash_jump(dir := "move_right") -> Vector2:
	Input.action_press(dir)
	await _wait(0.1)
	Input.action_press("jump")
	await _tick()
	await _tick()
	while p.velocity.y < -40.0:
		await _tick()
	Input.action_press("dash")
	await _tick()
	await _tick()
	Input.action_release("dash")
	var landing := await _until_floor()
	_release_all()
	return landing

## Pulo para a direita; caindo, depois da coluna `strike_col` e perto do chão, golpe para baixo (S + J).
func _pogo(strike_col: float) -> Vector2:
	var floor_y: float = p.global_position.y + 28.0
	Input.action_press("jump")
	Input.action_press("move_right")
	var struck := false
	var airborne := false
	var landing := Vector2.INF
	for i in 180:
		await _tick()
		if not struck and p.global_position.x > strike_col * 32.0 and p.velocity.y > 0.0 \
				and p.global_position.y + 28.0 > floor_y - 40.0:
			Input.action_release("jump")
			Input.action_press("move_down")
			Input.action_press("attack")
			struck = true
		elif struck and Input.is_action_pressed("attack"):
			Input.action_release("attack")
		elif struck and p.velocity.y < 0.0:
			Input.action_release("move_down")
		if not p.is_on_floor():
			airborne = true
		elif airborne:
			landing = p.global_position
			break
	_release_all()
	await _wait(0.1)
	return landing if landing != Vector2.INF else p.global_position

## Golpes seguidos virado para `dir` (quebra parede rachada).
func _strike(dir: String, times: int) -> void:
	Input.action_press(dir)
	await _wait(0.1)
	Input.action_release(dir)
	for i in times:
		Input.action_press("attack")
		await _tick()
		await _tick()
		Input.action_release("attack")
		await _wait(0.6)

## Segue para `dir` até a sala trocar para `scene` (a porta funciona). Pula de leve se travar.
func _exit(dir: String, scene: String) -> bool:
	Input.action_press(dir)
	var ok := false
	for i in 900:
		await _tick()
		if current_scene != null and current_scene.scene_file_path.ends_with(scene):
			ok = true
			break
	Input.action_release(dir)
	if ok:
		await _settle_room()
	return ok

func _landed(pos: Vector2, row: float, c0: float, c1: float) -> bool:
	return pos.y > py(row) - 6.0 and pos.y < py(row) + 20.0 and pos.x > c0 * 32.0 and pos.x < (c1 + 1) * 32.0
