extends "res://tests/vila_route_check.gd"

## Corridas da Âncora até os chefes (diretrizes HK, seção 7; Fase 5). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/boss_run_check.gd
## Um robô sai da Âncora de verdade de cada área e corre até a arena com teclas simuladas. O tempo conta só os
## quadros em que ele anda (sem as pausas do robô nem as telas de carregamento). Uma pessoa leva ~1,3x isso:
## 15 a 31 s do robô = 20 a 40 s jogando.
## Ruínas: na 1ª corrida passa pelos três fossos e solta a ponte da sala 7 (DropBridge); na 2ª, usa a ponte.
## Os inimigos saem das salas (é o caminho, não a luta).

const RUI := "res://scenes/world/ruinas/"
const CAV := "res://scenes/world/cavernas/"
const MIN_TIME := 13.0 # com o atalho a corrida pode ficar um pouco abaixo (15-20 s jogando)
const MAX_TIME := 31.0
const ARENAS := ["ruinas_08_arena.tscn", "vila_04_porao.tscn", "cavernas_07_coracao.tscn", "cavernas_02_mina.tscn", "vale_04_leito.tscn", "pantano_08_trono.tscn"]
## Só se chega nela com o chefe já vencido (o portão de cristal da K2 se desfaz): não serve à luta.
const AFTER_BOSS := ["cavernas_03_poco.tscn"]
const FLAG := "ponte_ancora_colosso"

const TO_ROOM_7 := [
	["exit", "move_right", "ruinas_07_ancora_colosso.tscn"],
]
const PITS := [
	["walk", 12],
	["pogo", 15.5, 0, 21, 29, "fosso 1"],
	["walk", 28],
	["pogo", 31.5, -2, 36, 44, "fosso 2, sem a ponte"],
	["walk", 44],
	["hop", "move_right", -1, 46, 47, "laje que vira"],
	["edge", 47],
	["pogo", 50.5, -1, 55, 59, "fosso 3, sem a ponte"],
]
const BRIDGE := [
	["walk", 12],
	["pogo", 15.5, 0, 21, 29, "fosso 1"],
	["walk", 34],
	["hop", "move_right", -2, 36, 44, "da ponte 1 ao bloco alto"],
	["walk", 50],
	["land", -1, 45, 54, "em cima da ponte 2"],
	["walk", 58],
]
const TO_ARENA := [["exit", "move_right", "ruinas_08_arena.tscn"]]
const VILA_RUN := [
	["exit", "move_left", "vila_02_ruas.tscn"],
	["walk", 75],
	["land", 17, 68, 83, "desce ao terraço B"],
	["walk", 71],
	["hop", "move_left", 15, 68, 69, "degrau da casa"],
	["hop", "move_left", 13, 60, 67, "telhado"],
	["walk", 57],
	["land", 17, 40, 59, "desce do telhado"],
	["walk", 34],
	["land", 23, 18, 39, "terraço C"],
	["use", "Exits/PortaDoColetor", "Entrar", "vila_04_porao.tscn"],
	["land", 5, 64, 69, "patamar da escada"],
	["walk", 56],
	["land", 20, 54, 59, "antessala"],
	["walk", 48],
]
const VALE := "res://scenes/world/vale/"
const PAN := "res://scenes/world/pantano/"
## Com o monta-cargas já solto: Estufas, Torre, descida e a antessala do Trono.
const REI_RUN := [
	["walk", 36],
	["edge", 34],
	["hop", "move_left", 18, 26, 29, "poço do Brejo"],
	["walk", 25],
	["hop", "move_left", 16, 22, 23, "floreira da névoa"],
	["hop", "move_left", 18, 16, 21, "chão depois da floreira"],
	["walk", 13],
	["hop", "move_left", 16, 10, 11, "segunda floreira"],
	["hop", "move_left", 18, 4, 9, "chão depois da segunda"],
	["walk", 2],
	["exit", "move_left", "pantano_05_torre.tscn"],
	["walk", 26],
	["ride"],
	["walk", 17],
	["hop", "move_left", 24, 8, 12, "vão do salão"],
	["walk", 2],
	["exit", "move_left", "pantano_08_trono.tscn"],
	["walk", 56],
]
## Com a costela-ponte já solta (o atalho da 1ª passagem).
const VELOZ_RUN := [
	["exit", "move_left", "vale_03_peito.tscn"],
	["walk", 50],
	["exit", "move_left", "vale_04_leito.tscn"],
	["walk", 46],
]
const CRISTAL_RUN := [
	["walk", 57],
	["hop", "move_right", 19, 58, 61, "degrau da bancada"],
	["hop", "move_right", 17, 62, 71, "bancada"],
	["walk", 76],
	["exit", "move_right", "cavernas_05_criptas.tscn"],
	["walk", 10],
	["hop", "move_right", 16, 12, 19, "cripta 1"],
	["walk", 18],
	["hop", "move_right", 14, 20, 27, "cripta 2"],
	["walk", 26],
	["hop", "move_right", 12, 28, 35, "cripta 3"],
	["walk", 40],
	["land", 18, 36, 49, "desce das criptas"],
	["exit", "move_right", "cavernas_07_coracao.tscn"],
	["land", 16, 40, 55, "arena do Cristal Vivo"],
]
const LAPIDARIO_RUN := [
	["walk", 42],
	["hop", "move_right", 17, 44, 47, "viga baixa do poço"],
	["hop", "", 14, 44, 47, "viga alta do poço"],
	["up", "", "cavernas_01_galeria.tscn"],
	["land", 22, 24, 60, "sai do poço na Galeria"],
	["cross"],
	["walk", 70],
	["hop", "move_right", 19, 72, 75, "viga 1"],
	["hop", "", 16, 72, 75, "viga 2"],
	["hop", "move_right", 14, 76, 95, "prateleira da Mina"],
	["exit", "move_right", "cavernas_02_mina.tscn"],
	["walk", 20],
	["land", 18, 13, 55, "arena do Lapidário"],
]

