extends "res://tools/levels/level_builder.gd"

## Gera as salas do Vale dos Colossos (layout_vale.md) a partir de tools/levels/vale/*.txt (gerar_mapas.py, com a
## legenda). Feitas: C1 a C4, com a arte do dev (tools/levels/vale/processar_arte.py).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_vale.gd
## ATENÇÃO: reescreve as cenas do zero (ajustes feitos à mão no editor se perdem).

const CROW := "res://scenes/enemy/vale_gralha.tscn"
const SCAVENGER := "res://scenes/enemy/vale_carniceiro.tscn"
const MEMORY := "res://scenes/enemy/vale_eco_colosso.tscn"
const FOLLOWER := "res://scenes/enemy/vale_seguidor.tscn"
const SEDENTO := "res://scenes/enemy/vale_sedento.tscn"
const ART := "res://assets/sprites/world/vale/"

func _run() -> void:
	out_dir = "res://scenes/world/vale/"
	maps_dir = "res://tools/levels/vale/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	deco_dir = ART
	skin = "vale"
	backdrop_scene = "res://scenes/world/vale/vale_backdrop.tscn"

	# C1. Pé do Colosso: entra-se embaixo (Pântano), a primeira pegada em chão largo e vazio, a volta pelos dedos,
	#     a correia da sandália com as Gralhas, e sai-se por cima, do mesmo lado. No alto (col. 20), a boca do
	#     ombro (C6): vê-se e não se alcança.
	foreground_scene = "res://scenes/world/vale/vale_foreground.tscn"
	begin_room("Vale01Pe", "01_pe.txt")
	painting("vale_pe.png", Rect2i(50, 9, 22, 12))
	strap(44, 67, 9)
	open_sky(0, 13, -6, 0)
	open_sky(30, 77, -6, 0)
	open_sky(72, 77, 1, 4)
	exit_to("ParaOPantano", Vector2(-44, fy(21) - 64), "res://scenes/world/pantano/pantano_04_estufas.tscn", "do_vale")
	entry("do_pantano", spawn_point(), 1)
	door_left(9, "vale_02_braco.tscn")
	shaft_up(20, 23, -3, "vale_06_ombro.tscn", "da_c1", "da_c6")
	drop_slab("EscadaDaLaje", 1, cells_of("S"))
	area_title(6, 16, 21, "Vale dos Colossos Caídos", "Pé do Colosso", {"view_zoom": 0.66, "view_shift": Vector2(180, -60)})
	footprints()
	for c: Vector2i in cells_of("g"):
		crow(c.x, c.y - 1)
	grass(6, 20, 21, 1)
	grass(26, 48, 21, 2, 22.0)
	deco("deco_sandalias.png", mx(15), fy(21)) # de gente: alguém as tirou para correr aqui
	deco("deco_marco.png", mx(36), fy(21))
	deco("deco_dedo.png", mx(45), fy(21))
	deco("deco_ninho.png", mx(50), fy(9))
	grass(0, 19, 9, 5, 20.0)
	grass(32, 43, 9, 6)
	# Iluminação atmosférica: boca do poço do Ombro (atiça curiosidade) e chegada ensolarada no Pé
	light_shaft(cx(21.5), fy(-4), fy(9))
	light_shaft(cx(46), fy(1), fy(21))
	_vale_light(Vector2(mx(3), fy(19)), Color(0.74, 0.88, 0.78), 0.24, 150.0, 0.05) # transição vinda do Pântano
	_vale_light(Vector2(mx(21.5), fy(7)), Color(0.96, 0.88, 0.70), 0.26, 155.0, 0.04) # boca do poço C6
	finish("vale_01_pe.tscn", 72, fy(-5), fy(24))

	# C2. Braço Estendido: a mão fechada (sobe-se pelos nós dos dedos), o Carniceiro sozinho em chão plano e o vão de
	#     10, que só passa com a Passada. A pegada da direita solta uma pedra do alto da mão, que cai no vão. Âncora no
	#     cotovelo. A chaminé de pedra lisa sobe para a C5; a porta da esquerda dá na C3 (fechadas até elas existirem).
	foreground_scene = "res://scenes/world/vila/vila_foreground.tscn" # vento e poeira, céu limpo
	begin_room("Vale02Braco", "02_braco.txt")
	painting("vale_mao_fechada.png", Rect2i(70, 8, 20, 6))
	open_sky(16, 89, -8, 2)
	open_sky(90, 101, -8, 2)
	door_left(14, "vale_03_peito.tscn")
	shaft_up(8, 11, -6, "vale_05_rosto.tscn", "da_c2", "da_c5")
	echo_draft(8, 11, fy(12), fy(-7))
	door_right(96, 14, "vale_01_pe.tscn")
	close_passage(74, 80, 11, 13) # o oco da mão: abre com as Três Batidas (6º Vagante)
	niche_back(90, 5, 6, 3)
	abyss(cx(38), cx(52), fy(19))
	room.get_node("KillZone").set("show_haze", false) # céu aberto: o vão já se lê como queda
	footprints({62: Vector2(cx(68), fy(5))})
	for c: Vector2i in cells_of("c"):
		scavenger(c)
	grass(13, 17, 14, 1)
	grass(28, 38, 14, 2, 22.0)
	grass(51, 57, 14, 3, 20.0)
	grass(62, 65, 14, 4)
	grass(74, 82, 8, 5, 12.0)
	deco("deco_anel.png", mx(31), fy(14))
	deco("deco_marco.png", mx(15), fy(14))
	deco("deco_migalhas.png", mx(54), fy(14))
	calamo_paper("vale", 30, 14) # o rastro do Cálamo começa na C2 e entra na C3
	calamo_paper("vale", 12, 14)
	light_shaft(cx(9.5), fy(-6), fy(14)) # chaminé lisa para o Rosto de Pedra
	light_shaft(cx(45), fy(-3), fy(14)) # sol aberto sobre o vão da Passada
	var anchor_c2 := cells_of("k")
	if not anchor_c2.is_empty():
		_vale_light(Vector2(mx(anchor_c2[0].x), fy(anchor_c2[0].y)), Color(0.56, 0.90, 0.92), 0.34, 165.0, 0.06)
	_vale_light(Vector2(mx(9.5), fy(10)), Color(0.72, 0.92, 0.90), 0.26, 150.0, 0.05) # corrente de eco na chaminé
	finish("vale_02_braco.tscn", 96, fy(-5), fy(19.5))

	# C3. Peito Aberto: o esterno (chão 12) partido no meio. Cai-se dentro do peito: o primeiro Seguidor, com chão livre para
	#     correr até a parede, e no fundo o Veio de Âmbar, que é o Cerco das costelas (col. 56-83). Sobe-se pelas vigas da
	#     esquerda e solta-se a costela, que vira ponte. A porta da esquerda dá na C4.
	#     Cálamo na costela alta (67, 6); faltam a Escuta (47, 21) e o Último Eco (28, 5).
	begin_room("Vale03Peito", "03_peito.txt")
	open_sky(8, 23, -6, 0)
	open_sky(32, 61, -6, 0)
	open_sky(76, 90, -6, 0)
	door_left(12, "vale_04_leito.tscn")
	door_right(96, 12, "vale_02_braco.tscn")
	for c: Vector2i in cells_of("c"):
		scavenger(c)
	for c: Vector2i in cells_of("s"):
		inst(FOLLOWER, room.get_node("Enemies"), "Seguidor1", Vector2(mx(c.x), fy(c.y + 1) - 26))
	for c: Vector2i in cells_of("e"):
		inst(MEMORY, room.get_node("Enemies"), "EcoDeColosso1", Vector2(mx(c.x), fy(c.y + 1) - 26))
	chest(0, 83, 14, 22)
	rib_bridge(37, 12, 40, 53)
	siege()
	calamo_paper("vale", 86, 12)
	var calamo_c3 := inst("res://scenes/npc/calamo.tscn", room, "Calamo", Vector2(mx(67), fy(6)))
	calamo_c3.set("area", "vale")
	calamo_c3.set("unlock_flag", "calamo_vale_encontrado")
	calamo_c3.set("shop_id", "calamo_vale")
	grass(5, 22, 12, 1)
	grass(26, 36, 12, 2, 20.0)
	grass(66, 74, 12, 3, 14.0)
	grass(84, 94, 12, 4)
	deco("deco_marco.png", mx(88), fy(12))
	roots(mx(12), fy(14))
	deco("deco_peito_toco.png", mx(18), fy(22) + 2.0)
	deco("deco_peito_ombreira.png", mx(39), fy(22) + 2.0)
	deco("deco_peito_costelas.png", mx(51), fy(22) + 3.0)
	roots(mx(67), fy(14))
	deco("deco_peito_ambar.png", mx(79), fy(22) + 8.0)
	# Fachos de luz caindo pelo esterno partido + canto acolhedor do Cálamo + brilho quente do Veio/Coração
	light_shaft(cx(46), fy(-4), fy(22))
	light_shaft(cx(51), fy(-4), fy(22))
	_vale_light(Vector2(mx(67), fy(5)), Color(0.95, 0.82, 0.56), 0.30, 145.0, 0.08) # Cálamo na costela alta
	_vale_light(Vector2(mx(78), fy(20)), Color(1.0, 0.76, 0.34), 0.42, 185.0, 0.09) # Veio de Âmbar / Coração do Cerco
	finish("vale_03_peito.tscn", 96, fy(-5), fy(24))

	# C4. Leito do Veloz: a antessala (54-63), com pegadas umas sobre as outras, e a pista reta até o joelho de pedra. O portão
	#     fecha quando ele passa correndo; abre quando se segura a mão dele. O Fragmento VI aparece em cima do joelho.
	begin_room("Vale04Leito", "04_leito.txt")
	open_sky(-6, 51, -4, 1) # a antessala é coberta: a verga do portão se prende nessa pedra
	door_right(64, 16, "vale_03_peito.tscn")
	veloz_arena()
	grass(5, 14, 16, 1)
	grass(20, 27, 16, 2, 12.0)
	grass(38, 50, 16, 3)
	grass(0, 3, 12, 4, 12.0)
	deco("deco_marco.png", mx(62), fy(16))
	light_shaft(cx(28), fy(-2), fy(16))
	light_shaft(cx(12), fy(-2), fy(16))
	_vale_light(Vector2(mx(54), fy(14)), Color(0.98, 0.72, 0.42), 0.30, 160.0, 0.08) # antecipação no portão da pista
	_vale_light(Vector2(mx(2), fy(11)), Color(0.55, 0.92, 0.95), 0.30, 155.0, 0.06) # joelho do Fragmento VI
	finish("vale_04_leito.tscn", 64, fy(-3), fy(18.5))

	# C5. Rosto de Pedra: subida vertical pela barba e pelo andaime do Gorm até a boca, depois nariz (Garra), olho (Titã)
	#     e testa (saída para a C6, fechada até ela existir). Atrás da boca: a garganta (3 pisos rachados para o Impacto e
	#     um Eco de Colosso no fundo, saindo por uma porta de um lado só). Na testa: dobra da orelha (parede lisa) com
	#     parede falsa escondendo a Âncora dentro do ouvido.
	begin_room("Vale05Rosto", "05_rosto.txt")
	open_sky(-6, 53, -36, -32)
	shaft_down(8, 11, 22, "vale_02_braco.tscn", "da_c5", "da_c2", 1)
	door_right(48, -25, "vale_06_ombro.tscn")
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(41, -21, 6, 4))
	one_way_door(24, 22, 1)
	for r: int in [10, 14, 18]:
		cracked_floor(33, 36, r)
	for c: Vector2i in cells_of("e"):
		inst(MEMORY, room.get_node("Enemies"), "EcoDeColosso1", Vector2(mx(c.x), fy(c.y + 1) - 26))
	scaffold(16, 21, 7, 22)
	var gorm := Area2D.new()
	gorm.name = "Gorm"
	gorm.set_script(load("res://scripts/world/vale_gorm.gd"))
	gorm.position = Vector2(mx(27), fy(10))
	own(gorm, room)
	var tita := Area2D.new()
	tita.name = "TitaRemanescente"
	tita.set_script(load("res://scripts/world/vale_tita.gd"))
	tita.position = Vector2(mx(31), fy(-9))
	own(tita, room)
	grass(0, 6, 22, 1)
	grass(13, 22, 22, 2, 18.0)
	grass(25, 32, 10, 3, 14.0)
	grass(25, 33, -9, 4, 14.0)
	grass(25, 35, -25, 5, 18.0)
	grass(41, 47, -25, 6, 16.0)
	deco("deco_marco.png", mx(3), fy(22))
	deco("deco_migalhas.png", mx(29), fy(10))
	deco("deco_marco.png", mx(45), fy(-25))
	# Oficina do Gorm, brilho sutil do Olho do Titã e luz aberta na testa
	light_shaft(cx(28), fy(-32), fy(-25))
	_vale_light(Vector2(mx(27), fy(8)), Color(0.96, 0.78, 0.48), 0.34, 165.0, 0.08) # lanterna/oficina do Gorm
	_vale_light(Vector2(mx(31), fy(-11)), Color(0.45, 0.92, 0.88), 0.36, 180.0, 0.05) # Olho do Titã Remanescente
	_vale_light(Vector2(mx(44), fy(-20)), Color(0.56, 0.90, 0.92), 0.28, 130.0, 0.06) # Âncora secreta no ouvido
	finish("vale_05_rosto.tscn", 48, fy(-31), fy(23.5))

	# C6. Ombro: travessia em cima (Seguidor, 3 Gralhas, laje-atalho que cai na C1, vão de 10 com Passada e pedras),
	#     bolso da Lasca de Eco sob piso rachado (Impacto) e cova da clavícula (fora do caminho: lugar do Sedento e Sede da Lâmina).
	begin_room("Vale06Ombro", "06_ombro.txt")
	open_sky(-6, 101, -4, 0)
	door_left(14, "vale_05_rosto.tscn")
	door_right(96, 14, "vale_07_mirante.tscn")
	shaft_down(68, 71, 14, "vale_01_pe.tscn", "da_c6", "da_c1", -1)
	drop_slab("LajeDoOmbro", 0, cells_of("Y"))
	cracked_floor(12, 15, 14)
	for c: Vector2i in cells_of("x"):
		echo_shard("LascaDeEcoVale", mx(c.x), fy(c.y + 1))
	abyss(cx(76), cx(86), fy(20))
	room.get_node("KillZone").set("show_haze", false)
	footprints({64: Vector2(cx(54), fy(9)), 92: Vector2(cx(94), fy(9))})
	for c: Vector2i in cells_of("s"):
		inst(FOLLOWER, room.get_node("Enemies"), "Seguidor1", Vector2(mx(c.x), fy(c.y + 1) - 26))
	for c: Vector2i in cells_of("g"):
		crow(c.x, c.y - 1)
	scaffold(24, 27, 14, 22, [14, 17, 19])
	# Cova da clavícula (fora do caminho obrigatório): elite O Sedento; vencido, deixa a relíquia Sede da Lâmina.
	var elite: Node = inst(SEDENTO, room, "OSedento", Vector2(mx(54), fy(22) - 34.0))
	memory("SedeDaLamina", "sede_da_lamina", 58, 22)
	var drop := Node.new()
	drop.name = "PremioDoSedento"
	drop.set_script(load("res://scripts/world/vila_boss_drop.gd"))
	own(drop, room)
	drop.set("boss", elite)
	drop.set("pickup", room.get_node("Items/SedeDaLamina"))
	drop.set("owned_flag", "vale_sedento_vencido")
	drop.set("appear_delay", 1.2)
	grass(2, 11, 14, 1, 20.0)
	grass(31, 48, 14, 2, 22.0)
	grass(52, 62, 14, 3, 20.0)
	grass(87, 94, 14, 4, 16.0)
	deco("deco_marco.png", mx(6), fy(14))
	deco("deco_migalhas.png", mx(45), fy(14))
	deco("deco_anel.png", mx(89), fy(14))
	light_shaft(cx(25.5), fy(-2), fy(22)) # facho descendo pelo andaime para a cova da clavícula
	light_shaft(cx(69.5), fy(-2), fy(14)) # luz sobre a laje-atalho
	_vale_light(Vector2(mx(55), fy(20)), Color(1.0, 0.58, 0.26), 0.38, 190.0, 0.10) # cova âmbar do Sedento
	_vale_light(Vector2(mx(13.5), fy(15)), Color(0.55, 0.90, 0.94), 0.24, 125.0, 0.06) # bolso da Lasca de Eco
	finish("vale_06_ombro.tscn", 96, fy(-3), fy(24))

	# C7. Mirante: sala de respiro sem inimigos; beiral de baixo com vão de 10 (Passada) para o Fragmento de Memória;
	#     saída da direita liga direto à Ponte Partida (Vila V5), fechando o grande laço do Vale.
	begin_room("Vale07Mirante", "07_mirante.txt")
	open_sky(-6, 77, -6, 0)
	door_left(14, "vale_06_ombro.tscn")
	door_right(72, 10, "res://scenes/world/vila/vila_05_ponte.tscn", "do_vale")
	abyss(cx(28), cx(38), fy(22))
	room.get_node("KillZone").set("show_haze", false)
	footprints()
	scaffold(8, 11, 14, 22, [14, 17, 19])
	grass(1, 7, 14, 1, 16.0)
	grass(13, 19, 14, 2, 16.0)
	grass(25, 69, 10, 3, 20.0)
	grass(13, 26, 22, 4, 14.0)
	deco("deco_marco.png", mx(35), fy(10))
	deco("deco_sandalias.png", mx(58), fy(10))
	# Etapa 5 da Elowen (NPC Viajante): aparece no Mirante após o Veloz parar de correr
	npc_spot("LugarElowenMirante", &"elowen_mirante", "vazio", 50, 10)
	room.get_node("Decor/LugarElowenMirante").set("needs_flag", "veloz_mao_dada")
	# Sala de respiro contemplativa: fachos dourados largos e luz serena
	light_shaft(cx(36), fy(-4), fy(10))
	light_shaft(cx(56), fy(-4), fy(10))
	_vale_light(Vector2(mx(46), fy(8)), Color(1.0, 0.88, 0.64), 0.34, 220.0, 0.04)
	_vale_light(Vector2(mx(10), fy(20)), Color(0.88, 0.84, 0.72), 0.24, 145.0, 0.05)
	finish("vale_07_mirante.tscn", 72, fy(-5), fy(24))
	quit()

