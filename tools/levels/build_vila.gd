extends "res://tools/levels/level_builder.gd"

## Gera as salas V1–V5 da Vila Cerrada (layout em docs/01_game_design/layout_vila.md) a partir dos mapas
## ASCII de tools/levels/vila/ (gerados por tools/levels/vila/gen_mapas.py). Legenda e helpers: level_builder.gd.
## Letras só da Vila (tratadas aqui, não no level_builder):
##   v  Vagante Partido (em pé)   l  Lanterneiro Oco (em pé)   C  Carrasco (mini-chefe, em pé; posto em carrasco_arena())
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_vila.gd
## ATENÇÃO: reescreve as cenas vila_01..05 do zero (ajustes feitos à mão no editor se perdem).
##
## Ligações: V1 (direita) ↔ Torre do Sino do Santuário (S5, entrada "porta_esq"; o lado do Santuário é aberto
## depois do merge); V1 ↔ V2 ↔ V3 ↔ V5 por portas; V2 ↔ V4 pela porta arrombada da casa do Coletor ("Entrar") e
## a escada no patamar do alto do poço do porão ("Subir") (VilaPassage; antes era um buraco na rua, dev 18/12). A V5 acaba na quebra da ponte (o outro lado só com a Investida).
## Arte: a da Vila (fundos, terreno e peças pintadas pelo dev, recortadas por tools/levels/vila/process_vila_art.py;
## prompts em docs/05_ai_handoffs/prompts_arte_vila.md). A ponte (guarita, pontas, pilares) ainda é o terreno + o desenho provisório.

const SANTUARIO_TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
const PARTIDO := "res://scenes/enemy/vila_partido.tscn"
const VIGILIA := "res://scenes/enemy/vila_vigilia.tscn"
const LANTERNEIRO := "res://scenes/enemy/vila_lanterneiro.tscn"
const CARRASCO := "res://scenes/enemy/vila_carrasco.tscn"
const MOTH := "res://scenes/enemy/enemy_moth.tscn"
## Dano da mariposa na Vila: fraco da F2 (460 / 8 golpes).
const VILA_MOTH_DAMAGE := 58
const WEAPON_STONE := "res://scenes/world/weapon_stone.tscn"
const VILA_ART := "res://assets/sprites/world/vila/"

