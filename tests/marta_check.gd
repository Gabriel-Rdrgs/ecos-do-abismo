extends SceneTree

## Teste automático da Marta, a Afinadora, e da afinação das armas (npcs_interativos.md, 1.5).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/marta_check.gd
## Confere:
## - WeaponTuning: preço, bloqueios, +1..+5 só com o que é pedido, +10% de dano por nível, save e referência intacta;
## - as 3 Lascas de Eco (uma por área) e o diapasão: alcançados com a Garra, pulando de verdade; pegos uma vez só;
## - a Lasca Pura não existe nas áreas de hoje (dev: só no fim do jogo); guardada por um chefe, aparece quando ele cai (na hora e ao voltar);
## - Marta: some até o Lapidário cair, encontro, entrega do diapasão, "Afinar", e muda da Mina para a Praça;
## - a tela: o 1º aperto pergunta, o 2º afina; Esc desiste.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const W := "res://scenes/world/"
const MINA := W + "cavernas/cavernas_02_mina.tscn"
const PRACA := W + "santuario/santuario_02_praca.tscn"
## sala, coluna e linha do chão de onde se começa a subir, lado da parede lisa
const NICHES := [
	["ruinas/ruinas_02_escadaria", 46.0, -13.0, "move_right"],
	["vila/vila_03_capela", 68.5, 20.0, "move_right"],
	["cavernas/cavernas_01_galeria", 94.5, 14.0, "move_right"],
]
var fails := 0
var gm: Node
var inv: Node
var tuning: GDScript
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func fy(r: float) -> float: return 11.0 + 32.0 * r

func _initialize() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _open(scene: String, keep_enemies := false) -> void:
	_release_all()
	change_scene_to_file(scene)
	await _frames(30)
	p = current_scene.get_node("Player")
	var enemies := current_scene.get_node_or_null("Enemies")
	if enemies != null and not keep_enemies:
		for e: Node in enemies.get_children():
			e.free()

func _release_all() -> void:
	for a: String in ["move_left", "move_right", "jump"]:
		Input.action_release(a)

func _tap_jump(frames: int) -> void:
	Input.action_press("jump")
	await _frames(frames)
	Input.action_release("jump")

## Sobe segurando `dir`, pulando sempre que agarra ou está no chão, até `done`.
func _climb(dir: String, done: Callable, max_sec: float) -> bool:
	Input.action_press(dir)
	var claw: Node = p.get("claw")
	var t := 0.0
	while t < max_sec and not done.call():
		if (bool(claw.get("is_clinging")) and float(p.get("current_stamina")) >= float(p.get("jump_stamina_cost"))) or p.is_on_floor():
			await _tap_jump(16)
			t += 16.0 / 60.0
		await physics_frame
		t += 1.0 / 60.0
	return done.call()

func _put(pos: Vector2) -> void:
	p.global_position = pos
	p.set("velocity", Vector2.ZERO)
	p.call("_set_stamina", float(p.get("max_stamina")))
	await _frames(10)

func _run() -> void:
	gm = root.get_node("GameManager")
	inv = root.get_node("Inventory")
	tuning = load("res://scripts/systems/weapon_tuning.gd")
	gm.call("new_game")
	await _check_rules()
	gm.call("new_game")
	for n: Array in NICHES:
		await _check_niche(n)
	check(int(inv.call("count", "lasca_de_eco")) == NICHES.size(), "as %d Lascas estão na bolsa" % NICHES.size())
	await _open(PRACA)
	check((current_scene.get_node("Decor/LugarMarta") as Node).get_node_or_null("FornalhaFria") != null, "antes dela, a fornalha da Praça está fria")
	await _open(W + str(NICHES[0][0]) + ".tscn")
	check(current_scene.get_node_or_null("Items/LascaDeEco") == null, "Lasca pega não volta")
	await _check_pure()
	await _check_marta()
	root.get_node("SaveManager").call("delete_save")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)

func _damage(weapon: Resource) -> int:
	return int(load("res://scripts/systems/combat_calculator.gd").call("calculate_physical_damage", p.get("stats"), weapon))