func scavenger(c: Vector2i) -> void:
	inst(SCAVENGER, room.get_node("Enemies"), "Carniceiro1", Vector2(mx(c.x), fy(c.y + 1) - 26))

## O chefe, o portão, as pegadas, o prêmio e a cena do fim (ValeVelozFarewell).
func veloz_arena() -> void:
	var floor_y := fy(16)
	var arena := Vector2(cx(4), cx(52))
	var trail_ids: Array[NodePath] = []
	for part: Array in [["PegadasDaAntessala", [62.4, 60.9, 59.6, 58.5, 57.5, 56.6, 55.8, 55.0]], ["PegadasDaPista", [48, 41, 35.5, 31, 27, 23.5, 20, 16, 11]]]:
		var trail := Node2D.new()
		trail.name = part[0]
		trail.set_script(load("res://scripts/world/vale_print_trail.gd"))
		trail.position = Vector2(0, floor_y)
		own(trail, room.get_node("Decor"))
		var marks := PackedFloat32Array()
		for c: float in part[1]:
			marks.append(cx(c))
		trail.set("marks", marks)
		trail_ids.append(NodePath("../Decor/" + str(part[0])))
	var c: Vector2i = cells_of("V")[0]
	var boss: Node = inst("res://scenes/enemy/vale_veloz.tscn", room, "Veloz", Vector2(mx(c.x), floor_y - 1.0))
	boss.set("arena_left", arena.x)
	boss.set("arena_right", arena.y)
	var gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "PortaoDaPista", Vector2(mx(52), floor_y - 64.0))
	gate.set_script(load("res://scripts/world/vila_arena_gate.gd"))
	gate.set("boss", boss)
	gate.set("starts_open", true)
	gate.set("close_sound", &"vale_pedra_cai")
	gate.set("lift_sound", &"vale_pedra_quebra")
	room.set_editable_instance(gate, true)
	gate.get_node("Pillar/Art").set("skin", "vale")
	var j: Vector2i = cells_of("j")[0]
	var frag := scroll("FragmentoDaChama6", "fragmento_chama_6", j.x, j.y + 1)
	frag.set("title", "Fragmento da Chama VI")
	frag.set("subtitle", "Um dos seis Fragmentos da Chama Branca")
	frag.set("art", load("res://assets/sprites/world/vale/fragmento_chama_6.png"))
	var end := Node2D.new()
	end.name = "DespedidaDoVeloz"
	end.set_script(load("res://scripts/world/vale_veloz_farewell.gd"))
	own(end, room)
	end.set("boss", boss)
	end.set("fragment", frag)
	end.set("trails", trail_ids)
	end.set("floor_y", floor_y)
	end.set("arena_x", arena)
	gate.set("farewell", end)

