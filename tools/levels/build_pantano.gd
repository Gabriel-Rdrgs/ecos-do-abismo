extends "res://tools/levels/level_builder.gd"

## Gera as salas do Pântano da Podridão (layout em docs/01_game_design/layout_pantano.md) a partir dos mapas ASCII de
## tools/levels/pantano/. A legenda comum e os helpers estão em level_builder.gd.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_pantano.gd
## ATENÇÃO: reescreve as cenas pantano_01..04 do zero (ajustes feitos à mão no editor se perdem).
##
## Letras do Pântano tratadas aqui (sem mexer no level_builder):
##   W lodo podre (PantanoMud)   w água rasa (PantanoWater, só desenho)   v boca da névoa   , chão coberto pela névoa
##   2 os dois anéis do Pulo Duplo (PantanoRings)   L parede lisa (só a Garra)   F a fonte (StillWater)   z Escuta
##   f s u t E K b inimigos (b = Libélula do Brejo, voa)
##   l lápide · i Ivo · c caderno do Ivo · e mesa da Elowen (etapa 3, ainda vazia) · h Último Eco
## Arte PROVISÓRIA (etapa 3, para o dev jogar): a pedra das Ruínas tingida de verde-musgo, névoa/lodo/água/anéis
## desenhados em código. A arte do Gemini (assets/source/pantano/) entra depois.
## Portas para salas que ainda não existem (M5, M6, Vale) ficam fechadas com pedra até a sala existir.

const SAN := "res://scenes/world/santuario/"
const ENEMY := "res://scenes/enemy/"
const VALE := "res://scenes/world/vale/vale_01_pe.tscn" # contrato (layout_vale.md, 3): entrada do_pantano lá, do_vale aqui
## Verde-musgo por cima das paredes lisas (L), que ainda usam a pedra das Ruínas (provisório).
const MOSS := Color(0.66, 0.76, 0.58)
## Peças do cenário (P1–P9), em 2x do jogo: tools/levels/pantano/processar_pecas.py.
const ART := "res://assets/sprites/world/pantano/"
## Letras de inimigo que podem estar dentro de um trecho de água ou de névoa (o trecho não se parte nelas).
const ENEMY_MARKS := "fsutEb"

