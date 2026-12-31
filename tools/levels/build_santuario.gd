extends "res://tools/levels/level_builder.gd"

## Gera as salas S1–S5 do Santuário das Almas (layout em docs/01_game_design/layout_santuario.md) a partir
## dos mapas ASCII de tools/levels/santuario/. A legenda dos mapas e os helpers estão em level_builder.gd.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tools/levels/build_santuario.gd
## ATENÇÃO: reescreve as cenas santuario_01..05 do zero (ajustes feitos à mão no editor se perdem).
##
## Sem inimigos e sem abismo: quem cai sempre volta a pé. Passagens verticais nos dois sentidos (poço no chão
## da sala de cima, poço no teto da de baixo), marcadas pelo Sopro do Eco. Saídas para áreas que ainda não
## existem (Pântano, Cavernas, Fortaleza) ficam FECHADAS no mapa (decisão do dev, 16/12): quando a
## área existir, abra o bloco no mapa .txt e ligue com door_left()/door_right().
## A S6 (Poço do Elevador até a Cidade Afundada) entra com a Cidade: por enquanto o elevador da S4 está parado.
## Arte própria (skin "santuario" do terreno e das lajes, fundo de 6 camadas em santuario_backdrop.tscn,
## silhuetas de frente em santuario_foreground.tscn), decoração A8 em assets/sprites/world/santuario/ (o
## entulho das passagens fechadas, a coluna caída e as estátuas dos Colossos ao fundo vêm das Ruínas).

const RUINAS := "res://scenes/world/ruinas/"