## O peito por dentro (PA4), das colunas c0 a c1. A pintura com o coração vai uma vez, no lugar do Cerco; o resto repete a
## metade sem ele. No vão do esterno (colunas 38 a 54) ela some, e entra a luz de fora.
func chest(c0: int, c1: int, top_row: int, floor_row: int) -> void:
	var hall: Texture2D = load(ART + "parallax/vale_peito.png")
	var heart: Texture2D = load(ART + "parallax/vale_peito_coracao.png")
	# [textura, coluna, coluna, força à esquerda, força à direita]
	for part: Array in [[hall, c0, 34, 1.0, 1.0], [hall, 34, 39, 1.0, 0.0], [hall, 53, 57, 0.0, 1.0], [hall, 57, 61, 1.0, 1.0],
			[heart, 58, 61, 0.0, 1.0], [heart, 61, c1 + 1, 1.0, 1.0]]:
		var piece := Polygon2D.new()
		piece.name = "PeitoAoFundo%d" % room.get_node("DecorBack").get_child_count()
		piece.texture = part[0]
		piece.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		var a := Vector2(cx(part[1]), fy(top_row))
		var b := Vector2(cx(part[2]), fy(floor_row))
		var corners := PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])
		piece.polygon = corners
		var origin := Vector2(cx(58 if part[0] == heart else c0), a.y - 14.0) # o alto da pintura entra na pedra do teto
		var uv := PackedVector2Array()
		for p: Vector2 in corners:
			uv.append((p - origin) / 0.4)
		piece.uv = uv
		var tint := Color(0.86, 0.9, 0.9)
		piece.vertex_colors = PackedColorArray([Color(tint, part[3]), Color(tint, part[4]), Color(tint, part[4]), Color(tint, part[3])])
		own(piece, room.get_node("DecorBack"))

