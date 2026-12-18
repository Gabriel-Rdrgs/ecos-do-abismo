extends "res://tests/ruinas_critical_path_check.gd"

## Teste de rota de PORTA A PORTA da Vila Cerrada (salas V1–V5), sem teletransporte.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vila_route_check.gd
##
## Usa os movimentos do ruinas_critical_path_check (teclas simuladas: andar, pular guiando no ar, dash).
##   1. Rota: da porta da Torre do Sino (S5) → V1 (sobe a torre de vigia, pula a muralha, abre o portão por
##      dentro) → V2 (desce os terraços até a Âncora) → cai pela boca do porão → V4 (vence o Carrasco, pega a
##      Chave do Elevador, sobe pelo poço) → V2 → V3 (sobe a torre da capela, câmara do sino) → V5 (vãos,
##      guarita, dash, pilares, até a quebra: o outro lado NÃO se alcança; quem cai no vale volta).
##   2. A Chave do Elevador fica no save (habilidade + item) e o Carrasco vencido também.
##   3. A sacada alta da V2 não se alcança sem Pulo Duplo.
##   4. Nada solto no ar (as regras do ruinas_v2_route_check) e todas as saídas levam a uma entrada que existe.
## Passos novos (além dos do teste das Ruínas):
##   ["use", nó, texto, cena]        anda até a passagem (VilaPassage), o aviso diz `texto`; usa; a sala troca
##   ["prompt", nó, texto]           o aviso do nó está visível e contém `texto`
##   ["miss", dir, r, c0, c1, nome]  um pulo para lá NÃO chega
##   ["ledge", c]                    anda até a beirada ESQUERDA da coluna c
##   ["dash_left", r, c0, c1, nome]  pulo + dash para a esquerda
##   ["carrasco"]                    entra na arena, ele acorda, cai; os portões abrem
##   ["peek", nó]                    a câmera está olhando longe (VilaCameraPeek)

const VILA := "res://scenes/world/vila/"
const ROOMS := ["vila_01_portoes.tscn", "vila_02_ruas.tscn", "vila_03_capela.tscn", "vila_04_porao.tscn",
	"vila_05_ponte.tscn"]