func _run() -> void:
	out_dir = "res://scenes/world/santuario/"
	maps_dir = "res://tools/levels/santuario/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	skin = "santuario"
	backdrop_scene = "res://scenes/world/santuario_backdrop.tscn"
	foreground_scene = "res://scenes/world/santuario_foreground.tscn"
	deco_dir = "res://assets/sprites/world/santuario/"
	shaft_dust = 40

	# S1. Escada do Peregrino (1 x 3,3 telas): sobe da sala 9 das Ruínas até a Praça, em zigue-zague.
	#     Andar 1: vão de 7 que só passa com pulo + dash (o Dash acabou de ser ganho). Andar 2: laje fixa;
	#     andar 3: laje que vira; no topo, laje fixa e a sacada embaixo do poço de cima.
	#     Desvio: nicho na parede direita (Veio de Âmbar). Cada queda leva só ao andar de baixo.
	begin_room("Santuario01Escada", "01_escada.txt")
	shaft_down(19, 22, 4, RUINAS + "ruinas_09_visao.tscn", "da_escada", "da_visao", -1)
	shaft_up(4, 7, -41, "santuario_02_praca.tscn", "da_escada", "da_praca")
	echo_draft(4, 7, fy(-36), fy(-46))
	area_title(10, 18, 4, "Santuário das Almas", "Escada do Peregrino",
		{"view_zoom": 0.92, "view_shift": Vector2(-60, -142), "sound": &"sino_grande", "sound_volume": -10.0}) # a chegada: a câmera se abre para a paisagem
	hint(6, -5, ["jump", "dash"], "Pulo + dash: vãos largos")
	pillar(cx(6) + 16, fy(4), fy(-3))     # sob o andar 1 (esquerda)
	pillar(cx(17) + 16, fy(-5), fy(-12))  # sob o andar 2 (direita)
	pillar(cx(10) + 16, fy(-14), fy(-21)) # sob o andar 3 (esquerda)
	light_shaft(cx(6), fy(-41), fy(-36))
	light_shaft(cx(12), fy(-40), fy(-23))
	deco("estatua_colosso.png", cx(12), fy(4), true)
	deco("estatua_colosso.png", cx(4), fy(-23), true)
	deco("deco_entulho.png", cx(4), fy(4))
	lampiao(cx(21), fy(-23))
	velas(cx(2), fy(-36))
	finish("santuario_01_escada.tscn", 24, fy(-40.5), fy(8))

	# S2. Praça da Âncora (5 x 1,8 telas): a Âncora principal aos pés de um Colosso sentado (a cena das
	#     Ruínas: degraus à direita, é a escada do meio). Ponte de vigas entre os terraços passando pela
	#     cabeça dele. Lugares dos NPCs, vazios: capela (Liriel) e banca (cartógrafo) embaixo, leitoril
	#     (Elowen) e um 4º lugar em cima. Saídas: poço no chão (S1), porta de cima à esquerda (S3), porta de
	#     baixo à direita (S4), poço no teto da base da torre (S5).
	begin_room("Santuario02Praca", "02_praca.txt")
	colossus(66, 12, "", Color(0.84, 0.83, 0.79), Color(0.84, 0.82, 0.77, 0.25))
	shaft_down(52, 55, 24, "santuario_01_escada.tscn", "da_praca", "da_escada", 1)
	shaft_up(116, 119, 1, "santuario_05_torre.tscn", "da_praca", "da_torre")
	echo_draft(116, 119, fy(12), fy(-6))
	door_left(12, "santuario_03_passagem.tscn")
	door_right(120, 24, "santuario_04_fenda.tscn")
	var anchor: Node2D = room.get_node("Checkpoint")
	# a Âncora principal (arte A5): altar maior, com a bacia no alto; a chama acende dentro da bacia
	room.set_editable_instance(anchor, true) # para salvar as mudanças nos filhos da cena da Âncora
	var altar: Sprite2D = anchor.get_node("Visual/Altar")
	altar.texture = load("res://assets/sprites/world/santuario/altar_ancora_principal.png")
	altar.scale = Vector2(0.5, 0.5)
	altar.position = Vector2(0, -altar.texture.get_height() * 0.25)
	var flame: Sprite2D = anchor.get_node("Visual/Flame")
	flame.position = Vector2(0, -78)
	# a chama feita no código (SantuarioAnchorFlame) substitui o desenho do sprite pequeno; ela é filha
	# da Flame para aparecer, sumir e crescer junto com ela (o checkpoint.gd continua igual)
	flame.self_modulate = Color(1, 1, 1, 0)
	var fire := Node2D.new()
	fire.name = "ChamaDoSantuario"
	fire.set_script(load("res://scripts/world/santuario_anchor_flame.gd"))
	fire.scale = Vector2.ONE / flame.scale.x
	fire.position = Vector2(0, 13.0 / flame.scale.y) # a base da chama (FLAME_BASE_BELOW do checkpoint)
	own(fire, flame)
	# pássaros bem longe, lá no céu aberto (CC0, isaiah658; ver CREDITS.md)
	var birds := AudioStreamPlayer.new()
	birds.name = "PassarosDistantes"
	birds.set_script(load("res://scripts/world/santuario_ambient_loop.gd"))
	birds.set("file", "res://assets/audio/ambience/santuario_passaros.ogg")
	birds.set("target_db", -17.0)
	own(birds, room)
	light_shaft(cx(62) + 16, fy(0), fy(24))
	npc_spot("LugarLiriel", &"liriel", "capela", 14, 24)
	# As Velas da Liriel (Fase 7): uma para cada Último Eco, entre o altar dela e o pilar da coluna 24
	var candles := Area2D.new()
	candles.name = "VelasDosEcos"
	candles.set_script(load("res://scripts/world/echo_candles.gd"))
	candles.position = Vector2(cx(20), fy(24))
	own(candles, room.get_node("Decor"))
	npc_spot("LugarElowen", &"elowen", "leitoril", 20, 12)
	npc_spot("LugarIvo", &"ivo", "vazio", 26, 12) # Ivo se muda para o Leitoril ao lado da Elowen (Rede de NPCs)
	room.get_node("Decor/LugarIvo").set("needs_flag", "ivo_no_santuario")
	npc_spot("LugarCartografo", &"cartografo", "banca", 104, 24)
	npc_spot("LugarMarta", &"marta", "forja", 92, 12) # o 4º lugar: a lanterna acende quando a Marta chega da Mina
	room.get_node("Decor/LugarMarta").set("needs_flag", "marta_diapasao_de_cristal")
	lore_stone("estela_santuario", cx(46), fy(24))
	bras_encounter("santuario", 56, 24, 1, true) # Brás, o Invicto se gabando na Praça após o 1º salvamento
	for c: int in [12, 24, 36, 86, 98, 110]:
		pillar(cx(c), fy(24), fy(14)) # arcos sob os terraços
	deco("estatua_colosso.png", cx(30), fy(12), true)
	deco("estatua_colosso.png", cx(100), fy(12), true)
	deco("deco_peregrino.png", cx(2), fy(12))
	deco("deco_bacia_lotus.png", cx(114), fy(24))
	hang("deco_estandarte.png", cx(8), fy(14))
	hang("deco_estandarte.png", cx(116), fy(14))
	fireflies(Vector2(cx(24), fy(24) - 70.0), Vector2(420, 110), 8) # sob os arcos dos terraços
	fireflies(Vector2(cx(98), fy(24) - 70.0), Vector2(420, 110), 8)
	# Três Batidas (Fase 7D): quem já foi achado descansa aqui (cena, coluna, linha do chão, quadro, virado p/ esquerda)
	for r: Array in [["ruinas_ponte", 76, 24, 0, false], ["vila_porao", 80, 24, 1, true],
			["cavernas_criptas", 91, 24, 3, false], ["cavernas_poco", 31, 24, 2, false]]:
		var rescued := Sprite2D.new()
		rescued.name = "Resgatado_" + str(r[0])
		rescued.set_script(load("res://scripts/world/rescued_vagante.gd"))
		rescued.texture = load("res://assets/sprites/world/vagantes_descansando.png")
		rescued.hframes = 4
		rescued.frame = r[3]
		rescued.flip_h = r[4]
		rescued.offset = Vector2(0, -102)
		rescued.scale = Vector2(0.333, 0.333)
		rescued.position = Vector2(cx(r[1]), fy(r[2]))
		own(rescued, room.get_node("Decor"))
		rescued.set("lost_id", r[0])
	listening("santuario_colosso", 80, 24) # na outra ponta dos pés dele: entre as cols. 66 e 78 o chão é o corpo do Colosso
	finish("santuario_02_praca.tscn", 120, fy(0), fy(27))

	# S3. Passagem Oeste (4 x 0,8 telas): colunata que desce para o oeste, rumo ao Pântano. Poça funda no
	#     meio (com degrau para sair). No teto baixo, o nicho do Fragmento de Memória: 6 tiles acima do chão,
	#     só com Pulo Duplo. A porta da esquerda leva ao Pântano da Podridão (M1, Margem).
	begin_room("Santuario03Passagem", "03_passagem.txt")
	door_right(96, 8, "santuario_02_praca.tscn")
	door_left(10, "res://scenes/world/pantano/pantano_01_margem.tscn")
	# fronteira: o Pântano aparece antes da porta (juncos e cogumelos da Margem)
	_pantano_edge()
	deco("deco_coluna_caida.png", cx(6), fy(10))
	lampiao(cx(20), fy(10))
	deco("deco_peregrino.png", cx(72), fy(8))
	deco("deco_cajados.png", cx(88), fy(8)) # cajados de peregrinos e uma lápide
	deco("estatua_colosso.png", cx(34), fy(9), true)
	deco("estatua_colosso.png", cx(80), fy(8), true)
	hang("deco_estandarte.png", cx(60), fy(-1))
	fireflies(Vector2(cx(20), fy(10) - 70.0), Vector2(520, 110), 12) # sob a colunata
	fireflies(Vector2(cx(78), fy(8) - 70.0), Vector2(360, 100), 8)
	listening("santuario_peregrino", 72, 8)
	finish("santuario_03_passagem.tscn", 96, fy(-1.5), fy(12.5))

	# S4. Fenda Leste (4 x 0,75 telas): o elevador parado (falta a chave da Vila), o alçapão selado no teto
	#     (atalho da Fortaleza: só abre de cima) e a Fenda, um vão de 7 tiles (pulo + dash), com as beiradas
	#     quebradas e vento subindo. No fundo da Fenda, uma lápide; um degrau leva de volta. A passagem das
	#     Cavernas (direita) leva à K1, Galeria. (O Pergaminho Selado saiu daqui para a Torre do Sino, dev 17/12.)
	begin_room("Santuario04Fenda", "04_fenda.txt")
	door_left(8, "santuario_02_praca.tscn")
	var lift: Node = moving_platform("Elevador", 32, 8, 0.0, 320.0)
	elevator_console("PainelDoElevador", 29, 8, 28, 36, lift, 0, false,
		&"chave_elevador", "Trancado: falta a Chave do Elevador")
	sealed_hatch("Alcapao", 58, 61, -2, 8)
	lore_stone("estela_fenda", cx(81) + 16, fy(14))
	deco("deco_entulho.png", cx(75) + 16, fy(8)) # beiradas quebradas da Fenda
	deco("deco_entulho.png", cx(85) + 16, fy(8))
	updraft(cx(77), cx(84), fy(14), 300.0) # vento subindo do fundo
	# 2ª marca da Lira (roteiro 3.8): na parede do fundo da Fenda, a flecha aponta para o leste (as Cavernas).
	# O Cálamo "ouviu alguma coisa respirar" e voltou; ela desceu e seguiu.
	lira_mark("lira_marca_2", cx(84) + 10, fy(14), 0.0, 56.0, 80.0) # zona estreita: a lápide fica ao lado
	door_right(96, 8, "res://scenes/world/cavernas/cavernas_01_galeria.tscn")
	deco("deco_sino_caido.png", cx(89), fy(8)) # um sino que caiu da torre
	bell_ring(_last_decor(), "chao", &"sino_caido", 2.0)
	lampiao(cx(14), fy(8))
	velas(cx(70), fy(8))
	deco("estatua_colosso.png", cx(48), fy(8), true)
	hang("deco_estandarte.png", cx(20), fy(-2))
	fireflies(Vector2(cx(80) + 16.0, fy(14) - 60.0), Vector2(150, 80), 6) # o fundo da Fenda, no escuro (vão: colunas 77–83)
	# Fronteira (diretrizes HK, 1.17; dev, 22/12): os cristais das Cavernas já nascem deste lado, mais perto da porta mais altos.
	for c: Array in [[78, 14, "cristal_pequeno"], [87, 8, "cristal_pequeno"], [91, 8, "cristal_medio"], [94, 8, "cristal_grande"]]:
		_cavernas_crystal(cx(c[0]) + 16.0, fy(c[1]), c[2])
	_cavernas_portal("PortalDasCavernas", cx(96) + 56.0, fy(8), 1)
	listening("santuario_elevador", 38, 8) # do outro lado do vão, longe do aviso do painel
	finish("santuario_04_fenda.tscn", 96, fy(-2.5), fy(14.5))

	# S5. Torre do Sino (2 x 5,2 telas): cinco lances até o andar da Vila (porta à esquerda: a Vila Cerrada).
	#     Elevador interno (coluna da direita): preso lá em cima; [E] Destravar no andar da Vila (uma vez, vai
	#     no save) e ele passa a ligar a base ao andar da Vila. No beiral 6 tiles acima, o Portão Branco da
	#     Fortaleza; acima dele, a câmara do sino (Veio de Âmbar): os dois só com Pulo Duplo.
	begin_room("Santuario05Torre", "05_torre.txt")
	shaft_down(20, 23, 4, "santuario_02_praca.tscn", "da_torre", "da_praca", -1)
	var tower_lift: Node = moving_platform("ElevadorDaTorre", 43, -49, fy(4) - fy(-49), 128.0)
	var lock := Node2D.new()
	lock.name = "TravaDoElevador"
	lock.set_script(load("res://scripts/world/elevator_lock.gd"))
	lock.position = Vector2(cx(48) - 10, fy(-49) - 2)
	own(lock, room)
	tower_lift.set("lock_path", tower_lift.get_path_to(lock))
	elevator_console("PainelDeCima", 39, -49, 37, 47, tower_lift, 0, true, &"", "", lock)
	elevator_console("PainelDeBaixo", 39, 4, 37, 47, tower_lift, 1, false, &"", "", lock)
	var bell := Node2D.new()
	bell.name = "Sino"
	bell.set_script(load("res://scripts/world/bell_prop.gd"))
	bell.position = Vector2(cx(20), fy(-66))
	own(bell, room.get_node("Decor"))
	var bell_tex: Texture2D = load("res://assets/sprites/world/santuario/sino.png")
	var bell_w := 168.0 * bell_tex.get_width() / bell_tex.get_height()
	bell_ring(bell, "pendurado", &"sino_grande", 0.05, 1.3, Rect2(-bell_w / 2.0, 60.0, bell_w, 108.0))
	# Desafio do Sino (ideia do dev, 20/12): a 1ª badalada acorda 3 ondas de ecos na câmara; Eco no fim, uma vez só.
	var challenge := Node2D.new()
	challenge.name = "DesafioDoSino"
	challenge.set_script(load("res://scripts/world/bell_challenge.gd"))
	own(challenge, room)
	challenge.set("bell_path", challenge.get_path_to(bell.get_node("BellRing")))
	var ground: Array[Vector2] = [Vector2(cx(8) + 16, fy(-59) - 26), Vector2(cx(14) + 16, fy(-59) - 26),
		Vector2(cx(30) + 16, fy(-59) - 26)]
	var air: Array[Vector2] = [Vector2(cx(9), fy(-64)), Vector2(cx(31), fy(-64)), Vector2(cx(26), fy(-65))]
	challenge.set("ground_points", ground)
	challenge.set("air_points", air)
	challenge.set("reward_point", Vector2(cx(20), fy(-61)))
	var white_gold := Node2D.new() # luz do Portão Branco (Fortaleza), vista de baixo
	white_gold.name = "LuzDoPortaoBranco"
	white_gold.set_script(load("res://scripts/world/light_shaft.gd"))
	white_gold.position = Vector2(cx(47), fy(-59))
	own(white_gold, room.get_node("DecorBack"))
	white_gold.set("length", 128.0)
	white_gold.set("top_width", 60.0)
	white_gold.set("bottom_width", 140.0)
	white_gold.set("color", Color(1.0, 0.92, 0.7, 0.3))
	pillar(cx(21) + 16, fy(-7), fy(-16))  # sob o piso -18 (meio)
	pillar(cx(9) + 16, fy(-18), fy(-27))  # sob o piso -29 (esquerda)
	pillar(cx(20) + 16, fy(-40), fy(-48)) # sob o andar da Vila
	door_left(-49, "res://scenes/world/vila/vila_01_portoes.tscn") # a Vila Cerrada (aberta em 18/12)
	deco("estatua_colosso.png", cx(12), fy(4), true)
	deco("estatua_colosso.png", cx(30), fy(-29), true)
	deco("deco_peregrino.png", cx(32), fy(-40))
	# Lance D, logo depois do vão de 7 (Dash): o Pergaminho Selado (Elowen decifra), largado com pressa por um
	# escriba do Conclave que subia para a Fortaleza; as velas dele ainda acesas ao lado (dev, 17/12).
	scroll("PergaminhoDardoErrante", "pergaminho_dardo_errante", 26, -29)
	velas(cx(28), fy(-29), 0)
	deco("deco_bacia_lotus.png", cx(10), fy(-7))
	hang("deco_estandarte.png", cx(10), fy(-48)) # sob o andar da Vila
	hang("deco_sineta.png", cx(16), fy(-48))
	bell_ring(_last_decor(), "pendurado", &"sineta", 0.4)
	# Fronteira (diretrizes HK, 1.17; dev, 22/12): perto da porta da Vila, as coisas de quem fugiu para lá e parou aqui.
	_vila_prop("deco_carroca", cx(6), fy(-49))
	_vila_prop("deco_barril", cx(8) + 16.0, fy(-49))
	_vila_prop("deco_lenha", cx(3), fy(-49))
	finish("santuario_05_torre.tscn", 48, fy(-66.5), fy(8))
	quit()

