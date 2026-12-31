extends "res://tools/levels/level_builder.gd"

## Gera as salas K1–K8 das Cavernas de Cristal (layout em docs/01_game_design/layout_cavernas.md) a partir
## dos mapas ASCII de tools/levels/cavernas/. A legenda comum e os helpers estão em level_builder.gd.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_cavernas.gd
## ATENÇÃO: reescreve as cenas cavernas_01..08 do zero (ajustes feitos à mão no editor se perdem).
##
## Letras novas destes mapas (tratadas aqui, sem mexer no level_builder):
##   L parede lisa (sólida; só a Garra sobe)   X cristal grosso (sólido; só a Investida quebra)
##   Z gelo (sólido; a saída para a Cidade)    M cristal que reflete (sólido; teto do Salão dos Espelhos)
##   E escuro (parede de névoa; abre com a Lamparina)   P pilar de cristal (K7; o chefe quebra)
##   Y portão de cristal (abre com o Lapidário vencido)
##   g Golem de Cristal · f Eco Retido · c Prisma Vigia · b Lapidário · V Cristal Vivo
##   T túmulo das Lâminas · n Nara · w Elowen · C Cálamo (lugares vazios) · l lápide
## Arte: o terreno é a skin "cavernas" do RuinTerrainArt (peças do T1 do dev, `processar_terreno.py`); as travas e
## os cristais ainda são desenhados em código (CavernasTileArt, CavernasCrystalCluster).
## Saídas para áreas que ainda não existem ficam fechadas: o alto do K3 (Arquivo Silente, entulho) e o fundo do
## K8 (Cidade Afundada, gelo). A porta da esquerda do K1 já aponta para a Fenda Leste (S4, entrada porta_dir):
## o lado de lá é do chat A (trabalho_paralelo.md).

const SAN := "res://scenes/world/santuario/"
const ENEMY := "res://scenes/enemy/"
const SOLID_MARKS := ["L", "X", "Z", "M"]
const ART_KIND := {"L": "lisa", "X": "cristal", "Z": "gelo", "M": "espelho"}