func _run() -> void:
	out_dir = "res://scenes/world/vila/"
	maps_dir = "res://tools/levels/vila/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	shaft_dust = 30
	deco_dir = "res://assets/sprites/world/santuario/" # provisório: o que não existe lá vem das Ruínas

	# V1. Portões Fechados (4 x 1,3 telas): o player chega da Torre do Sino (direita). A muralha (col. 52–57)
	#     fecha a rua: o portão pintado (só abre por dentro) com as ameias em cima. Sobe-se pela torre de vigia
	#     (arte, col. 61–68: as tábuas da face direita e o piso da cabine), desce-se no adarve (col. 58–62), sobe-se
	#     na muralha e abre-se o portão por dentro (atalho). A Âncora da Vila fica na rua, entre as casas (col. 16).
	outdoor()
	begin_room("Vila01Portoes", "01_portoes.txt")
	door_right(96, 12, SANTUARIO_TORRE, "porta_esq")
	door_left(12, "vila_02_ruas.tscn")
	area_title(78, 95, 12, "Vila Cerrada", "Portões Fechados",
		{"view_zoom": 0.64, "view_shift": Vector2(-120, -60), "sound": &"vila_rajada", "sound_volume": 6.0}) # a chegada: a câmera se abre para a paisagem
	lore_stone("vila_edito", cx(76), fy(12)) # na rua, antes da torre de vigia
	prop("deco_telhas", cx(84), fy(12))
	lamp_post(80, 12)
	prop("deco_poco", cx(31), fy(12))
	lamp_post(18, 12)
	prop("deco_barril", cx(14) + 8, fy(12))
	prop("deco_lenha", cx(44), fy(12))
	eco_deposit("DepositoEcoV1", cx(26), fy(12))
	prop("deco_oratorio", cx(48), fy(12)) # o oratório da Lótus antes do portão
	city_wall(52, 57, 58, 62, 12)
	watchtower(cx(61), 12)
	# Último Eco (Fase 6, dev 22/12): nicho dentro da muralha; a parede rachada dá para o adarve
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(54, 4, 3, 2))
	niche_back(54, 4, 4, 2)
	last_echo("vila_muralha", -1) # de testa na parede do fundo, de costas para quem quebra a rachada
	room.get_node("DecorBack").move_child(room.get_node("DecorBack/SustentacaoPoterna"), -1)
	for partido: String in ["Partido1", "Partido2"]: # não patrulham até a Âncora
		room.get_node("Enemies/" + partido).set("patrol_range", 192.0)
	moth(38, 7) # sobre a casa de dentro do portão, longe da Âncora (col. 16)
	var f_v1_a := facade(8, 12, 8.5, 3, "batida_ruinas_ponte", 1)
	wall_lantern(f_v1_a, -102.0, -108.0)
	chimney_smoke(f_v1_a, Vector2(52.0, -148.0))
	var f_v1_b := facade(22, 12, 6.0, 2, "batida_vila_porao", 1)
	chimney_smoke(f_v1_b, Vector2(-32.0, -214.0))
	var f_v1_c := facade(38, 12, 8.5, 3, "batida_cavernas_criptas", 1)
	sway_ribbons(f_v1_c, 0.0, -138.0)
	chimney_smoke(f_v1_c, Vector2(54.0, -148.0))
	clothesline(cx(12), fy(12) - 118.0, cx(19), fy(12) - 134.0, 5, 1)
	clothesline(cx(25), fy(12) - 132.0, cx(34), fy(12) - 116.0, 6, 3)
	ambient_whisper(22, 12,
		PackedStringArray(["Psiu… apaga o lampião.", "Tira as crianças da janela.", "É outro deles lá fora…"]),
		PackedStringArray(["Ouviu? O sino não tocou hoje.", "Dizem que o porão calou."]), 226.0)
	perched_birds(cx(7), fy(12) - 140.0, 3)
	perched_birds(cx(55), fy(3), 2)
	var gate: Node = room.get_node("PortaTrancada1")
	door_voice("VozDoVigia", 70, 12, "vila_vigia", "vila_vigia_aberto", "", gate)
	# Três Batidas (Fase 7D): as casas de quem foi achado
	vagante_house("ruinas_ponte", 8, 12, true)
	vagante_house("vila_porao", 22, 12, false)
	vagante_house("cavernas_criptas", 38, 12, true)
	listening("vila_muralha", 59, 12, "", "medo") # pista: o Último Eco dentro da muralha
	finish("vila_01_portoes.tscn", 96, fy(-6), fy(15))

	# V2. Ruas de Lótus (5 x 1,8 telas): três terraços descendo para oeste (A chão 11, B chão 17, C chão 23),
	#     cada um com um beiral para voltar ao de cima. No telhado da casa do terraço B, o Lanterneiro. A Âncora fica na V1
	#     (22/12: nunca na sala da porta do chefe). No C, a casa do Coletor: pela porta arrombada ("Entrar") desce-se ao porão (V4). Sacada alta (Veio de Âmbar) só com Pulo Duplo.
	outdoor()
	begin_room("Vila02Ruas", "02_ruas.txt")
	door_right(120, 11, "vila_01_portoes.tscn")
	door_left(23, "vila_03_capela.tscn")
	calamo_paper("vila", 1, 23) # o rastro do Cálamo, até a porta da Capela
	prop("deco_carroca", cx(102), fy(11))
	prop("deco_barril", cx(90), fy(11))
	lamp_post(88, 11)
	prop("deco_telhas", cx(54), fy(17))
	lamp_post(52, 17)
	bras_encounter("vila", 76, 17, 1) # Brás, o Invicto no lado leste do Terraço B, longe da VozDaFamilia (col 48)
	eco_deposit("DepositoEcoV2", cx(46), fy(17))
	prop("deco_lenha", cx(42), fy(17), false, true)
	prop("deco_oratorio", cx(26), fy(23))
	lamp_post(22, 23)
	moth(102, 6) # perto das janelas acesas do terraço A
	var f_v2_dalia := facade(96, 11, 8.5, 3, "carrasco_vencido", 1) # a casa da Dália: depois do Carrasco, uma janela fica acesa
	chimney_smoke(f_v2_dalia, Vector2(-54.0, -148.0))
	var f_v2_a := facade(110, 11, 6.0, 2, "batida_cavernas_poco", 1)
	wall_lantern(f_v2_a, -70.0, -92.0)
	chimney_smoke(f_v2_a, Vector2(32.0, -214.0))
	var f_v2_b := facade(48, 17, 6.0, 2)
	sway_ribbons(f_v2_b, 0.0, -116.0)
	chimney_smoke(f_v2_b, Vector2(-32.0, -214.0))
	clothesline(cx(100), fy(11) - 120.0, cx(107), fy(11) - 138.0, 5, 2)
	clothesline(cx(51), fy(17) - 124.0, cx(60) + 4.0, fy(17) - 102.0, 5, 4)
	ambient_whisper(110, 11,
		PackedStringArray(["Tranca a tramela.", "Não olha pela fresta…", "Ainda tá na rua?"]),
		PackedStringArray(["O machado parou…", "Será que acabou mesmo?"]), 226.0)
	ambient_whisper(48, 17,
		PackedStringArray(["Fica quieto, já vai passar…", "Fecha a cortina."]),
		PackedStringArray(["Deixa uma fresta aberta.", "A rua tá mais quieta."]), 226.0)
	perched_birds(cx(102), fy(11) - 34.0, 3)
	perched_birds(cx(26), fy(23) - 48.0, 2)
	rooftop_cat(cx(60) + 18.0, fy(13)) # gato de telhado na beirada oeste do telhado do terraço B
	# a casa do Coletor, arrombada: a porta (no desenho, 45 px à esquerda do meio, na escala 1) leva ao porão
	var coletor_spr := prop("casa_coletor", mx(8), fy(23), true, false, COLETOR_SIZE)
	var door_x := mx(8) - 45.0 * COLETOR_SIZE
	var coletor_depth := Node2D.new()
	coletor_depth.name = "PortaDoColetorProfundidade"
	coletor_depth.set_script(load("res://scripts/world/door_depth.gd"))
	coletor_depth.position = Vector2(door_x, fy(23))
	coletor_depth.set("opening_size", Vector2(44.0, 72.0))
	coletor_depth.set("near_side", 1)
	coletor_depth.set("recess_color", Color(0.0, 0.0, 0.0, 0.0))
	coletor_depth.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	coletor_depth.set("front_texture", coletor_spr.texture)
	coletor_depth.set("front_region", Rect2(132.0, 124.0, 14.0, 110.0))
	coletor_depth.set("front_height", 110.0 * coletor_spr.scale.y)
	var jamb_x := coletor_spr.position.x + (139.0 - 192.0) * coletor_spr.scale.x
	var jamb_bottom_y := coletor_spr.position.y + (234.0 - 132.0 + coletor_spr.offset.y) * coletor_spr.scale.y
	coletor_depth.set("front_offset", Vector2(jamb_x - door_x, jamb_bottom_y - fy(23)))
	coletor_depth.set("front_tint", back_tint().lerp(Color.WHITE, 0.15))
	coletor_depth.set("shadow_width", 68.0)
	own(coletor_depth, room.get_node("DecorBack"))
	passage("PortaDoColetor", door_x, fy(23), "vila_04_porao.tscn", "do_porao", "Entrar")
	lore_stone("vila_aviso_coletor", cx(12), fy(23)) # aviso rasgado do Conclave / bilhete do Coletor na porta
	entry("da_rua", Vector2(door_x, py(23)), 1, 0.0)
	dalia_door(96, 11)
	door_voice("VozDaFamilia", 48, 17, "vila_familia", "vila_familia_depois", "carrasco_vencido")
	# Três Batidas (Fase 7D): a casa 21 e o porão murado embaixo do terraço B
	vagante_house("cavernas_poco", 110, 11, false)
	# a parede tem 2 tiles: a linha 20 fica de pé, senão o beiral das cols. 36–39 flutuava
	knocking_wall("vila_porao", Rect2i(40, 21, 1, 2), Rect2i(41, 20, 4, 3), -1)
	listening("vila_janela", 92, 11, "", "medo")
	# --- ONDA 1 (Padrão Cidade das Lágrimas + DS1): Telhados Altos e Oficina do Sineiro (rows -11..-3) ---
	side_door("ParaCapelaAlta", "telhados_esq", false, 120, 4, "vila_03_capela.tscn", "coro_dir")
	# Pilares estruturais contínuos descendo até o chão, movidos para trás das fachadas das casas (índice 0 de DecorBack)
	var db := room.get_node("DecorBack")
	var pre_count := db.get_child_count()
	pillar(cx(23), fy(23), fy(2))
	pillar(cx(29), fy(23), fy(-2))
	pillar(cx(53), fy(17), fy(-2))
	pillar(cx(30), fy(-3), fy(-10))
	pillar(cx(52), fy(-3), fy(-10))
	pillar(cx(64), fy(13), fy(-2))
	pillar(cx(83), fy(11), fy(-2))
	pillar(cx(94), fy(11), fy(-2))
	var roof_vis := Node2D.new()
	roof_vis.name = "TelhadosVisual"
	own(roof_vis, db)
	# Interior pintado a óleo da Oficina do Sineiro (encaixado dentro de cols 26..56, rows -11..-3)
	var oficina_tex: Texture2D = load(VILA_ART + "vila_interior_oficina.png")
	if oficina_tex != null:
		var bg_of := Sprite2D.new()
		bg_of.name = "FundoOficinaSineiro"
		bg_of.texture = oficina_tex
		var ow := 30.0 * 32.0
		var oh := 8.0 * 32.0
		bg_of.scale = Vector2(ow / float(oficina_tex.get_width()), oh / float(oficina_tex.get_height()))
		bg_of.position = Vector2(cx(41), fy(-7))
		bg_of.z_index = -3
		own(bg_of, roof_vis)
	# Garante que pilares e fundo da oficina fiquem sempre ATRÁS das fachadas, casas, varais e do Veio de Âmbar
	var new_nodes: Array[Node] = []
	for i in range(pre_count, db.get_child_count()):
		new_nodes.append(db.get_child(i))
	for i in range(new_nodes.size() - 1, -1, -1):
		db.move_child(new_nodes[i], 0)
	# Luz quente das velas + facho frio da janela gótica dentro da Oficina do Sineiro
	warm_light(Vector2(cx(36), fy(-3) - 42.0), 150.0, 0.44)
	warm_light(Vector2(cx(48), fy(-3) - 38.0), 130.0, 0.36)
	light_shaft(cx(41), fy(-11), fy(-3))
	lore_stone("vila_sineiro", cx(33), fy(-3))
	# Alçapão rachado no teto da Oficina (cols 38..41, row -11): quebra com Queda de Impacto (S+K) para flanquear por cima!
	var roof_seal := Area2D.new()
	roof_seal.name = "PisoSeladoOficina"
	roof_seal.set_script(load("res://scripts/world/sealed_floor.gd"))
	roof_seal.position = Vector2(cx(39.5), fy(-11))
	roof_seal.set("required_ability", &"impacto")
	roof_seal.set("message", "Telhado rachado: use Queda de Impacto (S+K no ar)")
	var roof_cells: Array[Vector2i] = [Vector2i(38, -11), Vector2i(39, -11), Vector2i(40, -11), Vector2i(41, -11)]
	roof_seal.set("cells", roof_cells)
	own(roof_seal, room)
	# Telhado da Oficina & Mirante Contemplativo ("Banco com Quirrel"): facho de luz, pássaros, lampião e Fragmento de Memória
	light_shaft(cx(46), fy(-18), fy(-11))
	lamp_post(48, -11)
	perched_birds(cx(52), fy(-11) - 2.0, 3)
	inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), "FragmentoDosTelhados", Vector2(mx(30), fy(-11) - 23.0))
	lamp_post(74, -3)
	lamp_post(108, -3)
	lamp_post(10, 4)
	# Chuva fina / cinza inclinada ao vento sobre toda a Vila (textura pintada e unshaded para não cintilar)
	var rain := CPUParticles2D.new()
	rain.name = "ChuvaFinaVila"
	rain.light_mask = 0
	var rain_mat := CanvasItemMaterial.new()
	rain_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	rain.material = rain_mat
	rain.texture = load("res://assets/vfx/vfx_nevoa_rastro.png")
	rain.position = Vector2(cx(60), fy(-17))
	rain.amount = 64
	rain.lifetime = 2.6
	rain.preprocess = 2.6
	rain.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rain.emission_rect_extents = Vector2(1950.0, 24.0)
	rain.direction = Vector2(-0.22, 1.0)
	rain.spread = 4.0
	rain.gravity = Vector2(-28.0, 120.0)
	rain.initial_velocity_min = 320.0
	rain.initial_velocity_max = 460.0
	rain.scale_amount_min = 0.025
	rain.scale_amount_max = 0.055
	rain.color = Color(0.72, 0.80, 0.88, 0.26)
	rain.z_index = 2
	own(rain, room.get_node("Decor"))
	finish("vila_02_ruas.tscn", 120, fy(-18), fy(26))

	# V3. Capela da Lótus (3 x 2 telas): a nave (chão 20), a torre da capela à esquerda, câmara do sino (row 5),
	#     refúgio secreto da irmã (Âncora escondida) e o novo Coro Alto (row 1) ligando aos Telhados da V2 (laço DS1!).
	indoor("capela")
	begin_room("Vila03Capela", "03_capela.txt")
	door_right(72, 20, "vila_02_ruas.tscn")
	side_door("ParaTelhadosVila", "coro_dir", true, 72, 1, "vila_02_ruas.tscn", "telhados_esq")
	door_left(8, "vila_05_ponte.tscn")
	capela_arch("SaidaCapelaDirProfundidade", cx(72) + 4.0, fy(20), 1)
	capela_arch("SaidaCapelaEsqProfundidade", cx(0) - 4.0, fy(8), -1)
	prop("altar_capela", cx(40), fy(20))
	warm_light(Vector2(cx(40), fy(20) - 52.0), 130.0, 0.34) # velas quentes no altar da Capela
	prop("banco_capela", cx(48), fy(20))
	prop("banco_virado", cx(56), fy(20))
	eco_deposit("DepositoEcoV3", cx(60), fy(20))
	prop("banco_capela", cx(64), fy(20))
	prop("confessionario", cx(30), fy(20), true) # a voz atrás da grade
	# Cálamo (dev, 22/12: dentro da área, não na entrada): ao pé da torre do sino, no fundo da Capela
	var calamo := inst("res://scenes/npc/calamo.tscn", room, "Calamo", Vector2(mx(13), fy(20)))
	calamo.set("area", "vila")
	calamo.set("unlock_flag", "calamo_vila_encontrado")
	calamo.set("shop_id", "calamo_vila")
	calamo_paper("vila", 67, 20)
	hang_prop("sino_capela", cx(9) + 16, fy(0), 0.7) # na câmara do sino, em cima da torre
	light_shaft(cx(40), fy(6), fy(20)) # do teto da nave
	light_shaft(cx(28), fy(6), fy(20))
	# Iluminação do Coro Alto (row 1) levando aos Telhados da Vila
	light_shaft(cx(50), fy(-4), fy(1))
	warm_light(Vector2(cx(64), fy(1) - 36.0), 120.0, 0.32)
	moth(36, 12) # sob os fachos de luz da nave
	moth(11, 10) # guarda a subida vertical da torre do sino
	# Âncora escondida (dev, 22/12): o refúgio da irmã que "subiu para a torre e levou as velas" (a voz do confessionário)
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(19, 1, 7, 4))
	niche_back(19, 1, 7, 4)
	lit_candles(mx(21), fy(5))
	lit_candles(mx(25) - 4.0, fy(5))
	warm_light(Vector2(cx(23), fy(5) - 40.0), 110.0, 0.3)
	door_voice("VozDoConfessionario", 30, 20, "vila_confessionario", "vila_confessionario_depois", "carrasco_vencido")
	# Lasca de Eco (Marta): nicho no alto da nave, em cima da porta da direita. Só com a Garra (volta depois).
	echo_shard_niche("LascaDeEco", 70, 7, 3, 2, [70, 9, 15], Color(0.46, 0.44, 0.43))
	listening("vila_banco", 63, 20)
	finish("vila_03_capela.tscn", 72, fy(-5.5), fy(23), cx(73) + 16.0) # fy(23): sem pisar no Porão no mapa (18/12)

	# V4. Porão do Coletor (3 x 1,2 telas + poço): chega-se pela escada da casa do Coletor no patamar do alto do
	#     poço (col. 64–69, chão 5) e desce-se pelo poço (col. 60–63) até a antessala. Arena (col. 8–49)
	#     atrás da verga da col. 50–53: o portão fecha quando o Carrasco acorda e abre quando ele cai. No fundo, a
	#     câmara da pedra do machado (col. 0–5), atrás de outro portão. Parede rachada (col. 64): nicho com Âmbar
	#     e o livro do Coletor. Volta-se pelos beirais do poço (linhas 17, 14, 11, 8) até o patamar e a escada.
	indoor("porao")
	begin_room("Vila04Porao", "04_porao.txt")
	# o patamar no alto do poço (col. 64–69, chão 5): escada encaixada atrás das bordas de pedra do nicho
	var escada_tex: Texture2D = load(VILA_ART + "escada_porao.png")
	var escada_depth := Node2D.new()
	escada_depth.name = "EscadaDoColetorProfundidade"
	escada_depth.set_script(load("res://scripts/world/door_depth.gd"))
	escada_depth.position = Vector2(cx(67), fy(5))
	escada_depth.set("opening_size", Vector2(100.0, 112.0))
	escada_depth.set("near_side", 1)
	escada_depth.set("recess_color", Color(0.0, 0.0, 0.0, 0.0))
	escada_depth.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	escada_depth.set("back_texture", escada_tex)
	escada_depth.set("back_height", 142.0) # ultrapassa ~7 px em cada borda, encaixando por trás da pedra do nicho
	escada_depth.set("back_offset", Vector2(0.0, 6.0))
	escada_depth.set("back_tint", Color(0.46, 0.41, 0.37, 1.0))
	escada_depth.set("front_texture", escada_tex)
	# Recorta só o pilar de pedra direito (sem invadir o teto nem a parede de tijolos da col. 70)
	escada_depth.set("front_region", Rect2(252.0, 24.0, 52.0, 224.0))
	var escada_s := 142.0 / 256.0
	escada_depth.set("front_height", 224.0 * escada_s)
	escada_depth.set("front_offset", Vector2((278.0 - 192.0) * escada_s, 6.0 - (256.0 - 248.0) * escada_s))
	escada_depth.set("front_tint", Color(0.52, 0.46, 0.41, 1.0))
	escada_depth.set("shadow_width", 116.0)
	own(escada_depth, room.get_node("DecorBack"))
	passage("EscadaDoColetor", cx(67), fy(5), "vila_02_ruas.tscn", "da_rua", "Subir")
	entry("do_porao", Vector2(cx(66), py(5)), -1, 0.0)
	carrasco_arena(50, 53, 6, 9, 28, 20)
	if ResourceLoader.exists(WEAPON_STONE):
		inst(WEAPON_STONE, room, "PedraDoMachado", Vector2(mx(2), fy(20)))
	# (Veio de Âmbar duplicado removido: Vila mantém apenas 1 Veio na V2; teto global = 15 curas.)
	lore_stone("vila_livro_coletor", cx(68), fy(20))
	# Parede falsa no padrão das Ruínas (véu de tijolos): o nicho (col. 65–69, linhas 17–19) parece rocha maciça
	# até a parede da col. 64 quebrar; só a costura sutil e a poeira da fresta denunciam.
	var w_v4 := room.get_node_or_null("ParedeRachada1")
	if w_v4 != null:
		w_v4.set("secret_rect", Rect2i(65, 17, 5, 3))
	light_shaft(cx(67), fy(1), fy(20)) # a luz da porta da casa, lá em cima
	prop("caixas_numeradas", cx(56), fy(20))
	var c17_spr := prop("caixa_17", cx(58) + 8, fy(20)) # a caixa com o cavalinho
	caixa_17(cx(58) + 8, fy(20), c17_spr)
	prop("caixas_numeradas", cx(46), fy(20), true, true)
	prop("caixas_numeradas", cx(10), fy(20), true)
	add_sway(hang_prop("correntes_ganchos", cx(20), fy(4)), 1.4, 0.9)
	add_sway(hang_prop("correntes_ganchos", cx(38), fy(4)), 1.6, 0.8)
	porao_drips(14, 58, fy(4))
	finish("vila_04_porao.tscn", 72, fy(0), fy(23))

	# V5. Ponte Partida (13 x 1 telas): da porta da torre da capela (direita) até a quebra (col. 10–23).
	#     Vãos de 5, 7 (dash) e 5, a guarita, os topos de pilares, dois Lanterneiros e a Última Vigília (elite, col. 34). Embaixo, o vale: KillZone.
	#     O outro lado (col. 0–9) só se vê: a estrada do Vale espera a Investida.
	outdoor()
	begin_room("Vila05Ponte", "05_ponte.txt")
	for r: int in range(5, 9):
		for c: int in range(-6, 0):
			layer.erase_cell(Vector2i(c, r))
	exit_to("ParaVale", Vector2(-44, fy(9) - 64), "res://scenes/world/vale/vale_07_mirante.tscn", "porta_dir")
	entry("do_vale", Vector2(-78, py(9)), 1)
	door_right(312, 9, "vila_03_capela.tscn")
	abyss(cx(-6), cx(318), fy(16))
	room.get_node("KillZone").set("fire", false) # vale de névoa, sem Fogo do Abismo (18/12)
	vigilia(34, 30, 9)
	# Atalho da ronda (proposta_elites.md, seção 2; diretrizes HK, seção 7): da porta da Capela até a Vigília eram ~69 s.
	# Um alçapão perto dela abre a galeria por dentro da ponte, que sai logo depois da guarita, do lado da Capela.
	watch_hatch("AlcapaoDaRonda", 64, 9, "da_ronda", "da_guarita", true)
	watch_hatch("AlcapaoDaGuarita", 240, 9, "da_guarita", "da_ronda", false)
	lore_stone("vila_estela_ponte", cx(31), fy(9))
	lore_stone("vila_carta_coletor", cx(229), fy(2)) # última folha do Coletor, no topo da guarita no meio da ponte
	# (Veio de Âmbar duplicado removido: Vila mantém apenas 1 Veio na V2; teto global = 15 curas.)
	add_sway(hang_prop("correntes_ganchos", cx(14), fy(0)), 2.2, 1.1)
	add_sway(hang_prop("correntes_ganchos", cx(20), fy(0)), 2.6, 0.95)
	# Face pintada da guarita sobre o bloco de tijolos (col. 226–233, chão 9)
	var guarita_wrap := Node2D.new()
	guarita_wrap.name = "GuaritaFace"
	own(guarita_wrap, room.get_node("Decor"))
	var guarita := _face_sprite("guarita_ponte", guarita_wrap)
	guarita.position = Vector2((cx(226) + cx(234)) * 0.5, fy(9) + 2.0)
	prop("entulho_ponte", cx(27), fy(9)) # a beirada da quebra (arte própria da Vila)
	prop("entulho_ponte", cx(9), fy(9), false, true)
	lamp_post(4, 9, false) # o lampião apagado do outro lado
	lamp_post(184, 9) # pouso firme entre o abismo dos sinos e os pilares alternados
	lamp_post(294, 9) # cabeça da ponte
	prop("entulho_ponte", cx(290), fy(9), false, true)
	perched_birds(cx(285), fy(9), 3)
	# Trecho 1: vão 281..273 com laje rachada que cede no meio (Investida cruza direto)
	crumbling_slab(276, 9, 3)
	# Trecho 2: corredor de espinhos (248..255, 8 tiles) — pogo + dash (ou Investida cancelada antes da guarita)
	bridge_spikes(248, 9, 8)
	# Trecho 4: abismo largo (191..213) — 2 sinos de pogo + laje que cede no meio (Investida cruza reto)
	pogo_bell(209, 8)
	crumbling_slab(201, 9, 3)
	pogo_bell(196, 8)
	# Trecho 5: pilares em alturas alternadas (110..179) — sino de pogo + laje que cede + Mariposa (Investida não serve)
	pogo_bell(160, 8)
	crumbling_slab(152, 9, 3)
	moth(128, 5) # patrulhando entre os pilares altos e baixos
	# Trecho 6: espinhos de rota dupla (87..92) + sino de pogo sobre o vão 71..77
	bridge_spikes(87, 9, 6)
	pogo_bell(74, 8)
	var drizzle := Node2D.new()
	drizzle.name = "Garoa"
	drizzle.set_script(load("res://scripts/world/vila_drizzle.gd"))
	drizzle.set("floor_y", fy(9))
	own(drizzle, room)
	camera_peek(22, 44, 9)
	finish("vila_05_ponte.tscn", 312, fy(-1), fy(15))
	quit()