const V1 := [ # chegou da Torre do Sino pela direita: a muralha fecha a rua
	["walk", 71],
	["prompt", "VozDoVigia", "Escutar"],
	["walk", 68], # encosta no plinto de pedra da torre
	# as tábuas da torre de vigia (arte): o topo de cada uma em linhas quebradas (watchtower() do build_vila)
	["hop", "move_left", 8.97, 66, 68, "torre de vigia: tábua 1"],
	["hop", "", 6.72, 66, 68, "torre de vigia: tábua 2"],
	["hop", "", 4.16, 66, 68, "torre de vigia: tábua 3"],
	["hop", "move_left", 1.95, 62, 67, "piso da cabine da torre"],
	["walk", 61],
	["land", 6, 58, 62, "desce no adarve"],
	["ledge", 58],
	["hop", "move_left", 3, 52, 57, "sobe na muralha"],
	["walk", 48],
	["land", 12, 40, 51, "desce para dentro da vila"],
	["walk", 54],
	["interact"],
	["got_door", "PortaTrancada1", "abre o portão por dentro (atalho)"],
	["exit", "move_left", "vila_02_ruas.tscn"],
]
const V2_DOWN := [ # chegou pela porta de cima à direita: três terraços até a Âncora
	["miss", "", 5, 114, 119, "sacada alta: não alcança sem Pulo Duplo"],
	["walk", 96],
	["prompt", "VozDaDalia", "Escutar"],
	["walk", 75],
	["land", 17, 68, 83, "desce ao terraço B"],
	["walk", 71],
	["hop", "move_left", 15, 68, 69, "degrau da casa"],
	["hop", "move_left", 13, 60, 67, "telhado da casa"],
	["walk", 57],
	["land", 17, 40, 59, "desce do telhado"],
	["hop", "move_right", 15, 58, 59, "volta: degrau do lado oeste da casa (a parede de 4 tiles não se pulava)"],
	["hop", "move_right", 13, 60, 67, "volta: telhado da casa"],
	["walk", 57],
	["land", 17, 40, 59, "desce do telhado de novo"],
	["walk", 48],
	["prompt", "VozDaFamilia", "Escutar"],
	["walk", 34],
	["land", 23, 18, 39, "desce ao terraço C (a Âncora)"],
	["use", "Exits/PortaDoColetor", "Entrar", "vila_04_porao.tscn"], # a porta arrombada da casa do Coletor
]
const V4 := [ # chegou pela escada no patamar do alto do poço: desce, antessala, arena, chefe, chave; volta
	["land", 5, 64, 69, "chega no patamar da escada"],
	["walk", 56], # sai do patamar, passa pelo beiral de cima do poço e cai ao lado dos outros
	["land", 20, 54, 59, "desce o poço até a antessala"],
	["carrasco"],
	["got", "ChaveDoElevador", "pega a Chave do Elevador"],
	["walk", 61],
	["hop", "", 17, 60, 63, "poço: beiral 1"],
	["hop", "", 14, 60, 63, "poço: beiral 2"],
	["hop", "", 11, 60, 63, "poço: beiral 3"],
	["hop", "", 8, 60, 63, "poço: beiral 4"],
	["hop", "move_right", 5, 64, 69, "poço: patamar da escada"],
	["use", "Exits/EscadaDoColetor", "Subir", "vila_02_ruas.tscn"],
]
const V2_TO_V3 := [ # saiu pela porta da casa do Coletor: vai à porta da capela (a rua não tem buraco)
	["land", 23, 0, 12, "sai pela porta da casa do Coletor"],
	["exit", "move_left", "vila_03_capela.tscn"],
]
const V3 := [
	["walk", 30],
	["prompt", "VozDoConfessionario", "Escutar"],
	["walk", 2],
	["hop", "", 17, 0, 3, "torre da capela: beiral 1"],
	["hop", "", 14, 0, 3, "torre da capela: beiral 2"],
	["hop", "", 11, 0, 3, "torre da capela: beiral 3"],
	["hop", "", 8, 0, 3, "torre da capela: beiral 4"],
	["edge", 3],
	["hop", "move_right", 5, 6, 17, "câmara do sino"],
	["walk", 14],
	["got", "FragmentoDeMemoria1", "Fragmento de Memória na câmara do sino"],
	["ledge", 6],
	["hop", "move_left", 8, 0, 3, "volta ao beiral de cima"],
	["exit", "move_left", "vila_05_ponte.tscn"],
]
const V5 := [ # da porta da torre da capela (direita) até a quebra
	["ledge", 281],
	["hop", "move_left", 9, 234, 275, "vão de 5"],
	["walk", 235],
	["hop", "", 6, 234, 236, "guarita: beiral 1"],
	["hop", "", 3, 234, 236, "guarita: beiral 2"],
	["hop", "move_left", 2, 226, 234, "telhado da guarita"],
	["walk", 220],
	["land", 9, 193, 225, "desce da guarita"],
	["ledge", 193],
	["dash_left", 9, 155, 185, "vão de 7 com pulo + dash"],
	["ledge", 155],
	["hop", "move_left", 11, 149, 151, "pilar 1"],
	["ledge", 149],
	["hop", "move_left", 11, 141, 143, "pilar 2"],
	["ledge", 141],
	["hop", "move_left", 11, 133, 135, "pilar 3"],
	["ledge", 133],
	["hop", "move_left", 11, 125, 127, "pilar 4"],
	["ledge", 125],
	["hop", "move_left", 9, 70, 121, "volta ao tabuleiro"],
	["ledge", 70],
	["hop", "move_left", 9, 24, 64, "vão de 5 (o do Lanterneiro)"],
	["walk", 30],
	["peek", "OlharLonge"],
	["ledge", 24],
	["miss", "move_left", 9, -6, 9, "a quebra: o outro lado não se alcança sem a Investida"],
	["land", 9, 24, 63, "caiu no vale e voltou ao último chão"],
]
const V5_BACK := [ # VOLTA da quebra da Ponte até a porta da Capela (V3)
	["edge", 64],
	["hop", "move_right", 9, 70, 121, "volta: vão de 5 (o do Lanterneiro)"],
	["edge", 121],
	["hop", "move_right", 11, 125, 127, "volta: pilar 4"],
	["edge", 127],
	["hop", "move_right", 11, 133, 135, "volta: pilar 3"],
	["edge", 135],
	["hop", "move_right", 11, 141, 143, "volta: pilar 2"],
	["edge", 143],
	["hop", "move_right", 11, 149, 151, "volta: pilar 1"],
	["edge", 151],
	["hop", "move_right", 9, 155, 185, "volta: sobe ao tabuleiro"],
	["edge", 185],
	["dash_right", 9, 193, 225, "volta: vão de 7 com pulo + dash"],
	["walk", 224],
	["hop", "", 6, 223, 225, "volta: guarita beiral esquerdo 1"],
	["hop", "", 3, 223, 225, "volta: guarita beiral esquerdo 2"],
	["hop", "move_right", 2, 225, 233, "volta: telhado da guarita"],
	["walk", 239],
	["land", 9, 234, 275, "volta: desce da guarita"],
	["edge", 275],
	["hop", "move_right", 9, 281, 311, "volta: vão de 5"],
	["exit", "move_right", "vila_03_capela.tscn"],
]
const V3_BACK := [ # VOLTA da torre da Capela (chão 8) até V2
	["walk", 5],
	["land", 20, 0, 17, "volta: desce a torre da capela"],
	["exit", "move_right", "vila_02_ruas.tscn"],
]
const V2_BACK := [ # VOLTA dos três terraços (C -> B -> A) até V1
	["walk", 37],
	["hop", "", 20, 36, 39, "volta: beiral C -> B"],
	["hop", "move_right", 17, 40, 59, "volta: terraço B"],
	["walk", 57],
	["hop", "move_right", 15, 58, 59, "volta: degrau oeste da casa"],
	["hop", "move_right", 13, 60, 67, "volta: telhado da casa"],
	["walk", 72],
	["land", 17, 68, 83, "volta: desce pelo lado leste da casa"],
	["walk", 81],
	["hop", "", 14, 80, 83, "volta: beiral B -> A"],
	["hop", "move_right", 11, 84, 119, "volta: terraço A"],
	["exit", "move_right", "vila_01_portoes.tscn"],
]
const V1_BACK := [ # VOLTA pelo portão aberto + poterna do adarve até a Torre do Sino (S5)
	["walk", 70],
	["prompt", "VozDoVigia", "Escutar"],
	["exit", "move_right", "santuario_05_torre.tscn"],
]