## Velas da área (deco_velas) acesas: CandleFlames nos seis pavios (px da textura 66 x 60).
const VELAS_PAVIOS := [Vector2(25, 3), Vector2(15.5, 13), Vector2(37.5, 14.5), Vector2(32, 24), Vector2(23.5, 35), Vector2(49, 33)]
## Lampião (deco_lampiao, 50 x 184): o meio do vidro, em px da textura.
const LAMPIAO_VIDRO := Vector2(24, 54)

## Velas acesas, com mariposas em volta (`moths` = quantas).
func velas(x: float, y: float, moths := 2) -> void:
	deco("deco_velas.png", x, y)
	var s := room.get_node("Decor").get_child(-1) as Sprite2D
	var pts := PackedVector2Array()
	for p: Vector2 in VELAS_PAVIOS:
		pts.append(p - Vector2(33, 60)) # textura -> local do sprite (a base está no chão)
	_flames(s, pts, 9.0, 18.0)
	_moths(s, Vector2(37, 10) - Vector2(33, 60), moths)
	warm_light(s.position + (Vector2(33, 20) - Vector2(33, 60)) * s.scale, 80.0, 0.3)

## Lampião aceso: chaminha e o vidro todo brilhando, e mariposas.
func lampiao(x: float, y: float, moths := 3) -> void:
	deco("deco_lampiao.png", x, y)
	var s := room.get_node("Decor").get_child(-1) as Sprite2D
	var glass := LAMPIAO_VIDRO - Vector2(25, 184)
	var f := _flames(s, PackedVector2Array([glass + Vector2(0, 10)]), 14.0, 0.0)
	f.set("halo_center", glass)
	f.set("halo_radius", 40.0)
	_moths(s, glass, moths)
	warm_light(s.position + glass * s.scale, 120.0, 0.4)