## Raízes secas penduradas do teto (PA3); atrás de tudo que se mexe.
func roots(x: float, ceiling: float) -> void:
	var back := room.get_node("DecorBack")
	var s := Sprite2D.new()
	s.name = "PenduradoRaizes%d" % back.get_child_count()
	s.texture = load(ART + "deco_peito_raizes.png")
	s.offset = Vector2(0, s.texture.get_height() / 2.0)
	s.scale = Vector2(0.5, 0.5)
	s.modulate = Color(0.86, 0.9, 0.9)
	s.position = Vector2(x, ceiling - 2.0)
	own(s, back)

## A costela que vira ponte: `c` = onde se solta; cobre as colunas c0..c1 da linha `row`.
func rib_bridge(c: int, row: int, c0: int, c1: int) -> void:
	var b := Node2D.new()
	b.name = "CostelaPonte"
	b.set_script(load("res://scripts/world/vale_rib_bridge.gd"))
	b.position = Vector2(mx(c), fy(row))
	own(b, room)
	room.move_child(b, layer.get_index()) # atrás da pedra: as pontas entram nela
	b.set("rib_offset", cx(c0) - mx(c) - 10.0)
	b.set("rib_length", cx(c1 + 1) - cx(c0) + 20.0)

## O Cerco das costelas em volta do Veio de Âmbar, e a batida do coração.
func siege() -> void:
	var heart := Node.new()
	heart.name = "Coracao"
	heart.set_script(load("res://scripts/world/vale_heart.gd"))
	own(heart, room)
	var s := Node2D.new()
	s.name = "CercoDasCostelas"
	s.set_script(load("res://scripts/world/vale_rib_siege.gd"))
	own(s, room)
	var vein: Node2D = room.get_node("Items/VeioDeAmbar1")
	s.set("vein_path", s.get_path_to(vein))
	s.set("heart_path", s.get_path_to(heart))
	s.set("reward_point", vein.position)
	s.set("ceiling_y", fy(14))
	s.set("floor_y", fy(22))
	s.set("left_x", cx(56))
	s.set("right_x", cx(84) - 20.0)
	var ground: Array[Vector2] = []
	var air: Array[Vector2] = []
	for col: int in [59, 65, 71, 77, 81]:
		ground.append(Vector2(mx(col), fy(22) - 26.0))
		air.append(Vector2(mx(col), fy(16)))
	s.set("ground_points", ground)
	s.set("air_points", air)

