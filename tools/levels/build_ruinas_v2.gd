extends "res://tools/levels/level_builder.gd"

## Gera as Áreas 0–9 das Ruínas Cinzentas (layout v2) a partir dos mapas em ASCII desta pasta.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_ruinas_v2.gd
## ATENÇÃO: reescreve as cenas ruinas_00..09 do zero. Ajustes feitos à mão no editor se perdem;
## use isto só para o rascunho (ou mude o mapa .txt e gere de novo antes de ajustar no editor).
##
## Legenda dos mapas e helpers (portas, decoração, câmera...): `level_builder.gd`.
## Portas, entradas, placas, decoração e câmera ficam no código abaixo, sala por sala.

func _run() -> void:
	# 0. Leito de Cinzas (1,5 tela): logo depois da intro, o Eco-Vagante se forma das cinzas aqui
	#    (Awakening: animação "wake" do player). À esquerda a fenda do Abismo, de onde as almas sobem
	#    (só para ver: a borda de 3 tiles não deixa cair); um facho de luz desce da rachadura do teto e
	#    chama para a direita. Chão plano até a porta: nada de pulo aqui (o pulo é ensinado na sala 1).
	begin("Ruinas00Leito")
	load_map("00_leito.txt")
	place_marks()
	door_right(40, 7, "ruinas_01_despertar.tscn")
	abyss(cx(0), cx(7), fy(10) + 24.0)
	var wake := Node2D.new()
	wake.name = "Despertar"
	wake.set_script(load("res://scripts/world/awakening.gd"))
	wake.position = spawn_point()
	own(wake, room)
	hint(17, 7, ["move_left", "move_right"], "Andar")
	for h in room.get_children():
		if h.get_script() != null and str(h.get_script().resource_path).ends_with("tutorial_hint.gd"):
			h.set("wait_for_awakening", true)
	# Parapeito baixo à esquerda (cols 7-8): barreira invisível na borda (col 6.5) impede queda no Abismo
	var abyss_wall := StaticBody2D.new()
	abyss_wall.name = "BarreiraAbismo"
	abyss_wall.collision_layer = 16
	abyss_wall.collision_mask = 0
	abyss_wall.position = Vector2(cx(6.5), fy(3))
	var wall_cs := CollisionShape2D.new()
	var wall_rect := RectangleShape2D.new()
	wall_rect.size = Vector2(32.0, 260.0)
	wall_cs.shape = wall_rect
	own(abyss_wall, room)
	own(wall_cs, abyss_wall)
	lore_stone("ruinas_leito_abismo", cx(8.0), fy(6))
	light_shaft(cx(27.5), fy(-8), fy(7))
	var shaft := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if shaft != null:
		shaft.set("dust", 18)
	deco("estatua_colosso.png", cx(31), fy(7), true)
	deco("deco_cristais.png", cx(11.5), fy(7))
	deco("deco_rosto_colosso.png", cx(23), fy(7))
	deco("deco_entulho.png", cx(35), fy(7))
	deco("deco_coluna_quebrada.png", cx(38), fy(7))
	chain(cx(15) + 16, fy(-2), fy(2))
	finish("ruinas_00_leito.tscn", 40, fy(-4.5), fy(10))

	# 1. Despertar (3 telas): primeiros passos depois do Leito, rampa de entulho, degrau alto, fosso com espinhos
	#    e, no fim, a queda sem volta para a Escadaria.
	begin("Ruinas01Despertar")
	load_map("01_despertar.txt")
	place_marks()
	drop_exit(61, 66, 11, "ruinas_02_escadaria.tscn", "queda")
	door_left(7, "ruinas_00_leito.tscn") # volta para o Leito de Cinzas (a dica "Andar" ficou lá)
	hint(10, 7, ["jump"], "Pular (segure para pular mais alto)") # antes do primeiro degrau (col. 14)
	light_shaft(cx(34), fy(-14), fy(2))
	var s1_mid := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s1_mid != null:
		s1_mid.set("dust", 12)
	light_shaft(cx(63.5), fy(-14), fy(11))
	# Último Eco (Fase 6, dev 22/12): nicho no alto da parede da direita; a parede lisa só a Garra sobe.
	# O mapa ganhou 8 linhas de céu em cima e a câmera mostra o fundo do nicho.
	smooth_wall(67, -10, 9)
	niche_back(67, -12, 4, 2)
	last_echo("ruinas_despertar", -1) # olha para o caminho
	var s1_exit := room.get_node("DecorBack").get_node_or_null("FachoDeLuz2")
	if s1_exit != null:
		s1_exit.set("dust", 14)
	lore_stone("ruinas_despertar_colossos", mx(33), fy(2))
	deco("estatua_colosso.png", cx(22), fy(5), true)
	deco("estatua_colosso.png", cx(56), fy(4), true)
	deco("deco_entulho.png", cx(10), fy(7))
	deco("deco_coluna_quebrada.png", cx(20), fy(5))
	deco("deco_coluna_caida.png", cx(36), fy(2))
	deco("deco_rosto_colosso.png", cx(45), fy(4))
	deco("deco_cristais.png", cx(59.5), fy(4))
	var moths := Node2D.new()
	moths.name = "MariposasSaida"
	moths.set_script(load("res://scripts/world/moth_swarm.gd"))
	moths.position = Vector2(cx(59.5), fy(4) - 44.0)
	moths.set("count", 3)
	own(moths, room.get_node("Decor"))
	eco_deposit("DepositoEcoS1", cx(56), fy(4))
	finish("ruinas_01_despertar.tscn", 67, fy(-14), fy(11), cx(71) + 16.0)

	# 2. Escadaria Partida (2 x 3 telas): desce em zigue-zague; 1º Oco sozinho no patamar largo,
	#    buracos levam ao andar de baixo (não matam), parede rachada com um Fragmento de Memória.
	#    Nada solto no ar: os andares largos ficam em colunas de sustentação (fundo) e a volta do fundo
	#    para o andar do meio é por beirais presos na parede.
	begin("Ruinas02Escadaria")
	load_map("02_escadaria.txt")
	place_marks()
	entry("queda", Vector2(mx(4) + 16, fy(-26)), 1, 0.0) # cai do Despertar pelo poço do teto
	door_right(48, 4, "ruinas_03_limiar.tscn")
	light_shaft(cx(4.5), fy(-27), fy(-20))
	var s2_entry := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s2_entry != null:
		s2_entry.set("dust", 16)
	hint(11, -20, ["attack"], "Atacar")
	hint(22, -13, ["heavy_attack"], "Golpe pesado") # antes do 1º Oco (col. 34)
	# postura: depois do 1º Oco, onde o player cai do patamar (col. 42-44); o 2º Oco (col. 18) serve de treino
	hint(36, -4, ["heavy_attack"], "Dourado: golpe pesado para executar")
	# parry: no andar de baixo, antes do 3º Oco (col. 28): aparar também deixa o inimigo dourado
	hint(18, 3, ["parry"], "Aparar no instante do golpe")
	pillar(cx(12), fy(-4), fy(-18))   # sob a sacada A
	pillar(cx(19), fy(-4), fy(-11))   # sob o patamar B
	pillar(cx(38), fy(-4), fy(-11))
	pillar(cx(10), fy(4), fy(-2))     # sob o andar C
	pillar(cx(24), fy(4), fy(-2))
	deco("estatua_colosso.png", cx(30), fy(-13), true)
	deco("estatua_colosso.png", cx(16), fy(4), true)
	deco("deco_entulho.png", cx(8), fy(-20))
	deco("deco_coluna_caida.png", cx(28), fy(-13))
	hang("deco_estandarte.png", cx(40), fy(-24))
	deco("deco_cristais.png", cx(46), fy(-4))
	var w_s2 := room.get_node_or_null("ParedeRachada1")
	if w_s2 != null:
		w_s2.set("secret_rect", Rect2i(49, -7, 3, 3))
	deco("deco_coluna_quebrada.png", cx(36), fy(4))
	eco_deposit("DepositoEcoS2", cx(9), fy(4))
	# Lasca de Eco (Marta): nicho no alto da parede da direita, à vista do patamar do 1º Oco. Só com a Garra (volta depois).
	echo_shard_niche("LascaDeEco", 48, -22, 3, 2, [48, -20, -14])
	listening("ruinas_nicho", 46, -13) # pista: a Lasca de Eco do nicho
	finish("ruinas_02_escadaria.tscn", 48, fy(-25), fy(12), cx(51) + 16.0)

	# 3. Âncora do Limiar (2 x 2 telas): a Âncora no santuário de baixo; logo depois, o fosso de espinhos
	#    largo demais para pular: ensina o golpe para baixo (pogo), perto da Âncora. Depois uma colunata
	#    partida (colunas em pé no chão), um beiral de parede e a laje de uma corrente sobem até a torre da
	#    saída. Teto baixo (abóbada) no meio; no alto à esquerda, a sacada da porta trancada (atalho de 7).
	begin("Ruinas03Limiar")
	load_map("03_limiar.txt")
	place_marks()
	door_left(6, "ruinas_02_escadaria.tscn")
	door_right(48, -6, "ruinas_04_salao.tscn")
	# A sacada do alto à esquerda, atrás da porta trancada (só abre do lado da sacada), fica guardada para o
	# backtracking futuro (decisão do dev, 15/12): o atalho que vinha da sala 7 foi fechado, porque chegava
	# a um lugar vazio. Quando houver o que encontrar ali (ex.: com o Dash), ligue de novo com side_door().
	hint(13, 6, ["move_down", "attack"], "No ar: golpe para baixo. Quica nos espinhos!")
	light_shaft(cx(8), fy(-6), fy(6))
	var s3_anchor := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s3_anchor != null:
		s3_anchor.set("dust", 14)
	var moths_s3 := Node2D.new()
	moths_s3.name = "MariposasAncora"
	moths_s3.set_script(load("res://scripts/world/moth_swarm.gd"))
	moths_s3.position = Vector2(cx(8), fy(6) - 54.0)
	moths_s3.set("count", 2)
	own(moths_s3, room.get_node("Decor"))
	light_shaft(cx(32), fy(-10), fy(6))
	var s3_climb := room.get_node("DecorBack").get_node_or_null("FachoDeLuz2")
	if s3_climb != null:
		s3_climb.set("dust", 10)
	deco("estatua_colosso.png", cx(22), fy(6), true)
	hang("deco_estandarte.png", cx(14), fy(-7))
	hang("deco_estandarte.png", cx(24), fy(-7))
	deco("deco_coluna_caida.png", cx(2), fy(-6))
	deco("deco_cristais.png", cx(35), fy(6))
	listening("ruinas_estatua", 21, 6)
	# --- ONDA 2 (Laço estilo Dark Souls 1): Cripta do Limiar no alto (row -10) abrindo a PortaTrancada1 por dentro ---
	pillar(cx(12), fy(6), fy(-7))
	pillar(cx(28), fy(6), fy(-7))
	light_shaft(cx(20), fy(-15), fy(-10))
	_ruinas_light(Vector2(cx(20), fy(-12)), Color(0.42, 0.84, 0.90), 0.36, 150.0, 0.08)
	lore_stone("ruinas_cripta_limiar", cx(16), fy(-10))
	inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), "FragmentoDaCripta", Vector2(mx(24), fy(-10) - 23.0))
	finish("ruinas_03_limiar.tscn", 48, fy(-15.5), fy(12))

	# 4. Salão dos Colossos (4 x 2 telas): a rota de cima (lajes penduradas, cabeças de dois colossos) é o
	#    desafio e leva à saída alta (o Veio de Âmbar do nível fica perto do chefe, na sala 7). A rota de baixo é só
	#    caminho de volta: quem cai sobe no colosso que ficou para trás (degraus do lado direito; as costas
	#    são lisas) e retoma pela cabeça dele; antes do 1º colosso, escadaria até a entrada. A torre da saída
	#    é parede lisa. Embaixo: 6 Ocos, uma Mariposa, fosso de espinhos. Desvio alto: Fragmento de Memória.
	begin("Ruinas04Salao")
	load_map("04_salao.txt")
	place_marks()
	colossus(28, -6, "", Color(0.62, 0.67, 0.74), Color(0.55, 0.62, 0.70, 0.22))
	colossus(55, -6, "_b", Color(0.62, 0.67, 0.74), Color(0.55, 0.62, 0.70, 0.22))
	_ruinas_light(Vector2(cx(31), fy(-4)), Color(0.34, 0.78, 0.84), 0.24, 110.0, 0.08)
	_ruinas_light(Vector2(cx(58), fy(-4)), Color(0.34, 0.78, 0.84), 0.24, 110.0, 0.08)
	door_left(-6, "ruinas_03_limiar.tscn")
	door_right(96, -4, "ruinas_05_corredor.tscn")
	hint(86, -4, ["heal"], "Curar com âmbar")
	hint(34, 6, ["heal"], "Curar com âmbar") # também para quem caiu e lutou embaixo
	light_shaft(cx(14), fy(-18), fy(-12))
	var s4_frag := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s4_frag != null:
		s4_frag.set("dust", 10)
	light_shaft(cx(30), fy(-18), fy(6))
	var s4_c1 := room.get_node("DecorBack").get_node_or_null("FachoDeLuz2")
	if s4_c1 != null:
		s4_c1.set("dust", 14)
	light_shaft(cx(57), fy(-18), fy(6))
	var s4_c2 := room.get_node("DecorBack").get_node_or_null("FachoDeLuz3")
	if s4_c2 != null:
		s4_c2.set("dust", 14)
	deco("estatua_colosso.png", cx(22), fy(6), true)
	deco("estatua_colosso.png", cx(52), fy(6), true)
	deco("deco_coluna_caida.png", cx(18), fy(6))
	deco("deco_cristais.png", cx(17), fy(6))
	deco("deco_cristais.png", cx(35), fy(6))
	eco_deposit("DepositoEcoS4", cx(22), fy(6))
	deco("deco_cristais.png", cx(92), fy(-4))
	var moths_s4 := Node2D.new()
	moths_s4.name = "MariposasSaida"
	moths_s4.set_script(load("res://scripts/world/moth_swarm.gd"))
	moths_s4.position = Vector2(cx(92), fy(-4) - 46.0)
	moths_s4.set("count", 3)
	own(moths_s4, room.get_node("Decor"))
	hang("deco_estandarte.png", cx(88), fy(-19))
	# Garra numa área antiga (feat/cavernas, aprovado pelo dev 18/12): uma torre desce do teto sobre a
	# passagem para a sacada (col. 92–95, até a linha -9); a face esquerda é lisa e quem tem a Garra sobe
	# por ela até o nicho do alto, com um Fragmento de Memória ("r" no mapa). Sem a Garra, o nicho fica
	# 9 linhas acima do chão da passagem; a passagem continua com 4 linhas de altura.
	smooth_wall(92, -14, -9)
	# Alcova do Colosso (mapa_mundo.md, seção 8): um bloco pendurado no teto, do outro lado do vão, com um Fragmento de Memória
	# atrás de cristal grosso. À vista desde a 1ª passagem; só a Investida (Vale) quebra o cristal, vinda da laje da linha -12 (col. 48–51).
	crystal_lock(64, -15, -13)
	# fora do mapa de letras: um "r" ali trocaria o número do Fragmento da Garra, que já está nos saves
	inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), "FragmentoDaAlcova", Vector2(mx(67), fy(-12) - 23))
	_ruinas_light(Vector2(cx(67), fy(-13.5)), Color(1.0, 0.78, 0.42), 0.55, 120.0, 0.1)
	# --- ONDA 2 (Catedral Vertical estilo Cidade das Lágrimas): Relicário dos Colossos (rows -28..-20) ---
	pillar(cx(30), fy(-20), fy(-27))
	pillar(cx(52), fy(-20), fy(-27))
	var rel_vis := Node2D.new()
	rel_vis.name = "RelicarioVisual"
	own(rel_vis, room.get_node("DecorBack"))
	room.get_node("DecorBack").move_child(rel_vis, 0)
	var rel_tex: Texture2D = load("res://assets/sprites/world/ruinas/ruinas_interior_relicario.png")
	if rel_tex != null:
		var bg_rel := Sprite2D.new()
		bg_rel.name = "FundoRelicarioColossos"
		bg_rel.texture = rel_tex
		var rw := 30.0 * 32.0
		var rh := 8.0 * 32.0
		bg_rel.scale = Vector2(rw / float(rel_tex.get_width()), rh / float(rel_tex.get_height()))
		bg_rel.position = Vector2(cx(41), fy(-24))
		bg_rel.z_index = -3
		own(bg_rel, rel_vis)
	light_shaft(cx(41), fy(-28), fy(-20))
	_ruinas_light(Vector2(cx(41), fy(-22.5)), Color(0.46, 0.88, 0.92), 0.44, 185.0, 0.08)
	lore_stone("ruinas_relicario", cx(34), fy(-20))
	eco_deposit("DepositoEcoRelicario", cx(49), fy(-20))
	inst("res://scenes/world/memory_pickup.tscn", room.get_node("Items"), "FragmentoDoRelicario", Vector2(mx(41), fy(-20) - 23.0))
	var rel_seal := Area2D.new()
	rel_seal.name = "PisoSeladoRelicario"
	rel_seal.set_script(load("res://scripts/world/sealed_floor.gd"))
	rel_seal.position = Vector2(cx(40.5), fy(-20))
	rel_seal.set("required_ability", &"impacto")
	rel_seal.set("message", "Laje antiga: use Queda de Impacto (S+K no ar)")
	var rel_cells: Array[Vector2i] = [Vector2i(39, -20), Vector2i(40, -20), Vector2i(41, -20), Vector2i(42, -20)]
	rel_seal.set("cells", rel_cells)
	own(rel_seal, room)
	finish("ruinas_04_salao.tscn", 96, fy(-32), fy(12))

	# 5. Ponte das Correntes (4 telas): o grande abismo. Dois caminhos:
	#    - principal: a ponte partida em pilares que somem na névoa, com lajes penduradas nos vãos (fixas e que
	#      viram), duas Mariposas sobre o vazio e um Oco; do patamar da saída anda-se direto até a porta.
	#      Cair tira vida e devolve à ponte.
	#    - opcional (mais difícil): no 2º pilar, a laje que vira e a laje fixa sobem até um alçapão no teto; a
	#      galeria de cima tem um fosso de espinhos (pogo), uma Mariposa e a parede rachada que guarda o
	#      Fôlego do Colosso (a única relíquia do nível). A galeria termina num buraco que só desce, no patamar da saída.
	begin("Ruinas05Ponte")
	load_map("05_ponte.txt")
	place_marks()
	door_left(0, "ruinas_04_salao.tscn")
	door_right(96, -1, "ruinas_06_galeria.tscn")
	abyss(cx(10), cx(80), fy(8))
	hint(46, 0, ["cast_spell"], "Magia: acerta de longe")
	# aviso das chamas logo na entrada, antes do 1º buraco (decisão do dev, 15/12)
	lore_stone("estela_abismo", cx(7), fy(0))
	# Fachos revelando o alçapão da galeria opcional (col 40) e o pouso de saída dela (col 90)
	light_shaft(cx(40), fy(-15), fy(0))
	var s5_trap := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s5_trap != null:
		s5_trap.set("dust", 14)
	light_shaft(cx(90), fy(-15), fy(-1))
	var s5_drop := room.get_node("DecorBack").get_node_or_null("FachoDeLuz2")
	if s5_drop != null:
		s5_drop.set("dust", 12)
	# Reflexos quentes do Fogo do Abismo iluminando a base dos 3 pilares da ponte
	_ruinas_light(Vector2(cx(18), fy(2)), Color(0.95, 0.45, 0.18), 0.24, 120.0, 0.14)
	_ruinas_light(Vector2(cx(42), fy(2)), Color(0.95, 0.45, 0.18), 0.24, 130.0, 0.14)
	_ruinas_light(Vector2(cx(68), fy(2)), Color(0.95, 0.45, 0.18), 0.24, 120.0, 0.14)
	deco("estatua_colosso.png", cx(5), fy(0), true)
	deco("estatua_colosso.png", cx(91), fy(-1), true)
	deco("deco_coluna_quebrada.png", cx(39), fy(0))
	deco("deco_entulho.png", cx(18), fy(0))
	deco("deco_cristais.png", cx(94), fy(-1))
	var moths_s5 := Node2D.new()
	moths_s5.name = "MariposasSaida"
	moths_s5.set_script(load("res://scripts/world/moth_swarm.gd"))
	moths_s5.position = Vector2(cx(94), fy(-1) - 44.0)
	moths_s5.set("count", 2)
	own(moths_s5, room.get_node("Decor"))
	memory("FolegoDoColosso", "folego_do_colosso", 76, -9)
	var w_s5 := room.get_node_or_null("ParedeRachada1")
	if w_s5 != null:
		w_s5.set("secret_rect", Rect2i(69, -15, 24, 6))
	deco("deco_cristais.png", cx(72), fy(-9))
	deco("deco_entulho.png", cx(45), fy(-9))
	hang("deco_estandarte.png", cx(10), fy(-8))
	hang("deco_estandarte.png", cx(66), fy(-8))
	# Três Batidas (Fase 7D): atrás da parede do fim esquerdo da galeria de cima
	knocking_wall("ruinas_ponte", Rect2i(34, -12, 1, 3), Rect2i(30, -12, 4, 3), 1)
	finish("ruinas_05_corredor.tscn", 96, fy(-16), fy(9))

	# 6. Poço da Galeria (1,8 x 3,6 telas): sobe em quatro andares; cada um se atravessa (laje fixa sobre
	#    um buraco, fosso de espinhos, laje que vira com a Mariposa em cima) e se sobe por beirais na parede
	#    do outro lado. Cair leva só ao andar de baixo. No topo, a Estátua do Colosso Veloz (só decoração:
	#    o Dash passou para depois do chefe, na sala 9 — decisão do dev, 15/12: a luta sem dash é melhor).
	#    Segredo: na parede direita do andar 2, a parede rachada esconde o nicho da Lança Cristalina
	#    (coberto por SecretVeil até a parede quebrar).
	begin("Ruinas06Poco")
	load_map("06_poco.txt")
	place_marks()
	door_left(6, "ruinas_05_corredor.tscn")
	door_right(44, -30, "ruinas_07_ancora_colosso.tscn")
	memory("LancaCristalina", "lanca_cristalina", 47, -12)
	var w_s6 := room.get_node_or_null("ParedeRachada1")
	if w_s6 != null:
		w_s6.set("secret_rect", Rect2i(45, -14, 4, 2))
	light_shaft(cx(22), fy(-36), fy(6))
	var s6_shaft := room.get_node("DecorBack").get_node_or_null("FachoDeLuz1")
	if s6_shaft != null:
		s6_shaft.set("dust", 14)
	light_shaft(cx(36), fy(-36), fy(-30))
	for x: float in [cx(8), cx(30)]:
		pillar(x, fy(6), fy(-1))     # sob o andar 1
		pillar(x + 64.0, fy(-12), fy(-19))  # sob o andar 3
	pillar(cx(12), fy(-3), fy(-10))  # sob o andar 2
	pillar(cx(32), fy(-21), fy(-28)) # sob o andar 4
	deco("estatua_colosso.png", cx(14), fy(6), true)
	deco("estatua_colosso.png", cx(34), fy(-30))
	lore_stone("ruinas_poco_colosso", cx(30), fy(-30))
	deco("deco_coluna_caida.png", cx(12), fy(-21))
	deco("deco_entulho.png", cx(26), fy(-3))
	eco_deposit("DepositoEcoS6", cx(10), fy(-3))
	deco("deco_cristais.png", cx(9), fy(-12))
	hang("deco_estandarte.png", cx(20), fy(-36))
	hang("deco_estandarte.png", cx(40), fy(-36))
	finish("ruinas_06_galeria.tscn", 44, fy(-37), fy(9), cx(49))

	# 7. Âncora do Colosso (2,7 x 2 telas): a segunda Âncora e três fossos de espinhos no nível do chão, largos
	#    demais para pular: passam com o golpe para baixo (pogo), cada um mais difícil — reto (revisão da sala 3),
	#    subindo 2 tiles até o bloco alto, e saindo de uma laje que vira. Sem Dash (ele vem depois do chefe).
	#    O único Veio de Âmbar do nível fica logo depois do 1º vão (volta fácil à Âncora para queimá-lo).
	#    (O nicho no teto, que guardava o Fôlego do Colosso, foi fechado: o Fôlego está na sala 5.)
	#    (O poço do último patamar e a passagem para a sala 3 foram fechados: reservados ao backtracking futuro;
	#    o poço tem agora o piso selado com runas, que só a Queda do Colosso vai abrir.)
	#    Corrida até o Guardião (HK, Fase 5, dev 22/12): a Âncora foi para o topo da sala 6. Atalho: depois do 3º fosso,
	#    [E] solta uma ponte de lajes sobre os fossos 2 e 3 (DropBridge); até lá elas pendem no alto, à vista.
	#    Combate: uma Mariposa sobre o fosso 2 e o Oco do bloco alto longe da beirada (col. 39).
	begin("Ruinas07AncoraColosso")
	load_map("07_colosso.txt")
	place_marks()
	door_left(0, "ruinas_06_galeria.tscn")
	door_right(64, -1, "ruinas_08_arena.tscn")
	(room.get_node("Items/VeioDeAmbar1") as Node).name = "VeioDeAmbar"
	deco("estatua_colosso.png", cx(24), fy(0), true)
	deco("estatua_colosso.png", cx(40), fy(-2), true)
	lore_stone("estela_vagantes", cx(23), fy(0))
	deco("deco_coluna_quebrada.png", cx(42), fy(-2))
	hang("deco_estandarte.png", cx(30), fy(-12))
	# Marco: o rosto de um colosso meio enterrado no bloco alto, entre os fossos 2 e 3 (fundo).
	buried_deco("deco_rosto_colosso.png", cx(37.9), fy(-2), 0.55, 0.62)
	# Segredo (estilo Hollow Knight): a beirada alta à esquerda (cols 3-5, sobe-se do degrau de pedra)
	# encosta numa parede falsa; atrás, um nicho com o aviso sobre o Guardião. Sem luz nem brilho:
	# só a costura sutil da BreakableWall. A lápide entra sem a luz quente do lore_stone() (vazaria no véu).
	var w_s7 := room.get_node_or_null("ParedeRachada1")
	if w_s7 != null:
		w_s7.set("secret_rect", Rect2i(-1, -8, 3, 2))
	var lore_s7: Node = inst("res://scenes/world/lore_stone.tscn", room.get_node("Decor"), "Lapide_ruinas_guardiao_aviso",
		Vector2(mx(0), fy(-6)))
	lore_s7.set("lore_id", "ruinas_guardiao_aviso")
	drop_bridge("ponte_ancora_colosso", 55, -1, [[30, 0, 6], [45, -1, 10]], [46, -1])
	colosso_antechamber()
	listening("ruinas_rosto", 37, -2)
	finish("ruinas_07_ancora_colosso.tscn", 64, fy(-12.5), fy(9))

	# 8. Arena do Guardião: chão largo, duas lajes fixas para fugir da investida. A porta da direita
	#    é um pilar que só some quando o chefe (Guardião das Sombras, scenes/enemy/boss_guardiao.tscn) morre.
	begin("Ruinas08Arena")
	fog_front = 0.4 # menos névoa: a luta precisa ser legível (pedido do dev)
	fog_back = 0.7
	load_map("08_arena.txt")
	place_marks()
	door_left(4, "ruinas_07_ancora_colosso.tscn")
	door_right(40, 4, "ruinas_09_visao.tscn")
	var boss: Node2D = inst("res://scenes/enemy/boss_guardiao.tscn", room, "Guardiao", Vector2(mx(26), fy(4) - 1))
	boss.set("start_facing", -1) # olhando para a entrada
	var gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "BossGate", Vector2(cx(40) + 16, fy(4) - 64))
	gate.set("boss", boss)
	# Polimento (21/12): o Guardião dorme ajoelhado entre as duas estátuas (ele parece a terceira) e acorda quando
	# o player chega perto; uma grade fecha a porta da esquerda durante a luta (VilaArenaGate, a mesma do Carrasco).
	deco("estatua_colosso.png", cx(19), fy(4), true)
	deco("estatua_colosso.png", cx(33), fy(4), true)
	hang("deco_estandarte.png", cx(4), fy(-10))
	hang("deco_estandarte.png", cx(20), fy(-10))
	hang("deco_estandarte.png", cx(36), fy(-10))
	guardiao_arena(boss)
	finish("ruinas_08_arena.tscn", 40, fy(-10.5), fy(9))

	# 9. Câmara da Visão: o Altar do Colosso Veloz dá o Dash (recompensa do chefe).
	#    Polimento (21/12, dev): o pedestal virou um altar com degrau (cols 8-12, topo na linha 0); pegar o Dash
	#    abre a tela de "Nova habilidade" e, ao fechar, a visão toca (a memória do Colosso; antes tocava na
	#    entrada). Depois, os olhos da estátua acendem e um eco do Colosso faz o pulo + dash até o beiral da
	#    direita: a subida para o poço (Escada do Peregrino, Santuário) pede o dash no ar (vão de 7 até o
	#    beiral da linha 0; do chão ele fica alto demais). Segredo: o beiral alto da esquerda (linha -2,
	#    cols 0-4), a 5 tiles do altar e 2 linhas acima (o pulo sozinho não chega), encosta numa parede falsa; atrás, riscos de quem treinava o dash (lore; as Ruínas têm um Veio de Âmbar só, na sala 7).
	#    Degrau da direita (22/12): o altar tem 4 tiles e o pulo sobe ~3,5; sem ele, quem caía desse lado ficava
	#    preso. Tem 1 tile de largura (col 13) de propósito: mais largo, o beiral sairia sem o Dash.
	#    A Lança Cristalina foi para o nicho secreto da sala 6. A passagem da direita, que levava ao
	#    "Fim da demonstração", fechou (dev, 16/12).
	begin("Ruinas09Visao")
	load_map("09_visao.txt")
	place_marks()
	door_left(4, "ruinas_08_arena.tscn")
	var dash_item: Node = inst("res://scenes/world/ability_pickup.tscn", room.get_node("Items"), "DashColossoVeloz",
		Vector2(mx(11), fy(0) - 40))
	vision_trigger(10, 12, 0, "res://data/cutscenes/visao_ruinas.tres",
		"res://scenes/world/santuario/santuario_02_praca.tscn") # a visão mostra a Praça do Santuário
	var vision: Node = room.get_node("Visao")
	vision.set("starts_on_touch", false)
	shaft_up(19, 22, -7, "res://scenes/world/santuario/santuario_01_escada.tscn", "da_visao", "da_escada")
	echo_draft(19, 22, fy(-3), fy(-12))
	light_shaft(cx(20.5), fy(-7), fy(4))
	deco("estatua_colosso.png", cx(16.5), fy(4), true)
	lore_stone("estela_escolha", cx(5), fy(4))
	# 1ª marca da Lira (roteiro 3.8, dev 17/12): na face do altar, a flecha aponta para o poço de luz.
	# Ela passou do Guardião, de quem o Cálamo correu (o mapa dele acaba antes da arena).
	lira_mark("lira_marca_1", cx(11) + 16, fy(4), -50.0, 30.0)
	hang("deco_estandarte.png", cx(6), fy(-6))
	hang("deco_estandarte.png", cx(14), fy(-6))
	var altar := Node2D.new()
	altar.name = "AltarDoColosso"
	altar.set_script(load("res://scripts/world/colosso_altar.gd"))
	altar.position = Vector2(cx(10), fy(0))
	altar.z_index = 5
	own(altar, room.get_node("Decor"))
	altar.set("pickup_path", altar.get_path_to(dash_item))
	altar.set("vision_path", altar.get_path_to(vision))
	altar.set("eye_position", Vector2(cx(16.5), fy(4) - 202) - altar.position)
	altar.set("ghost_texture", deco_texture("estatua_colosso.png"))
	var o: Vector2 = altar.position
	altar.set("ghost_path", PackedVector2Array([Vector2(cx(12.6), fy(0)) - o, Vector2(cx(14), fy(0) - 100) - o,
		Vector2(cx(19.5), fy(0) - 100) - o, Vector2(cx(21.5), fy(0)) - o]))
	colossus_watch(vision, altar)
	finish("ruinas_09_visao.tscn", 24, fy(-6.5), fy(9))
	quit()

