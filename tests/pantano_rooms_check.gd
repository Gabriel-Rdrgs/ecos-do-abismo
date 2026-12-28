extends SceneTree

## Teste automático das salas M1–M4 do Pântano (layout_pantano.md, seções 2 e 5; etapa 3).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/pantano_rooms_check.gd
## Confere:
## - as quatro salas abrem, têm a respiração e o som do Pântano, e toda porta leva a uma sala que existe;
## - névoa só na M2 e na M4 (nunca na M1 nem na M3), e longe da Âncora da M4;
## - lodo (M1): um golpe comum da F2 (77), volta ao chão seguro, sem pogo;
## - névoa (M2): nada no calmo; na expiração, o 1º segundo é de graça e depois 46 a cada 1,2 s; saiu, parou;
## - o relógio é um só (não recomeça na porta) e para para sempre com a marca do Rei;
## - a decoração das 9 salas fica apoiada no chão (toco de espera, fonte, grade e armário são as exceções).
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const DIR := "res://scenes/world/pantano/"
const ROOMS := ["pantano_01_margem", "pantano_02_charco", "pantano_03_academia", "pantano_04_estufas",
	"pantano_05_torre", "pantano_06_brejo", "pantano_07_lagoa", "pantano_09_canal", "pantano_10_patio"]
const DECOR_ROOMS := ["pantano_01_margem", "pantano_02_charco", "pantano_03_academia", "pantano_04_estufas",
	"pantano_05_torre", "pantano_06_brejo", "pantano_07_lagoa", "pantano_08_trono", "pantano_09_canal",
	"pantano_10_patio"]