func _run() -> void:
	out_dir = "res://scenes/world/pantano/"
	maps_dir = "res://tools/levels/pantano/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	skin = "pantano" # chão natural: tools/levels/pantano/processar_arte.py
	backdrop_scene = "res://scenes/world/pantano/pantano_backdrop.tscn" # o "Fundo de fora" (C0–C4)

	# M1. Margem: a porta da área. Ensina com calma o Fungo e o primeiro lodo (separados). Sem névoa: só se ouve
	#     a respiração. Ao fundo, o livro de pedra (a arte C0 ainda não chegou).
	begin_room("Pantano01Margem", "01_margem.txt")
	door_left(16, "pantano_02_charco.tscn")
	door_right(72, 12, SAN + "santuario_03_passagem.tscn") # contrato: a S3 abre a porta da esquerda (chat principal)
	area_title(62, 71, 12, "Pântano da Podridão", "Margem")
	var l1: Vector2i = cells_of("l")[0]
	lore_stone("pantano_margem", mx(l1.x), fy(l1.y + 1))
	_props([["pantano_juncos", 2, 16], ["pantano_cogumelos", 8, 16], ["pantano_livros", 14, 16, true],
		["pantano_juncos", 20, 14, true], ["pantano_cogumelos", 24, 16], ["pantano_juncos", 27, 16],
		["pantano_toco", 29, 16], ["pantano_livros", 40, 16], ["pantano_juncos", 45, 14, true],
		["pantano_cogumelos", 49, 14], ["pantano_placa", 58, 12], ["pantano_juncos", 66, 12],
		["pantano_cogumelos", 70, 12, true], ["pantano_juncos", 75, 12, true]])
	finish_room("pantano_01_margem.tscn", 72)

	# M2. Charco Raso: a aula da respiração (uma boca logo depois da porta, sem inimigo) e a travessia dos Sapos.
	begin_room("Pantano02Charco", "02_charco.txt")
	door_left(16, "pantano_03_academia.tscn")
	door_right(96, 16, "pantano_01_margem.tscn")
	_props([["pantano_juncos", 17, 16], ["pantano_cogumelos", 24, 16], ["pantano_livros", 37, 16],
		["pantano_juncos", 46, 16, true], ["pantano_toco", 58, 16], ["pantano_cogumelos", 60, 16],
		["pantano_livros", 66, 16, true], ["pantano_juncos", 70, 16], ["pantano_cogumelos", 82, 16],
		["pantano_juncos", 92, 16, true]])
	_echo_reservoir("eco_charco_beiral", 44, 10, 320)
	bras_encounter("pantano", 20, 16, 1) # Brás preso nas raízes ("emboscada subterrânea")
	calamo_paper("pantano", 8, 16) # trilha do Cálamo levando para a Academia (M3)
	finish_room("pantano_02_charco.tscn", 96)

	# M3. Academia Afundada: o respiro. A fonte (Elowen, etapas 1–2), o Cálamo (perto da entrada do Pântano),
	#     a biblioteca e a Escuta no banco da fonte. Sem névoa e sem inimigo no caminho (Primeira na galeria).
	begin_room("Pantano03Academia", "03_academia.txt")
	door_left(19, "pantano_04_estufas.tscn")
	door_right(96, 15, "pantano_02_charco.tscn")
	_fountain()
	_primeira_prize(3)
	calamo_paper("pantano", 86, 15)
	var calamo := inst("res://scenes/npc/calamo.tscn", room, "Calamo", Vector2(mx(73), fy(23)))
	calamo.set("area", "pantano")
	calamo.set("unlock_flag", "calamo_pantano_encontrado")
	calamo.set("shop_id", "calamo_pantano")
	var l3: Vector2i = cells_of("l")[0]
	lore_stone("pantano_academia", mx(l3.x), fy(l3.y + 1))
	listening("pantano_fonte", cells_of("z")[0].x, cells_of("z")[0].y + 1)
	var fonte_escuta := room.get_node("Decor/Escuta_pantano_fonte")
	fonte_escuta.set("after_flag", "elowen_agua_parada")
	fonte_escuta.set("after_dialog", load("res://data/dialog/escuta_pantano_fonte_depois.tres"))
	listening("pantano_biblioteca", 12, 19) # a lousa da biblioteca: Escuta quieta, sem combate
	var biblio := room.get_node("Decor/Escuta_pantano_biblioteca")
	biblio.set("after_flag", "primeira_da_turma_vencida")
	biblio.set("after_dialog", load("res://data/dialog/escuta_pantano_biblioteca_depois.tres"))
	listening("pantano_carteira_elowen", 8, 19) # carteira antiga da Elowen (nenhuma página arrancada)
	room.get_node("Decor/Escuta_pantano_carteira_elowen").set("mark_flag", "carteira_elowen")
	# Etapa 2 do Ivo (NPC Viajante pós-Rei): sai do esconderijo da M5 e volta a estudar na Academia (M3)
	npc_spot("LugarIvoAcademia", &"ivo", "vazio", 32, 23)
	room.get_node("Decor/LugarIvoAcademia").set("needs_flag", "rei_dos_esporos_vencido")
	room.get_node("Decor/LugarIvoAcademia").set("gone_flag", "ivo_no_santuario")
	var fonte_arte := room.get_node_or_null("DecorBack/Fonte1") as Sprite2D
	if fonte_arte != null:
		fonte_arte.set_script(load("res://scripts/world/pantano_fonte_nivel.gd"))
	# a biblioteca afundada: estantes, carteiras e lousas; no alto, a galeria da Primeira da Turma
	_props([["pantano_estante", 3, 10], ["pantano_estante", 9, 10], ["pantano_lousa", 13, 10, true],
		["pantano_carteira", 8, 19],
		["pantano_estante", 24, 23], ["pantano_carteira", 30, 23], ["pantano_estante", 36, 23],
		["pantano_livros", 42, 23], ["pantano_carteira", 44, 23, true], ["pantano_juncos", 57, 23],
		["pantano_lousa", 62, 23, true], ["pantano_carteira", 66, 23], ["pantano_livros", 69, 23],
		["pantano_carteira", 71, 23], ["pantano_juncos", 74, 23, true], ["pantano_cogumelos", 77, 23]])
	light_shaft(cx(50), fy(2), fy(23)) # facho de luz caindo sobre a fonte limpa
	_pantano_light(Vector2(mx(8), fy(17)), Color(0.76, 0.90, 0.94), 0.24, 110.0, 0.05) # carteira limpa da Elowen
	_pantano_light(Vector2(mx(50), fy(21)), Color(0.52, 0.88, 0.92), 0.36, 170.0, 0.06)
	_pantano_light(Vector2(mx(73), fy(21)), Color(0.95, 0.82, 0.56), 0.30, 140.0, 0.08) # canto acolhedor do Cálamo
	finish_room("pantano_03_academia.tscn", 96)

	# M4. Estufas de Esporos: o cruzamento e a Âncora (na estufa de vidro inteiro, longe da névoa). À esquerda a
	#     névoa com duas floreiras de 2 para esperar; o poço do chão desce ao Brejo; a chaminé lisa sobe ao Vale.
	backdrop_scene = "res://scenes/world/pantano/pantano_estufa_backdrop.tscn" # por dentro: a parede de vidro (CI1)
	begin_room("Pantano04Estufas", "04_estufas.txt")
	backdrop_scene = "res://scenes/world/pantano/pantano_backdrop.tscn"
	_door_left_or_wall(18, "pantano_05_torre.tscn")
	door_right(72, 18, "pantano_03_academia.tscn")
	if _exists("pantano_06_brejo.tscn"):
		shaft_down(30, 33, 18, "pantano_06_brejo.tscn", "da_estufa", "do_brejo", 1)
	else:
		_wall(Rect2i(30, 18, 4, 1)) # o poço do Brejo abre quando a M6 existir
	# o alto da chaminé lisa (só com a Garra): a porta do Vale, chão na linha -10
	if ResourceLoader.exists(VALE):
		exit_to("ParaOVale", Vector2(cx(72) + 44, fy(-10) - 64), VALE, "do_pantano")
		entry("do_vale", Vector2(cx(72) + 78, py(-10)), -1)
	else:
		_wall(Rect2i(72, -14, 6, 4))
	last_echo("pantano_chamine", 1)
	_claw_mark(50, 12)
	# a estufa de vidro inteiro em volta da Âncora (P2) e floreiras de pedra encostadas na parede
	var anchor: Vector2i = cells_of("k")[0]
	_prop("pantano_estufa", anchor.x + 0.5, anchor.y + 1, true)
	light_shaft(mx(anchor.x), fy(0), fy(anchor.y + 1)) # luz filtrando pelo vidro da estufa na Âncora
	_pantano_light(Vector2(mx(anchor.x), fy(anchor.y)), Color(0.55, 0.90, 0.92), 0.38, 175.0, 0.06)
	_place_cage()
	_prop("pantano_placa", 44, 18, true)
	_props([["pantano_floreira", 3, 18, true], ["pantano_cogumelos", 12, 18], ["pantano_juncos", 20, 18, true],
		["pantano_cogumelos", 26, 18, true], ["pantano_floreira", 37, 18, true],
		["pantano_cogumelos", 42, 18], ["pantano_livros", 50, 18], ["pantano_floreira", 54, 18, true],
		["pantano_carteira", 60, 18], ["pantano_livros", 66, 18, true],
		["pantano_cogumelos", 74, 18, true]])
	finish_room("pantano_04_estufas.tscn", 72)

	# M5. Torre dos Alunos: a descida até o Trono, estreia do Aluno (chão 0) e das Folhas Soltas (dormitório, chão 8),
	#     o monta-cargas preso em cima (trava no salão de baixo, chão 24) e a cripta (chão 30).
	backdrop_scene = "res://scenes/world/pantano/pantano_torre_backdrop.tscn"
	begin_room("Pantano05Torre", "05_torre.txt")
	backdrop_scene = "res://scenes/world/pantano/pantano_backdrop.tscn"
	door_right(32, 0, "pantano_04_estufas.tscn")
	_door_left_or_wall(24, "pantano_08_trono.tscn")
	# saída da cripta (chão 30, direita) → M7 Lagoa (nomes próprios para não colidir com a porta de cima da M4)
	if _exists("pantano_07_lagoa.tscn"):
		exit_to("ParaLagoa", Vector2(cx(32) + 44, fy(30) - 64), "pantano_07_lagoa.tscn", "da_cripta")
		entry("da_lagoa", Vector2(cx(32) + 78, py(30)), -1)
	else:
		_wall(Rect2i(32, 26, 6, 4))
	# a porta de um lado só da cripta (`D`) abre de quem chega da Lagoa (direita)
	_dress_crypt_door()
	# lápide da cripta
	var l5: Vector2i = cells_of("l")[0]
	lore_stone("pantano_cripta", mx(l5.x), fy(l5.y + 1))
	# Escuta do dormitório
	listening("pantano_dormitorio", cells_of("z")[0].x, cells_of("z")[0].y + 1)
	# monta-cargas: preso no andar da entrada (linha 0), destravado no salão de baixo (linha 24)
	_place_torre_lift()
	# armário das Três Batidas (visual pronto; o 5º Vagante entra no merge junto com a casa na Vila)
	_prop("pantano_armario", -1.5, 8, true)
	# decoração da torre: estantes, carteiras, camas no dormitório e livros na cripta
	_props([["pantano_estante", 15, 0, true], ["pantano_lousa", 19, 0, true],
		["pantano_livros", 22, 0], ["pantano_cama", 10, 8, true], ["pantano_cama", 13, 8, true],
		["pantano_cama", 16, 8, true],
		["pantano_carteira", 8, 16, true], ["pantano_estante", 16, 16, true],
		["pantano_lousa", 20, 16], ["pantano_livros", 4, 24, true], ["pantano_carteira", 10, 24, true],
		["pantano_cogumelos", 10, 30], ["pantano_livros", 18, 30, true]])
	_echo_reservoir("eco_torre_alto", 2, -12, 320)
	# Luz acolhedora na sala do Ivo e antecipação dramática vazando da porta do Trono do Rei (esquerda, chão 24)
	var ivo_cells := cells_of("i")
	if not ivo_cells.is_empty():
		_pantano_light(Vector2(mx(ivo_cells[0].x), fy(ivo_cells[0].y)), Color(0.95, 0.80, 0.52), 0.32, 145.0, 0.08)
	_pantano_light(Vector2(cx(1), fy(22)), Color(0.45, 0.92, 0.78), 0.44, 185.0, 0.12)
	var throne_spores := CPUParticles2D.new()
	throne_spores.name = "EsporosDaPortaDoTrono"
	throne_spores.position = Vector2(cx(0), fy(22))
	throne_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	throne_spores.emission_rect_extents = Vector2(18.0, 48.0)
	throne_spores.amount = 16
	throne_spores.lifetime = 2.6
	throne_spores.direction = Vector2(1.0, -0.2)
	throne_spores.spread = 28.0
	throne_spores.initial_velocity_min = 18.0
	throne_spores.initial_velocity_max = 46.0
	throne_spores.gravity = Vector2(0.0, -6.0)
	throne_spores.scale_amount_min = 1.8
	throne_spores.scale_amount_max = 3.6
	throne_spores.color = Color(0.55, 0.95, 0.78, 0.65)
	own(throne_spores, room.get_node("Decor"))
	finish_room("pantano_05_torre.tscn", 32)

	# M6. Brejo Profundo: travessia no ritmo da respiração, dois chapéus de cogumelo (pogo) sobre o lodo largo,
	#     Sopro do Eco de volta à M4, parede falsa com Fragmento de Memória e a cova sob a névoa permanente.
	begin_room("Pantano06Brejo", "06_brejo.txt")
	shaft_up(30, 33, 0, "pantano_04_estufas.tscn", "do_brejo", "da_estufa")
	echo_draft(30, 33, fy(14), fy(-2))
	if _exists("pantano_07_lagoa.tscn"):
		shaft_down(64, 67, 16, "pantano_07_lagoa.tscn", "do_brejo", "da_lagoa", -1)
	else:
		_wall(Rect2i(64, 16, 4, 1)) # o poço da Lagoa abre quando a M7 existir
	# Último Eco 1 na cova: só aparece depois de vencer o Rei (quando a névoa permanente some)
	last_echo("pantano_cova", -1)
	room.get_node("Items/UltimoEco1").set("needs_flag", "pantano_respiracao_parada")
	_cova_notice()
	# véu e silêncio da parede falsa (o Fragmento fica no nicho da esquerda)
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(-5, 10, 4, 4))
	_props([["pantano_juncos", 3, 14], ["pantano_cogumelos", 11, 14], ["pantano_livros", 21, 14],
		["pantano_juncos", 34, 14, true], ["pantano_juncos", 51, 14], ["pantano_cogumelos", 61, 14]])
	finish_room("pantano_06_brejo.tscn", 72)

	# M7. Lagoa dos Sapos: a lagoa de lodo com 4 pedras, descida para o Canal (M9) e porta esquerda
	#     fechando o círculo para a cripta da Torre (M5).
	begin_room("Pantano07Lagoa", "07_lagoa.txt")
	# queda de mão única vinda da M6 (col. 64–67)
	# o x acompanha a queda da M6 (col. 64–67, centro 2112), para o mapa do mundo encaixar
	entry("do_brejo", Vector2(2112, py(-3)), -1, 0.0)
	# porta esquerda (chão 16) → cripta da Torre (M5), fecha o círculo
	exit_to("ParaCripta", Vector2(-44, fy(16) - 64), "pantano_05_torre.tscn", "da_lagoa")
	entry("da_cripta", Vector2(-78, py(16)), 1)
	# descida para o Canal Velho (M9, col. 4–7)
	if _exists("pantano_09_canal.tscn"):
		shaft_down(4, 7, 16, "pantano_09_canal.tscn", "da_lagoa", "do_canal", 1)
	else:
		_wall(Rect2i(4, 16, 4, 1))
	# cols. 20 e 36 ficam em cima das pedras (topo na linha 15); o resto, na margem (linha 16)
	_props([["pantano_juncos", 1, 16], ["pantano_livros", 12, 16], ["pantano_cogumelos", 19, 15],
		["pantano_juncos", 36, 15, true], ["pantano_cogumelos", 62, 16], ["pantano_juncos", 69, 16, true]])
	door_right(72, 16, "pantano_10_patio.tscn")
	finish_room("pantano_07_lagoa.tscn", 72)

	# M9. Canal Velho: passarelas em zigue-zague (Folhas Soltas no meio), túnel da grade (Cidade Afundada, fechada)
	#     com a única Lasca de Eco da área (só Pulo Duplo), Escuta da comporta e Âncora escondida atrás da parede falsa.
	backdrop_scene = "res://scenes/world/pantano/pantano_canal_backdrop.tscn"
	begin_room("Pantano09Canal", "09_canal.txt")
	backdrop_scene = "res://scenes/world/pantano/pantano_backdrop.tscn"
	shaft_up(4, 7, 0, "pantano_07_lagoa.tscn", "do_canal", "da_lagoa")
	echo_draft(4, 7, fy(4), fy(-2))
	var shard_cell: Vector2i = cells_of("x")[0]
	echo_shard("LascaDeEco", mx(shard_cell.x), fy(shard_cell.y + 1))
	listening("pantano_comporta", cells_of("z")[0].x, cells_of("z")[0].y + 1)
	# casa do canaleiro em volta da Âncora escondida (atrás da parede falsa) e grade da Cidade Afundada (fechada)
	var k9: Vector2i = cells_of("k")[0]
	_prop("pantano_casa_canaleiro", k9.x, k9.y + 1, true)
	_prop("pantano_grade", -5.2, 28, false)
	var pingo := Node2D.new()
	pingo.name = "PingoDaGrade"
	pingo.set_script(load("res://scripts/world/pantano_grade_pingo.gd"))
	pingo.position = Vector2(mx(-5), fy(28))
	own(pingo, room)
	# o chão pisável do fundo é a linha 33; a 34 já é miolo e enterrava as peças
	_props([["pantano_cogumelos", 6, 33], ["pantano_juncos", 12, 33], ["pantano_livros", 20, 33],
		["pantano_juncos", 27, 33, true], ["pantano_carteira", 16, 33, true], ["pantano_livros", 24, 33],
		["pantano_cogumelos", 30, 33, true]])
	lore_stone("pantano_canal_fundo", mx(18), fy(33))
	room.get_node("ParedeRachada1").set("secret_rect", Rect2i(-5, 29, 4, 4))
	finish_room("pantano_09_canal.tscn", 32)

	# M10. Pátio dos Chapéus: desafio de pogo em 3 trechos (sem plataformas de descanso no meio). O único Veio de Âmbar da área fica no alto à esquerda.
	begin_room("Pantano10Patio", "10_patio.txt")
	door_left(20, "pantano_07_lagoa.tscn")
	_props([["pantano_cogumelos", 2, 20], ["pantano_juncos", 46, 15, true], ["pantano_livros", 7, 3]])
	lore_stone("pantano_patio", mx(3), fy(20))
	# Brilho suave do Veio de Âmbar descendo do alto à esquerda (promessa vista já da porta, como nos Ermos Fúngicos)
	var glint := CPUParticles2D.new()
	glint.name = "BrilhoDoVeio"
	glint.position = Vector2(mx(4), fy(3))
	glint.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	glint.emission_rect_extents = Vector2(56.0, 20.0)
	glint.amount = 20
	glint.lifetime = 4.2
	glint.direction = Vector2(0.0, 1.0)
	glint.spread = 16.0
	glint.initial_velocity_min = 32.0
	glint.initial_velocity_max = 75.0
	glint.gravity = Vector2(0.0, 16.0)
	glint.scale_amount_min = 2.0
	glint.scale_amount_max = 4.2
	glint.color = Color(1.0, 0.78, 0.32, 0.70)
	own(glint, room)
	light_shaft(mx(4), fy(-5), fy(3))
	_pantano_light(Vector2(mx(4), fy(2)), Color(1.0, 0.80, 0.38), 0.42, 165.0, 0.08)
	finish_room("pantano_10_patio.tscn", 48)

	# M8. Trono dos Esporos: arena do Rei dos Esporos (chefe). Antessala curta, portão da arena nas col. 52–53,
	#     três galerias a 3 tiles e uma a 6, trono à esquerda. Vencido: respiração para para sempre, Pulo Duplo + Fragmento I.
	backdrop_scene = "res://scenes/world/pantano/pantano_auditorio_backdrop.tscn"
	begin_room("Pantano08Trono", "08_trono.txt")
	backdrop_scene = "res://scenes/world/pantano/pantano_backdrop.tscn"
	door_right(64, 16, "pantano_05_torre.tscn")
	# Trono à esquerda (troca para rachado na Fase 2 / após a vitória)
	var throne := _prop("pantano_trono", 2.5, 12, true)
	throne.name = "Trono"
	light_shaft(cx(4), fy(-2), fy(12))
	_pantano_light(Vector2(cx(4), fy(10)), Color(0.55, 0.94, 0.78), 0.46, 210.0, 0.10)
	# Portão da arena (col. 52–53, fecha quando a luta começa e abre quando o Rei cai)
	var gate := StaticBody2D.new()
	gate.name = "PortaoDaArena"
	gate.collision_layer = 16
	gate.collision_mask = 0
	gate.position = Vector2(cx(53), fy(16))
	gate.visible = true
	own(gate, room)
	var gate_shape := CollisionShape2D.new()
	gate_shape.name = "CollisionShape2D"
	var gate_rect := RectangleShape2D.new()
	gate_rect.size = Vector2(64.0, 128.0)
	gate_shape.shape = gate_rect
	gate_shape.position = Vector2(0.0, -64.0)
	gate_shape.disabled = true
	own(gate_shape, gate)
	var gate_sprite := Sprite2D.new()
	gate_sprite.name = "Sprite2D"
	gate_sprite.texture = load("res://assets/sprites/world/pantano/pantano_portao_aberto.png")
	gate_sprite.scale = Vector2(0.5, 0.5)
	gate_sprite.position = Vector2(0.0, -72.0)
	own(gate_sprite, gate)
	# Névoa controlada pelo Rei (chão inteiro da arena, col. 5..51, altura 2 tiles)
	var arena_mist := Area2D.new()
	arena_mist.name = "NevoaDaArena"
	arena_mist.set_script(load("res://scripts/world/pantano_mist.gd"))
	arena_mist.position = Vector2(cx(5), fy(16))
	arena_mist.z_index = 2
	own(arena_mist, room)
	arena_mist.set("width_tiles", 47)
	arena_mist.set("height_tiles", 2)
	arena_mist.set("manual_control", true)
	# Recompensas do chefe: Pulo Duplo (`d`) + Fragmento da Chama I (`j`), reveladas após a vitória
	var items := room.get_node("Items")
	var d_cell: Vector2i = cells_of("d")[0]
	var pd := inst("res://scenes/world/ability_pickup.tscn", items, "PuloDuplo", Vector2(mx(d_cell.x), fy(d_cell.y + 1) - 36.0))
	pd.set("ability_id", &"pulo_duplo")
	pd.set("title", "Pulo Duplo")
	pd.set("subtitle", "Pule de novo no ar.")
	pd.set("art", load("res://assets/sprites/world/pantano/habilidade_pulo_duplo.png"))
	var pd_acts: Array[StringName] = [&"jump"]
	pd.set("actions", pd_acts)
	var j_cell: Vector2i = cells_of("j")[0]
	scroll("FragmentoDaChama1", "fragmento_chama_1", j_cell.x, j_cell.y + 1)
	var frag1 := items.get_node("FragmentoDaChama1")
	frag1.set("title", "Fragmento da Chama I")
	frag1.set("subtitle", "Um dos seis Fragmentos da Chama Branca")
	var frag1_sp := frag1.get_node("Visual/Sprite2D") as Sprite2D
	frag1_sp.texture = load("res://assets/sprites/world/pantano/fragmento_chama_1.png")
	frag1_sp.scale = Vector2(0.08, 0.08)
	room.set_editable_instance(frag1, true)
	var reward := Node2D.new()
	reward.name = "Recompensa"
	reward.set_script(load("res://scripts/world/cavernas_reward.gd"))
	own(reward, room)
	reward.set("defeated_flag", "rei_dos_esporos_vencido")
	reward.set("boss_path", NodePath("../Enemies/Rei"))
	reward.set("after_ability", &"pulo_duplo")
	var rpaths: Array[NodePath] = [NodePath("../Items/PuloDuplo"), NodePath("../Items/FragmentoDaChama1")]
	reward.set("reward_paths", rpaths)
	_props([["pantano_carteira", 56, 16], ["pantano_livros", 60, 16, true], ["pantano_estante", 62, 16]])
	# Liga o Rei aos nós da arena
	var boss := room.get_node_or_null("Enemies/Rei")
	if boss != null:
		boss.set("gate_path", boss.get_path_to(gate))
		boss.set("throne_path", boss.get_path_to(throne))
		boss.set("arena_mist_path", boss.get_path_to(arena_mist))
	finish_room("pantano_08_trono.tscn", 64)
	quit()