func _check_rules() -> void:
	await _open(W + "santuario/santuario_01_escada.tscn")
	var weapons: Node = p.get("weapons")
	var id := &"espada_longa_cinzenta"
	var base := _damage(weapons.get("current"))
	var block: Dictionary = tuning.get("Block")
	check(int(tuning.call("block_reason", p, id)) == block["NO_SHARDS"], "sem Lasca não afina")
	inv.call("add", "lasca_de_eco", 10)
	check(int(tuning.call("block_reason", p, id)) == block["NO_ECO"] and not tuning.call("tune", p, id), "sem Eco também não")
	p.call("add_eco", 20000)
	check(tuning.call("tune", p, id) and int(p.get("eco")) == 19400 and int(inv.call("count", "lasca_de_eco")) == 9, "+1: 1 Lasca e 600 de Eco")
	check(_damage(weapons.get("current")) == int(base * 1.1), "+10%% de dano na mão (%d -> %d)" % [base, _damage(weapons.get("current"))])
	check(_damage(null) == base, "a arma de referência não muda")
	for i in 3:
		tuning.call("tune", p, id)
	check(int(weapons.call("tuning", id)) == 4 and int(inv.call("count", "lasca_de_eco")) == 0 and int(p.get("eco")) == 11100, "+4: 10 Lascas ao todo")
	check(int(tuning.call("block_reason", p, id)) == block["NO_PURE"], "+5 pede a Lasca Pura")
	inv.call("add", "lasca_pura", 1)
	check(tuning.call("tune", p, id) and int(tuning.call("block_reason", p, id)) == block["MAX"], "+5 é o fim")
	check(_damage(weapons.get("current")) == int(base * 1.5), "+5 = 1,5 vez o dano")
	check(str(weapons.get("current").call("title")).ends_with(" +5"), "o nome mostra o nível")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(weapons.call("to_dict")))
	weapons.call("from_dict", {"equipped": "espada_longa_cinzenta", "known": []})
	check(_damage(weapons.get("current")) == base, "save antigo: nada afinado")
	weapons.call("from_dict", saved)
	check(_damage(weapons.get("current")) == int(base * 1.5), "o save guarda a afinação")

func _check_niche(n: Array) -> void:
	await _open(W + str(n[0]) + ".tscn")
	p.get("abilities").call("unlock", &"garra")
	var shard := current_scene.get_node_or_null("Items/LascaDeEco") as Node2D
	check(shard != null, "%s: tem uma Lasca de Eco" % n[0])
	if shard == null:
		return
	await _put(Vector2(float(n[1]) * 32.0, fy(n[2]) - 28.0))
	# sem Garra nem Pulo Duplo ela não pode ser alcançada pulando
	check(p.global_position.y - shard.global_position.y > 4.5 * 32.0, "%s: fora do alcance de um pulo" % n[0])
	var before := int(inv.call("count", "lasca_de_eco"))
	var got := func() -> bool: return int(inv.call("count", "lasca_de_eco")) > before
	var ok := await _climb(n[3], got, 12.0)
	_release_all()
	check(ok, "%s: com a Garra se chega e se pega" % n[0])
	await _frames(40)

## Uma Lasca Pura como as que virão nos chefes opcionais do fim do jogo (aqui, no posto do Golem Espelhado).
func _guarded_pure() -> Area2D:
	var pure := (load("res://scenes/world/echo_shard.tscn") as PackedScene).instantiate() as Area2D
	pure.name = "LascaPuraDeTeste"
	pure.set("item_id", "lasca_pura")
	pure.set("needs_flag", "golem_espelhado_vencido")
	pure.set("guard_path", NodePath("../../Enemies/GolemEspelhado"))
	pure.position = Vector2(8.5 * 32.0, fy(14) - 28.0)
	current_scene.get_node("Items").add_child(pure)
	return pure

func _check_pure() -> void:
	var room := W + "cavernas/cavernas_06_espelhos.tscn"
	await _open(room, true)
	check(current_scene.get_node_or_null("Items/LascaPura") == null, "Golem Espelhado: não guarda Lasca Pura")
	var pure := _guarded_pure()
	var golem := current_scene.get_node("Enemies/GolemEspelhado")
	check(not pure.visible and not pure.monitoring, "Lasca Pura: escondida enquanto o chefe que a guarda vive")
	golem.emit_signal("died")
	await _frames(120)
	check(pure.visible and pure.monitoring, "ele cai: ela aparece")
	gm.call("set_flag", "golem_espelhado_vencido")
	await _open(room)
	pure = _guarded_pure()
	check(pure.visible and pure.monitoring, "save antigo, já vencido: ela espera na sala")
	await _put(pure.global_position)
	await _frames(40)
	check(int(inv.call("count", "lasca_pura")) == 1, "Lasca Pura na bolsa")

func _marta() -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == "marta" and n.has_method("can_talk"):
			return n as Node2D
	return null

## Vai até ela, fala e fecha a conversa. Devolve o id da conversa ("" se abriu o menu).
func _talk(marta: Node2D) -> String:
	await _put(marta.global_position + Vector2(40, -28))
	await _frames(100)
	var ids: Array[String] = []
	marta.connect("talked", func(id: String) -> void: ids.append(id), CONNECT_ONE_SHOT)
	marta.call("talk")
	var box: Node = marta.get("_box")
	if box == null or not box.has_method("next_line"):
		return ""
	box.call("close")
	await _frames(30)
	return ids[0] if not ids.is_empty() else ""