## Peças presas na parede ou na bacia: o pé não fica no chão livre, de propósito.
const DECOR_ANCHORED := ["Fonte", "Grade", "Armario"]
const WITH_MIST := ["pantano_02_charco", "pantano_04_estufas", "pantano_06_brejo", "pantano_07_lagoa"]
const BREATH := "res://scripts/world/pantano_breath.gd"
var fails := 0
var breath_script: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	breath_script = load(BREATH)
	var gm := root.get_node("GameManager")
	gm.new_game()

	# --- as salas ---
	for r: String in ROOMS:
		var room: Node = (load(DIR + r + ".tscn") as PackedScene).instantiate()
		check(room.has_node("Respiracao"), "%s: tem a respiração" % r)
		check(room.get("ambience") == &"pantano", "%s: som do Pântano" % r)
		for x: Node in room.get_node("Exits").get_children():
			var target := str(x.get("target_scene"))
			check(ResourceLoader.exists(target), "%s: %s leva a %s" % [r, x.name, target.get_file()])
		var mists := room.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Nevoa"))
		check(mists.is_empty() != WITH_MIST.has(r), "%s: névoa %s" % [r, "sim" if WITH_MIST.has(r) else "não"])
		if room.has_node("Checkpoint"):
			var anchor := (room.get_node("Checkpoint") as Node2D).position
			for m: Node2D in mists:
				var w := float(m.get("width_tiles")) * 32.0
				var gap := maxf(m.position.x - anchor.x, anchor.x - (m.position.x + w))
				check(gap > 320.0, "%s: Âncora longe da névoa (%.0f px)" % [r, gap])
		room.free()

	for r: String in DECOR_ROOMS:
		_check_decor_grounded((load(DIR + r + ".tscn") as PackedScene).instantiate())

	# --- lodo (M1) ---
	change_scene_to_file(DIR + "pantano_01_margem.tscn")
	await wait(0.8)
	var p: CharacterBody2D = current_scene.get_node("Player")
	var mud: Node2D = current_scene.get_node("Lodo1")
	check(not mud.get_node("PogoBox").is_in_group(&"pogo_obstacle"), "lodo: não aceita pogo")
	check(int(mud.call("hit_damage")) == 77, "lodo: golpe comum da F2 (%d)" % int(mud.call("hit_damage")))
	var mud_mid := mud.global_position + Vector2(float(mud.get("width_tiles")) * 16.0, 0.0)
	p.global_position = mud_mid + Vector2(120.0, -28.0) # no chão, ao lado do poço
	await wait(0.6)
	var hp: int = p.get("current_hp")
	p.global_position = mud_mid + Vector2(0.0, -40.0)
	await wait(0.4)
	check(int(p.get("current_hp")) == hp - 77, "caiu no lodo: %d → %d" % [hp, int(p.get("current_hp"))])
	await wait(1.5)
	check(p.global_position.y < mud.global_position.y and absf(p.global_position.x - mud_mid.x) > 60.0,
		"voltou ao chão seguro (%.0f, %.0f)" % [p.global_position.x, p.global_position.y])

	# --- névoa (M2) ---
	breath_script.set("clock", 0.0)
	change_scene_to_file(DIR + "pantano_02_charco.tscn")
	await wait(0.8)
	p = current_scene.get_node("Player")
	var mist: Area2D
	for n: Node in current_scene.get_children():
		if n.name.begins_with("Nevoa") and not (n.get("vents") as PackedInt32Array).is_empty():
			mist = n
	check(mist != null, "M2: o trecho com a boca")
	var inside := mist.global_position + Vector2(float(mist.get("vents")[0]) * 32.0 + 16.0, -28.0)
	p.global_position = inside
	await wait(0.3)
	check(not bool(mist.get("active")), "no calmo, sem névoa")
	hp = p.get("current_hp")
	await wait(0.5)
	check(int(p.get("current_hp")) == hp, "no calmo, não dói")
	breath_script.set("clock", 7.9) # calmo 6 s + inspiração 2 s: a névoa sobe 0,1 s depois daqui
	hp = p.get("current_hp")
	await wait(0.3)
	check(bool(mist.get("active")), "expirou: a névoa sobe")
	await wait(0.6) # 0,8 s dentro da névoa
	check(int(p.get("current_hp")) == hp, "1º segundo de graça")
	await wait(0.35) # 1,15 s
	var tick := hp - int(p.get("current_hp"))
	check(tick == 46, "depois do 1º segundo: 46 (%d)" % tick)
	await wait(1.25)
	check(hp - int(p.get("current_hp")) == 92, "a cada 1,2 s: 46 de novo (%d)" % (hp - int(p.get("current_hp"))))
	p.global_position = Vector2(mist.global_position.x + float(mist.get("width_tiles")) * 32.0 + 160.0, inside.y) # fora
	await wait(0.2)
	hp = p.get("current_hp")
	await wait(1.5)
	check(int(p.get("current_hp")) == hp, "saiu da névoa: parou de doer")

	# --- o relógio é um só ---
	breath_script.set("clock", 5.0)
	change_scene_to_file(DIR + "pantano_03_academia.tscn")
	await wait(0.5)
	var c: float = breath_script.get("clock")
	check(c >= 5.0 and c < 6.5, "o ciclo não recomeça na porta (%.1f s)" % c)
	check(current_scene.has_node("DecorBack/AneisDoPuloDuplo1"), "M3: anéis na beira da galeria")
	check(current_scene.has_node("DecorBack/Fonte1"), "M3: a fonte tem a pintura")
	var biblio := current_scene.get_node_or_null("Decor/Escuta_pantano_biblioteca")
	check(biblio != null and str(biblio.get("after_flag")) == "primeira_da_turma_vencida", "M3: a biblioteca muda a Escuta depois da Primeira")
	var fonte := current_scene.get_node_or_null("Decor/Escuta_pantano_fonte")
	check(fonte != null and str(fonte.get("after_flag")) == "elowen_agua_parada", "M3: a fonte muda a Escuta depois da água entregue")

	# --- M6 antes do Rei: chapéus com pogo, névoa da cova ligada e Último Eco 1 escondido ---
	change_scene_to_file(DIR + "pantano_06_brejo.tscn")
	await wait(0.6)
	var cap1 := current_scene.get_node_or_null("Chapeu1")
	var cap2 := current_scene.get_node_or_null("Chapeu2")
	check(cap1 != null and cap1.get_node("PogoBox").is_in_group(&"pogo_obstacle"), "M6: Chapeu1 aceita pogo")
	check(cap2 != null and cap2.get_node("PogoBox").is_in_group(&"pogo_obstacle"), "M6: Chapeu2 aceita pogo")
	var pit_mist := current_scene.get_node_or_null("NevoaDaCova")
	check(pit_mist != null and bool(pit_mist.get("active")), "M6: névoa da cova sempre ligada antes do Rei")
	check(current_scene.get_node_or_null("Items/UltimoEco1") == null, "M6: Último Eco 1 escondido antes do Rei")

	# --- M5 Torre: Alunos, Folhas, monta-cargas travado e porta da cripta ---
	change_scene_to_file(DIR + "pantano_05_torre.tscn")
	await wait(0.5)
	check(current_scene.has_node("Enemies/Aluno1") and current_scene.has_node("Enemies/Aluno2"), "M5: os 2 Alunos")
	check(current_scene.has_node("Enemies/Folhas"), "M5: grupo de Folhas Soltas no dormitório")
	check(str(current_scene.get_node("Enemies/Folhas").get("page_lore")) == "pantano_pagina_dormitorio", "M5: as Folhas deixam a página da aula")
	check(current_scene.has_node("MontaCargas") and current_scene.has_node("TravaDoMontaCargas"), "M5: monta-cargas travado")
	check(current_scene.has_node("Decor/Lapide_pantano_cripta"), "M5: lápide da cripta")
	check(int(current_scene.get_node("PortaTrancada1").get("open_side")) == 1, "M5: porta da cripta abre pela direita (M7)")
	await _check_lift()

	# --- M7 Lagoa e M9 Canal: Cálamo, Lasca de Eco, Âncora escondida e Escuta ---
	change_scene_to_file(DIR + "pantano_07_lagoa.tscn")
	await wait(0.5)
	check(current_scene.has_node("Calamo"), "M7: Cálamo na margem oeste")
	check(current_scene.has_node("Exits/ParaCripta"), "M7: saída para a cripta da M5 (fecha o círculo)")
	change_scene_to_file(DIR + "pantano_09_canal.tscn")
	await wait(0.5)
	check(current_scene.has_node("Items/LascaDeEco"), "M9: Lasca de Eco no túnel da grade")
	check(current_scene.has_node("Checkpoint"), "M9: Âncora escondida atrás da parede falsa")
	check(current_scene.has_node("Decor/Escuta_pantano_comporta"), "M9: Escuta da comporta")
	check(current_scene.has_node("Enemies/Folhas"), "M9: Folhas Soltas na passarela")
	check(current_scene.has_node("Enemies/Fungo2"), "M9: segundo Fungo na passarela do alto")
	check(current_scene.has_node("PingoDaGrade"), "M9: a grade pinga enquanto o brejo respira")
	change_scene_to_file(DIR + "pantano_02_charco.tscn")
	await wait(0.4)
	check(current_scene.has_node("Items/ReservatorioDeEco"), "M2: reservatório de Eco no beiral")
	check(current_scene.get_node_or_null("Items/VeioDeAmbar1") == null, "M2: o beiral não paga Veio de Âmbar")
	change_scene_to_file(DIR + "pantano_04_estufas.tscn")
	await wait(0.4)
	check(current_scene.has_node("GaiolaDeDesafio"), "M4: gaiola de desafio no chão das estufas")
	change_scene_to_file(DIR + "pantano_05_torre.tscn")
	await wait(0.4)
	check(current_scene.has_node("Items/ReservatorioDeEco"), "M5: reservatório de Eco no quarto do alto")
	check(current_scene.get_node_or_null("Items/VeioDeAmbar1") == null, "M5: o Veio saiu da cripta")
	change_scene_to_file(DIR + "pantano_10_patio.tscn")
	await wait(0.4)
	check(current_scene.has_node("Items/VeioDeAmbar1"), "M10: o Veio de Âmbar fica no alto do pátio")
	check(current_scene.has_node("Exits/ParaEsquerda"), "M10: volta para a Lagoa")
	check(str(current_scene.get_node("Exits/ParaEsquerda").get("target_scene")).ends_with("pantano_07_lagoa.tscn"),
		"M10: a porta da esquerda leva à Lagoa, não ao Brejo")
	var cap_arts: Dictionary = {}
	var floating_caps: Array[String] = []
	for cap: Node in current_scene.get_children():
		if not str(cap.name).begins_with("Chapeu"):
			continue
		var art := cap.get_node_or_null("Sprite") as Sprite2D
		if art != null and art.texture != null:
			cap_arts[art.texture.resource_path] = true
		var drop := float(cap.get("stem_drop"))
		var stem := cap.get_node_or_null("Caule") as Sprite2D
		if drop >= 12.0 and (stem == null or not stem.visible):
			floating_caps.append(str(cap.name))
		elif drop >= 12.0 and float(cap.call("stem_bottom_y")) < cap.global_position.y + drop - 6.0:
			floating_caps.append(str(cap.name))
	check(cap_arts.size() >= 3, "M10: os chapéus de pogo usam desenhos diferentes %s" % [cap_arts.keys()])
	check(floating_caps.is_empty(), "M10: o caule de cada chapéu desce até o apoio %s" % [floating_caps])
	change_scene_to_file(DIR + "pantano_01_margem.tscn")
	await wait(0.4)
	var mush_arts: Dictionary = {}
	for d: Node in current_scene.get_node("DecorBack").get_children():
		var spr := d as Sprite2D
		if spr == null or spr.texture == null:
			continue
		if spr.texture.resource_path.contains("cogumelo"):
			mush_arts[spr.texture.resource_path] = true
	check(mush_arts.size() >= 3, "M1: os cogumelos do cenário têm chapéu e caule diferentes %s" % [mush_arts.keys()])
	change_scene_to_file(DIR + "pantano_04_estufas.tscn")
	await wait(0.4)
	var cage: Node2D = current_scene.get_node("GaiolaDeDesafio")
	check(float(cage.get("right_x")) - float(cage.get("left_x")) >= 800.0, "M4: a gaiola fecha um chão largo")
	check(cage.get_node_or_null("Selo") != null, "M4: a gaiola tem o selo próprio")
	change_scene_to_file(DIR + "pantano_02_charco.tscn")
	await wait(0.4)
	var chest: Node = current_scene.get_node("Items/ReservatorioDeEco")
	check(chest.get_node_or_null("HurtBox") != null, "M2: o reservatório recebe golpe")
	check(chest.get_node_or_null("Arte") != null, "M2: o reservatório tem a arte própria")
	var hero: CharacterBody2D = current_scene.get_node("Player")
	var eco_before: int = int(hero.get("eco"))
	(chest.get_node("HurtBox") as Area2D).call("take_damage", 10, hero.global_position)
	await wait(0.1)
	check(int(hero.get("eco")) == eco_before + 40, "M2: um golpe solta só uma parte do Eco")
	check(current_scene.has_node("Items/ReservatorioDeEco"), "M2: o cofre continua depois do primeiro golpe")

	# --- o Rei caiu: o Pântano para de respirar e a cova da M6 se abre ---
	gm.call("set_flag", "pantano_respiracao_parada")
	breath_script.set("clock", 11.5)
	change_scene_to_file(DIR + "pantano_04_estufas.tscn")
	await wait(0.8)
	var b: Node = current_scene.get_node("Respiracao")
	check(bool(b.get("stopped")), "com a marca do Rei, parou")
	var any_on := false
	for n: Node in current_scene.get_children():
		if n.name.begins_with("Nevoa") and bool(n.get("active")):
			any_on = true
	check(not any_on, "e a névoa não sobe mais")
	change_scene_to_file(DIR + "pantano_06_brejo.tscn")
	await wait(0.6)
	pit_mist = current_scene.get_node_or_null("NevoaDaCova")
	check(pit_mist != null and not bool(pit_mist.get("active")), "M6: com o Rei morto, a névoa da cova some")
	check(current_scene.get_node_or_null("Items/UltimoEco1") != null, "M6: com o Rei morto, o Último Eco 1 aparece")

	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