func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	fog_front = 0.5
	fog_back = 0.7
	room.set("ambience", &"vale")
	load_map(map_file)
	for ch: String in ["L", "X", "3", "Q", "Y"]: # pedra especial: também é sólida
		for c: Vector2i in cells_of(ch):
			layer.set_cell(c, 0, SOLID)
	marks.erase("~") # a costela que cai (rib_bridge), não uma laje pendurada
	marks.erase("h") # Último Eco 2: entra com a Investida (a frase dele espera o dev)
	marks.erase("D") # porta de um lado só (C5 tem bloco 2x3 de D; uma única OneWayDoor basta)
	marks.erase("m") # Sede da Lâmina na C6 (senão o level_builder põe uma Mariposa)
	place_marks()
	if not cells_of("L").is_empty():
		tile_art("ParedeLisa", "lisa", cells_of("L"))
	if not cells_of("X").is_empty():
		tile_art("CristalGrosso", "cristal", cells_of("X"))

## Porta de um lado só com a pedra do Vale (`open_side`: 1 abre pela direita, -1 pela esquerda).
func one_way_door(c: int, floor_row: int, open_side: int) -> void:
	var door: Node = inst("res://scenes/world/one_way_door.tscn", room, "PortaTrancada1", Vector2(mx(c), fy(floor_row) - 64.0))
	door.set("open_side", open_side)
	room.set_editable_instance(door, true)
	door.get_node("Pillar/Art").set("skin", "vale")