func _run() -> void:
	out_dir = "res://scenes/world/cavernas/"
	maps_dir = "res://tools/levels/cavernas/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	backdrop_scene = "res://scenes/world/cavernas/cavernas_backdrop.tscn"
	foreground_scene = "res://scenes/world/cavernas/cavernas_foreground.tscn"
	skin = "cavernas"
	deco_dir = "res://assets/sprites/world/cavernas/" # decorações D1–D4 (processar_cenario.py)

	# K1. Galeria Refratária: a porta da área. Do degrau alto da entrada se vê a galeria inteira: o Golem no
	#     chão largo, o Prisma guardando a porta alta da Mina, a chaminé lisa com o Fragmento (Garra).
	begin_room("Cavernas01Galeria", "01_galeria.txt")
	door_left(10, SAN + "santuario_04_fenda.tscn")
	door_right(96, 14, "cavernas_02_mina.tscn")
	shaft_down(44, 47, 22, "cavernas_04_laboratorio.tscn", "da_galeria", "do_laboratorio", 1)
	area_title(0, 12, 10, "Cavernas de Cristal", "Galeria Refratária",
		{"view_zoom": 0.68, "view_shift": Vector2(160, -40), "whisper": true}) # a chegada: a câmera se abre para a paisagem
	lore_stone("estela_cavernas_galeria", mx(10), fy(10))
	echo_crystal("k1", 30, 22)
	falling_crystal(7, 1) # o 1º da área, no degrau da entrada: sem inimigo nem queda por perto (HK, 10.1)
	crystals([[58, 22, false], [86, 14, false], [36, 1, true], [70, 1, true], [6, -9, false]])
	bras_encounter("cavernas", 61, 22, 2) # Brás preso num cristal ("meditação em formato de prisma")
	eco_deposit("DepositoEcoK1", mx(64), fy(22), "cristal_pequeno.png")
	_nara_echo("CristalDissonante1", "nara_eco_1", 21, 22, "\"Eu só atrapalhava...\"") # escondido no canto esquerdo atrás do Golem
	calamo_paper("cavernas", 42, 22) # trilha do Cálamo descendo para a K4
	_entrance_portal("PortalDoSantuario", -56.0, fy(10), -1)
	# Lasca de Eco (Marta): nicho em cima da porta da Mina, guardado pelo Prisma. Só com a Garra.
	echo_shard_niche("LascaDeEco", 96, 2, 3, 2)
	room.set_meta("map_trim", Vector2(0, 80)) # o nicho invadiria a K5 no mapa do mundo
	finish("cavernas_01_galeria.tscn", 96, fy(-12.5), fy(25.5), cx(99) + 16.0)

	# K2. Mina dos Lapidários: arena do Lapidário. A luta começa quando o Vagante desce; a porta da esquerda
	#     tranca (cristal) até ele cair. Vencido: o portão do K3 se desfaz e o túmulo das Lâminas se descobre
	#     (Tarefa 3: twin_blades_tomb.tscn).
	begin_room("Cavernas02Mina", "02_mina.txt")
	door_left(9, "cavernas_01_galeria.tscn")
	door_right(72, 14, "cavernas_03_poco.tscn")
	var lapidario := room.get_node_or_null("Enemies/Lapidario")
	var lock := crystal_gate("TrancaDaArena", cx(-6), fy(5), Vector2(cx(6), cx(4)), "", true)
	var gate := crystal_gate("PortaoDeCristal", cx(71), fy(10), Vector2(cx(1), cx(4)), "lapidario_vencido", false)
	if lapidario != null:
		lapidario.set("arena_lock_path", lapidario.get_path_to(lock))
		lapidario.set("gate_path", lapidario.get_path_to(gate))
	tomb_spot()
	echo_crystal("k2", 24, 18)
	crystals([[48, 18, false], [6, 9, false], [30, 0, true], [58, 0, true]])
	# a mina abandonada: carrinho, escora (atrás), minério; lanternas apagadas do teto
	deco("mina_carrinho.png", mx(14), fy(18))
	deco("mina_escora.png", mx(40), fy(18), true)
	deco("mina_minerio.png", mx(58), fy(18))
	hang("mina_lanterna.png", mx(20), fy(0))
	hang("mina_lanterna.png", mx(52), fy(0))
	# Marta, a Afinadora (npcs_interativos.md 1.5): aparece depois do Lapidário; com o diapasão entregue, muda-se para a Praça.
	npc_spot("LugarMarta", &"marta", "forja_mina", 34, 18)
	room.get_node("Decor/LugarMarta").set("needs_flag", "lapidario_vencido")
	room.get_node("Decor/LugarMarta").set("gone_flag", "marta_diapasao_de_cristal")
	listening("cavernas_mina", 57, 18, "lapidario_vencido", "medo")
	finish("cavernas_02_mina.tscn", 72, fy(-0.5), fy(20)) # fy(20): não invade a K5 no mapa do mundo

	# K3. Poço Cristalino: a Âncora do braço de cima (atrás do portão do Lapidário). As paredes lisas sobem até
	#     a boca do Arquivo Silente (fechada por entulho até ele existir); a alcova da esquerda (só com a Garra)
	#     tem um Veio de Âmbar e o lugar do cristal escondido da Nara (dev, 19/12; o cristal e a voz são do chat A).
	begin_room("Cavernas03Poco", "03_poco.txt")
	door_left(6, "cavernas_02_mina.tscn")
	for c in range(12, 20):
		layer.set_cell(Vector2i(c, -51), 0, SOLID) # entulho na boca do Arquivo
	light_shaft(cx(16), fy(-50), fy(6))
	crystals([[24, 6, false], [8, 6, false], [3, -24, false], [29, -38, false]])
	quest_spot("LugarCristalNara", -2, -26) # col. −2 da alcova (a borda de dentro); o Âmbar fica na −4
	var nara_crystal := Area2D.new()
	nara_crystal.name = "CristalNara"
	nara_crystal.set_script(load("res://scripts/world/cavernas_nara_crystal.gd"))
	nara_crystal.position = Vector2(mx(-2), fy(-26))
	own(nara_crystal, room)
	# Três Batidas (Fase 7D): na parede da prateleira alta (linha -38, só com a Garra). A câmera mostra mais rocha à
	# direita para o nicho caber na tela
	knocking_wall("cavernas_poco", Rect2i(32, -41, 1, 3), Rect2i(33, -41, 3, 3), -1)
	# (O Diapasão da Marta foi movido para K5 Criptas Cristalinas para separar as quests e incentivar exploração.)
	finish("cavernas_03_poco.tscn", 32, fy(-50.5), fy(9.5), cx(37))

	# K4. Laboratório: o cruzamento do braço de baixo, com a Âncora (dev, 22/12) que serve aos dois chefes.
	#     Nara num canto, o cristal
	#     grosso da Investida na parede atrás dela (Fragmento de Memória do outro lado).
	begin_room("Cavernas04Laboratorio", "04_laboratorio.txt")
	shaft_up(44, 47, 9, "cavernas_01_galeria.tscn", "do_laboratorio", "da_galeria")
	echo_draft(44, 47, fy(14), fy(2))
	shaft_down(20, 23, 20, "cavernas_06_espelhos.tscn", "do_laboratorio", "dos_espelhos", 1)
	door_right(96, 20, "cavernas_05_criptas.tscn")
	calamo_paper("cavernas", 48, 20) # trilha do Cálamo logo ao descer da K1
	var calamo_k4 := inst("res://scenes/npc/calamo.tscn", room, "Calamo", Vector2(mx(58), fy(20)))
	calamo_k4.set("area", "cavernas")
	calamo_k4.set("unlock_flag", "calamo_cavernas_encontrado")
	calamo_k4.set("shop_id", "calamo_cavernas")
	npc_spot("LugarNara", &"nara", "cristais", 8, 20, true)
	var nara := Area2D.new()
	nara.name = "Nara"
	nara.set_script(load("res://scripts/world/cavernas_nara.gd"))
	nara.position = Vector2(mx(8), fy(20))
	own(nara, room)
	echo_crystal("k4", 76, 20)
	falling_crystal(30, 12) # em cima do Golem: dá para derrubar nele
	falling_crystal(54, 12) # meio do corredor do Laboratório
	falling_crystal(78, 12) # no caminho para as Criptas
	crystals([[4, 20, false], [12, 20, false], [34, 20, false], [60, 12, true], [88, 12, true]])
	# o laboratório: bancada caída, prateleira de frascos (quebrável), a lente, a cuba
	deco("lab_bancada.png", mx(18), fy(20))
	deco("lab_frascos.png", mx(25), fy(20))
	deco("lab_lente.png", mx(40), fy(20))
	deco("lab_cuba.png", mx(92), fy(20))
	eco_deposit("DepositoEcoK4", mx(84), fy(20), "cristal_pequeno.png")
	finish("cavernas_04_laboratorio.tscn", 96, fy(2), fy(24))

	# K5. Criptas Cristalinas (a Âncora daqui foi para a K4 em 22/12: a corrida até o chefe era de 10 s). Criptas empilhadas sobem à galeria alta;
	#     na ponta dela, o escuro (Lamparina) com um Veio de Âmbar. O buraco do chão é a queda para o chefe:
	#     paredes lisas, só se volta com a Garra. Uma cripta empilhada (cols 36-38, topo na linha 15) encostada
	#     na cripta 3 deixa quem desceu ao chão da direita voltar (dev, 21/12: antes só restava o poço do chefe).
	begin_room("Cavernas05Criptas", "05_criptas.txt")
	door_left(18, "cavernas_04_laboratorio.tscn")
	shaft_down(50, 53, 18, "cavernas_07_coracao.tscn", "das_criptas", "do_coracao", -1)
	darkness()
	echo_crystal("k5", 47, 18)
	cutting_crystals(58, 18, 4) # antes do Prisma do chão da direita (fora do caminho do chefe)
	falling_crystal(42, 0) # entrada da galeria alta (sobre as plataformas)
	falling_crystal(54, 0) # na galeria alta, antes do escuro
	crystals([[56, 18, false], [16, 16, false], [40, 9, false], [50, 0, true]])
	# as criptas: caixões de cristal (um partido), um vaso de flores secas e um atril (atrás: não é lápide)
	deco("cripta_caixao.png", mx(64), fy(18))
	deco("cripta_caixao_quebrado.png", mx(70), fy(18))
	deco("cripta_vaso.png", mx(31), fy(12))
	deco("cripta_atril.png", mx(9), fy(18), true)
	eco_deposit("DepositoEcoK5", mx(22), fy(14), "cristal_pequeno.png") # em cima da cripta 2
	# Três Batidas (Fase 7D): dentro da parede grossa que o Prisma guarda (cols. 68-71)
	knocking_wall("cavernas_criptas", Rect2i(68, 15, 1, 3), Rect2i(69, 15, 3, 3), -1)
	# O Diapasão da Marta: movido da K3 para o fundo direito das Criptas (atrás dos cristais cortantes e do Prisma).
	var fork := scroll("DiapasaoDaMarta", "diapasao_de_cristal", 67, 18)
	fork.set("title", "Diapasão de Cristal")
	fork.set("subtitle", "No cabo, um nome riscado: Marta")
	fork.set("art", load("res://assets/ui/objetos/icone_diapasao_de_cristal.png"))
	# 2º Cristal Dissonante da Nara: escondido na ponta extrema da galeria alta, na beira do escuro.
	_nara_echo("CristalDissonante2", "nara_eco_2", 56, 9, "\"Eles ficaram melhor sem mim...\"")
	finish("cavernas_05_criptas.tscn", 72, fy(-0.5), fy(22))

	# K6. Salão dos Espelhos: o lugar da Elowen (etapa 4), diante do corredor de teto espelhado, e a descida
	#     para o K8. Prismas: aqui a magia volta.
	begin_room("Cavernas06Espelhos", "06_espelhos.txt")
	shaft_up(20, 23, -3, "cavernas_04_laboratorio.tscn", "dos_espelhos", "do_laboratorio")
	echo_draft(20, 23, fy(2), fy(-4))
	shaft_down(64, 67, 14, "cavernas_08_descida.tscn", "dos_espelhos", "da_descida", -1)
	# Etapa 4 da Elowen (sistema_quests.md §3.4): após entregar a Água Parada, ela viaja ao Salão dos Espelhos (mecânica de silêncio)
	npc_spot("LugarElowen", &"elowen_espelhos", "espelho", 36, 14)
	room.get_node("Decor/LugarElowen").set("needs_flag", "elowen_agua_parada")
	echo_crystal("k6", 60, 14)
	# 3º Cristal Dissonante da Nara: escondido no fundo do beco da esquerda, guardado pelo Golem Espelhado.
	_nara_echo("CristalDissonante3", "nara_eco_3", 5, 14, "\"Era melhor nem voltar...\"")
	calamo_paper("cavernas", 62, 14)
	cutting_crystals(56, 14, 2) # logo depois do teto espelhado: embaixo dele o pulo bate no teto e não passa
	# Último Eco (Fase 6, dev 22/12): prateleira na parede esquerda; pulo + dash da viga da linha 5
	# até a ponta livre e um pulo por cima dos cristais cortantes. Quem erra cai no chão do Golem e sobe de novo.
	cutting_crystals(4, 5, 2)
	last_echo("cavernas_espelhos", 1)
	# Coração de Âmbar (dev, 23/12: a Sede da Lâmina, que ficava aqui, vai para o Vale dos Colossos): no fim do beco do Golem, atrás de uma parede rachada (quebra com golpes).
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(0, 11, 4, 3))
	niche_back(0, 11, 4, 3)
	# Golem Espelhado (elite; proposta_elites.md, seção 3): guarda o beco. A maça dele também abre a parede.
	inst(ENEMY + "cavernas_golem_espelhado.tscn", room.get_node("Enemies"), "GolemEspelhado", Vector2(mx(10), fy(14)))
	memory("CoracaoDeAmbar", "coracao_de_ambar", 1, 14)
	# Coração de Eco (dev, 22/12): no alto da direita. Vigas e lajes até a linha 3, um cristal que cai em cima da última e, no fim,
	# 6 tiles de vão (só com pulo + dash) até o nicho dentro do bloco do teto espelhado. Quem erra cai no salão.
	falling_crystal(64, -2)
	niche_back(50, 1, 6, 3)
	memory("CoracaoDeEco", "coracao_de_eco", 52, 4)
	crystals([[9, 14, false], [30, 14, false], [70, 14, false], [10, 0, true]])
	finish("cavernas_06_espelhos.tscn", 72, fy(-4), fy(18))

	# K7. Coração Refletido: arena do Cristal Vivo. Cai-se pelo canto direito; a parede lisa da direita sobe
	#     até a saída (só com a Garra, ganha aqui). Quatro pilares de cristal: cobertura contra o feixe.
	begin_room("Cavernas07Coracao", "07_coracao.txt")
	shaft_up(52, 55, -6, "cavernas_05_criptas.tscn", "do_coracao", "das_criptas")
	pillars()
	crystals([[4, 16, false], [12, 0, true], [40, 0, true]])
	boss_reward()
	finish("cavernas_07_coracao.tscn", 56, fy(-8), fy(19.5))

	# K8. Descida Fria: patamares presos às paredes, alternando os lados (cada queda leva só ao patamar de
	#     baixo). No fundo, o gelo (a Cidade, fechada), um Veio de Âmbar e uma lápide.
	#     Cálamo, o lugar dele nas Cavernas (dev, 22/12: dentro da área, não na entrada): no alto, na beira da descida, desenhando a borda sem descer (falas do
	#     chat A). Logo depois de onde ele para, no fundo, a marca torta da Lira (etapa 4 do arco dele, roteiro
	#     3.8: ela seguiu cansada); a flecha aponta para o gelo, por onde ela foi.
	begin_room("Cavernas08Descida", "08_descida.txt")
	shaft_up(2, 5, -1, "cavernas_06_espelhos.tscn", "da_descida", "dos_espelhos")
	echo_draft(2, 5, fy(4), fy(-4))
	lore_stone("estela_cavernas_descida", mx(6), fy(46))
	echo_crystal("k8", 28, 31)
	npc_spot("LugarCalamoDescida", &"calamo_descida", "borda", 13, 4, true)
	# (Cálamo das Cavernas movido para K4 Laboratório para o mapa ficar acessível logo no início da área.)
	lira_mark("lira_marca_4", mx(22), fy(47), 165.0, 40.0, 80.0)
	# Fôlego Arcano (dev, 22/12): atrás da parede rachada do patamar da linha 25 (quebra com golpes).
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(29, 22, 3, 3))
	niche_back(29, 22, 3, 3)
	memory("FolegoArcano", "folego_arcano", 30, 25)
	crystals([[24, 13, false], [6, 22, false]], Color(0.65, 0.85, 1.0))
	listening("cavernas_descida", 25, 25) # pista: o Fôlego Arcano
	# Duelo-teste de Cássia, a Que Voltou Antes (npcs_interativos.md §1.1): para em 50% HP e deixa Eco Transbordante.
	var cassia := inst("res://scenes/enemy/cassia_boss.tscn", room, "Cassia", Vector2(mx(18), fy(46)))
	memory("EcoTransbordante", "eco_transbordante", 18, 46)
	var drop := Node.new()
	drop.name = "PremioDaCassia"
	drop.set_script(load("res://scripts/world/vila_boss_drop.gd"))
	own(drop, room)
	drop.set("boss", cassia)
	drop.set("pickup", room.get_node("Items/EcoTransbordante"))
	drop.set("owned_flag", "cassia_teste_cavernas")
	drop.set("appear_delay", 0.6)
	finish("cavernas_08_descida.tscn", 32, fy(-4), fy(49.5))
	quit()