## Sala 9: três colossos ao longe e a cena antes da visão (as cabeças se viram para o Vagante; ColossusWatch).
func colossus_watch(vision: Node, altar: Node) -> void:
	var back := room.get_node("DecorBack")
	var near: Node = null
	for n: Node in back.get_children():
		if n.name.begins_with("EstatuaColosso"):
			near = n
	var statues: Array[Node] = [near]
	for spot: Vector2 in [Vector2(231, 0.31), Vector2(613, 0.22), Vector2(72, 0.25)]: # x, escala (menor = mais longe)
		var s := Sprite2D.new()
		s.name = "ColossoAoLonge%d" % statues.size()
		s.texture = deco_texture("estatua_colosso.png")
		s.offset = Vector2(0, -s.texture.get_height() / 2.0)
		s.position = Vector2(spot.x, fy(4) + 8)
		s.scale = Vector2(spot.y, spot.y)
		s.modulate = Color(0.5, 0.58, 0.68, 0.55)
		own(s, back)
		back.move_child(s, 0) # atrás do arco, da luz e do colosso de perto
		statues.append(s)
	var watch := Node2D.new()
	watch.name = "VigiaDosColossos"
	watch.set_script(load("res://scripts/world/colossus_watch.gd"))
	own(watch, room.get_node("Decor"))
	var paths: Array[NodePath] = []
	for s: Node in statues:
		paths.append(watch.get_path_to(s))
	watch.set("statue_paths", paths)
	watch.set("altar_path", watch.get_path_to(altar))
	vision.set("prelude_path", vision.get_path_to(watch))

