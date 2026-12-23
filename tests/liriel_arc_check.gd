extends SceneTree

## Teste automático do arco da Liriel, etapas 1–2 (roteiro_subtexto.md 3.8 e 4.2): a cinza e o Rito do Alívio.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/liriel_arc_check.gd
## Confere:
## - ouvido o aprofundamento, a Liriel entrega a Cinza do Incensário (o item aparece pela marca);
## - a oferta do rito só abre com a cinza E a primeira área nova (fora das Ruínas e do Santuário);
## - ouvida a oferta, o menu dela tem "Rito do Alívio"; aceitar marca o rito ativo;
## - morrer com o rito: o Eco não cai (sem sombra), as salas não passadas a limpo somem do mapa, e cada NPC
##   amigo começa a próxima conversa sem conhecer o jogador (uma vez);
## - o segundo uso com o arco aberto: ela esquece a cinza e a conversa volta à do encontro;
## - morte comum (sem o rito) continua deixando a sombra.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const RITE := "res://scripts/systems/rite_of_relief.gd"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	var rite: GDScript = load(RITE)
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.8).timeout
	var talks: Resource = load("res://scripts/systems/npc_talks.gd").call("find", "liriel")
	var elowen_talks: Resource = load("res://scripts/systems/npc_talks.gd").call("find", "elowen")
	var cinza: Resource = load("res://data/items/cinza_do_incensario.tres")

	# --- Etapa 1: a cinza ---
	for f in ["liriel_encontro", "elowen_encontro", "calamo_met", "liriel_conversa_1", "liriel_conversa_2",
			"liriel_conversa_3", "calamo_fase1_1"]:
		gm.call("set_flag", f)
	talks.call("heard", "liriel_fase1_1")
	check(talks.call("next") == "liriel_fase1_2", "a cinza espera o aprofundamento inteiro")
	talks.call("heard", "liriel_fase1_2")
	check(talks.call("next") == "liriel_cinza_entregue", "aprofundamento ouvido: ela entrega a cinza")
	check(not cinza.call("owned_by_flags"), "antes da conversa, sem a cinza")
	talks.call("heard", "liriel_cinza_entregue")
	check(cinza.call("owned_by_flags"), "depois da conversa, a Cinza do Incensário está com o jogador")
	check(talks.call("next") == "liriel_cinza_1", "depois, as conversas da cinza guardada (o caminho)")
	talks.call("heard", "liriel_cinza_1")
	talks.call("heard", "liriel_cinza_2")

	# --- Etapa 2: a área nova ---
	check(rite.call("area_of", "res://scenes/world/ruinas/ruinas_01.tscn") == "ruinas", "área de uma sala pela pasta")
	check(rite.call("area_of", "res://scenes/world/test_level.tscn") == "", "sala de teste não é área")
	rite.call("on_room_entered", "res://scenes/world/santuario/santuario_05_torre.tscn")
	rite.call("on_room_entered", "res://scenes/world/test_level.tscn")
	check(not gm.call("has_flag", "liriel_area_nova"), "Santuário e salas de teste não abrem a oferta")
	check(talks.call("next") != "liriel_rito_oferta", "sem área nova, nada de rito")
	rite.call("on_room_entered", "res://scenes/world/pantano/pantano_01.tscn")
	check(gm.call("has_flag", "liriel_area_nova"), "a primeira área nova abre a oferta")
	check(talks.call("next") == "liriel_rito_oferta", "a Liriel oferece o rito na conversa")
	check(not rite.call("can_offer"), "o menu só mostra o rito depois da fala")
	talks.call("heard", "liriel_rito_oferta")
	check(rite.call("can_offer"), "ouvida a oferta: o menu mostra o Rito do Alívio")

	# --- Morte comum: sombra ---
	var player: Node = current_scene.get_node("Player")
	player.call("_set_eco", 120)
	gm.call("on_player_death", player)
	check(gm.get("has_lost_eco") and int(gm.get("lost_eco")) == 120, "sem o rito, a morte deixa a sombra")
	gm.call("try_recover_eco", player)
	await create_timer(2.2).timeout

	# --- 1º uso ---
	rite.call("accept")
	check(rite.call("is_active") and not rite.call("can_offer"), "aceito: o rito fica ativo (e sai do menu)")
	gm.set("mapped_rooms", ["res://scenes/world/santuario/santuario_02_praca.tscn"] as Array[String])
	gm.set("visited_rooms", ["res://scenes/world/santuario/santuario_02_praca.tscn",
		"res://scenes/world/santuario/santuario_05_torre.tscn"] as Array[String])
	player.call("_set_eco", 300)
	gm.call("on_player_death", player)
	check(gm.get("has_lost_eco") and int(gm.get("lost_eco")) == 0 and int(player.get("eco")) == 300,
		"com o rito, o Eco não cai (a Sombra nasce vazia, para cobrar a mana)")
	gm.call("try_recover_eco", player)
	check(not rite.call("is_active"), "o rito foi usado")
	check((gm.get("visited_rooms") as Array) == ["res://scenes/world/santuario/santuario_02_praca.tscn"],
		"as salas desde o último descanso somem do mapa")
	check(elowen_talks.call("next") == "elowen_esquecido", "a Elowen começa sem conhecer o jogador")
	elowen_talks.call("heard", "elowen_esquecido")
	check(elowen_talks.call("next") != "elowen_esquecido", "só uma vez")
	check(talks.call("next") == "liriel_esquecido", "a Liriel também esquece o jogador")
	talks.call("heard", "liriel_esquecido")
	check(not gm.call("has_flag", "liriel_esqueceu_cinza"), "um uso: ela ainda lembra a cinza")
	await create_timer(2.2).timeout

	# --- 2º uso: ela esquece a cinza ---
	rite.call("accept")
	gm.call("on_player_death", player)
	check(gm.call("has_flag", "liriel_esqueceu_cinza"), "dois usos com o arco aberto: ela esquece a cinza")
	talks.call("heard", "liriel_esquecido")
	var seen := {}
	for i in 6:
		seen[talks.call("next")] = true
	check(seen.has("liriel_conversa_1") and not seen.has("liriel_cinza_1") and not seen.has("liriel_rito_oferta"),
		"a conversa volta à do encontro %s" % [seen.keys()])
	check(rite.call("can_offer"), "ela continua oferecendo o rito")
	await create_timer(2.2).timeout

	print("FALHAS: %d" % fails)
	quit(fails)