## Piso rachado da garganta/bolso (Q): quebra com a Técnica Impacto do Gorm e salva no GameManager.
func cracked_floor(c0: int, c1: int, floor_row: int) -> void:
	var f := Area2D.new()
	f.name = "PisoRachado%d" % floor_row
	f.set_script(load("res://scripts/world/sealed_floor.gd"))
	f.position = Vector2((cx(c0) + cx(c1 + 1)) * 0.5, fy(floor_row))
	own(f, room)
	f.set("required_ability", &"impacto")
	f.set("width_tiles", c1 - c0 + 1)
	var list: Array[Vector2i] = []
	for c: int in range(c0, c1 + 1):
		list.append(Vector2i(c, floor_row))
	f.set("cells", list)

## Laje-atalho (ValeDropSlab): mode 0 = laje na C6 que cai com [E]; mode 1 = escada na C1 depois que caiu.
func drop_slab(node_name: String, mode: int, slab_cells: Array) -> void:
	var n := Node2D.new()
	n.name = node_name
	n.set_script(load("res://scripts/world/vale_drop_slab.gd"))
	n.position = Vector2(0, 11)
	own(n, room)
	n.set("mode", mode)
	var list: Array[Vector2i] = []
	list.assign(slab_cells)
	n.set("cells", list)