## Nada de decoração flutuando: o pé (o meio de 60% da largura) tem que estar inteiro em cima de chão,
## e o espaço logo acima do pé tem que estar livre. Mesma regra de tests/ruinas_v2_route_check.gd.
## O toco dos lugares altos de 2 fica no chão, com o bloco 2x2 em cima: só o chão é cobrado.
func _check_decor_grounded(room: Node) -> void:
	var terrain: TileMapLayer = room.get_node("Terrain")
	var floating: Array[String] = []
	for group in ["Decor", "DecorBack"]:
		var parent := room.get_node_or_null(group)
		if parent == null:
			continue
		for d: Node in parent.get_children():
			var sprite := d as Sprite2D
			if sprite == null or sprite.texture == null:
				continue
			var anchored := false
			for prefix: String in DECOR_ANCHORED:
				if sprite.name.begins_with(prefix):
					anchored = true
			if anchored:
				continue
			var row := roundi((sprite.position.y - 2.0 - 11.0) / 32.0)
			var half := sprite.texture.get_width() * sprite.scale.x * 0.3
			var perch := sprite.name.begins_with("Toco")
			var ok := perch or terrain.get_cell_source_id(Vector2i(floori(sprite.position.x / 32.0), row - 1)) == -1
			var x := sprite.position.x - half
			while x <= sprite.position.x + half:
				if terrain.get_cell_source_id(Vector2i(floori(x / 32.0), row)) == -1:
					ok = false
				x += 8.0
			if not ok:
				floating.append("%s (%.0f, %.0f)" % [sprite.name, sprite.position.x, sprite.position.y])
	check(floating.is_empty(), "%s: decoração toda apoiada no chão %s" % [room.name, floating])
	room.free()

## O monta-cargas desce ao salão e o player consegue sair para a esquerda. Sem a porta, a parede do poço prende quem chegou.
func _check_lift() -> void:
	var lift: Node2D = current_scene.get_node("MontaCargas")
	var player: CharacterBody2D = current_scene.get_node("Player")
	current_scene.get_node("PainelDeBaixo").call("use")
	await wait(0.8)
	check(not bool(lift.call("is_locked")), "M5: a trava do salão solta o monta-cargas")
	player.velocity = Vector2.ZERO
	player.global_position = lift.global_position + Vector2(0, -28)
	for i in 20:
		await physics_frame
	for i in 900:
		if not bool(lift.get("is_moving")) and int(lift.get("stop")) == 1:
			break
		await physics_frame
	check(int(lift.get("stop")) == 1 and not bool(lift.get("is_moving")), "M5: monta-cargas chega no salão")
	Input.action_press("move_left")
	for i in 36:
		await physics_frame
	Input.action_release("move_left")
	for i in 8:
		await physics_frame
	check(player.global_position.x < 736.0 and player.is_on_floor() and player.global_position.y > 700.0,
		"M5: dá para sair do monta-cargas para o salão (x %.0f)" % player.global_position.x)