func _check_marta() -> void:
	await _open(MINA)
	check(_marta() == null, "Mina: ninguém enquanto o Lapidário corta")
	gm.call("set_flag", "lapidario_vencido")
	await _open(MINA)
	var marta := _marta()
	check(marta != null, "Mina: com ele vencido, Marta está lá")
	check(await _talk(marta) == "marta_encontro", "primeiro o encontro")
	check(await _talk(marta) == "marta_lasca_pura", "ela repara na Lasca Pura")
	check(await _talk(marta) == "marta_conversa_1", "sem o diapasão, só conversa")
	await _open(W + "cavernas/cavernas_05_criptas.tscn")
	var fork_node := current_scene.get_node_or_null("Items/DiapasaoDaMarta") as Node2D
	check(fork_node != null, "Criptas (K5): DiapasaoDaMarta está no fundo direito")
	await _put(fork_node.global_position + Vector2(-48.0, -24.0))
	var got := func() -> bool: return gm.call("has_flag", "diapasao_de_cristal")
	Input.action_press("move_right")
	var t := 0.0
	while t < 3.0 and not got.call():
		await _frames(2)
		t += 2.0 / 60.0
	_release_all()
	check(got.call(), "Criptas (K5): player coleta o Diapasão de Cristal")
	check(bool(inv.call("owns", "diapasao_de_cristal")), "ele aparece no inventário")
	await create_timer(3.0).timeout
	paused = false
	await _open(MINA)
	marta = _marta()
	check(await _talk(marta) == "marta_diapasao_de_cristal", "ela recebe o diapasão")
	check(not bool(inv.call("owns", "diapasao_de_cristal")), "e ele sai do inventário")
	marta.call("talk")
	var menu: Node = marta.get("_box")
	check((menu.get("buttons") as Array).map(func(b: Button) -> String: return b.text) == ["Conversar", "Afinar", "Sair"], "o menu ganha Afinar")
	menu.call("_choose", &"tune")
	await _frames(20)
	var screen: Node = marta.get("_box")
	check(screen.name == "TuningScreen" and paused, "a tela abre e o jogo pausa")
	p.call("add_eco", 600)
	var weapons: Node = p.get("weapons")
	screen.call("press", 0)
	check(int(weapons.call("tuning", &"espada_longa_cinzenta")) == 0, "o 1º aperto só pergunta")
	screen.call("press", 0)
	check(int(weapons.call("tuning", &"espada_longa_cinzenta")) == 1, "o 2º afina")
	screen.call("close")
	await create_timer(0.4).timeout
	check(not paused and marta.get("_box") == null, "fechar devolve o jogo")
	await _open(MINA)
	check(_marta() == null, "depois ela já não está na Mina")
	await _open(PRACA)
	marta = _marta()
	check(marta != null, "está na Praça do Santuário")
	check((current_scene.get_node("Decor/LugarMarta") as Node).get_node_or_null("FornalhaFria") == null, "a fornalha da Praça está acesa")
	# a forja (arte do dev, 23/12): longe, ela martela na bigorna, virada para ela
	var hits := [0]
	marta.connect("worked", func(at: Vector2) -> void:
		var anvil: Node2D = current_scene.get_node("Decor/LugarMarta/Forja/Bigorna")
		if absf(at.x - anvil.global_position.x) < 6.0:
			hits[0] += 1)
	await create_timer(3.0).timeout
	check(hits[0] >= 1, "longe, ela martela em cima da bigorna")
	var hero: Node2D = root.get_node("GameManager").call("current_player")
	var from := hero.global_position
	hero.global_position = marta.global_position + Vector2(-40, -28)
	await create_timer(1.2).timeout
	check(marta.get("anim") == "falando" and (marta.get_node("Sprite2D") as Sprite2D).flip_h, "chegando pela esquerda, ela se vira para o player")
	hero.global_position = from
	await create_timer(1.4).timeout
	check(marta.get("anim") == "martelando" and not (marta.get_node("Sprite2D") as Sprite2D).flip_h, "ele sai: ela volta para a bigorna")
	check((current_scene.get_node("Decor/LugarMarta") as Node).get_node_or_null("Forja/Lanterna") != null, "a lanterna do lugar dela foi para o gancho da forja, acesa")
	var talks: Object = load("res://scripts/systems/npc_talks.gd").call("find", "marta")
	check(talks.call("next") == "marta_fase1_1", "e as conversas são outras")