## Antessala do chefe (sala 7, cols 58-64, chão na linha -1): luz fria, cinza caindo, entulho e armas
## quebradas, o piso selado com runas sobre o poço antigo (cols 60-63; backtracking com a Queda do Colosso)
## e um tremor leve na entrada, uma vez por visita.
func colosso_antechamber() -> void:
	var floor_y := fy(-1)
	_ruinas_light(Vector2(cx(61), floor_y - 72.0), Color(0.52, 0.64, 0.86), 0.34, 160.0, 0.05)
	var ash := CPUParticles2D.new()
	ash.name = "CinzaAntessala"
	ash.texture = load("res://assets/vfx/vfx_nevoa_rastro.png")
	ash.position = Vector2(cx(61), fy(-9))
	ash.amount = 16
	ash.lifetime = 7.0
	ash.preprocess = 7.0
	ash.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ash.emission_rect_extents = Vector2(120.0, 8.0)
	ash.direction = Vector2(0.15, 1.0)
	ash.spread = 18.0
	ash.gravity = Vector2(4.0, 10.0)
	ash.initial_velocity_min = 8.0
	ash.initial_velocity_max = 18.0
	ash.scale_amount_min = 0.03
	ash.scale_amount_max = 0.07
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.15, 0.85, 1.0])
	grad.colors = PackedColorArray([Color(0.7, 0.7, 0.72, 0.0), Color(0.7, 0.7, 0.72, 0.5),
		Color(0.55, 0.55, 0.58, 0.4), Color(0.55, 0.55, 0.58, 0.0)])
	ash.color_ramp = grad
	own(ash, room.get_node("Decor"))
	# Antessala limpa (sem entulho nem arco duplicado brigando com a porta da direita):
	# PisoSelado à esquerda (cx 57.5, cols 56-59) abre a Cripta Subterrânea com Impacto (K carregado ou S+K no ar).
	var seal := Area2D.new()
	seal.name = "PisoSelado"
	seal.set_script(load("res://scripts/world/sealed_floor.gd"))
	seal.position = Vector2(cx(57.5), floor_y)
	seal.set("required_ability", &"impacto")
	seal.set("message", "Piso rachado: use Impacto (segure K ou S+K no ar)")
	var seal_cells: Array[Vector2i] = []
	for c: int in range(56, 60):
		for r: int in [-1, 0]:
			seal_cells.append(Vector2i(c, r))
	seal.set("cells", seal_cells)
	own(seal, room)
	# Cripta Subterrânea sob o PisoSelado (cols 49-59, chão na linha 5): recompensa de backtracking (Sede Voraz).
	memory("SedeVoraz", "sede_voraz", 51, 5)
	_ruinas_light(Vector2(cx(51.5), fy(3.5)), Color(0.78, 0.28, 0.34), 0.42, 165.0, 0.08)
	deco("deco_cristais.png", cx(50), fy(5))
	deco("deco_entulho.png", cx(55), fy(5))
	var weapons := Node2D.new()
	weapons.name = "ArmasQuebradas"
	weapons.set_script(load("res://scripts/world/broken_weapons.gd"))
	weapons.position = Vector2(cx(61.5), floor_y)
	own(weapons, room.get_node("Decor"))
	var tremor := Area2D.new()
	tremor.name = "TremorAntessala"
	tremor.set_script(load("res://scripts/world/tremor_zone.gd"))
	tremor.position = Vector2(cx(58.5), floor_y)
	own(tremor, room)