## Luz quente que treme (SantuarioWarmLight) num ponto do mundo.
func warm_light(pos: Vector2, radius: float, energy: float) -> void:
	var l := PointLight2D.new()
	l.name = "LuzQuente%d" % room.get_node("Decor").get_child_count()
	l.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	l.position = pos
	own(l, room.get_node("Decor"))
	l.set("radius", radius)
	l.set("base_energy", energy)

## Vagalumes de eco (SantuarioFireflies) numa área (centro, tamanho em px).
func fireflies(center: Vector2, size: Vector2, n := 10) -> void:
	var f := Node2D.new()
	f.name = "Vagalumes%d" % room.get_node("Decor").get_child_count()
	f.set_script(load("res://scripts/world/santuario_fireflies.gd"))
	f.position = center
	own(f, room.get_node("Decor"))
	f.set("area", size)
	f.set("count", n)

## Fecha a sala: antes, os estandartes ganham o balanço do vento (SantuarioSway).
func finish(file: String, w: int, limit_top: float, limit_bottom: float, limit_right := -1.0, limit_left := -32.0) -> void:
	for d: Node in room.get_node("Decor").get_children():
		if d.name.begins_with("PenduradoDecoEstandarte"):
			var sway := Node2D.new()
			sway.name = "Balanco"
			sway.set_script(load("res://scripts/world/santuario_sway.gd"))
			own(sway, d)
	super.finish(file, w, limit_top, limit_bottom, limit_right, limit_left)

