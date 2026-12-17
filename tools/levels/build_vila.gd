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
## depois do merge); V1 ↔ V2 ↔ V3 ↔ V5 por portas; V2 → V4 pela boca do porão (queda) e V4 → V2 pelo poço
## (Sopro do Eco). A V5 acaba na quebra da ponte (o outro lado só com a Investida).
## Arte provisória: terreno "ruinas", céu do Santuário nas salas abertas (V1, V2, V5) e o fundo das Ruínas nas
## fechadas (V3, V4). A arte própria vem dos prompts em docs/05_ai_handoffs/prompts_arte_vila.md.

const SANTUARIO_TORRE := "res://scenes/world/santuario/santuario_05_torre.tscn"
const PARTIDO := "res://scenes/enemy/vila_partido.tscn"
const LANTERNEIRO := "res://scenes/enemy/vila_lanterneiro.tscn"
const CARRASCO := "res://scenes/enemy/vila_carrasco.tscn"
const WEAPON_STONE := "res://scenes/world/weapon_stone.tscn"

func _run() -> void:
	out_dir = "res://scenes/world/vila/"
	maps_dir = "res://tools/levels/vila/"
	DirAccess.make_dir_recursive_absolute(out_dir)
	shaft_dust = 30
	deco_dir = "res://assets/sprites/world/santuario/" # provisório: o que não existe lá vem das Ruínas

	# V1. Portões Fechados (4 x 1,3 telas): o player chega da Torre do Sino (direita). A muralha (col. 52–57)
	#     fecha a rua; o portão (col. 55) só abre por dentro. Sobe-se pela torre de vigia (col. 63–66, beirais
	#     na face direita), pula-se a muralha e abre-se o portão por dentro (atalho de volta).
	outdoor()
	begin_room("Vila01Portoes", "01_portoes.txt")
	door_right(96, 12, SANTUARIO_TORRE, "porta_esq")
	door_left(12, "vila_02_ruas.tscn")
	area_title(78, 95, 12, "Vila Cerrada", "Portões Fechados")
	lore_stone("vila_edito", cx(60), fy(12))
	deco("deco_entulho.png", cx(84), fy(12))
	deco("deco_coluna_caida.png", cx(40), fy(12))
	deco("deco_peregrino.png", cx(10), fy(12), true)
	finish("vila_01_portoes.tscn", 96, fy(-6), fy(15))

	# V2. Ruas de Lótus (5 x 1,8 telas): três terraços descendo para oeste (A chão 11, B chão 17, C chão 23),
	#     cada um com um beiral para voltar ao de cima. No telhado da casa do terraço B, o Lanterneiro. No C, a
	#     Âncora e a boca do porão (col. 14–17: cai na V4). Sacada alta (Veio de Âmbar) só com Pulo Duplo.
	outdoor()
	begin_room("Vila02Ruas", "02_ruas.txt")
	door_right(120, 11, "vila_01_portoes.tscn")
	door_left(23, "vila_03_capela.tscn")
	shaft_down(14, 17, 23, "vila_04_porao.tscn", "da_rua", "do_porao", 1)
	pillar(cx(117), fy(11), fy(6)) # a sacada alta, apoiada
	deco("deco_entulho.png", cx(50), fy(17))
	deco("deco_coluna_caida.png", cx(100), fy(11))
	deco("deco_peregrino.png", cx(26), fy(23))
	finish("vila_02_ruas.tscn", 120, fy(0), fy(26))

	# V3. Capela da Lótus (3 x 1,5 telas): a nave (chão 20) e a torre da capela à esquerda, subida por quatro
	#     beirais (col. 0–3). No alto, a câmara do sino (Fragmento de Memória) e a porta para a Ponte (V5).
	indoor()
	begin_room("Vila03Capela", "03_capela.txt")
	door_right(72, 20, "vila_02_ruas.tscn")
	door_left(8, "vila_05_ponte.tscn")
	deco("deco_bacia_lotus.png", cx(40), fy(20)) # o altar
	deco("deco_entulho.png", cx(58), fy(20))
	light_shaft(cx(40), fy(0), fy(20))
	light_shaft(cx(28), fy(0), fy(20))
	finish("vila_03_capela.tscn", 72, fy(-1.5), fy(23.5))

	# V4. Porão do Coletor (3 x 1,2 telas + poço): cai-se pelo poço (col. 60–63) na antessala. Arena (col. 8–49)
	#     atrás da verga da col. 50–53: o portão fecha quando o Carrasco acorda e abre quando ele cai. No fundo, a
	#     câmara da pedra do machado (col. 0–5), atrás de outro portão. Parede rachada (col. 64): nicho com Âmbar
	#     e o livro do Coletor. Volta-se pelo poço (beirais nas linhas 17, 14, 11, 8 e o Sopro do Eco).
	indoor()
	begin_room("Vila04Porao", "04_porao.txt")
	shaft_up(60, 63, 3, "vila_02_ruas.tscn", "do_porao", "da_rua")
	echo_draft(60, 63, fy(20), fy(-8))
	carrasco_arena(52, 7, 28, 20)
	if ResourceLoader.exists(WEAPON_STONE):
		inst(WEAPON_STONE, room, "PedraDoMachado", Vector2(mx(2), fy(20)))
	inst("res://scenes/world/amber_vein.tscn", room.get_node("Items"), "VeioDeAmbarDoNicho", Vector2(mx(66), fy(20) - 20))
	lore_stone("vila_livro_coletor", cx(68), fy(20))
	light_shaft(cx(62), fy(-8), fy(20))
	deco("deco_entulho.png", cx(56), fy(20))
	deco("deco_coluna_caida.png", cx(30), fy(20))
	finish("vila_04_porao.tscn", 72, fy(-2), fy(23))

	# V5. Ponte Partida (13 x 1 telas): da porta da torre da capela (direita) até a quebra (col. 10–23).
	#     Vãos de 5, 7 (dash) e 6, a guarita, os topos de pilares e dois Lanterneiros. Embaixo, o vale: KillZone.
	#     O outro lado (col. 0–9) só se vê: a estrada do Vale espera a Investida.
	outdoor()
	begin_room("Vila05Ponte", "05_ponte.txt")
	door_right(312, 9, "vila_03_capela.tscn")
	abyss(cx(-6), cx(318), fy(16))
	lore_stone("vila_estela_ponte", cx(26), fy(9))
	deco("deco_entulho.png", cx(24), fy(9)) # a beirada da quebra
	deco("deco_entulho.png", cx(9), fy(9))
	deco("deco_lampiao.png", cx(4), fy(9)) # o lampião apagado do outro lado
	deco("deco_coluna_caida.png", cx(290), fy(9))
	finish("vila_05_ponte.tscn", 312, fy(-1), fy(15))
	quit()