var _moving := 0
var _timing := false
var _last := Vector2.INF

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	_anchors_away_from_arenas()
	if OS.get_environment("ONLY_AREA") == "pantano":
		await _pantano()
		print("FALHAS: %d" % fails)
		quit(fails)
		return
	await _vale()
	if OS.get_environment("ONLY_AREA") == "vale":
		print("FALHAS: %d" % fails)
		quit(fails)
		return
	await _ruinas()
	await _timed("Vila: Âncora -> Carrasco", VILA + "vila_01_portoes.tscn", VILA_RUN)
	await _timed("Cavernas: Âncora -> Cristal Vivo", CAV + "cavernas_04_laboratorio.tscn", CRISTAL_RUN)
	await _timed("Cavernas: Âncora -> Lapidário", CAV + "cavernas_04_laboratorio.tscn", LAPIDARIO_RUN)
	await _pantano()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

## Regra 1 da seção 7: nenhuma sala com Âncora tem porta para a arena de um chefe.
func _anchors_away_from_arenas() -> void:
	for arena: String in ARENAS:
		var bad: Array[String] = []
		for dir: String in [RUI, VILA, CAV, VALE, PAN]:
			for file: String in DirAccess.get_files_at(dir):
				if not file.ends_with(".tscn") or AFTER_BOSS.has(file):
					continue
				var room: Node = (load(dir + file) as PackedScene).instantiate()
				if room.has_node("Checkpoint") and room.has_node("Exits"):
					for e: Node in room.get_node("Exits").get_children():
						if str(e.get("target_scene")).ends_with(arena):
							bad.append(file)
				room.free()
		check(bad.is_empty(), "nenhuma Âncora na sala vizinha de %s %s" % [arena, bad])

func _pantano() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	await _timed("Pântano: Âncora -> Rei, com o monta-cargas", PAN + "pantano_04_estufas.tscn", REI_RUN)

func _vale() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.call("set_flag", "vale_costela_ponte")
	await _timed("Vale: Âncora -> Veloz", VALE + "vale_02_braco.tscn", VELOZ_RUN)