func _flames(sprite: Sprite2D, pts: PackedVector2Array, height: float, glow: float) -> Node2D:
	var f := Node2D.new()
	f.name = "Chamas"
	f.set_script(load("res://scripts/world/candle_flames.gd"))
	own(f, sprite)
	f.set("points", pts)
	f.set("flame_height", height)
	f.set("glow_radius", glow)
	return f

## Mariposas no mundo (fora do sprite, para não encolher com a escala dele), em volta do ponto da textura.
func _moths(sprite: Sprite2D, tex_point: Vector2, n: int) -> void:
	if n <= 0:
		return
	var m := Node2D.new()
	m.name = "Mariposas" + sprite.name
	m.set_script(load("res://scripts/world/moth_swarm.gd"))
	m.position = sprite.position + tex_point * sprite.scale
	own(m, room.get_node("Decor"))
	m.set("count", n)

## Faz um sino de decoração tocar quando acertado (BellRing, filho dele).
func bell_ring(target: Node2D, kind: String, sound: StringName, strength: float, swing_time := 0.45,
		rect := Rect2()) -> void:
	var r := Node.new()
	r.name = "BellRing"
	r.set_script(load("res://scripts/world/bell_ring.gd"))
	own(r, target)
	r.set("kind", kind)
	r.set("sound", sound)
	r.set("strength", strength)
	r.set("swing_time", swing_time)
	r.set("hit_rect", rect)