## Postes e travas de madeira do andaime/vigas (colunas c0..c1, de top_row até floor_row): nada flutua.
func scaffold(c0: int, c1: int, top_row: int, floor_row: int, brace_rows: Array = [7, 10, 13, 16, 19]) -> void:
	var back := room.get_node("DecorBack")
	var x0 := cx(c0) + 6.0
	var x1 := cx(c1 + 1) - 6.0
	var y0 := fy(top_row) + 4.0
	var y1 := fy(floor_row) + 4.0
	var wood := Color(0.28, 0.24, 0.2, 0.92)
	var brace := Color(0.23, 0.2, 0.17, 0.85)
	for side: Array in [["PosteEsq", x0], ["PosteDir", x1]]:
		var p := Polygon2D.new()
		p.name = "Andaime" + str(side[0])
		var x: float = side[1]
		p.polygon = PackedVector2Array([Vector2(x - 5, y0), Vector2(x + 5, y0), Vector2(x + 5, y1), Vector2(x - 5, y1)])
		p.color = wood
		own(p, back)
	for r: int in brace_rows:
		var ya := fy(r) + 6.0
		var yb := minf(fy(r + 3) + 2.0, y1)
		var a := Vector2(x0, ya) if (r % 2 == 1) else Vector2(x1, ya)
		var b := Vector2(x1, yb) if (r % 2 == 1) else Vector2(x0, yb)
		var perp := (b - a).normalized().orthogonal() * 3.5
		var d := Polygon2D.new()
		d.name = "AndaimeTrava%d" % r
		d.polygon = PackedVector2Array([a + perp, b + perp, b - perp, a - perp])
		d.color = brace
		own(d, back)

## Último nó da sala: dá Dash, Garra e atributos a quem a abre sozinha no editor (AreaTestStart).
func _before_pack() -> void:
	var start := Node.new()
	start.name = "InicioDeTeste"
	start.set_script(load("res://scripts/world/area_test_start.gd"))
	own(start, room)

## Pintura única que cobre as células de `cells` (elas continuam sólidas; a arte do terreno as deixa em branco). A imagem
## tem 1 tile de margem em volta, como no molde.
func painting(file: String, cells: Rect2i) -> void:
	cover(cells)
	picture(file, Vector2(cx(cells.position.x - 1), fy(cells.position.y - 1)))

func cover(cells: Rect2i) -> void:
	var art := layer.get_node("Art")
	var rects: Array[Rect2i] = []
	rects.assign(art.get("painted_rects"))
	rects.append(cells)
	art.set("painted_rects", rects)

func picture(file: String, at: Vector2, size := Vector2(0.5, 0.5), flip := false) -> void:
	var parent := room.get_node_or_null("Pinturas")
	if parent == null:
		parent = node2d("Pinturas")
		room.move_child(parent, layer.get_index() + 1) # na frente da pedra, atrás do capim, dos inimigos e do player
	var s := Sprite2D.new()
	s.name = file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = load(ART + file)
	s.centered = false
	s.position = at
	s.scale = size
	s.flip_h = flip
	own(s, parent)