## Decoração meio enterrada (fundo): mostra só a parte de cima da textura (`visible_frac`), com a base no chão.
func buried_deco(file: String, x: float, floor_y: float, scale: float, visible_frac: float) -> void:
	var s := Sprite2D.new()
	var parent := room.get_node("DecorBack")
	s.name = file.get_basename().to_pascal_case() + str(parent.get_child_count())
	s.texture = deco_texture(file)
	var h := s.texture.get_height() * visible_frac
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, s.texture.get_width(), h)
	s.offset = Vector2(0, -h / 2.0)
	s.position = Vector2(x, floor_y + 2.0)
	s.scale = Vector2(scale, scale)
	s.modulate = Color(0.74, 0.8, 0.85, 0.85)
	own(s, parent)

## Cristal grosso (letra "X" do mapa; só a Investida quebra): a mesma arte das Cavernas, para a trava ter sempre a mesma cara.
func crystal_lock(c: int, r0: int, r1: int) -> void:
	var art := Node2D.new()
	art.name = "TravaCristal"
	art.set_script(load("res://scripts/world/cavernas_tile_art.gd"))
	art.position = Vector2(0, 11)
	own(art, room)
	art.set("kind", "cristal")
	var list: Array[Vector2i] = []
	for r in range(r0, r1 + 1):
		layer.set_cell(Vector2i(c, r), 0, SOLID)
		list.append(Vector2i(c, r))
	art.set("cells", list)