## Vento subindo de um buraco: fiapos claros que nascem no fundo (x0..x1, `bottom`) e sobem `height` px.
func updraft(x0: float, x1: float, bottom: float, height: float) -> void:
	var p := CPUParticles2D.new()
	p.name = "Vento"
	p.position = Vector2((x0 + x1) / 2.0, bottom)
	p.amount = 22
	p.lifetime = 2.6
	p.preprocess = 2.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2((x1 - x0) / 2.0, 4.0)
	p.direction = Vector2(0, -1)
	p.spread = 8.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = height / 2.6 * 0.8
	p.initial_velocity_max = height / 2.6 * 1.2
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	var fade := Gradient.new()
	fade.set_color(0, Color(0.92, 0.9, 0.82, 0.0))
	fade.set_color(1, Color(0.92, 0.9, 0.82, 0.0))
	fade.add_point(0.25, Color(0.92, 0.9, 0.82, 0.45))
	fade.add_point(0.75, Color(0.92, 0.9, 0.82, 0.3))
	p.color_ramp = fade
	own(p, room.get_node("Decor"))

func _last_decor() -> Node2D:
	return room.get_node("Decor").get_child(-1) as Node2D

## Começa a sala: lê o mapa e põe as letras.
func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	room.set("ambience", &"santuario")
	# a pedra envelhecida (só no Santuário): material da arte do terreno
	(room.get_node("Terrain/Art") as CanvasItem).material = load("res://assets/shaders/santuario_pedra_gasta.tres")
	load_map(map_file)
	place_marks()

## Letreiro da área (AreaTitleTrigger) na zona das colunas c0..c1, do chão da linha floor_row até 4 acima.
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

## Lugar de NPC (NpcSpot), vazio por enquanto, em pé no chão da linha floor_row.
func npc_spot(node_name: String, npc_id: StringName, kind: String, c: int, floor_row: int) -> void:
	var n := Node2D.new()
	n.name = node_name
	n.set_script(load("res://scripts/world/npc_spot.gd"))
	n.position = Vector2(mx(c), fy(floor_row))
	own(n, room.get_node("Decor"))
	n.set("npc_id", npc_id)
	n.set("kind", kind)

