extends "res://tests/santuario_route_check.gd"

## Teste de rota de PORTA A PORTA das Cavernas de Cristal, sem teletransporte (teclas simuladas, como o
## do Santuário). Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/cavernas_route_check.gd
## 1. Até o chefe: K1 (entrando pela porta da Fenda Leste) → poço → K4 (descansa na Âncora) → K5 →
##    queda → K7, a arena do Cristal Vivo.
## 2. Até o Poço: K1 → K2 (o Lapidário é dado como vencido pelo teste: o portão abre) → K3 (descansa).
## 3. Voltas: da K4 pelo Sopro do Eco até a K1 e a porta da Fenda Leste; da arena da K2 à porta dela.
## 4. Nada solto no ar (as regras do ruinas_v2_route_check).
## (Os inimigos saem das salas; as lutas estão em cavernas_enemies_check e cavernas_bosses_check.)
## A passagem do lado do Santuário (S4 → K1) é do chat A: enquanto ela não existe, a rota começa na
## porta esquerda da K1, como se o jogador tivesse acabado de passar por ela.
## Passos novos: ["rest"] descansa na Âncora ao lado; ["open", nó] abre o portão (chefe vencido).

const CAV := "res://scenes/world/cavernas/"

const K1_TO_SHAFT := [
	["walk", 30],
	["land", 22, 24, 43, "chão da Galeria"],
	["exit", "move_right", "cavernas_04_laboratorio.tscn"],
]
const K4_TO_K5 := [
	["land", 14, 44, 47, "cai do poço na viga embaixo dele"],
	["walk", 42],
	["land", 20, 24, 47, "chão do Laboratório"],
	["walk", 54],
	["rest"],
	["walk", 57],
	["hop", "move_right", 19, 58, 61, "degrau da bancada caída"],
	["hop", "move_right", 17, 62, 71, "bancada"],
	["walk", 76],
	["exit", "move_right", "cavernas_05_criptas.tscn"],
]
const K5_TO_K7 := [
	["walk", 10],
	["hop", "move_right", 16, 12, 19, "cripta 1"],
	["walk", 18],
	["hop", "move_right", 14, 20, 27, "cripta 2"],
	["walk", 26],
	["hop", "move_right", 12, 28, 35, "cripta 3"],
	["walk", 40],
	["land", 18, 36, 49, "desce das criptas por baixo da galeria alta"],
	# quem desce ao chão da direita sem querer o chefe volta pela cripta empilhada (dev, 21/12)
	["walk", 41],
	["hop", "move_left", 15, 36, 38, "volta: cripta empilhada"],
	["hop", "move_left", 12, 28, 35, "volta: cripta 3"],
	["walk", 40],
	["land", 18, 36, 49, "desce de novo"],
	["exit", "move_right", "cavernas_07_coracao.tscn"],
]
const K7_ARRIVE := [
	["land", 16, 40, 55, "cai na arena do Cristal Vivo"],
]
const K1_TO_K2 := [
	["walk", 30],
	["land", 22, 24, 43, "chão da Galeria"],
	["edge", 43],
	["hop", "move_right", 22, 48, 60, "pula o poço"],
	["walk", 70],
	["hop", "move_right", 19, 72, 75, "viga 1"],
	["hop", "", 16, 72, 75, "viga 2"],
	["hop", "move_right", 14, 76, 95, "prateleira da porta da Mina"],
	["exit", "move_right", "cavernas_02_mina.tscn"],
]
const K2_TO_K3 := [
	["walk", 20],
	["land", 18, 13, 55, "chão da arena"],
	["open", "PortaoDeCristal"],
	["walk", 54],
	["hop", "move_right", 15, 56, 61, "viga"],
	["hop", "move_right", 14, 62, 71, "bloco da porta"],
	["exit", "move_right", "cavernas_03_poco.tscn"],
]
## Voltas: da K4 (vindo da K5) pelo Sopro do Eco até a K1 e a porta da Fenda; da arena da K2 à porta.
const K4_BACK := [
	["walk", 76],
	["hop", "move_left", 19, 72, 75, "degrau da bancada (lado direito)"],
	["hop", "move_left", 17, 62, 71, "bancada"],
	["walk", 50],
	["land", 20, 24, 57, "desce da bancada"],
	["walk", 42],
	["hop", "move_right", 17, 44, 47, "viga baixa do poço"],
	["hop", "", 14, 44, 47, "viga alta do poço"],
	["up", "", "cavernas_01_galeria.tscn"],
]
const K1_BACK := [
	["land", 22, 24, 60, "sai do poço na Galeria"],
	["walk", 48],
	["hop", "move_left", 22, 24, 43, "pula o poço indo para a esquerda"],
	["walk", 25],
	["hop", "move_left", 19, 20, 23, "viga 1"],
	["hop", "", 16, 20, 23, "viga 2"],
	["hop", "", 13, 20, 23, "viga 3"],
	["hop", "", 10, 20, 23, "beiral do degrau da entrada"],
	["exit", "move_left", "santuario_04_fenda.tscn"],
]
const K2_BACK := [
	["walk", 20],
	["land", 18, 13, 55, "chão da arena"],
	["walk", 14],
	["hop", "move_left", 15, 10, 12, "viga 1"],
	["hop", "", 12, 10, 12, "viga 2"],
	["hop", "", 9, 10, 12, "beiral do degrau da entrada"],
	["exit", "move_left", "cavernas_01_galeria.tscn"],
]
const K3_REST := [
	["walk", 5],
	["hop", "move_right", 4, 6, 7, "degrau de pedra (dele se sobe à viga da Garra)"],
	["walk", 14],
	["rest"],
]

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)
	await _enter_at(CAV + "cavernas_01_galeria.tscn", "porta_esq", true)
	var ok := await _cav_route("Rota até o chefe: K1", K1_TO_SHAFT)
	ok = ok and await _cav_route("Rota até o chefe: K4", K4_TO_K5)
	ok = ok and await _cav_route("Rota até o chefe: K5", K5_TO_K7)
	ok = ok and await _cav_route("Rota até o chefe: K7", K7_ARRIVE)
	check(ok, "Rota até o chefe: da porta da K1 à arena do Cristal Vivo, andando")
	await _enter_at(CAV + "cavernas_01_galeria.tscn", "porta_esq", true)
	ok = await _cav_route("Rota até o Poço: K1", K1_TO_K2)
	ok = ok and await _cav_route("Rota até o Poço: K2", K2_TO_K3)
	ok = ok and await _cav_route("Rota até o Poço: K3", K3_REST)
	check(ok, "Rota até o Poço: da K1 à Âncora do Poço Cristalino, andando")
	await _enter_at(CAV + "cavernas_04_laboratorio.tscn", "porta_dir", true)
	ok = await _cav_route("Volta: K4", K4_BACK)
	ok = ok and await _cav_route("Volta: K1", K1_BACK)
	check(ok, "Volta: da K4 pelo Sopro do Eco até a porta da Fenda Leste (Santuário), andando")
	await _enter_at(CAV + "cavernas_02_mina.tscn", "porta_esq", true)
	ok = await _cav_route("Volta: K2", K2_BACK)
	check(ok, "Volta: da arena da Mina à porta da Galeria, andando")
	_cav_nothing_floats()
	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(fails)