## Começo de toda sala do Pântano: neblina, som, o mapa, as letras e a respiração.
func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	fog_front = 0.7
	fog_back = 0.85
	room.set("ambience", &"pantano")
	# o atlas da skin "pantano" guarda a forma; quem pinta é este material (faixas tiradas da T2)
	layer.get_node("Art").material = load("res://assets/tilesets/pantano/pantano_terreno_material.tres")
	load_map(map_file)
	_smooth_walls()
	_solid_marks("N3G") # parede escura do Ninhal (N), armário (3) e grade da Cidade Afundada (G)
	# a mesa da Elowen (e) fica para a etapa 3 do arco dela; Ivo e o caderno entram abaixo
	if not cells_of("e").is_empty():
		print("  (e fica de fora até a etapa 3 da Elowen: ", cells_of("e"), ")")
		marks.erase("e")
	_place_ivo()
	place_marks()
	_place_mud()
	_place_caps()
	_place_water()
	_place_mist()
	_place_pit_mist()
	_place_rings()
	_place_enemies()
	_dress_perches()
	var breath := Node.new()
	breath.name = "Respiracao"
	breath.set_script(load("res://scripts/world/pantano_breath.gd"))
	own(breath, room)

## Fim de toda sala: os esporos do ar (cobrem a sala inteira) e a câmera presa nas bordas do mapa.
func finish_room(file: String, w: int) -> void:
	var rows := _row_range()
	var top := fy(rows.x + 6) - 16.0
	var bottom := fy(rows.y - 3.5)
	# a cova da M6 fica abaixo do chão principal; sem isto a câmera corta o Último Eco
	if file == "pantano_06_brejo.tscn":
		bottom = maxf(bottom, 571.0)
		# a câmera desce 256 px além do retângulo do mapa: a Lagoa encosta embaixo, sem cobrir o Brejo
		room.set_meta("map_trim_y", Vector2(0, 256))
	# o Canal é fundo; sem este corte o retângulo da câmera entra na sala 1 das Ruínas
	if file == "pantano_09_canal.tscn":
		room.set_meta("map_trim_y", Vector2(0, 280))
	var spores := CPUParticles2D.new()
	spores.name = "Esporos"
	spores.set_script(load("res://scripts/world/pantano_spores.gd"))
	own(spores, room)
	spores.set("area", Rect2(0.0, top, cx(w), bottom - top))
	_place_fringe()
	var front := CanvasLayer.new()
	front.name = "Frente"
	front.set_script(load("res://scripts/world/pantano_front.gd"))
	own(front, room)
	finish(file, w, top, bottom)