## Elevador (MovingPlatform) de 5 tiles com o canto esquerdo na coluna c0, o topo rente ao chão da linha
## floor_row. `travel`: px até a outra parada (para baixo). `chain_height`: a roldana fica isso acima da parada mais alta.
func moving_platform(node_name: String, c0: int, floor_row: int, travel: float, chain_height: float) -> Node:
	var p := AnimatableBody2D.new()
	p.name = node_name
	p.set_script(load("res://scripts/world/moving_platform.gd"))
	p.position = Vector2(cx(c0) + 80.0, fy(floor_row))
	own(p, room)
	p.set("travel", travel)
	p.set("chain_height", chain_height)
	return p

## Painel do elevador (ElevatorConsole) em pé na coluna c, chão floor_row; a zona cobre as colunas zc0..zc1
## (o chão do painel e a plataforma parada ali).
func elevator_console(node_name: String, c: int, floor_row: int, zc0: int, zc1: int, platform: Node, stop: int,
		can_unlock: bool, required: StringName, missing_text: String, lock: Node = null) -> void:
	var e := Area2D.new()
	e.name = node_name
	e.set_script(load("res://scripts/world/elevator_console.gd"))
	e.position = Vector2(mx(c), fy(floor_row))
	own(e, room)
	e.set("platform_path", e.get_path_to(platform))
	e.set("stop", stop)
	e.set("can_unlock", can_unlock)
	if required != &"":
		e.set("required_ability", required)
		e.set("missing_text", missing_text)
	if lock != null:
		e.set("lock_path", e.get_path_to(lock))
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(cx(zc1 + 1) - cx(zc0), 96.0)
	shape.shape = rect
	shape.position = Vector2((cx(zc0) + cx(zc1 + 1)) / 2.0 - mx(c), -48.0)
	own(shape, e)

## Alçapão selado (SealedHatch) no teto das colunas c0..c1: `ceiling_row` é a primeira linha aberta embaixo
## dele (a face de baixo do teto fica em fy(ceiling_row)); floor_row é o chão embaixo.
func sealed_hatch(node_name: String, c0: int, c1: int, ceiling_row: int, floor_row: int) -> void:
	var h := Area2D.new()
	h.name = node_name
	h.set_script(load("res://scripts/world/sealed_hatch.gd"))
	h.position = Vector2((cx(c0) + cx(c1 + 1)) / 2.0, fy(ceiling_row))
	own(h, room)
	h.set("width_tiles", c1 - c0 + 1)
	h.set("floor_depth", fy(floor_row) - fy(ceiling_row))

## Portas laterais do Santuário com portal pintado (arco_santuario.png) encostado rente à face da parede.
func door_left(f: int, scene: String, target_entry := "porta_dir") -> void:
	super.door_left(f, scene, target_entry)
	_santuario_door_depth("ArcoEsquerda", -52.0, fy(f), -1)

func door_right(w: int, f: int, scene: String, target_entry := "porta_esq") -> void:
	super.door_right(w, f, scene, target_entry)
	_santuario_door_depth("ArcoDireita", cx(w) + 52.0, fy(f), 1)

func _santuario_door_depth(node_name: String, x: float, floor_y: float, near_side: int) -> void:
	var tex: Texture2D = load("res://assets/sprites/world/santuario/arco_santuario.png")
	var d := Node2D.new()
	d.name = node_name
	d.set_script(load("res://scripts/world/door_depth.gd"))
	d.position = Vector2(x, floor_y)
	d.set("opening_size", Vector2(72.0, 128.0))
	d.set("arch_top", true)
	d.set("near_side", near_side)
	d.set("bevel_width", 10.0)
	d.set("recess_color", Color(0.03, 0.03, 0.04, 0.94))
	d.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	var full_h := 136.0 # encaixa 8 px por trás da verga de pedra da parede (sem fresta)
	var s := full_h / float(tex.get_height())
	d.set("back_texture", tex)
	d.set("back_height", full_h)
	d.set("back_offset", Vector2(0.0, 4.0))
	d.set("back_tint", Color(0.98, 0.96, 0.92, 1.0))
	d.set("front_texture", tex)
	var jamb_w := 56.0
	var reg_x := float(tex.get_width()) - jamb_w if near_side > 0 else 0.0
	var center_off_x := (reg_x + jamb_w * 0.5 - float(tex.get_width()) * 0.5) * s
	d.set("front_region", Rect2(reg_x, 0.0, jamb_w, float(tex.get_height())))
	d.set("front_height", 128.0)
	d.set("front_offset", Vector2(center_off_x, 2.0))
	d.set("front_tint", Color(1.0, 0.99, 0.96, 1.0))
	d.set("shadow_width", 128.0)
	own(d, room.get_node("DecorBack"))

