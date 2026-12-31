extends SceneTree

## Teste automático dos dados do inventário v2 (docs/02_technical/inventario.md, passo 1.2).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/item_catalog_check.gd
## Confere:
## - o ItemCatalog acha todo id da ORDER, com nome, ícone e descrição;
## - cada aba tem os itens certos, na ordem (a Lasca de Âmbar em primeiro nos Consumíveis);
## - os consumíveis continuam sendo ConsumableData (efeito, limite) e agora são ItemData também;
## - itens de marca (mapas, pergaminho): têm com a marca, deixam de ter com a marca de "entregue".
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd): scripts por load().

const CATALOG := "res://scripts/systems/item_catalog.gd"
const CONSUMABLE := "res://scripts/systems/consumable_data.gd"
const ITEM := "res://scripts/systems/item_data.gd"
# ItemData.Category
const CONSUMABLE_CAT := 0
const KEY := 1
const MATERIAL := 2
const ABILITY := 3
const RESOURCE := 4
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm: Node = root.get_node("GameManager")
	gm.call("new_game")
	var catalog: Script = load(CATALOG)
	var order: Array = catalog.get("ORDER")
	var missing: Array = []
	for id: String in order:
		var item: Resource = catalog.call("find", id)
		if item == null or item.get("id") != id or str(item.get("display_name")).is_empty() \
				or item.get("icon") == null or str(item.get("description")).is_empty():
			missing.append(id)
	check(missing.is_empty(), "o catálogo acha todo item, com nome, ícone e descrição %s" % [missing])

	check(_ids(catalog, [CONSUMABLE_CAT]) == ["lasca_de_ambar", "agulhas_de_cristal", "sebo_consagrado", "sebo_de_lampadario"],
		"Consumíveis: a Lasca de Âmbar em primeiro, depois os da loja (%s)" % [_ids(catalog, [CONSUMABLE_CAT])])
	check(_ids(catalog, [KEY, MATERIAL]) == ["mapa_ruinas", "mapa_santuario", "pergaminho_selado",
		"frasco_de_cristal", "frasco_com_agua", "cinza_do_incensario", "ambar_de_colosso", "chave_elevador",
		"machado_de_asper", "cavalinho_de_madeira", "fragmento_chama_2", "fragmento_chama_6", "fragmento_chama_1", "caderno_do_ivo", "laminas_gemeas", "mapa_vila", "mapa_cavernas", "mapa_pantano",
		"lasca_de_eco", "lasca_pura", "diapasao_de_cristal", "cristal_da_nara", "preceitos_de_bras"],
		"Objetos: mapas, pergaminho, frascos, cinza, Âmbar de Colosso, itens da Vila, Cavernas, Vale e Pântano (%s)" % [_ids(catalog, [KEY, MATERIAL])])
	check(_ids(catalog, [ABILITY]) == ["dash", "garra", "investida", "pulo_duplo"], "Habilidades: o Dash, a Garra, a Investida e o Pulo Duplo")
	check(_ids(catalog, [RESOURCE]) == ["eco", "fragmento_de_memoria", "ultimo_eco"], "Recursos (fora da grade): Eco, Fragmento e Último Eco")

	var needles: Resource = catalog.call("find", "agulhas_de_cristal")
	check(needles.get_script() == load(CONSUMABLE) and needles.get("effect") != null,
		"as Agulhas continuam ConsumableData (com efeito)")
	check(_extends(needles.get_script(), load(ITEM)), "e agora são ItemData também")
	check(int(needles.get("max_carry")) == 10 and int(catalog.call("find", "sebo_consagrado").get("max_carry")) == 3,
		"limites: 10 agulhas, 3 sebos")
	check((load(CONSUMABLE) as Script).call("find", "sebo_de_lampadario") != null
		and (load(CONSUMABLE) as Script).call("find", "lasca_de_ambar") == null,
		"ConsumableData.find continua achando só consumíveis")

	var map: Resource = catalog.call("find", "mapa_santuario")
	check(not map.call("owned_by_flags"), "jogo novo: sem o mapa do Santuário")
	gm.call("set_flag", "mapa_santuario")
	check(map.call("owned_by_flags"), "com a marca do Cálamo: tem o mapa")
	var scroll: Resource = catalog.call("find", "pergaminho_selado")
	gm.call("set_flag", "pergaminho_dardo_errante")
	check(scroll.call("owned_by_flags"), "pegou o pergaminho: tem")
	gm.call("set_flag", "elowen_pergaminho_dardo_errante")
	check(not scroll.call("owned_by_flags"), "entregou à Elowen: não tem mais")
	check(not catalog.call("find", "ambar_de_colosso").call("owned_by_flags"), "item de quantidade não usa marca")

	print("FALHAS: %d" % fails)
	quit(fails)

func _ids(catalog: Script, categories: Array) -> Array:
	var typed: Array[int] = []
	typed.assign(categories)
	var list: Array = []
	for item: Resource in catalog.call("all", typed):
		list.append(item.get("id"))
	return list

func _extends(script: Script, base: Script) -> bool:
	while script != null:
		if script == base:
			return true
		script = script.get_base_script()
	return false