## Cor do terreno nas salas fechadas: a pedra da rua é clara e, contra o fundo escuro, cada parede parecia um
## bloco recortado e colado (revisão da V4, dev 18/12). O porão é o mais escuro.
const INDOOR_TINT := {"capela": Color(0.74, 0.72, 0.7), "porao": Color(0.5, 0.47, 0.45)}
var terrain_tint := Color.WHITE

## Peças do fundo (DecorBack) nas salas fechadas: um pouco mais claras que o terreno (estão na luz da sala).
func back_tint() -> Color:
	return terrain_tint.lerp(Color.WHITE, 0.35)

## Salas abertas (céu nublado, a Ponte Partida ao longe): arte C0–C5 dos prompts da Vila.
## As cenas de fundo saem de tools/levels/vila/make_vila_backdrops.py; as texturas, de process_vila_art.py.
func outdoor() -> void:
	terrain_tint = Color.WHITE
	skin = "vila"
	backdrop_scene = "res://scenes/world/vila/vila_backdrop.tscn"
	foreground_scene = "res://scenes/world/vila/vila_foreground.tscn"

## Salas fechadas: "capela" (V3, CC4/CC5) ou "porao" (V4, CP0–CP5).
func indoor(place: String) -> void:
	terrain_tint = INDOOR_TINT[place]
	skin = "vila"
	backdrop_scene = "res://scenes/world/vila/vila_%s_backdrop.tscn" % place
	foreground_scene = "res://scenes/world/vila/vila_%s_foreground.tscn" % place

