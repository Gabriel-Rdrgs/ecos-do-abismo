extends SceneTree

## Teste automático da bolsa (autoload Inventory; docs/02_technical/inventario.md, passo 1.3).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/inventory_check.gd
## Confere:
## - limites (10 agulhas; Âmbar de Colosso sem limite), tirar mais do que tem não tira nada, sinal changed;
## - itens de marca (mapas) aparecem por items() sem quantidade;
## - save: to_dict/from_dict; jogo novo zera; save versão 2 (quantidades no player) é convertido;
##   o SaveManager aceita a versão 2 e grava a 3;
## - o player lê a bolsa: cinto (count) e Âmbar de Colosso (amber.raw + raw_changed), também depois de
##   trocar de sala.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const ESCADA := "res://scenes/world/santuario/santuario_01_escada.tscn"
# ItemData.Category
const KEY := 1
const MATERIAL := 2
var fails := 0
var _signals := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	var inv: Node = root.get_node("Inventory")
	gm.call("new_game")
	inv.connect("changed", func(_id: String) -> void: _signals += 1)

	check(int(inv.call("count", "agulhas_de_cristal")) == 0, "jogo novo: bolsa vazia")
	check(int(inv.call("add", "agulhas_de_cristal", 12)) == 10 and int(inv.call("count", "agulhas_de_cristal")) == 10,
		"agulhas: cabem 10 (de 12)")
	check(int(inv.call("room_for", "agulhas_de_cristal")) == 0 and int(inv.call("add", "agulhas_de_cristal")) == 0,
		"cheio: não entra mais")
	check(_signals == 1, "add avisa a UI uma vez (changed: %d)" % _signals)
	check(inv.call("remove", "agulhas_de_cristal", 3) and int(inv.call("count", "agulhas_de_cristal")) == 7,
		"usar 3: sobram 7")
	check(not inv.call("remove", "agulhas_de_cristal", 99) and int(inv.call("count", "agulhas_de_cristal")) == 7,
		"tirar mais do que tem: não tira nada")
	check(int(inv.call("add", "ambar_de_colosso", 50)) == 50, "Âmbar de Colosso: sem limite")
	check(int(inv.call("add", "item_que_nao_existe")) == 0, "item desconhecido: não entra")

	var owned := _ids(inv.call("items", _cats([KEY, MATERIAL])))
	check(owned == ["ambar_de_colosso"], "Objetos sem mapa: só o âmbar (%s)" % [owned])
	gm.call("set_flag", "mapa_ruinas")
	owned = _ids(inv.call("items", _cats([KEY, MATERIAL])))
	check(owned == ["mapa_ruinas", "ambar_de_colosso"], "com a marca do Cálamo, o mapa aparece (%s)" % [owned])

	var saved: Dictionary = inv.call("to_dict")
	gm.call("new_game")
	check(int(inv.call("count", "agulhas_de_cristal")) == 0 and not gm.call("has_flag", "mapa_ruinas"),
		"novo jogo zera a bolsa")
	inv.call("from_dict", saved)
	check(int(inv.call("count", "agulhas_de_cristal")) == 7 and int(inv.call("count", "ambar_de_colosso")) == 50,
		"to_dict/from_dict devolvem tudo")

	# Save versão 2: quantidades dentro do player
	var v2 := {"scene": PRACA, "player": {"eco": 10, "amber_raw": 2,
		"belt": {"counts": {"sebo_consagrado": 2, "item_velho": 4}, "selected": "sebo_consagrado"}}}
	gm.call("_reset_state")
	gm.call("_load_save_state", v2)
	check(int(inv.call("count", "sebo_consagrado")) == 2 and int(inv.call("count", "ambar_de_colosso")) == 2
		and int(inv.call("count", "item_velho")) == 0,
		"save v2: sebos e Âmbar de Colosso vão para a bolsa (item desconhecido fica de fora)")
	var sm: Node = root.get_node("SaveManager")
	check(int(sm.get("SAVE_VERSION")) == 3 and int(sm.get("OLDEST_LOADABLE_VERSION")) == 2,
		"o save agora é a versão 3 e a 2 ainda abre")
	gm.call("_reset_state")
	gm.call("_load_save_state", {"scene": PRACA, "inventory": {"counts": {"agulhas_de_cristal": 5}},
		"player": {"amber_raw": 9}})
	check(int(inv.call("count", "agulhas_de_cristal")) == 5 and int(inv.call("count", "ambar_de_colosso")) == 0,
		"save v3: vale o inventário (o amber_raw velho é ignorado)")

	# O player lê a bolsa
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await create_timer(0.8).timeout
	var p: Node = current_scene.get_node("Player")
	var raw_seen := [-1]
	p.get("amber").connect("raw_changed", func(c: int) -> void: raw_seen[0] = c)
	inv.call("add", "sebo_de_lampadario", 2)
	inv.call("add", "ambar_de_colosso", 1)
	check(int(p.get("belt").call("count", "sebo_de_lampadario")) == 2, "o cinto lê a bolsa")
	check(int(p.get("amber").get("raw")) == 1 and raw_seen[0] == 1, "amber.raw lê a bolsa e avisa a HUD")
	p.get("amber").call("add_raw")
	check(int(inv.call("count", "ambar_de_colosso")) == 2, "pegar um veio põe o âmbar na bolsa")
	var data: Dictionary = gm.call("_build_save_data", p)
	check((data.get("inventory", {}) as Dictionary).get("counts", {}).get("sebo_de_lampadario", 0) == 2
		and not (data.get("player", {}) as Dictionary).has("amber_raw"),
		"o save guarda a bolsa em \"inventory\" (e não mais no player)")
	change_scene_to_file(ESCADA)
	await create_timer(0.8).timeout
	p = current_scene.get_node("Player")
	check(int(p.get("belt").call("count", "sebo_de_lampadario")) == 2 and int(p.get("amber").get("raw")) == 2,
		"outra sala, outro player: a bolsa continua")

	print("FALHAS: %d" % fails)
	quit(fails)

func _cats(list: Array) -> Array[int]:
	var typed: Array[int] = []
	typed.assign(list)
	return typed

func _ids(items: Array) -> Array:
	var list: Array = []
	for item: Resource in items:
		list.append(item.get("id"))
	return list