func _ruinas() -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	await _at_anchor(RUI + "ruinas_06_galeria.tscn", false)
	if not await _route("Ruínas, 1ª corrida", TO_ROOM_7):
		return
	var bridge: Node = current_scene.get_node("PonteDoAtalho")
	var slab: Node2D = current_scene.get_node("Slabs/Ponte1")
	check(not bool(bridge.get("is_down")) and slab.position.y < fy(-6), "a ponte começa no alto, à vista (y %.0f)" % slab.position.y)
	if not await _route("Ruínas, 1ª corrida", R7_A + PITS + [["walk", 55]]):
		return
	await _wait(0.2)
	check(bridge.get_node("Prompt").visible, "perto da corrente aparece \"Soltar a ponte\"")
	await _tap("interact")
	await _wait(1.6)
	check(bool(bridge.get("is_down")) and absf(slab.position.y - fy(0)) < 1.0, "[E] solta: a ponte desce até o lugar")
	check(not current_scene.has_node("Slabs/Laje1"), "a laje que virava some")
	check(gm.has_flag(FLAG) and JSON.stringify(root.get_node("SaveManager").call("load_game")).contains(FLAG), "a ponte solta vai para o save")
	await _route("Ruínas, 1ª corrida", TO_ARENA)
	await _timed("Ruínas: Âncora -> Guardião, com a ponte", RUI + "ruinas_06_galeria.tscn", TO_ROOM_7 + R7_A + BRIDGE + TO_ARENA, false)

## Abre a sala e põe o player na Âncora dela.
func _at_anchor(scene: String, with_dash: bool) -> void:
	change_scene_to_file(scene)
	await _wait(0.1)
	await _settle_room()
	if with_dash:
		p.get("abilities").call("unlock", &"dash")
	p.global_position = (current_scene.get_node("Checkpoint") as Node2D).global_position + Vector2(0, -28)
	p.velocity = Vector2.ZERO
	await _wait(0.4)

func _timed(label: String, scene: String, steps: Array, with_dash := true) -> void:
	await _at_anchor(scene, with_dash)
	_moving = 0
	_last = Vector2.INF
	_timing = true
	var ok := await _route(label, steps)
	_timing = false
	var t := _moving / 60.0
	check(ok and t >= MIN_TIME and t <= MAX_TIME, "%s: %.1f s em movimento (~%.0f s jogando)" % [label, t, t * 1.3])

func _tick() -> void:
	await super._tick()
	if not _timing or paused or not is_instance_valid(p) or not p.is_inside_tree() or bool(p.get("transition").get("is_active")):
		return
	if _last != Vector2.INF and p.global_position.distance_to(_last) > 0.3:
		_moving += 1
	_last = p.global_position

## Passos a mais: ["up", dir, cena] sobe pelo poço do teto; ["cross"] pula o poço da K1 se saiu do lado esquerdo.
func _route(label: String, steps: Array) -> bool:
	for s: Array in steps:
		match s[0]:
			"ride":
				# o monta-cargas já solto: sobe, espera a descida e sai no salão
				var lift: Node2D = current_scene.get_node_or_null("MontaCargas")
				var lock: Node = current_scene.get_node_or_null("TravaDoMontaCargas")
				if lock != null and lock.has_method("release"):
					lock.call("release")
					await _wait(0.6)
				check(lift != null, "%s: o monta-cargas está na Torre" % label)
				if lift == null:
					return false
				p.global_position = lift.global_position + Vector2(0, -28)
				p.velocity = Vector2.ZERO
				var arrived := false
				for i in 900:
					await _tick()
					if int(lift.get("stop")) == 1 and not bool(lift.get("is_moving")):
						arrived = true
						break
				check(arrived, "%s: o monta-cargas desce ao salão" % label)
				if not arrived:
					return false
			"up":
				await _until_floor()
				Input.action_press("jump")
				var ok := false
				for i in 240:
					await _tick()
					if current_scene != null and current_scene.scene_file_path.ends_with(s[2]):
						ok = true
						break
				_release_all()
				check(ok, "%s: sobe pelo poço até %s" % [label, s[2]])
				if not ok:
					return false
				await _settle_room()
			"cross":
				if p.global_position.x < 44 * 32.0 and not await super._route(label,
						[["edge", 43], ["hop", "move_right", 22, 48, 60, "pula o poço da K1"]]):
					return false
			_:
				if not await super._route(label, [s]):
					return false
	return true