## A correia da sandália em cima da plataforma das colunas c0..c1: ponta presa na perna, meios e a fivela. Um meio sim,
## outro não, vai espelhado: a emenda fica perfeita e a repetição não aparece.
func strap(c0: int, c1: int, row: int) -> void:
	cover(Rect2i(c0, row, c1 - c0 + 1, 1))
	var left: Texture2D = load(ART + "vale_correia_esq.png")
	var middle: Texture2D = load(ART + "vale_correia_meio.png")
	var right: Texture2D = load(ART + "vale_correia_dir.png")
	var x0 := cx(c0) - 24.0 # o encaixe de pedra entra na perna
	var x1 := cx(c1 + 1) + 6.0
	var a := x0 + left.get_width() * 0.5
	var b := x1 - right.get_width() * 0.5
	var count := roundi((b - a) / (middle.get_width() * 0.5))
	var step := (b - a) / count
	for i in count:
		picture("vale_correia_meio.png", Vector2(a + step * i, fy(row)), Vector2(step / middle.get_width(), 0.5), i % 2 == 1)
	picture("vale_correia_esq.png", Vector2(x0, fy(row)))
	picture("vale_correia_dir.png", Vector2(b, fy(row) - 7.0)) # a fivela passa 7 px da linha

func tile_art(node_name: String, kind: String, cells: Array) -> void:
	var art := Node2D.new()
	art.name = node_name
	art.set_script(load("res://scripts/world/cavernas_tile_art.gd"))
	art.position = Vector2(0, 11)
	own(art, room)
	art.set("kind", kind)
	if kind == "lisa":
		art.set("smooth_sheet", load("res://assets/tilesets/ruinas/ruinas_parede_lisa.png"))
		art.set("smooth_scratches", load("res://assets/tilesets/ruinas/ruinas_parede_lisa_riscos.png"))
		art.set("smooth_tint", Color(0.7, 0.76, 0.7))
	var list: Array[Vector2i] = []
	list.assign(cells)
	art.set("cells", list)

## O céu do mapa: apaga a pedra que só marcava a borda do desenho.
func open_sky(c0: int, c1: int, r0: int, r1: int) -> void:
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			layer.erase_cell(Vector2i(c, r))

## Passagem para uma sala que ainda não existe: fechada com pedra.
func close_passage(c0: int, c1: int, r0: int, r1: int) -> void:
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			layer.set_cell(Vector2i(c, r), 0, SOLID)

## As pegadas do mapa (> e <). `stones` = {coluna da pegada: de onde cai a pedra}.
func footprints(stones: Dictionary = {}) -> void:
	for ch: String in [">", "<"]:
		for c: Vector2i in cells_of(ch):
			var f := Area2D.new()
			f.name = "Pegada%d" % c.x
			f.set_script(load("res://scripts/world/vale_footprint.gd"))
			f.position = Vector2(mx(c.x), fy(c.y + 1))
			own(f, room)
			f.set("run_direction", 1 if ch == ">" else -1)
			if stones.has(c.x):
				f.set("stone_from", stones[c.x])

func crow(c: int, row: int) -> void:
	var enemies := room.get_node("Enemies")
	inst(CROW, enemies, "Gralha%d" % (enemies.get_child_count() + 1), Vector2(mx(c), fy(row + 2) - 18.0)) # pousada

func grass(c0: int, c1: int, floor_row: int, seed_value: int, height := 16.0) -> void:
	var g := Node2D.new()
	g.name = "Capim%d" % room.get_node("Decor").get_child_count()
	g.set_script(load("res://scripts/world/vale_grass.gd"))
	g.position = Vector2(cx(c0), fy(floor_row))
	own(g, room.get_node("Decor"))
	g.set("length", cx(c1 + 1) - cx(c0))
	g.set("height", height)
	g.set("seed_value", seed_value)

## Letreiro da área (AreaTitleTrigger); `arrival` = os campos da chegada, com a câmera aberta.
func area_title(c0: int, c1: int, floor_row: int, title: String, subtitle: String, arrival: Dictionary = {}) -> void:
	var a := Area2D.new()
	a.name = "Letreiro"
	a.set_script(load("res://scripts/world/area_title_trigger.gd"))
	a.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	own(a, room)
	a.set("title", title)
	a.set("subtitle", subtitle)
	for key: String in arrival:
		a.set(key, arrival[key])
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, a)

func _vale_light(pos: Vector2, col: Color, energy: float, radius: float, flicker := 0.06) -> void:
	var light := PointLight2D.new()
	light.name = "LuzVale%d" % room.get_node("Decor").get_child_count()
	light.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	light.position = pos
	light.color = col
	light.set("base_energy", energy)
	light.set("radius", radius)
	light.set("flicker", flicker)
	own(light, room.get_node("Decor"))

func npc_spot(node_name: String, npc_id: StringName, kind: String, c: int, floor_row: int) -> void:
	var n := Node2D.new()
	n.name = node_name
	n.set_script(load("res://scripts/world/npc_spot.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room.get_node("Decor"))
	n.set("npc_id", npc_id)
	n.set("kind", kind)