## Salas abertas (céu): o fundo do Santuário por enquanto.
func outdoor() -> void:
	skin = "ruinas"
	backdrop_scene = "res://scenes/world/santuario_backdrop.tscn"
	foreground_scene = "res://scenes/world/ruin_foreground.tscn"

## Salas fechadas (capela, porão): o fundo das Ruínas.
func indoor() -> void:
	skin = "ruinas"
	backdrop_scene = "res://scenes/world/ruin_backdrop.tscn"
	foreground_scene = "res://scenes/world/ruin_foreground.tscn"

## Começa a sala: lê o mapa, põe as letras padrão e as da Vila.
func begin_room(node_name: String, map_file: String) -> void:
	begin(node_name)
	room.set("ambience", &"vila")
	load_map(map_file)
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

## Arena do Carrasco: o chefe (na letra C do mapa, fora do nó Enemies: chefe não renasce), o portão da arena
## (coluna gate_c; começa aberto e fecha quando ele acorda), o portão da câmara da pedra (stone_c; fechado até
## ele cair) e a Chave do Elevador (escondida até ele cair; VilaBossDrop). key_c: onde a chave fica se o player
## sair sem pegar. floor_row: o chão da arena.
func carrasco_arena(gate_c: int, stone_c: int, key_c: int, floor_row: int) -> void:
	if not ResourceLoader.exists(CARRASCO):
		print("  (sem vila_carrasco.tscn ainda: arena sem chefe)")
		return
	var c: Vector2i = cells_of("C")[0]
	var boss: Node = inst(CARRASCO, room, "Carrasco", Vector2(mx(c.x), fy(c.y + 1) - 1))
	var arena_gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "PortaoDaArena", Vector2(mx(gate_c), fy(floor_row) - 64))
	arena_gate.set_script(load("res://scripts/world/vila_arena_gate.gd"))
	arena_gate.set("boss", boss)
	var stone_gate: Node = inst("res://scenes/world/boss_gate.tscn", room, "PortaoDaPedra", Vector2(mx(stone_c), fy(floor_row) - 64))
	stone_gate.set("boss", boss)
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

## Letreiro da área (AreaTitleTrigger) na zona das colunas c0..c1, do chão da linha floor_row até 4 acima.
## (Cópia do helper do build_santuario.gd: os geradores não dependem um do outro.)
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