# ---------------------------------------------------------------- sala

## Começa a sala: lê o mapa, pinta as letras sólidas novas, a arte das travas, os inimigos e o resto das letras.
func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	fog_front = 0.4 # caverna: pouca névoa na frente (a das Ruínas é de céu aberto)
	fog_back = 0.6
	room.set("ambience", &"cavernas")
	# o atlas da skin "cavernas" guarda a forma; quem pinta é este material (texturas da amostra T0)
	layer.get_node("Art").material = load("res://assets/tilesets/cavernas/cavernas_terreno_material.tres")
	load_map(map_file)
	for ch: String in SOLID_MARKS:
		for c: Vector2i in cells_of(ch):
			layer.set_cell(c, 0, SOLID)
	for ch: String in SOLID_MARKS:
		if cells_of(ch).is_empty():
			continue
		var art := Node2D.new()
		art.name = "Trava" + String(ART_KIND[ch]).capitalize()
		art.set_script(load("res://scripts/world/cavernas_tile_art.gd"))
		art.position = Vector2(0, 11)
		own(art, room)
		art.set("kind", ART_KIND[ch])
		var list: Array[Vector2i] = []
		list.assign(cells_of(ch))
		art.set("cells", list)
	place_marks()
	_place_enemies()

func _place_enemies() -> void:
	var enemies := room.get_node("Enemies")
	var kinds := [["g", "cavernas_golem.tscn", "Golem"], ["f", "cavernas_eco_retido.tscn", "EcoRetido"],
		["c", "cavernas_prisma.tscn", "Prisma"], ["b", "cavernas_lapidario.tscn", "Lapidario"],
		["V", "cavernas_cristal_vivo.tscn", "CristalVivo"]]
	for k: Array in kinds:
		if not ResourceLoader.exists(ENEMY + k[1]):
			if not cells_of(k[0]).is_empty():
				print("  (", k[1], " ainda não existe: ", k[2], " fica de fora)")
			continue
		var cells := cells_of(k[0])
		for i in cells.size():
			var c: Vector2i = cells[i]
			var node_name: String = k[2] if cells.size() == 1 else "%s%d" % [k[2], i + 1]
			inst(ENEMY + k[1], enemies, node_name, Vector2(mx(c.x), fy(c.y + 1)))