var _fails_at_start := 0

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _main_route()
	_exits_match()
	_nothing_floats()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _main_route() -> void:
	await _enter_at(VILA + "vila_01_portoes.tscn", "porta_dir")
	var legs := [["V1 Portões", V1], ["V2 Ruas (descida)", V2_DOWN], ["V4 Porão", V4], ["V2 -> V3", V2_TO_V3],
		["V3 Capela", V3], ["V5 Ponte", V5], ["V5 Ponte (volta)", V5_BACK], ["V3 Capela (volta)", V3_BACK],
		["V2 Ruas (volta)", V2_BACK], ["V1 Portões (volta à Torre)", V1_BACK]]
	for leg: Array in legs:
		if leg[0] == "V5 Ponte":
			var kz: Node = current_scene.get_node_or_null("KillZone")
			check(kz != null and not bool(kz.get("fire")), "V5 Ponte: vale tem névoa sem Fogo do Abismo (KillZone.fire == false)")
		if not await _route("Rota " + leg[0], leg[1]):
			print("     (a rota parou aqui)")
			return
	var gm := root.get_node("GameManager")
	gm.call("save_progress")
	var data: Dictionary = root.get_node("SaveManager").call("load_game")
	var text := JSON.stringify(data)
	check(text.contains("chave_elevador"), "a Chave do Elevador está no save")
	check(text.contains("carrasco_vencido"), "o Carrasco vencido está no save")

## Toda saída das salas da Vila aponta para uma sala e uma entrada que existem (a da Torre do Sino é do
## Santuário: o lado de lá é aberto depois do merge, então só confere que a cena existe).
func _exits_match() -> void:
	for scene: String in ROOMS:
		var room: Node = load(VILA + scene).instantiate()
		for x: Node in room.get_node("Exits").get_children():
			var target: String = x.get("target_scene")
			var entry: String = str(x.get("target_entry"))
			if not target.begins_with(VILA):
				check(ResourceLoader.exists(target), "%s: %s leva a uma cena que existe (%s)" % [scene, x.name, target])
				continue
			var other: Node = load(target).instantiate()
			var found := false
			for e: Node in other.get_node("Entries").get_children():
				found = found or str(e.get("entry_id")) == entry
			check(found, "%s: %s -> %s (%s) tem a entrada" % [scene, x.name, target.get_file(), entry])
			other.free()
		room.free()