## Cristal das Cavernas (CavernasCrystalCluster) nas salas da fronteira, atrás do player.
func _cavernas_crystal(x: float, floor_y: float, art: String) -> void:
	var n := Node2D.new()
	n.name = "CristalDaFronteira%d" % (room.find_children("CristalDaFronteira*", "", true, false).size() + 1)
	n.set_script(load("res://scripts/world/cavernas_crystal_cluster.gd"))
	n.position = Vector2(x, floor_y)
	own(n, room.get_node("DecorBack"))
	n.set("texture", load("res://assets/sprites/world/cavernas/%s.png" % art))

## Objeto de cenário da Vila (arte no dobro do tamanho), em pé no chão, atrás do player.
func _vila_prop(art: String, x: float, floor_y: float) -> void:
	var s := Sprite2D.new()
	s.name = "Vila" + art.to_pascal_case()
	s.texture = load("res://assets/sprites/world/vila/%s.png" % art)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	s.position = Vector2(x, floor_y + 2.0)
	s.scale = Vector2(0.5, 0.5)
	own(s, room.get_node("DecorBack"))

## Portal pintado de pedra e cristal (arco_cavernas.png) encostado rente à parede leste da S4.
func _cavernas_portal(node_name: String, x: float, floor_y: float, near_side: int) -> void:
	var old_arch := room.get_node("DecorBack").get_node_or_null("ArcoDireita")
	if old_arch != null:
		old_arch.free()
	var tex: Texture2D = load("res://assets/sprites/world/cavernas/arco_cavernas.png")
	var d := Node2D.new()
	d.name = node_name
	d.set_script(load("res://scripts/world/door_depth.gd"))
	d.position = Vector2(x, floor_y)
	d.set("opening_size", Vector2(72.0, 128.0))
	d.set("arch_top", true)
	d.set("near_side", near_side)
	d.set("bevel_width", 10.0)
	d.set("recess_color", Color(0.02, 0.03, 0.04, 0.94))
	d.set("bevel_color", Color(0.0, 0.0, 0.0, 0.0))
	var full_h := 136.0
	var s := full_h / float(tex.get_height())
	d.set("back_texture", tex)
	d.set("back_height", full_h)
	d.set("back_offset", Vector2(0.0, 4.0))
	d.set("back_tint", Color(0.96, 0.94, 0.90, 1.0))
	d.set("front_texture", tex)
	var jamb_w := 56.0
	var reg_x := float(tex.get_width()) - jamb_w if near_side > 0 else 0.0
	var center_off_x := (reg_x + jamb_w * 0.5 - float(tex.get_width()) * 0.5) * s
	d.set("front_region", Rect2(reg_x, 0.0, jamb_w, float(tex.get_height())))
	d.set("front_height", 128.0)
	d.set("front_offset", Vector2(center_off_x, 2.0))
	d.set("front_tint", Color(1.0, 0.98, 0.94, 1.0))
	d.set("shadow_width", 128.0)
	own(d, room.get_node("DecorBack"))
	# Luz cristalina suave emanando do túnel das Cavernas
	var light := PointLight2D.new()
	light.name = "LuzPortalCavernas"
	light.set_script(load("res://scripts/world/santuario_warm_light.gd"))
	light.position = Vector2(x - 36.0, floor_y - 56.0)
	light.color = Color(0.46, 0.86, 0.94)
	light.set("base_energy", 0.30)
	light.set("radius", 115.0)
	light.set("flicker", 0.08)
	own(light, room.get_node("Decor"))

## Juncos e cogumelos do Pântano nas últimas colunas da S3, antes da porta da Margem.
func _pantano_edge() -> void:
	var spots := [["pantano_juncos", 2, 10], ["pantano_cogumelos", 4, 10], ["pantano_juncos", 7, 10]]
	for spot: Array in spots:
		var spr := Sprite2D.new()
		spr.name = "BordaPantano" + str(spot[1])
		spr.texture = load("res://assets/sprites/world/pantano/%s.png" % spot[0])
		spr.scale = Vector2(0.5, 0.5)
		spr.position = Vector2(mx(int(spot[1])), fy(float(spot[2])) + 2.0)
		if spr.texture != null:
			spr.offset = Vector2(0, -spr.texture.get_height() / 2.0)
		own(spr, room.get_node("Decor"))