## Letreiro da área (AreaTitleTrigger) nas colunas c0..c1, do chão da linha floor_row até 4 acima.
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

## Lugar de NPC (NpcSpot), vazio, em pé no chão da linha floor_row. Quem põe o NPC é o chat A (os arcos).
func npc_spot(node_name: String, npc_id: StringName, kind: String, c: int, floor_row: int, occupied: bool = false) -> void:
	var n := Node2D.new()
	n.name = node_name
	n.set_script(load("res://scripts/world/npc_spot.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	n.visible = not occupied
	own(n, room.get_node("Decor"))
	n.set("npc_id", npc_id)
	n.set("kind", kind)

## Lugar marcado para uma quest (sem nada visível): o chat A troca pelo objeto da quest. Origem no chão da linha
## `floor_row`, no Decor, grupo `lugar_quest`.
func quest_spot(node_name: String, c: int, floor_row: int) -> void:
	var n := Marker2D.new()
	n.name = node_name
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room.get_node("Decor"))
	n.add_to_group(&"lugar_quest", true)

## Cristal que repete uma voz (CavernasEchoCrystal): a frase vem de data/dialog/cavernas_cristal_<id>.tres.
## Fica no Decor, com origem no chão da linha `floor_row`; os três sussurros provisórios se alternam.
var _echo_count := 0
func echo_crystal(id: String, c: int, floor_row: int) -> void:
	_echo_count += 1
	var n := Area2D.new()
	n.name = "CristalQueFala"
	n.set_script(load("res://scripts/world/cavernas_echo_crystal.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room.get_node("Decor"))
	n.set("dialog", load("res://data/dialog/cavernas_cristal_%s.tres" % id))
	n.set("whisper", load("res://assets/audio/ambience/sussurros/provisorio_%d.wav" % ((_echo_count - 1) % 3 + 1)))
	n.set("seed_value", c * 31 + floor_row)

## Cristais de decoração: [coluna, linha do chão (ou do teto, se pendurado), pendurado].
func crystals(list: Array, color := Color(0.3, 0.8, 0.8)) -> void:
	var parent := room.get_node("DecorBack")
	for i in list.size():
		var e: Array = list[i]
		var n := Node2D.new()
		n.name = "Cristais%d" % (i + 1)
		n.set_script(load("res://scripts/world/cavernas_crystal_cluster.gd"))
		var hanging: bool = e[2]
		n.position = Vector2(mx(e[0]), fy(e[1]) if not hanging else fy(e[1]))
		own(n, parent)
		n.set("hanging", hanging)
		n.set("seed_value", e[0] * 31 + e[1])
		n.set("color", color)

## Cristal que cai (FallingCrystal): pende do teto no topo da linha `ceiling_row` (a 1ª linha vazia), na coluna c.
func falling_crystal(c: int, ceiling_row: int) -> void:
	var items := room.find_children("CristalQueCai*", "", false, false)
	inst("res://scenes/world/falling_crystal.tscn", room, "CristalQueCai%d" % (items.size() + 1), Vector2(mx(c), fy(ceiling_row)))

## Cristais cortantes no chão da linha `floor_row`, das colunas c0 a c0 + width - 1 (c0 e width pares: ver a tira).
func cutting_crystals(c0: int, floor_row: int, width: int) -> void:
	var items := room.find_children("CristaisCortantes*", "", false, false)
	var n := inst("res://scenes/world/cutting_crystals.tscn", room, "CristaisCortantes%d" % (items.size() + 1),
		Vector2(cx(c0), fy(floor_row)))
	n.set("width_tiles", width)

## Portão de cristal (CavernasCrystalGate), canto de cima à esquerda em (x, y), tamanho em px.
func crystal_gate(node_name: String, x: float, y: float, size: Vector2, flag: String, lock: bool) -> Node:
	var g := StaticBody2D.new()
	g.name = node_name
	g.set_script(load("res://scripts/world/cavernas_crystal_gate.gd"))
	g.position = Vector2(x, y)
	own(g, room)
	g.set("size", size)
	g.set("open_flag", flag)
	g.set("lock_during_fight", lock)
	return g

## Escuro (CavernasDarkness) cobrindo as células "E" (um retângulo só).
func darkness() -> void:
	var cells := cells_of("E")
	if cells.is_empty():
		return
	var lo: Vector2i = cells[0]
	var hi: Vector2i = cells[0]
	for c: Vector2i in cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	var d := StaticBody2D.new()
	d.name = "Escuro"
	d.set_script(load("res://scripts/world/cavernas_darkness.gd"))
	d.position = Vector2(cx(lo.x), fy(lo.y))
	own(d, room)
	d.set("size", Vector2(cx(hi.x + 1) - cx(lo.x), cx(hi.y + 1) - cx(lo.y)))

## Pilares de cristal (CavernasCrystalPillar) nas colunas "P" (cada par de colunas vira um pilar).
func pillars() -> void:
	var tops := {}
	var bottoms := {}
	for c: Vector2i in cells_of("P"):
		tops[c.x] = mini(tops.get(c.x, c.y), c.y)
		bottoms[c.x] = maxi(bottoms.get(c.x, c.y), c.y)
	var xs: Array = tops.keys()
	xs.sort()
	var n := 0
	var i := 0
	while i < xs.size():
		var x0: int = xs[i]
		var x1: int = xs[i + 1] if i + 1 < xs.size() and xs[i + 1] == x0 + 1 else x0
		n += 1
		var p := StaticBody2D.new()
		p.name = "Pilar%d" % n
		p.set_script(load("res://scripts/world/cavernas_crystal_pillar.gd"))
		p.position = Vector2((cx(x0) + cx(x1 + 1)) / 2.0, fy(bottoms[x0] + 1))
		own(p, room)
		p.set("size", Vector2(cx(x1 + 1) - cx(x0), cx(bottoms[x0] - tops[x0] + 1)))
		i += 2 if x1 != x0 else 1

## Onde o túmulo das Lâminas fica (Tarefa 3). Enquanto a cena não existe, só um marcador.
func tomb_spot() -> void:
	var cells := cells_of("T")
	if cells.is_empty():
		return
	var c: Vector2i = cells[0]
	var pos := Vector2(mx(c.x), fy(c.y + 1))
	if ResourceLoader.exists("res://scenes/world/twin_blades_tomb.tscn"):
		var tomb := inst("res://scenes/world/twin_blades_tomb.tscn", room, "TumuloDasLaminas", pos)
		tomb.set("defeated_flag", "lapidario_vencido")
		var boss := room.get_node_or_null("Enemies/Lapidario")
		if boss != null:
			tomb.set("boss_path", tomb.get_path_to(boss))
	else:
		var m := Marker2D.new()
		m.name = "LugarDoTumulo"
		m.position = pos
		own(m, room.get_node("Decor"))

## K7: o que aparece quando o Cristal Vivo cai (CavernasReward): a Garra (cerimônia de habilidade, como o
## Dash) e o Fragmento II no meio da arena, onde o núcleo caiu; a luz nas paredes lisas da queda e a dica
## da Garra; depois da Garra, a visão curta das Cavernas (data/cutscenes/visao_cavernas.tres).
func boss_reward() -> void:
	var items := room.get_node("Items")
	var garra := inst("res://scenes/world/ability_pickup.tscn", items, "Garra", Vector2(mx(28), fy(16) - 40))
	garra.set("ability_id", &"garra")
	garra.set("title", "Garra")
	garra.set("subtitle", "Agarre as paredes lisas e pule delas.")
	garra.set("art", load("res://assets/sprites/world/cavernas/habilidade_garra.png"))
	var acts: Array[StringName] = [&"jump"]
	garra.set("actions", acts)
	scroll("FragmentoDaChama2", "fragmento_chama_2", 25, 16)
	var frag := items.get_node("FragmentoDaChama2")
	frag.set("title", "Fragmento da Chama II")
	frag.set("subtitle", "Um dos seis Fragmentos da Chama Branca")
	var sprite := frag.get_node("Visual/Sprite2D") as Sprite2D
	sprite.texture = load("res://assets/sprites/world/cavernas/fragmento_chama_2.png")
	sprite.scale = Vector2(0.08, 0.08)
	room.set_editable_instance(frag, true) # guarda a troca da imagem dentro da cena instanciada
	hint(49, 16, ["jump"], "Agarre a parede lisa e pule dela")
	var hint_node := room.get_node("Hints").get_child(room.get_node("Hints").get_child_count() - 1)
	vision_trigger(25, 31, 16, "res://data/cutscenes/visao_cavernas.tres")
	# luz teal nas paredes lisas da queda (a dica de que agora dá para subir)
	var glow := Node2D.new()
	glow.name = "LuzDaQueda"
	own(glow, room)
	for strip: Array in [[cx(52), fy(-8), fy(0)], [cx(56) - 6, fy(-8), fy(16)]]:
		var poly := Polygon2D.new()
		poly.color = Color(0.45, 0.95, 0.9, 0.35)
		poly.polygon = PackedVector2Array([Vector2(strip[0], strip[1]), Vector2(strip[0] + 6, strip[1]),
			Vector2(strip[0] + 6, strip[2]), Vector2(strip[0], strip[2])])
		own(poly, glow)
	var reward := Node2D.new()
	reward.name = "Recompensa"
	reward.set_script(load("res://scripts/world/cavernas_reward.gd"))
	own(reward, room)
	reward.set("boss_path", NodePath("../Enemies/CristalVivo"))
	var paths: Array[NodePath] = [NodePath("../Items/Garra"), NodePath("../Items/FragmentoDaChama2"),
		NodePath("../Hints/" + hint_node.name), NodePath("../LuzDaQueda")]
	reward.set("reward_paths", paths)
	var after: Array[NodePath] = [NodePath("../Visao")]
	reward.set("after_paths", after)
	# a cena da morte: os cristais se apagam um a um; a visão nasce do núcleo, o último
	var farewell := Node2D.new()
	farewell.name = "DespedidaDoCristal"
	farewell.position = Vector2(mx(28), fy(16))
	farewell.set_script(load("res://scripts/world/cristal_farewell.gd"))
	own(farewell, room)
	room.move_child(farewell, room.get_node("Hints").get_index()) # atrás da recompensa e dos pilares
	farewell.set("boss_path", NodePath("../Enemies/CristalVivo"))
	farewell.set("vision_path", NodePath("../Visao"))
	var lights: Array[NodePath] = []
	for n: Node in room.get_node("DecorBack").get_children():
		if n.name.begins_with("Cristais"):
			lights.append(NodePath("../DecorBack/" + n.name))
	for n: Node in room.get_children():
		if n.name.begins_with("Pilar"):
			lights.append(NodePath("../" + n.name))
	farewell.set("crystal_paths", lights)
	reward.set("farewell", farewell)
	room.get_node("Visao").set("prelude_path", NodePath("../DespedidaDoCristal"))
	var ending := Node.new() # fim da demonstração (tirar quando o Pântano abrir)
	ending.name = "FimDaDemo"
	ending.set_script(load("res://scripts/world/demo_ending.gd"))
	own(ending, room)

## Portal pintado de pedra e cristal (arco_cavernas.png) na entrada da K1.
func _entrance_portal(node_name: String, x: float, floor_y: float, near_side: int) -> void:
	var tex: Texture2D = load("res://assets/sprites/world/cavernas/arco_cavernas.png")
	var d := Node2D.new()
	d.name = node_name
	d.set_script(load("res://scripts/world/door_depth.gd"))
	d.position = Vector2(x, floor_y)
	d.set("opening_size", Vector2(72.0, 124.0))
	d.set("arch_top", true)
	d.set("near_side", near_side)
	d.set("bevel_width", 10.0)
	d.set("recess_color", Color(0.02, 0.03, 0.04, 0.92))
	d.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	var full_h := 136.0
	var s := full_h / float(tex.get_height())
	d.set("back_texture", tex)
	d.set("back_height", full_h)
	d.set("back_offset", Vector2(0.0, 4.0))
	d.set("back_tint", Color(0.74, 0.78, 0.82, 1.0))
	d.set("front_texture", tex)
	var jamb_w := 56.0
	var reg_x := float(tex.get_width()) - jamb_w if near_side > 0 else 0.0
	var center_off_x := (reg_x + jamb_w * 0.5 - float(tex.get_width()) * 0.5) * s
	d.set("front_region", Rect2(reg_x, 0.0, jamb_w, float(tex.get_height())))
	d.set("front_height", 128.0)
	d.set("front_offset", Vector2(center_off_x, 2.0))
	d.set("front_tint", Color(0.82, 0.86, 0.90, 1.0))
	d.set("shadow_width", 128.0)
	own(d, room.get_node("DecorBack"))
	var light := PointLight2D.new()
	light.name = "LuzPortalSantuario"
	light.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	light.position = Vector2(x + 18.0, floor_y - 60.0)
	light.color = Color(0.72, 0.86, 0.94)
	light.set("base_energy", 0.28)
	light.set("radius", 115.0)
	light.set("flicker", 0.08)
	own(light, room.get_node("Decor"))

## Cristal dissonante da Nara (quebrável com golpes; 3 espalhados em K1, K5 e K6).
func _nara_echo(node_name: String, flag_name: String, col: int, floor_row: int, whisper: String) -> void:
	var e := Node2D.new()
	e.name = node_name
	e.set_script(load("res://scripts/world/cavernas_nara_echo.gd"))
	e.position = Vector2(mx(col), fy(floor_row))
	e.set("flag_name", flag_name)
	e.set("whisper_text", whisper)
	own(e, room)