## Portas laterais das Ruínas com portal pintado (arco_ruinas.png) encostado rente à face da parede.
func door_left(f: int, scene: String, target_entry := "porta_dir") -> void:
	super.door_left(f, scene, target_entry)
	_ruinas_door_depth("ArcoEsquerda", -56.0, fy(f), -1)

func door_right(w: int, f: int, scene: String, target_entry := "porta_esq") -> void:
	super.door_right(w, f, scene, target_entry)
	_ruinas_door_depth("ArcoDireita", cx(w) + 56.0, fy(f), 1)

func _ruinas_door_depth(node_name: String, x: float, floor_y: float, near_side: int) -> void:
	var tex: Texture2D = load("res://assets/sprites/world/ruinas/arco_ruinas.png")
	var d := Node2D.new()
	d.name = node_name
	d.set_script(load("res://scripts/world/door_depth.gd"))
	d.position = Vector2(x, floor_y)
	d.set("opening_size", Vector2(72.0, 128.0))
	d.set("arch_top", true)
	d.set("near_side", near_side)
	d.set("bevel_width", 10.0)
	d.set("recess_color", Color(0.02, 0.025, 0.035, 0.94))
	d.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	var full_h := 136.0 # encaixa 8 px por trás da verga de pedra da parede (sem fresta)
	var s := full_h / float(tex.get_height())
	d.set("back_texture", tex)
	d.set("back_height", full_h)
	d.set("back_offset", Vector2(0.0, 4.0))
	d.set("back_tint", Color(0.95, 0.96, 0.94, 1.0))
	d.set("front_texture", tex)
	var jamb_w := 56.0
	var reg_x := float(tex.get_width()) - jamb_w if near_side > 0 else 0.0
	var center_off_x := (reg_x + jamb_w * 0.5 - float(tex.get_width()) * 0.5) * s
	d.set("front_region", Rect2(reg_x, 0.0, jamb_w, float(tex.get_height())))
	d.set("front_height", 128.0)
	d.set("front_offset", Vector2(center_off_x, 2.0))
	d.set("front_tint", Color(1.0, 1.0, 0.98, 1.0))
	d.set("shadow_width", 128.0)
	own(d, room.get_node("DecorBack"))