## Capim em cima de todo chão exposto e raízes debaixo de todo teto (PantanoFringe). Onde há lodo, água ou boca
## de névoa por cima o chão fica sem capim (a arte deles cobre a borda).
func _place_fringe() -> void:
	var covered := {}
	for ch: String in ["W", "w", "v"]:
		for c: Vector2i in cells_of(ch):
			covered[c] = true
	var tops: Array[Vector3i] = []
	var ceilings: Array[Vector3i] = []
	var solid := func(c: Vector2i) -> bool:
		return layer.get_cell_source_id(c) != -1 and layer.get_cell_atlas_coords(c) == SOLID
	var rect := layer.get_used_rect()
	for y in range(rect.position.y, rect.end.y):
		var top_start := -1
		var ceil_start := -1
		for x in range(rect.position.x, rect.end.x + 1):
			var c := Vector2i(x, y)
			var is_top: bool = x < rect.end.x and solid.call(c) and not solid.call(c + Vector2i.UP) \
				and not covered.has(c + Vector2i.UP) and layer.get_cell_source_id(c + Vector2i.UP) == -1
			var is_ceil: bool = x < rect.end.x and solid.call(c) and layer.get_cell_source_id(c + Vector2i.DOWN) == -1
			if is_top and top_start < 0:
				top_start = x
			elif not is_top and top_start >= 0:
				tops.append(Vector3i(top_start, y, x - top_start))
				top_start = -1
			if is_ceil and ceil_start < 0:
				ceil_start = x
			elif not is_ceil and ceil_start >= 0:
				ceilings.append(Vector3i(ceil_start, y, x - ceil_start))
				ceil_start = -1
	var fringe := Node2D.new()
	fringe.name = "Franja"
	fringe.set_script(load("res://scripts/world/pantano_fringe.gd"))
	fringe.position = layer.position
	own(fringe, room)
	fringe.set("tops", tops)
	fringe.set("ceilings", ceilings)