func _nothing_floats() -> void:
	var rules: Object = load("res://tests/ruinas_v2_route_check.gd").new()
	for scene: String in ROOMS:
		rules.call("_check_decor_grounded", load(VILA + scene).instantiate())
		rules.call("_check_nothing_floats", load(VILA + scene).instantiate())
	fails += int(rules.get("fails"))
	rules.free()

# ---------------------------------------------------------------- passos novos

func _enter_at(scene: String, entry: String) -> void:
	var gm := root.get_node("GameManager")
	gm.new_game()
	gm.set("_pending_entry", StringName(entry))
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(scene)
	await _settle_room()
	p.get("abilities").call("unlock", &"dash")

func _route(label: String, steps: Array) -> bool:
	_fails_at_start = fails
	for s: Array in steps:
		match s[0]:
			"use":
				var ok := await _use(s[1], s[2], s[3])
				check(ok, "%s: %s pela %s e chega em %s (parou em %s)" % [label, s[2], s[1].get_file(), s[3], p.global_position])
			"prompt":
				await _wait(0.2)
				var node: Node = current_scene.get_node_or_null(s[1])
				var prompt: Node = node.get("prompt") if node != null else null
				var text: String = str(prompt.get_node("Text").text) if prompt != null else ""
				check(prompt != null and prompt.visible and text.contains(s[2]),
					"%s: o aviso de %s diz \"%s\" (\"%s\")" % [label, s[1], s[2], text])
			"miss":
				var pos := await _hop(s[1], s[2], s[3], s[4])
				check(not _landed(pos, s[2], s[3], s[4]), "%s: %s (%s)" % [label, s[5], pos])
				await _until_floor()
			"ledge":
				await _walk_to(s[1] * 32.0 + 12.0)
			"dash_left":
				var pos := await _dash_jump_left()
				check(_landed(pos, s[1], s[2], s[3]), "%s: %s (%s)" % [label, s[4], pos])
			"dash_right":
				var pos := await _dash_jump_right()
				check(_landed(pos, s[1], s[2], s[3]), "%s: %s (%s)" % [label, s[4], pos])
			"carrasco":
				await _carrasco(label)
			"peek":
				await _wait(0.2)
				var zone: Node = current_scene.get_node_or_null(s[1])
				check(zone != null and bool(zone.call("is_peeking")), "%s: na quebra, a câmera olha para o outro lado" % label)
			_:
				await _play(label, [s])
		if fails > _fails_at_start:
			_release_all()
			return false
	_release_all()
	return true

## Entra na arena: o Carrasco acorda e o portão fecha atrás; ele cai (dano do teste); os portões abrem e a
## chave aparece onde ele caiu.
func _carrasco(label: String) -> void:
	var boss: Node2D = current_scene.get_node("Carrasco")
	var gate: Node = current_scene.get_node("PortaoDaArena")
	check(bool(gate.call("is_open")), "%s: o portão da arena está aberto" % label)
	await _walk_to(mx(42))
	await _wait(0.3)
	check(int(boss.get("state")) != 0, "%s: o Carrasco acorda" % label)
	check(not bool(gate.call("is_open")), "%s: o portão fecha atrás" % label)
	(boss.get_node("HurtBox") as Area2D).call("take_damage", 5000, Vector2.INF)
	await _wait(1.8)
	check(not current_scene.has_node("PortaoDaArena") and not current_scene.has_node("PortaoDaPedra"),
		"%s: com o Carrasco vencido os portões abrem" % label)
	var key: Node2D = current_scene.get_node("Items/ChaveDoElevador")
	check(key.visible, "%s: a Chave do Elevador aparece" % label)
	await _walk_to(key.global_position.x)

func _use(path: String, verb: String, scene: String) -> bool:
	var door: Node2D = current_scene.get_node_or_null(path)
	if door == null:
		return false
	await _walk_to(door.global_position.x)
	await _until_floor()
	await _wait(0.2)
	var prompt: Node = door.get("prompt")
	if not (prompt.visible and str(prompt.get_node("Text").text).contains(verb)):
		return false
	door.call("use")
	var ok := false
	for i in 240:
		await _tick()
		if current_scene != null and current_scene.scene_file_path.ends_with(scene):
			ok = true
			break
	_release_all()
	if ok:
		await _settle_room()
	return ok

## Como o _dash_jump, para a esquerda.
func _dash_jump_left() -> Vector2:
	Input.action_press("move_left")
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

func _dash_jump_right() -> Vector2:
	Input.action_press("move_right")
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