## Luz quente/cristalina sutil (SantuarioWarmLight) nos cristais e estelas das Ruínas.
func deco(file: String, x: float, y: float, back := false) -> void:
	super.deco(file, x, y, back)
	if file == "deco_cristais.png":
		_ruinas_light(Vector2(x, y - 22.0), Color(0.62, 0.84, 0.96), 0.26, 95.0, 0.10)

func lore_stone(id: String, x: float, y: float) -> void:
	super.lore_stone(id, x, y)
	_ruinas_light(Vector2(x, y - 34.0), Color(1.0, 0.72, 0.42), 0.30, 105.0, 0.16)

func _ruinas_light(pos: Vector2, col: Color, energy: float, radius: float, flicker: float) -> void:
	var light := PointLight2D.new()
	light.name = "LuzRuinas%d" % room.get_node("Decor").get_child_count()
	light.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	light.position = pos
	light.color = col
	light.set("base_energy", energy)
	light.set("radius", radius)
	light.set("flicker", flicker)
	own(light, room.get_node("Decor"))


## Sala 8 (polimento, 21/12): a arena que reage à luta (GuardiaoArena) e o que fica depois dela.
## - Grade na porta da esquerda: aberta até o Guardião acordar, fecha na luta, abre na vitória (VilaArenaGate).
## - Marcas de arena entalhadas na face do chão (ArenaFloorMarks): medalhão de runas no centro e riscos de lâmina.
## - Facho de luz pela fresta do teto e a glaive cravada no centro (LoreStone "ruinas_glaive_guardiao"): só depois
##   da vitória. O estandarte do meio cai na vitória.
## - Sacada no alto da parede direita (linha -5, cols 33-39) com um Fragmento de Memória: só com o Pulo Duplo
##   (do Pântano). Subiu da linha -3 para a -5 (21/12): quicar (pogo) no Guardião chegava na -3.
func guardiao_arena(boss: Node2D) -> void:
	var gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "GradeDaArena", Vector2(8, fy(4) - 64))
	gate.set_script(load("res://scripts/world/vila_arena_gate.gd"))
	gate.set("boss", boss)
	gate.set("starts_open", true)
	gate.set("closed_art", load("res://assets/sprites/world/vila/grade_fechada.png"))
	(gate as CanvasItem).modulate = Color(0.78, 0.8, 0.86)
	var marks := Node2D.new()
	marks.name = "MarcasDaArena"
	marks.set_script(load("res://scripts/world/arena_floor_marks.gd"))
	marks.position = Vector2(cx(20), fy(4))
	marks.z_index = 5
	own(marks, room.get_node("Decor"))
	light_shaft(cx(21), fy(-11), fy(4))
	var back := room.get_node("DecorBack")
	var shaft: Node = back.get_child(back.get_child_count() - 1)
	var glaive: Node = inst("res://scenes/world/lore_stone.tscn", room.get_node("Decor"), "GlaiveDoGuardiao",
		Vector2(cx(20), fy(4)))
	glaive.set("lore_id", "ruinas_glaive_guardiao")
	(glaive.get_node("Sprite2D") as CanvasItem).visible = false
	(glaive.get_node("Rune") as CanvasItem).visible = false
	var art := Node2D.new()
	art.name = "Arte"
	art.set_script(load("res://scripts/world/guardiao_glaive.gd"))
	own(art, glaive)
	glaive.move_child(art, 0)
	deco("deco_entulho.png", cx(34), fy(-5)) # a sacada quebrada (na beirada; o Fragmento fica à vista, na col. 37)
	var arena := Node2D.new()
	arena.name = "ArenaDoGuardiao"
	arena.set_script(load("res://scripts/world/guardiao_arena.gd"))
	own(arena, room)
	arena.set("boss_path", arena.get_path_to(boss))
	var slabs: Array[NodePath] = []
	for slab: Node in room.get_node("Slabs").get_children():
		slabs.append(arena.get_path_to(slab))
	arena.set("slab_paths", slabs)
	arena.set("backdrop_path", arena.get_path_to(room.get_node("Backdrop")))
	arena.set("banner_path", arena.get_path_to(room.get_node("Decor/PenduradoDecoEstandarte1")))
	arena.set("shaft_path", arena.get_path_to(shaft))
	arena.set("glaive_path", arena.get_path_to(glaive))
	var eyes: Array[Vector2] = [Vector2(cx(19), fy(4) - 202), Vector2(cx(33), fy(4) - 202)]
	arena.set("eye_positions", eyes)
	arena.set("arena_rect", Rect2(0, fy(-10), cx(40), fy(4) - fy(-10)))
	arena.set("glaive_spot", Vector2(cx(20), fy(4)))