## Primeira e última linha do mapa da sala (lidas do arquivo).
var _rows := Vector2i.ZERO
func load_map(file: String) -> void:
	super.load_map(file)
	var lines := FileAccess.get_file_as_string(maps_dir + file).split("\n", false)
	var r0 := int(lines[0].split(" ", false)[4])
	_rows = Vector2i(r0, r0 + lines.size() - 2)

func _row_range() -> Vector2i:
	return _rows

func _exists(scene: String) -> bool:
	return ResourceLoader.exists(scene_path(scene))

## Fecha com pedra as células de `rect` (porta para uma sala que ainda não existe).
func _wall(rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			layer.set_cell(Vector2i(x, y), 0, SOLID)

## Porta da esquerda (chão na linha f) ou, se a sala de lá ainda não existe, pedra na abertura.
func _door_left_or_wall(f: int, scene: String) -> void:
	if _exists(scene):
		door_left(f, scene)
	else:
		_wall(Rect2i(-6, f - 4, 6, 4))

## Porta da direita (largura w, chão na linha f) ou pedra na abertura até a sala existir.
func _door_right_or_wall(w: int, f: int, scene: String) -> void:
	if _exists(scene):
		door_right(w, f, scene)
	else:
		_wall(Rect2i(w, f - 4, 6, 4))

## Preenche com pedra as células das letras em `chars` (paredes especiais fechadas até outra etapa).
func _solid_marks(chars: String) -> void:
	for ch: String in chars:
		for c: Vector2i in cells_of(ch):
			layer.set_cell(c, 0, SOLID)

## Agrupa as células em trechos horizontais contínuos: [[início, largura], ...], por linha.
func _runs(cells: Array) -> Array:
	var list := cells.duplicate()
	list.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var runs: Array = []
	var i := 0
	while i < list.size():
		var start: Vector2i = list[i]
		var width := 1
		while i + width < list.size() and list[i + width] == start + Vector2i(width, 0):
			width += 1
		runs.append([start, width])
		i += width
	return runs

## Células de `chars` mais as de inimigo que ficam no meio delas (um Sapo dentro da água não parte o trecho).
func _cells_with_enemies(chars: String) -> Array:
	var base: Array = []
	for ch: String in chars:
		base.append_array(cells_of(ch))
	var all := base.duplicate()
	for ch: String in ENEMY_MARKS:
		for c: Vector2i in cells_of(ch):
			if base.has(c + Vector2i.LEFT) or base.has(c + Vector2i.RIGHT):
				all.append(c)
	return all

## Lodo (`W`): um PantanoMud por trecho, na superfície (a 1ª linha de W), descendo até o fundo do buraco.
func _place_mud() -> void:
	var cells := cells_of("W")
	var n := 0
	for run: Array in _runs(cells):
		var start: Vector2i = run[0]
		if cells.has(start + Vector2i.UP):
			continue # linha de baixo do mesmo poço
		var depth := 1
		while cells.has(start + Vector2i(0, depth)):
			depth += 1
		n += 1
		var mud := Node2D.new()
		mud.name = "Lodo%d" % n
		mud.set_script(load("res://scripts/world/pantano_mud.gd"))
		mud.position = Vector2(cx(start.x), fy(start.y))
		own(mud, room)
		mud.set("width_tiles", run[1])
		mud.set("depth_tiles", depth)

## Água rasa (`w`): só desenho, por cima do chão.
func _place_water() -> void:
	var n := 0
	for run: Array in _runs(_cells_with_enemies("w")):
		var start: Vector2i = run[0]
		n += 1
		var water := Node2D.new()
		water.name = "Agua%d" % n
		water.set_script(load("res://scripts/world/pantano_water.gd"))
		water.position = Vector2(cx(start.x), fy(start.y + 1))
		own(water, room.get_node("Decor"))
		water.set("width_tiles", run[1])

## Névoa (`,` e as bocas `v`): uma PantanoMist por trecho, 2 tiles de altura a partir do chão.
func _place_mist() -> void:
	var vents := cells_of("v")
	var n := 0
	for run: Array in _runs(_cells_with_enemies(",v")):
		var start: Vector2i = run[0]
		n += 1
		var mist := Area2D.new()
		mist.name = "Nevoa%d" % n
		mist.set_script(load("res://scripts/world/pantano_mist.gd"))
		mist.position = Vector2(cx(start.x), fy(start.y + 1))
		mist.z_index = 2 # a boca (arte da T5) por cima do capim e da faixa de chão do PantanoFringe
		own(mist, room)
		mist.set("width_tiles", run[1])
		var holes := PackedInt32Array()
		for c: Vector2i in vents:
			if c.y == start.y and c.x >= start.x and c.x < start.x + int(run[1]):
				holes.append(c.x - start.x)
		mist.set("vents", holes)

## Os dois anéis (`2`, duas células uma em cima da outra): uma peça, com a origem no meio da de baixo.
func _place_rings() -> void:
	var cells := cells_of("2")
	var n := 0
	for c: Vector2i in cells:
		if cells.has(c + Vector2i.DOWN):
			continue
		n += 1
		var rings := Node2D.new()
		rings.name = "AneisDoPuloDuplo%d" % n
		rings.set_script(load("res://scripts/world/pantano_rings.gd"))
		rings.position = Vector2(mx(c.x), fy(c.y) + 16.0)
		own(rings, room.get_node("DecorBack"))

## Parede lisa (`L`): sólida, com o mármore riscado por cima (só a Garra sobe). Uma por coluna contínua.
func _smooth_walls() -> void:
	var cells := cells_of("L")
	for c: Vector2i in cells:
		layer.set_cell(c, 0, SOLID)
	var by_col: Array = []
	for c: Vector2i in cells:
		by_col.append(Vector2i(c.y, c.x)) # troca para agrupar por coluna
	for run: Array in _runs(by_col):
		var start: Vector2i = run[0]
		smooth_wall(start.y, start.x, start.x + int(run[1]) - 1, MOSS)

## Uma peça do cenário em pé no chão da linha `row` (a linha do chão), centrada na coluna `c`. `back`: atrás do
## terreno (na camada DecorBack), um pouco mais escura, como coisa mais longe.
func _prop(file: String, c: float, row: int, back := false, sx := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	var parent := room.get_node("DecorBack" if back else "Decor")
	s.name = file.trim_prefix("pantano_").to_pascal_case() + str(parent.get_child_count())
	s.texture = load(ART + file + ".png")
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	s.position = Vector2(cx(c) + 16.0, fy(row) + 2.0)
	s.scale = Vector2(0.5 * sx, 0.5)
	if back:
		s.modulate = Color(0.78, 0.82, 0.76)
	own(s, parent)
	# Mundo vivo estilo Hollow Knight: juncos e cogumelos balançam ao passar/golpear; pilhas de livros na frente estilhaçam
	if file == "pantano_juncos" and not back:
		var rp := Node.new()
		rp.name = "Reativo"
		rp.set_script(load("res://scripts/world/reactive_prop.gd"))
		rp.set("kind", "banner")
		rp.set("strength", 0.22)
		rp.set("swing_time", 0.34)
		own(rp, s)
	elif file == "pantano_cogumelos":
		var rp := Node.new()
		rp.name = "Reativo"
		rp.set_script(load("res://scripts/world/reactive_prop.gd"))
		rp.set("kind", "banner")
		rp.set("strength", 0.14)
		rp.set("swing_time", 0.28)
		rp.set("sound", &"pantano_cap")
		own(rp, s)
	elif file == "pantano_livros" and not back:
		var bp := Node.new()
		bp.name = "Quebravel"
		bp.set_script(load("res://scripts/world/breakable_prop.gd"))
		bp.set("material_kind", "books")
		bp.set("hits_to_break", 1)
		bp.set("eco_drop", 1)
		own(bp, s)
	return s

## Luz pontual suave do Pântano (reaproveita santuario_warm_light.gd com cintilação leve).
func _pantano_light(pos: Vector2, col: Color, energy: float, radius: float, flicker := 0.08) -> void:
	var light := PointLight2D.new()
	light.name = "LuzPantano%d" % room.get_node("Decor").get_child_count()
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

## Várias peças: cada item é [arquivo, coluna, linha do chão, (atrás?)]. Os cogumelos ficam sempre atrás e mais
## escuros: perto de um Fungo (que também é um cogumelo) não podem parecer outro inimigo.
func _props(list: Array) -> void:
	for p: Array in list:
		_prop(p[0], p[1], p[2], (p.size() > 3 and p[3]) or p[0] == "pantano_cogumelos")

func _solid(c: int, r: int) -> bool:
	return layer.get_cell_source_id(Vector2i(c, r)) != -1 and layer.get_cell_atlas_coords(Vector2i(c, r)) == SOLID

## Os lugares altos de 2 (bloco 2 x 2 solto no chão, para esperar a névoa) viram um toco de árvore (P9).
func _dress_perches() -> void:
	for cell: Vector2i in layer.get_used_cells():
		var c := cell.x
		var r := cell.y
		if not (_solid(c, r) and _solid(c + 1, r) and _solid(c, r + 1) and _solid(c + 1, r + 1)):
			continue
		if _solid(c, r - 1) or _solid(c + 1, r - 1) or _solid(c - 1, r) or _solid(c + 2, r):
			continue
		if _solid(c - 1, r + 1) or _solid(c + 2, r + 1) or not (_solid(c, r + 2) and _solid(c + 1, r + 2)):
			continue
		_prop("pantano_toco", c + 0.5, r + 2, false, 1.12)

## Reservatório de Eco no lugar do Veio alto: bate-se nele e o Eco sai aos poucos.
func _echo_reservoir(flag_id: String, col: int, floor_row: int, amount: int) -> void:
	var pool := Node2D.new()
	pool.name = "ReservatorioDeEco"
	pool.set_script(load("res://scripts/world/echo_reservoir.gd"))
	pool.position = Vector2(mx(col), fy(floor_row))
	pool.set("flag_id", flag_id)
	pool.set("amount", amount)
	own(pool, room.get_node("Items"))

## Gaiola opcional nas Estufas: a prova fecha o chão largo, do poço até antes da Âncora.
func _place_cage() -> void:
	var cage := Node2D.new()
	cage.name = "GaiolaDeDesafio"
	cage.set_script(load("res://scripts/world/pantano_cage.gd"))
	cage.position = Vector2(mx(48), fy(18))
	own(cage, room)
	cage.set("left_x", cx(36))
	cage.set("right_x", cx(62))
	cage.set("floor_y", fy(18))
	cage.set("bar_height", fy(18) - fy(0) + 16.0)
	var gpts: Array[Vector2] = [
		Vector2(mx(42), fy(18)), Vector2(mx(46), fy(18)),
		Vector2(mx(50), fy(18)), Vector2(mx(54), fy(18)),
	]
	var apts: Array[Vector2] = [
		Vector2(mx(43), fy(18) - 80.0), Vector2(mx(48), fy(18) - 96.0), Vector2(mx(53), fy(18) - 76.0),
	]
	cage.set("ground_points", gpts)
	cage.set("air_points", apts)
	cage.set("reward_point", Vector2.ZERO)

## A fonte do pátio (`F`): a única água limpa do Pântano. A água parada da Elowen vem dela (etapas 1–2).
func _fountain() -> void:
	var c: Vector2i = cells_of("F")[0]
	# a bacia é o próprio buraco do chão (entre as duas muretas `#`); a fonte fica atrás, do tamanho da bacia
	var c0 := c.x
	while not _solid(c0 - 1, c.y):
		c0 -= 1
	var c1 := c.x
	while not _solid(c1 + 1, c.y):
		c1 += 1
	var mid := (cx(c0 - 1) + cx(c1 + 2)) / 2.0
	var bowl := _prop("pantano_fonte", 0, c.y + 1, true)
	var k := (cx(c1 + 1) - cx(c0)) / float(bowl.texture.get_width())
	bowl.scale = Vector2(k, k)
	bowl.position = Vector2(mid, fy(c.y + 1) + 26.0) # a bacia redonda afunda no buraco: só a borda aparece
	bowl.modulate = Color(0.86, 0.9, 0.86)
	inst("res://scenes/world/still_water.tscn", room.get_node("Items"), "Fonte", Vector2(mid, fy(c.y + 1)))

## O prêmio da Primeira da Turma (elite, `E`): a Memória Lição Decorada, escondida até ela cair e então no lugar onde
## caiu (VilaBossDrop); quem sair sem pegar a encontra na coluna `prize_c`, no chão da galeria.
func _primeira_prize(prize_c: int) -> void:
	if cells_of("E").is_empty() or not ResourceLoader.exists(ENEMY + "pantano_primeira.tscn"):
		return
	var e: Vector2i = cells_of("E")[0]
	memory("LicaoDecorada", "licao_decorada", prize_c, e.y + 1)
	var drop := Node.new()
	drop.name = "PremioDaPrimeira"
	drop.set_script(load("res://scripts/world/vila_boss_drop.gd"))
	own(drop, room)
	drop.set("boss", room.get_node("Enemies/PrimeiraDaTurma"))
	drop.set("pickup", room.get_node("Items/LicaoDecorada"))
	drop.set("owned_flag", "licao_decorada")
	drop.set("appear_delay", 3.0)

## Ivo na sala de aula (letra i) e o caderno no túnel do Canal (letra c), só com Pulo Duplo.
func _place_ivo() -> void:
	var seats := cells_of("i")
	if not seats.is_empty() and ResourceLoader.exists("res://scenes/npc/ivo.tscn"):
		var c: Vector2i = seats[0]
		var ivo := inst("res://scenes/npc/ivo.tscn", room, "Ivo", Vector2(mx(c.x), fy(c.y + 1)))
		ivo.set("gone_flag", "rei_dos_esporos_vencido")
		marks.erase("i")
	var books := cells_of("c")
	if not books.is_empty():
		var b: Vector2i = books[0]
		var note := scroll("CadernoDoIvo", "caderno_do_ivo", b.x, b.y + 1)
		note.set("title", "Caderno do Ivo")
		note.set("subtitle", "Leve até o Ivo, na Torre")
		var art := load("res://assets/sprites/world/pantano/caderno_do_ivo.png") as Texture2D
		if art != null:
			note.set("art", art)
		marks.erase("c")

## Inimigos do Pântano: só os que já têm cena (etapa 4 cria um por um).
func _place_enemies() -> void:
	var enemies := room.get_node("Enemies")
	var kinds := [["f", "pantano_fungo.tscn", "Fungo"], ["s", "pantano_sapo.tscn", "Sapo"],
		["u", "pantano_aluno.tscn", "Aluno"], ["E", "pantano_primeira.tscn", "PrimeiraDaTurma"],
		["K", "pantano_rei.tscn", "Rei"], ["b", "pantano_libelula.tscn", "Libelula"]]
	for k: Array in kinds:
		var cells := cells_of(k[0])
		if not ResourceLoader.exists(ENEMY + k[1]):
			if not cells.is_empty():
				print("  (", k[1], " ainda não existe: ", k[2], " fica de fora)")
			continue
		for i in cells.size():
			var c: Vector2i = cells[i]
			var node_name: String = k[2] if cells.size() == 1 else "%s%d" % [k[2], i + 1]
			var lift := 56.0 if k[0] == "b" else 0.0
			inst(ENEMY + k[1], enemies, node_name, Vector2(mx(c.x), fy(c.y + 1) - lift))
	# Folhas Soltas (`t`): a cena já traz 3 folhas lado a lado; agrupa `t.t.t` próximos na mesma linha num nó só.
	var leaf_cells := cells_of("t")
	if not leaf_cells.is_empty() and ResourceLoader.exists(ENEMY + "pantano_folhas.tscn"):
		leaf_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
		var groups: Array = []
		for c: Vector2i in leaf_cells:
			if not groups.is_empty():
				var last: Array = groups[-1]
				var prev: Vector2i = last[-1]
				if prev.y == c.y and c.x - prev.x <= 3:
					last.append(c)
					continue
			groups.append([c])
		for i in groups.size():
			var grp: Array = groups[i]
			var sum_x := 0.0
			for c: Vector2i in grp:
				sum_x += mx(c.x)
			var mid_x := sum_x / float(grp.size())
			var row: int = (grp[0] as Vector2i).y
			var node_name: String = "Folhas" if groups.size() == 1 else "Folhas%d" % (i + 1)
			var folhas := inst(ENEMY + "pantano_folhas.tscn", enemies, node_name, Vector2(mid_x, fy(row + 1)))
			if room.name == "Pantano05Torre":
				folhas.set("page_lore", "pantano_pagina_dormitorio")
				folhas.set("page_flag", "pantano_pagina_dormitorio")

## Chapéus de cogumelo (`O`): aceitam pogo com qualquer arma sobre o lodo e sempre crescem presos
## em uma parede ou chão firme por um caule orgânico de tamanho variado (nunca flutuando).
func _place_caps() -> void:
	var n := 0
	for run: Array in _runs(cells_of("O")):
		var start: Vector2i = run[0]
		var w: int = run[1]
		n += 1
		var cap := Node2D.new()
		cap.name = "Chapeu%d" % n
		cap.set_script(load("res://scripts/world/pantano_cap.gd"))
		var origin := Vector2(cx(start.x) + w * 16.0, fy(start.y + 1))
		cap.position = origin
		own(cap, room)
		cap.set("width_tiles", w)
		var stem := _cap_stem_anchor(start, w, origin)
		cap.set("stem_anchor", stem["anchor"])
		cap.set("stem_normal", stem["normal"])

## Procura a superfície sólida mais próxima (chão/fundo do lodo ou parede lateral) para prender o caule.
func _cap_stem_anchor(start: Vector2i, w: int, origin: Vector2) -> Dictionary:
	var best_floor_d := INF
	var best_floor := Vector2(0.0, 96.0)
	for dy in range(1, 16):
		var r := start.y + dy
		var hit := false
		for dx in range(w):
			if _solid(start.x + dx, r):
				hit = true
				break
		if hit:
			best_floor_d = fy(r) - origin.y
			best_floor = Vector2(0.0, best_floor_d + 14.0)
			break

	# Se está pertinho do chão/leito do lodo (até 3 tiles), enraíza direto para baixo
	if best_floor_d <= 96.0:
		return {"anchor": best_floor, "normal": Vector2.UP}

	# Para chapéus no alto, procura parede lateral ou quina de pedra próxima (até 7 tiles)
	var best_wall_d := INF
	var best_wall := Vector2.ZERO
	var best_wall_n := Vector2.LEFT
	for r_off: int in [1, 2, 0, 3, 4]:
		var r: int = start.y + r_off
		for dx in range(1, 8):
			var c_r := start.x + w - 1 + dx
			if _solid(c_r, r):
				var pt := Vector2(cx(c_r) + 12.0, fy(r) + 16.0) - origin
				var d := pt.length()
				if d < best_wall_d:
					best_wall_d = d
					best_wall = pt
					best_wall_n = Vector2.LEFT if r_off <= 2 else Vector2(-0.6, -0.8).normalized()
				break
		for dx in range(1, 8):
			var c_l := start.x - dx
			if _solid(c_l, r):
				var pt := Vector2(cx(c_l + 1) - 12.0, fy(r) + 16.0) - origin
				var d := pt.length()
				if d < best_wall_d:
					best_wall_d = d
					best_wall = pt
					best_wall_n = Vector2.RIGHT if r_off <= 2 else Vector2(0.6, -0.8).normalized()
				break

	# Prefere parede quando está próxima (até ~7 tiles e não muito mais longe que o chão)
	if best_wall_d < INF and (best_wall_d <= best_floor_d * 1.15 or best_floor_d == INF):
		return {"anchor": best_wall, "normal": best_wall_n}
	if best_floor_d < INF:
		return {"anchor": best_floor, "normal": Vector2.UP}
	return {"anchor": Vector2(0.0, 220.0), "normal": Vector2.UP}

## Névoa permanente (`:`): cobre a cova da M6 até a marca do Rei (`pantano_respiracao_parada`).
func _place_pit_mist() -> void:
	var cells := cells_of(":")
	if cells.is_empty():
		return
	var min_x: int = cells[0].x
	var max_x: int = cells[0].x
	var min_y: int = cells[0].y
	var max_y: int = cells[0].y
	for c: Vector2i in cells:
		min_x = mini(min_x, c.x)
		max_x = maxi(max_x, c.x)
		min_y = mini(min_y, c.y)
		max_y = maxi(max_y, c.y)
	var mist := Area2D.new()
	mist.name = "NevoaDaCova"
	mist.set_script(load("res://scripts/world/pantano_mist.gd"))
	mist.position = Vector2(cx(min_x), fy(max_y + 1))
	mist.z_index = 2
	own(mist, room)
	mist.set("width_tiles", max_x - min_x + 1)
	mist.set("height_tiles", max_y - min_y + 1)
	mist.set("always_on", true)
	mist.set("until_flag", "pantano_respiracao_parada")

## A cova avisa quando a névoa some: um som no lugar, uma vez.
func _cova_notice() -> void:
	var notice := Node.new()
	notice.name = "AvisoDaCova"
	notice.set_script(load("res://scripts/world/pantano_cova_aviso.gd"))
	own(notice, room)

## Monta-cargas da Torre (M5): poço nas colunas 24..27, preso no andar da entrada (linha 0) e destravado no
## salão de baixo (linha 24). Solto, vira o atalho entre a entrada e a porta do Rei.
func _dress_crypt_door() -> void:
	var crypt_door := room.get_node_or_null("PortaTrancada1")
	if crypt_door == null:
		return
	crypt_door.set("open_side", 1)
	crypt_door.set("swamp_look", true)
	crypt_door.queue_redraw()

## Risco na última floreira: daqui a parede só sobe com a Garra.
func _claw_mark(col: int, floor_row: int) -> void:
	var mark := Node2D.new()
	mark.name = "RiscoDaGarra"
	mark.position = Vector2(mx(col), fy(floor_row) - 28.0)
	mark.set_script(load("res://scripts/world/pantano_claw_mark.gd"))
	own(mark, room)

func _place_torre_lift() -> void:
	var lift := AnimatableBody2D.new()
	lift.name = "MontaCargas"
	lift.set_script(load("res://scripts/world/moving_platform.gd"))
	lift.position = Vector2(cx(24) + 64.0, fy(0))
	own(lift, room)
	lift.set("width_tiles", 4)
	lift.set("travel", fy(24) - fy(0))
	# A roldana sobe até o teto do poço. Antes ela parava no ar, 160 px acima da parada.
	var ceiling_gap := 48.0
	var probe := -1
	while probe > -20 and not _solid(25, probe):
		ceiling_gap += 32.0
		probe -= 1
	lift.set("chain_height", ceiling_gap)
	lift.set("bracket_height", 36.0)
	var lock := Node2D.new()
	lock.name = "TravaDoMontaCargas"
	lock.set_script(load("res://scripts/world/elevator_lock.gd"))
	lock.position = Vector2(cx(28) - 8.0, fy(24) - 2.0)
	own(lock, room)
	lift.set("lock_path", lift.get_path_to(lock))
	lock.set("release_sound", &"pantano_lift")
	lock.set("release_everywhere", true)
	_lift_console("PainelDeCima", 22, 0, 21, 27, lift, 0, false, lock)
	_lift_console("PainelDeBaixo", 22, 24, 21, 27, lift, 1, true, lock)

func _lift_console(node_name: String, c: int, floor_row: int, zc0: int, zc1: int, platform: Node, stop: int,
		can_unlock: bool, lock: Node) -> void:
	var e := Area2D.new()
	e.name = node_name
	e.set_script(load("res://scripts/world/elevator_console.gd"))
	e.position = Vector2(mx(c), fy(floor_row))
	own(e, room)
	e.set("platform_path", e.get_path_to(platform))
	e.set("stop", stop)
	e.set("can_unlock", can_unlock)
	e.set("lock_path", e.get_path_to(lock))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(zc1 + 1) - cx(zc0), 96.0)
	shape.shape = rect
	shape.position = Vector2((cx(zc0) + cx(zc1 + 1)) / 2.0 - mx(c), -48.0)
	own(shape, e)

## Letreiro da área (AreaTitleTrigger) nas colunas c0..c1, do chão da linha floor_row até 4 acima.
func area_title(c0: int, c1: int, floor_row: int, title: String, subtitle: String) -> void:
	var a := Area2D.new()
	a.name = "Letreiro"
	a.set_script(load("res://scripts/world/area_title_trigger.gd"))
	a.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(floor_row) - 64.0)
	own(a, room)
	a.set("title", title)
	a.set("subtitle", subtitle)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(c1 + 1) - cx(c0), 128.0)
	shape.shape = rect
	own(shape, a)