func _cav_route(label: String, steps: Array) -> bool:
	var start := fails
	for s: Array in steps:
		match s[0]:
			"rest":
				await _tap("interact")
				await _wait(3.0) # ajoelha, a Âncora acende e o menu de descanso abre
				var scene: String = root.get_node("GameManager").get("respawn_scene")
				check(scene == current_scene.scene_file_path, "%s: descansa na Âncora (%s)" % [label, scene.get_file()])
				for i in 3:
					_send("ui_cancel")
					await _wait(0.4)
				await _wait(0.6)
				check(not paused, "%s: sai do descanso e o jogo segue" % label)
			"open":
				current_scene.get_node(s[1]).call("open")
				await _wait(0.2)
			_:
				await _route(label, [s])
		if fails > start:
			_release_all()
			return false
	_release_all()
	return true

func _cav_nothing_floats() -> void:
	var rules: Object = load("res://tests/ruinas_v2_route_check.gd").new()
	for scene: String in ["cavernas_01_galeria", "cavernas_02_mina", "cavernas_03_poco", "cavernas_04_laboratorio",
			"cavernas_05_criptas", "cavernas_06_espelhos", "cavernas_07_coracao", "cavernas_08_descida"]:
		rules.call("_check_nothing_floats", load(CAV + scene + ".tscn").instantiate())
	fails += int(rules.get("fails"))
	rules.free()