## Ponte que se solta (DropBridge): corrente no chão da coluna c, linha `floor_row`. `spans`: [coluna, linha, largura]
## de cada laje, já no lugar final. `old`: [coluna, linha] da laje que gira e que a ponte substitui.
func drop_bridge(flag: String, c: int, floor_row: int, spans: Array, old: Array) -> void:
	var parent := room.get_node("Slabs")
	var old_slab: Node2D = null
	for s: Node2D in parent.get_children():
		if absf(s.position.y - fy(old[1])) < 1.0 and s.position.x > cx(old[0]) and s.position.x < cx(old[0] + 3):
			old_slab = s
	var bridge: Node = inst("res://scenes/world/drop_bridge.tscn", room, "PonteDoAtalho", Vector2(mx(c), fy(floor_row)))
	var paths: Array[NodePath] = []
	for i in spans.size():
		var e: Array = spans[i]
		var slab: Node = inst("res://scenes/world/hanging_slab.tscn", parent, "Ponte%d" % (i + 1),
			Vector2(cx(e[0]) + 16.0 * int(e[2]), fy(e[1])))
		slab.set("chain_count", 2)
		slab.set("width_tiles", e[2])
		paths.append(bridge.get_path_to(slab))
	bridge.set("flag_id", flag)
	bridge.set("slabs", paths)
	bridge.set("replaced", bridge.get_path_to(old_slab))