## Começa a sala: lê o mapa, põe as letras padrão e as da Vila.
func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	room.set("ambience", &"vila")
	load_map(map_file)
	(room.get_node("Terrain/Art") as CanvasItem).modulate = terrain_tint
	place_marks()
	place_vila_marks()

## Inimigos da Vila (cena que ainda não existe: pulada, com aviso).
func place_vila_marks() -> void:
	var enemies := room.get_node("Enemies")
	for i in cells_of("v").size():
		var c: Vector2i = cells_of("v")[i]
		_enemy(PARTIDO, enemies, "Partido%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 26))
	for i in cells_of("l").size():
		var c: Vector2i = cells_of("l")[i]
		_enemy(LANTERNEIRO, enemies, "Lanterneiro%d" % (i + 1), Vector2(mx(c.x), fy(c.y + 1) - 26))

func _enemy(path: String, parent: Node, node_name: String, pos: Vector2) -> void:
	if not ResourceLoader.exists(path):
		print("  (sem ", path.get_file(), " ainda: ", node_name, " pulado)")
		return
	inst(path, parent, node_name, pos)

## Última Vigília (elite): de costas na coluna `c`, olhando a quebra. Vencida, deixa a Memória Olhar Faminto onde
## caiu (VilaBossDrop, depois de a lanterna apagar); quem sair sem pegar a encontra na coluna `prize_c`.
func vigilia(c: int, prize_c: int, floor_row: int) -> void:
	var elite: Node = inst(VIGILIA, room.get_node("Enemies"), "UltimaVigilia", Vector2(mx(c), fy(floor_row) - 38))
	memory("OlharFaminto", "olhar_faminto", prize_c, floor_row)
	var drop := Node.new()
	drop.name = "PremioDaVigilia"
	drop.set_script(load("res://scripts/world/vila_boss_drop.gd"))
	own(drop, room)
	drop.set("boss", elite)
	drop.set("pickup", room.get_node("Items/OlharFaminto"))
	drop.set("owned_flag", "olhar_faminto")
	drop.set("appear_delay", 4.6)

## Arena do Carrasco: o chefe (na letra C do mapa, fora do nó Enemies: chefe não renasce), o portão da arena
## (sob a verga das colunas gate_c0..gate_c1; começa aberto e fecha quando ele acorda), o portão da câmara da
## pedra (sob a verga stone_c0..stone_c1; fechado até ele cair) e a Chave do Elevador (escondida até ele cair;
## VilaBossDrop). key_c: onde a chave fica se o player sair sem pegar. floor_row: o chão da arena.
## Os portões são a grade de ferro pintada (VilaArenaGate): a moldura com a grade levantada fica no fundo.
func carrasco_arena(gate_c0: int, gate_c1: int, stone_c0: int, stone_c1: int, key_c: int, floor_row: int) -> void:
	if not ResourceLoader.exists(CARRASCO):
		print("  (sem vila_carrasco.tscn ainda: arena sem chefe)")
		return
	var c: Vector2i = cells_of("C")[0]
	var boss: Node = inst(CARRASCO, room, "Carrasco", Vector2(mx(c.x), fy(c.y + 1) - 1))
	portcullis("PortaoDaArena", gate_c0, gate_c1, floor_row, boss, true, true)
	portcullis("PortaoDaPedra", stone_c0, stone_c1, floor_row, boss, false, true)
	var key: Node = inst("res://scenes/world/ability_pickup.tscn", room.get_node("Items"), "ChaveDoElevador",
		Vector2(mx(key_c), fy(floor_row) - 40))
	key.set("ability_id", &"chave_elevador")
	key.set("title", "Chave do Elevador")
	key.set("subtitle", "Liga o elevador da Fenda Leste, no Santuário.")
	key.set("art", load("res://assets/sprites/world/vila/chave_elevador.png"))
	var no_keys: Array[StringName] = []
	key.set("actions", no_keys)
	var drop := Node.new()
	drop.name = "RecompensaDoCarrasco"
	drop.set_script(load("res://scripts/world/vila_boss_drop.gd"))
	own(drop, room)
	drop.set("boss", boss)
	drop.set("pickup", key)
	# a cena da morte: a corrente se arrasta, ele vira cinza e só então a grade sobe e a chave aparece
	var farewell := Node2D.new()
	farewell.name = "DespedidaDoCarrasco"
	farewell.set_script(load("res://scripts/world/carrasco_farewell.gd"))
	own(farewell, room)
	farewell.set("boss", boss)
	farewell.set("floor_y", fy(floor_row))
	farewell.set("arena_x", Vector2(cx(stone_c1 + 1), cx(gate_c0)))
	for n: String in ["PortaoDaArena", "PortaoDaPedra"]:
		room.get_node(n).set("farewell", farewell)
	drop.set("farewell", farewell)
	drop.set("appear_delay", 1.6)

## Arco gótico pintado (arco_capela.png) com lateralidade 3D para as saídas da Capela da Lótus (V3).
func capela_arch(node_name: String, x: float, floor_y: float, near_side: int) -> Node2D:
	var tex: Texture2D = load(VILA_ART + "arco_capela.png")
	var d := Node2D.new()
	d.name = node_name
	d.set_script(load("res://scripts/world/door_depth.gd"))
	d.position = Vector2(x, floor_y)
	d.set("opening_size", Vector2(60.0, 122.0))
	d.set("arch_top", true)
	d.set("near_side", near_side)
	d.set("bevel_width", 12.0)
	d.set("bevel_color", Color(0.07, 0.06, 0.06, 0.78))
	var full_h := 148.0 # encaixa ~20 px por trás da verga de pedra de cima (sem fresta de céu)
	var s := full_h / 260.0
	d.set("back_texture", tex)
	d.set("back_height", full_h)
	d.set("back_offset", Vector2(0.0, 4.0))
	d.set("back_tint", Color(0.56, 0.50, 0.44, 1.0)) # tom quente escuro igual aos tijolos da Capela
	d.set("front_texture", tex)
	# Recorta o pilar frontal abaixo da verga (y: 36..260) para não sobrepor a parede de tijolos de cima
	var reg := Rect2(174.0, 36.0, 66.0, 224.0) if near_side > 0 else Rect2(0.0, 36.0, 66.0, 224.0)
	d.set("front_region", reg)
	d.set("front_height", 224.0 * s)
	d.set("front_offset", Vector2((87.0 if near_side > 0 else -87.0) * s, 4.0))
	d.set("front_tint", Color(0.64, 0.57, 0.50, 1.0))
	d.set("shadow_width", 108.0)
	own(d, room.get_node("DecorBack"))
	return d

## Luz quente pulsante (reaproveita SantuarioWarmLight sem alterar o Santuário).
func warm_light(pos: Vector2, radius := 115.0, energy := 0.36) -> void:
	var l := PointLight2D.new()
	l.name = "LuzQuente%d" % room.get_node("DecorBack").get_child_count()
	l.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	l.position = pos
	l.set("radius", radius)
	l.set("base_energy", energy)
	own(l, room.get_node("DecorBack"))

## Velas acesas no chão (a arte e os pavios das velas do Santuário).
const CANDLE_WICKS := [Vector2(25, 3), Vector2(15.5, 13), Vector2(37.5, 14.5), Vector2(32, 24), Vector2(23.5, 35), Vector2(49, 33)]
func lit_candles(x: float, floor_y: float) -> void:
	var s := Sprite2D.new()
	s.name = "Velas%d" % int(x)
	s.texture = load("res://assets/sprites/world/santuario/deco_velas.png")
	s.offset = Vector2(0, -30)
	s.scale = Vector2(0.5, 0.5)
	s.position = Vector2(x, floor_y + 1.0)
	own(s, room.get_node("Decor"))
	var flames := Node2D.new()
	flames.name = "Chamas"
	flames.set_script(load("res://scripts/world/candle_flames.gd"))
	own(flames, s)
	var points := PackedVector2Array()
	for w: Vector2 in CANDLE_WICKS:
		points.append(w - Vector2(33, 60))
	flames.set("points", points)
	flames.set("glow_radius", 18.0)

## Lampião da Vila (lampiao_poste.png) com luz quente opcional no vidro e reação a golpes.
func lamp_post(c: int, floor_row: int, lit := true) -> void:
	var s := prop("lampiao_poste", cx(c), fy(floor_row), true)
	var rp := Node.new()
	rp.name = "Reativo"
	rp.set_script(load("res://scripts/world/reactive_prop.gd"))
	rp.set("kind", "lamp")
	rp.set("sound", &"sineta")
	own(rp, s)
	if lit:
		warm_light(Vector2(cx(c) - 6.0, fy(floor_row) - 74.0), 120.0, 0.38)

## Muralha da V1: o portão pintado (VilaGate no lugar da PortaTrancada1: portão fechado na porta, o aberto no
## fundo), as ameias em cima da muralha (colunas w0..w1) e a face do adarve (a0..a1). Ameias e adarve ficam num nó
## próprio ("Muralha"): são a face da pedra do mapa, não decoração apoiada no chão.
func city_wall(w0: int, w1: int, a0: int, a1: int, floor_row: int) -> void:
	var x := (cx(w0) + cx(w1 + 1)) / 2.0
	var gate_tex: Texture2D = load(VILA_ART + "portao_aberto.png")
	var open_depth := Node2D.new()
	open_depth.name = "PortaoAberto"
	open_depth.set_script(load("res://scripts/world/door_depth.gd"))
	open_depth.position = Vector2(x, fy(floor_row))
	open_depth.set("opening_size", Vector2(68.0, 118.0))
	open_depth.set("arch_top", true)
	open_depth.set("near_side", 1)
	open_depth.set("bevel_width", 14.0)
	open_depth.set("bevel_color", Color(0.08, 0.08, 0.09, 0.72))
	open_depth.set("back_texture", gate_tex)
	open_depth.set("back_height", 162.5)
	open_depth.set("back_offset", Vector2(0.0, BACK_SINK))
	open_depth.set("back_tint", back_tint())
	open_depth.set("front_texture", gate_tex)
	open_depth.set("front_region", Rect2(263.0, 0.0, 121.0, 325.0))
	open_depth.set("front_height", 162.5)
	open_depth.set("front_offset", Vector2(65.75, BACK_SINK))
	open_depth.set("front_tint", back_tint().lerp(Color.WHITE, 0.2))
	open_depth.set("shadow_width", 136.0)
	own(open_depth, room.get_node("DecorBack"))
	var gate: Node = room.get_node("PortaTrancada1")
	var side: int = gate.get("open_side")
	gate.set_script(load("res://scripts/world/vila_gate.gd")) # troca o script: os exports voltam ao padrão
	gate.set("open_side", side)
	gate.set("closed_art", load(VILA_ART + "portao_fechado.png"))
	gate.set("art_offset_x", x - (gate as Node2D).position.x)
	var wall := Node2D.new()
	wall.name = "Muralha"
	own(wall, room.get_node("DecorBack"))
	# as ameias em cima da muralha (9 tiles), atrás da pedra: só aparece o que passa do topo
	var ameias := _face_sprite("ameias", wall)
	ameias.position = Vector2(x, fy(floor_row) - 32.0 * 9.0 + 4.0)
	# a poterna (arco de 4 tiles livres) sob o adarve, com arte pintada (poterna.png) e lateralidade 3D;
	# nome "Sustentacao..." em DecorBack informa ao verificador estrutural que os pilares apoiam o adarve
	var arch_x := (cx(a0) + cx(a1 + 1)) / 2.0
	var poterna_tex: Texture2D = load(VILA_ART + "poterna.png")
	var poterna := Node2D.new()
	poterna.name = "SustentacaoPoterna"
	poterna.set_script(load("res://scripts/world/door_depth.gd"))
	poterna.position = Vector2(arch_x, fy(floor_row))
	poterna.set("height", 128.0)
	poterna.set("opening_size", Vector2(86.0, 108.0))
	poterna.set("arch_top", true)
	poterna.set("near_side", 1)
	poterna.set("bevel_width", 14.0)
	poterna.set("bevel_color", Color(0.08, 0.08, 0.09, 0.72))
	poterna.set("back_texture", poterna_tex)
	poterna.set("back_height", 134.0)
	poterna.set("back_offset", Vector2(0.0, 4.0))
	poterna.set("back_tint", back_tint())
	poterna.set("front_texture", poterna_tex)
	poterna.set("front_region", Rect2(247.0, 0.0, 73.0, 268.0))
	poterna.set("front_height", 134.0)
	poterna.set("front_offset", Vector2(61.75, 4.0))
	poterna.set("front_tint", back_tint().lerp(Color.WHITE, 0.2))
	poterna.set("shadow_width", 138.0)
	own(poterna, room.get_node("DecorBack"))
	# a face do adarve na frente da pedra da passarela (2 tiles de altura: linhas 6–7), sem cobrir o arco
	var front := Node2D.new()
	front.name = "Adarve"
	own(front, room.get_node("Decor"))
	var adarve := _face_sprite("adarve", front)
	adarve.region_enabled = true
	adarve.region_rect = Rect2(0, 0, adarve.texture.get_width(), 128)
	adarve.offset.y = 64.0
	adarve.position = Vector2(arch_x, fy(floor_row) - 32.0 * 6.0 - 4.0)

## Sprite de uma peça da Vila (escala do jogo), com o pé no ponto do nó, dentro de `parent`.
func _face_sprite(file: String, parent: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = file.capitalize().replace(" ", "")
	s.texture = load(VILA_ART + file + ".png")
	s.scale = Vector2(0.5, 0.5)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	own(s, parent)
	return s

## Torre de vigia (arte torre_vigia, com o canto esquerdo em x e o pé no chão floor_row). A colisão sai das medidas
## da arte (px da imagem, 2x o jogo): o plinto de pedra é one-way (fica atrás da estrada e não bloqueia quem sai da
## poterna); as três tábuas da face direita e o piso da cabine são de um lado só (sobe-se por baixo).
const TOWER_PLINTH := Rect2(0, 745, 415, 180)                 # x, topo, largura, altura (até o pé)
const TOWER_PLANKS := [[330, 480, 713], [320, 462, 569], [315, 455, 405], [80, 452, 264]] # x0, x1, topo
func watchtower(x: float, floor_row: int) -> void:
	var art := prop("torre_vigia", x, fy(floor_row), true)
	art.position.x = x + art.texture.get_width() / 4.0
	var foot := fy(floor_row) + BACK_SINK + float(ART_FOOT.get("torre_vigia", 0.0)) # o pé da arte no jogo
	var art_y := func(row: float) -> float: return foot - (art.texture.get_height() - 1 - row) / 2.0
	var body := StaticBody2D.new()
	body.name = "TorreDeVigia"
	body.collision_layer = 16
	body.collision_mask = 0
	own(body, room)
	var plinth := CollisionShape2D.new()
	plinth.name = "Plinto"
	var rect := RectangleShape2D.new()
	var top: float = art_y.call(TOWER_PLINTH.position.y)
	rect.size = Vector2(TOWER_PLINTH.size.x / 2.0, fy(floor_row) - top)
	plinth.shape = rect
	plinth.one_way_collision = true # atrás da rua: não trava a saída da poterna
	plinth.position = Vector2(x + rect.size.x / 2.0, top + rect.size.y / 2.0)
	own(plinth, body)
	for i in TOWER_PLANKS.size():
		var p: Array = TOWER_PLANKS[i]
		var plank := CollisionShape2D.new()
		plank.name = "Tabua%d" % i
		var r := RectangleShape2D.new()
		r.size = Vector2((p[1] - p[0]) / 2.0, 8.0)
		plank.shape = r
		plank.one_way_collision = true
		plank.position = Vector2(x + (p[0] + p[1]) / 4.0, art_y.call(p[2]) + 4.0)
		own(plank, body)
	# Lanterneiro Oco em cima da cabine da torre de vigia (pedido do dev, 18/12)
	_enemy(LANTERNEIRO, room.get_node("Enemies"), "LanterneiroTorre",
		Vector2(mx(64), art_y.call(TOWER_PLANKS[3][2]) - 26.0))

## Mariposa de Cinza (inimigo voador das Ruínas, scenes/enemy/enemy_moth.tscn) na coluna c, linha row.
## Na Vila (faixa F2) ela dá o dano de inimigo fraco da F2 (diretrizes HK, seção 4).
func moth(c: int, row: int) -> void:
	var enemies := room.get_node("Enemies")
	var node_name := "Mariposa%d" % (enemies.get_child_count() + 1)
	_enemy(MOTH, enemies, node_name, Vector2(mx(c), fy(row)))
	var m := enemies.get_node_or_null(node_name)
	if m != null:
		m.set("tier", DifficultyTiers.Tier.F2)
		m.set("attack_damage", VILA_MOTH_DAMAGE)

## Portão de grade sob a verga das colunas c0..c1 (o vão de 4 tiles até o chão floor_row): o VilaArenaGate (com
## a colisão e a grade fechada) e, no fundo, a moldura com a grade levantada (aparece quando ele abre).
func portcullis(node_name: String, c0: int, c1: int, floor_row: int, boss: Node, starts_open: bool, with_depth: bool = false) -> void:
	var x := (cx(c0) + cx(c1 + 1)) / 2.0
	var open_node: Node2D
	if with_depth:
		var tex: Texture2D = load(VILA_ART + "grade_aberta.png")
		var depth := Node2D.new()
		depth.name = node_name + "Profundidade"
		depth.set_script(load("res://scripts/world/door_depth.gd"))
		depth.position = Vector2(x, fy(floor_row))
		depth.set("opening_size", Vector2(92.0, 118.0))
		depth.set("near_side", 1) # batente direito na frente (player passa por trás), esquerdo atrás (player passa pela frente)
		depth.set("bevel_width", 20.0)
		depth.set("back_texture", tex)
		depth.set("back_height", 128.0)
		depth.set("back_offset", Vector2(0.0, 2.0))
		depth.set("back_tint", back_tint())
		depth.set("front_texture", tex)
		depth.set("front_region", Rect2(243.0, 0.0, 59.0, 256.0))
		depth.set("front_height", 128.0)
		depth.set("front_offset", Vector2(60.75, 2.0))
		depth.set("front_tint", back_tint().lerp(Color.WHITE, 0.25))
		depth.set("shadow_width", 128.0)
		own(depth, room.get_node("DecorBack"))
		open_node = depth
	else:
		var frame := prop("grade_aberta", x, fy(floor_row), true)
		frame.name = node_name + "Moldura"
		var s := 128.0 / frame.texture.get_height()
		frame.scale = Vector2(s, s)
		frame.offset = Vector2(0, -frame.texture.get_height() / 2.0)
		frame.position = Vector2(x, fy(floor_row) + 2.0)
		open_node = frame
	var gate: Node = inst("res://scenes/world/boss_gate.tscn", room, node_name, Vector2(x, fy(floor_row) - 64))
	gate.set_script(load("res://scripts/world/vila_arena_gate.gd"))
	gate.set("boss", boss)
	gate.set("starts_open", starts_open)
	gate.set("closed_art", load(VILA_ART + "grade_fechada.png"))
	gate.set("open_art", gate.get_path_to(open_node))
	(gate as CanvasItem).modulate = back_tint()

## Fachada de casa com venezianas que fecham quando o player chega (VilaShutters), com o meio na coluna c e o pé
## no chão da linha floor_row. Fica no DecorBack (atrás do player). keep_flag/keep_window: a janela que não fecha.
## Peças ATRÁS do terreno (DecorBack: fachadas, casas, portas) afundam no chão: a beirada da rua cobre a base e
## a casa fica atrás da calçada, não equilibrada em cima do muro (dev, 18/12: "as casas não estão no nível do
## piso"). BACK_SINK vale para todas; ART_FOOT é o que cada arte tem ABAIXO da base da parede (tábuas, pedrinhas,
## sombra), em px do jogo na escala 1 (medido: a última linha com >= 60% da largura opaca).
const BACK_SINK := 8.0
const ART_FOOT := {"torre_vigia": 0.5, "casa_coletor": 15.5, "fachada_larga": 3.5, "fachada_estreita": 1.0, "porta_dalia": 0.5}

func facade(c: int, floor_row: int, width_tiles := 8.5, windows := 3, keep_flag := "", keep_window := -1) -> Node2D:
	var f := Node2D.new()
	f.name = "Fachada%d" % room.get_node("DecorBack").get_child_count()
	f.set_script(load("res://scripts/world/vila_shutters.gd"))
	# arte P1: a casa estreita (dois andares, 6 tiles); a larga (térrea, 8.5 tiles) — portas normalizadas em ~70-72 px
	var kind := "larga" if width_tiles >= 7.0 else "estreita"
	var art: Texture2D = load(VILA_ART + "fachada_%s_aberta.png" % kind)
	var art_scale := width_tiles * 32.0 / (art.get_width() / 2.0)
	f.position = Vector2(mx(c), fy(floor_row) + BACK_SINK + float(ART_FOOT["fachada_" + kind]) * art_scale)
	own(f, room.get_node("DecorBack"))
	f.set("width", width_tiles * 32.0)
	f.set("windows", windows)
	f.set("art_open", load(VILA_ART + "fachada_%s_aberta.png" % kind))
	f.set("art_shut", load(VILA_ART + "fachada_%s_fechada.png" % kind))
	if not keep_flag.is_empty():
		f.set("keep_lit_flag", keep_flag)
		f.set("keep_lit_window", keep_window)
	return f

## Peça pintada da Vila (assets/sprites/world/vila/, 2x o tamanho do jogo) com a base em (x, y).
## back = atrás do terreno (DecorBack); flip = espelhada; size = escala extra (1 = o tamanho do recorte).
const BREAKABLE_VILA: Dictionary = {
	"deco_barril": { "material": "wood", "eco": 2 },
	"deco_lenha": { "material": "wood", "eco": 1 },
	"deco_telhas": { "material": "pottery", "eco": 1 },
	"banco_virado": { "material": "wood", "eco": 2 },
}

func prop(file: String, x: float, y: float, back := false, flip := false, size := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	var parent := room.get_node("DecorBack" if back else "Decor")
	s.name = file.to_pascal_case() + str(parent.get_child_count())
	s.texture = load(VILA_ART + file + ".png")
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	s.position = Vector2(x, y + 2)
	s.scale = Vector2(-0.5 if flip else 0.5, 0.5) * size
	if back: # afunda pelo desenho (offset), não pela posição: o pé do nó continua na linha do chão
		s.offset.y += (BACK_SINK + float(ART_FOOT.get(file, 0.0)) * size - 2.0) / s.scale.y
		s.modulate = back_tint()
	own(s, parent)
	if not back and BREAKABLE_VILA.has(file):
		var cfg: Dictionary = BREAKABLE_VILA[file]
		var bp := Node.new()
		bp.name = "Quebravel"
		bp.set_script(load("res://scripts/world/breakable_prop.gd"))
		bp.set("material_kind", cfg["material"])
		bp.set("eco_drop", cfg["eco"])
		own(bp, s)
	return s

## Peça pendurada (sino, correntes, lanterna de parede): o topo em (x, y).
## O nome começa com "Pendurado" (o teste de "nada flutua" confere que há teto em cima).
func hang_prop(file: String, x: float, y: float, size := 1.0) -> Sprite2D:
	var s := prop(file, x, y, false, false, size)
	s.name = "Pendurado" + s.name
	s.offset = Vector2(0, s.texture.get_height() / 2.0)
	s.position = Vector2(x, y - 2.0)
	return s

## Escala da casa do Coletor (a porta arrombada fica da altura do player).
const COLETOR_SIZE := 1.3

## Passagem com "interact" (VilaPassage), com o pé em (x, floor_y): fica em Exits (o teste confere o destino).
func passage(node_name: String, x: float, floor_y: float, scene: String, target_entry: String, verb: String) -> void:
	var v := Area2D.new()
	v.name = node_name
	v.set_script(load("res://scripts/world/vila_passage.gd"))
	v.position = Vector2(x, floor_y)
	v.collision_layer = 0
	v.collision_mask = 1
	v.monitorable = false
	own(v, room.get_node("Exits"))
	v.set("target_scene", scene_path(scene))
	v.set("target_entry", StringName(target_entry))
	v.set("verb", verb)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(64.0, 64.0)
	shape.shape = rect
	shape.position = Vector2(0, -32)
	own(shape, v)
	inst("res://scenes/world/world_prompt.tscn", v, "Prompt", Vector2(0, -96))

## Uma ponta da passagem de ronda da Ponte (V5): alçapão na coluna c que leva à entrada `target` da mesma sala. `unlocks`: abre deste lado.
func watch_hatch(node_name: String, c: int, floor_row: int, entry_id: String, target: String, unlocks: bool) -> void:
	passage(node_name, cx(c), fy(floor_row), "vila_05_ponte.tscn", target, "Descer")
	var v := room.get_node("Exits/" + node_name)
	v.set("open_flag", "atalho_ronda")
	v.set("unlocks", unlocks)
	v.set("mouth_art", load(VILA_ART + "boca_porao.png"))
	v.set("z_index", 1)
	entry(entry_id, Vector2(cx(c), py(floor_row)), -1, 0.0)

## Casa de um Vagante das Três Batidas (VaganteHouse): número e presente na porta da fachada da coluna c.
func vagante_house(id: String, c: int, floor_row: int, wide: bool) -> void:
	var h := Area2D.new()
	h.name = "CasaDe_" + id
	h.set_script(load("res://scripts/world/vagante_house.gd"))
	h.position = Vector2(mx(c) + (77.0 if wide else -33.0), fy(floor_row))
	h.collision_layer = 0
	h.collision_mask = 1
	h.monitorable = false
	own(h, room)
	room.move_child(h, room.get_node("DecorBack").get_index() + 1) # na frente da fachada, atrás do player
	h.set("lost_id", id)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(80.0, 72.0)
	shape.shape = rect
	shape.position = Vector2(0, -36)
	own(shape, h)
	inst("res://scenes/world/world_prompt.tscn", h, "Prompt", Vector2(0, -88))

## Voz atrás de uma porta (VilaDoorVoice): "Escutar" com o player perto (3 tiles para cada lado da coluna c).
## alt_dialog: a fala que vale com a marca alt_flag, ou quando o nó alt_gone (ex.: o portão) já não está na sala.
func door_voice(node_name: String, c: int, floor_row: int, dialog: String, alt_dialog := "", alt_flag := "",
		alt_gone: Node = null) -> void:
	var v := Area2D.new()
	v.name = node_name
	v.set_script(load("res://scripts/world/vila_door_voice.gd"))
	v.position = Vector2(mx(c), fy(floor_row))
	v.collision_layer = 0
	v.collision_mask = 1
	v.monitorable = false
	own(v, room)
	v.set("dialog_id", dialog)
	v.set("alt_dialog_id", alt_dialog)
	v.set("alt_flag", alt_flag)
	if alt_gone != null:
		v.set("alt_when_gone", v.get_path_to(alt_gone))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(192.0, 96.0)
	shape.shape = rect
	shape.position = Vector2(0, -48)
	own(shape, v)
	inst("res://scenes/world/world_prompt.tscn", v, "Prompt", Vector2(0, -96))

## Zona em que a câmera olha mais longe (VilaCameraPeek), colunas c0..c1, do chão da linha floor_row até 4 acima.
func camera_peek(c0: int, c1: int, floor_row: int) -> void:
	var z := Area2D.new()
	z.name = "OlharLonge"
	z.set_script(load("res://scripts/world/vila_camera_peek.gd"))
	z.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	z.collision_layer = 0
	z.collision_mask = 1
	z.monitorable = false
	own(z, room)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, z)

## Letreiro da área (AreaTitleTrigger) na zona das colunas c0..c1, do chão da linha floor_row até 4 acima.
## (Cópia do helper do build_santuario.gd: os geradores não dependem um do outro.)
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

## Porta da Dália em V2 (VilaDaliaDoor): fases de conversa via NpcTalks, soleira e desfecho entreaberto.
func dalia_door(c: int, floor_row: int) -> void:
	var d := Area2D.new()
	d.name = "VozDaDalia"
	d.set_script(load("res://scripts/world/vila_dalia_door.gd"))
	d.position = Vector2(mx(c), fy(floor_row))
	d.collision_layer = 0
	d.collision_mask = 1
	d.monitorable = false
	own(d, room)
	room.move_child(d, room.get_node("DecorBack").get_index() + 1) # na frente da fachada (DecorBack) e atrás do player
	var art := Sprite2D.new()
	art.name = "PortaArte"
	art.texture = load(VILA_ART + "porta_dalia_aberta.png")
	art.scale = Vector2(0.5, 0.5)
	art.offset = Vector2(0, -art.texture.get_height() / 2.0)
	art.position = Vector2(77.0, 6.0) # encaixada exatamente no batente reto de madeira da fachada (8.5 tiles)
	art.visible = false
	own(art, d)
	d.set("door_offset_x", 77.0)
	if ResourceLoader.exists(VILA_ART + "porta_dalia_aberta.png"):
		d.set("open_art", load(VILA_ART + "porta_dalia_aberta.png"))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(192.0, 96.0)
	shape.shape = rect
	shape.position = Vector2(0, -48)
	own(shape, d)
	var p: Node2D = inst("res://scenes/world/world_prompt.tscn", d, "Prompt", Vector2(0, -96))
	p.z_index = 2

## Caixa 17 no Porão (V4, VilaCaixa17): libera "Pegar" (Cavalinho de Madeira) só depois do pedido da Dália.
func caixa_17(x: float, floor_y: float, spr: Sprite2D = null) -> void:
	var b := Area2D.new()
	b.name = "Caixa17"
	b.set_script(load("res://scripts/world/vila_caixa_17.gd"))
	b.position = Vector2(x, floor_y)
	b.collision_layer = 0
	b.collision_mask = 1
	b.monitorable = false
	own(b, room)
	if spr != null:
		b.set("box_sprite", b.get_path_to(spr))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(96.0, 80.0)
	shape.shape = rect
	shape.position = Vector2(0, -40)
	own(shape, b)
	inst("res://scenes/world/world_prompt.tscn", b, "Prompt", Vector2(0, -84))

## Aplica balanço suave ao vento (VilaSway) a um sprite pendurado.
func add_sway(sprite: Sprite2D, max_angle_deg := 2.8, speed := 1.6) -> void:
	sprite.set_script(load("res://scripts/world/vila_sway.gd"))
	sprite.set("max_angle_deg", max_angle_deg)
	sprite.set("speed", speed)

## Fitas de tecido presas numa fachada (com balanço ao vento e reação ao jogador/espada).
func sway_ribbons(parent: Node2D, x: float, y: float) -> void:
	var s := Sprite2D.new()
	s.name = "FitasVento"
	s.texture = load(VILA_ART + "deco_fitas.png")
	s.scale = Vector2(0.45, 0.45)
	s.offset = Vector2(0, s.texture.get_height() / 2.0)
	s.position = Vector2(x, y)
	own(s, parent)
	add_sway(s, 3.0, 1.8)
	var rp := Node.new()
	rp.name = "Reativo"
	rp.set_script(load("res://scripts/world/reactive_prop.gd"))
	rp.set("kind", "banner")
	rp.set("strength", 0.22)
	own(rp, s)

## Lanterna presa na parede de uma fachada, com halo quente suave.
func wall_lantern(parent: Node2D, x: float, y: float) -> void:
	var s := Sprite2D.new()
	s.name = "LanternaParede"
	s.texture = load(VILA_ART + "deco_lanterna_janela.png")
	s.scale = Vector2(0.42, 0.42)
	s.position = Vector2(x, y)
	own(s, parent)
	var l := PointLight2D.new()
	l.name = "LuzLanternaParede"
	l.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	l.position = Vector2(x, y + 6.0)
	l.set("radius", 85.0)
	l.set("base_energy", 0.28)
	own(l, parent)

## Gotas de umidade lentas caindo do teto do Porão (V4, só visual, 8 partículas).
func porao_drips(c0: int, c1: int, top_y: float) -> void:
	var p := CPUParticles2D.new()
	p.name = "GotasPorao"
	p.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, top_y + 4.0)
	p.amount = 8
	p.lifetime = 2.6
	p.preprocess = 2.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2((cx(c1 + 1) - cx(c0)) / 2.0, 4.0)
	p.direction = Vector2(0, 1)
	p.spread = 2.0
	p.gravity = Vector2(0, 180)
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 26.0
	p.scale_amount_min = 1.6
	p.scale_amount_max = 2.6
	p.color = Color(0.62, 0.72, 0.76, 0.35)
	own(p, room.get_node("DecorBack"))

## Fumaça de chaminé (VilaChimneySmoke) presa a uma fachada de casa habitada.
func chimney_smoke(parent: Node2D, offset: Vector2) -> void:
	var s := Node2D.new()
	s.name = "FumacaChamine"
	s.set_script(load("res://scripts/world/vila_chimney_smoke.gd"))
	s.position = offset
	own(s, parent)

## Varal de roupas (VilaClothesline) estendido entre dois pontos no DecorBack.
func clothesline(x1: float, y1: float, x2: float, y2: float, count := 5, seed_offset := 0) -> void:
	var c := Node2D.new()
	c.name = "Varal%d" % room.get_node("DecorBack").get_child_count()
	c.set_script(load("res://scripts/world/vila_clothesline.gd"))
	c.position = Vector2(x1, y1)
	c.set("end_offset", Vector2(x2 - x1, y2 - y1))
	c.set("cloth_count", count)
	c.set("seed_offset", seed_offset)
	own(c, room.get_node("DecorBack"))

## Sussurro curto de ambiente (VilaAmbientWhisper) acima de uma casa fechada.
func ambient_whisper(c: int, floor_row: int, lines_before: PackedStringArray, lines_after: PackedStringArray,
		height_above := 112.0) -> void:
	var w := Node2D.new()
	w.name = "SussurroAmbiente%d" % room.get_child_count()
	w.set_script(load("res://scripts/world/vila_ambient_whisper.gd"))
	w.position = Vector2(mx(c), fy(floor_row) - height_above)
	w.set("lines_before", lines_before)
	w.set("lines_after", lines_after)
	w.set("trigger_distance", maxf(140.0, height_above + 40.0))
	own(w, room)

## Pássaros empoleirados (VilaPerchedBirds) no DecorBack que levantam voo quando o jogador se aproxima.
func perched_birds(x: float, y: float, count := 3) -> void:
	var b := Node2D.new()
	b.name = "Passaros%d" % room.get_node("DecorBack").get_child_count()
	b.set_script(load("res://scripts/world/vila_perched_birds.gd"))
	b.position = Vector2(x, y)
	b.set("bird_count", count)
	own(b, room.get_node("DecorBack"))

## Gato de telhado (VilaRooftopCat) no DecorBack observando a rua abaixo.
func rooftop_cat(x: float, y: float) -> void:
	var cat := Node2D.new()
	cat.name = "GatoDoTelhado"
	cat.set_script(load("res://scripts/world/vila_rooftop_cat.gd"))
	cat.position = Vector2(x, y)
	own(cat, room.get_node("DecorBack"))

## Laje rachada que cede ao pisar (VilaCrumblingSlab), canto superior esquerdo na coluna c, linha row.
func crumbling_slab(c: int, row: int, width_tiles := 3) -> void:
	var s := StaticBody2D.new()
	s.name = "LajeQueCede%d" % room.get_child_count()
	s.set_script(load("res://scripts/world/vila_crumbling_slab.gd"))
	s.position = Vector2(cx(c), fy(row))
	s.set("width_tiles", width_tiles)
	own(s, room)

## Sino/braseiro suspenso por corrente (VilaPogoBell) para encadear pogo + dash sobre abismos.
func pogo_bell(c: int, row: int) -> void:
	var b := Node2D.new()
	b.name = "SinoPogo%d" % room.get_child_count()
	b.set_script(load("res://scripts/world/vila_pogo_bell.gd"))
	b.position = Vector2(mx(c), fy(row))
	b.set("chain_height", fy(row) - fy(-1) + 16.0)
	own(b, room)

## Tira de espinhos (Spikes) apoiada no tabuleiro da ponte (dá para fazer pogo ou passar por cima).
func bridge_spikes(c: int, floor_row: int, width_tiles := 6) -> void:
	var sp := Node2D.new()
	sp.name = "EspinhosPonte%d" % room.get_child_count()
	sp.set_script(load("res://scripts/world/spikes.gd"))
	sp.position = Vector2(cx(c), fy(floor_row))
	sp.set("width_tiles", width_tiles)
	own(sp, room)


