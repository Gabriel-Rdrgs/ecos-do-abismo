extends SceneTree

## Teste automático do cinto equipável (docs/02_technical/inventario.md, seção 2.3; passo 1.4).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/belt_equip_check.gd
## Confere:
## - jogo novo: 5 espaços, só o âmbar no 1º;
## - comprar (belt.add) equipa sozinho no 1º espaço vazio; pôr na bolsa por fora não equipa;
## - equipar num espaço escolhido (e trocar de lugar), tirar do cinto (o item fica na bolsa);
## - F só gira pelo que está equipado; o âmbar pode sair; cinto vazio: Q não faz nada e a HUD fica vazia;
## - item que acabou fica no espaço, mas o giro pula;
## - save: espaços e escolhido voltam; save antigo (sem "equipped") monta o cinto como era.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const AMBER := "lasca_de_ambar"
const NEEDLES := "agulhas_de_cristal"
const HOLY := "sebo_consagrado"
const LAMP := "sebo_de_lampadario"
var fails := 0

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
	change_scene_to_file(PRACA)
	await create_timer(0.8).timeout
	var p: Node = current_scene.get_node("Player")
	var belt: Node = p.get("belt")
	var hud: Node = current_scene.get_node("HUD")

	check(belt.get("equipped") == [AMBER, "", "", "", ""], "jogo novo: 5 espaços, o âmbar no 1º (%s)" % [belt.get("equipped")])
	check(belt.call("slots") == [AMBER] and belt.call("selected") == AMBER, "F só tem o âmbar")

	belt.call("add", NEEDLES, 3)
	belt.call("add", LAMP, 1)
	check(belt.get("equipped") == [AMBER, NEEDLES, LAMP, "", ""], "comprar equipa no 1º espaço vazio (%s)" % [belt.get("equipped")])
	inv.call("add", HOLY, 2)
	check(not belt.call("is_equipped", HOLY), "pôr na bolsa por fora (ex.: save) não equipa")

	check(belt.call("equip", HOLY, 4) and belt.get("equipped")[4] == HOLY, "equipar no espaço escolhido (5º)")
	belt.call("equip", NEEDLES, 4)
	check(belt.get("equipped") == [AMBER, HOLY, LAMP, "", NEEDLES], "equipar num espaço ocupado troca de lugar (%s)" % [belt.get("equipped")])
	check(belt.call("unequip", LAMP) and int(inv.call("count", LAMP)) == 1 and belt.call("slots") == [AMBER, HOLY, NEEDLES],
		"tirar do cinto: sai do giro, continua na bolsa")
	check(not belt.call("equip", "eco", 3) and not belt.call("equip", "mapa_ruinas", 3), "só âmbar e consumíveis entram no cinto")

	belt.call("cycle", 1)
	check(belt.call("selected") == HOLY, "F: âmbar → sebo")
	belt.call("cycle", 1)
	belt.call("cycle", 1)
	check(belt.call("selected") == AMBER, "F dá a volta pelos equipados")

	belt.call("unequip", AMBER)
	check(belt.call("slots") == [HOLY, NEEDLES] and belt.call("selected") == HOLY, "o âmbar pode sair do cinto")
	inv.call("set_count", NEEDLES, 0)
	check(belt.call("is_equipped", NEEDLES) and belt.call("slots") == [HOLY], "acabou: fica no espaço, mas o giro pula")
	belt.call("unequip", HOLY)
	await process_frame
	check(belt.call("slots").is_empty() and belt.call("selected") == "", "cinto sem nada para usar")
	var shards: int = p.get("amber").get("current_shards")
	belt.call("use_selected")
	check(int(p.get("amber").get("current_shards")) == shards and int(inv.call("count", LAMP)) == 1,
		"Q com o cinto vazio não faz nada")
	check(str(hud.get("amber_label").text) == "" and hud.get("amber_icon").texture == null, "HUD: cinto vazio, sem ícone")

	# Save
	belt.call("equip", AMBER, 2)
	belt.call("equip", HOLY, 0)
	belt.call("cycle", 1)
	var data: Dictionary = belt.call("to_dict")
	var picked: String = belt.call("selected")
	belt.call("from_dict", {})
	belt.call("from_dict", data)
	check(belt.get("equipped") == [HOLY, "", AMBER, "", NEEDLES] and belt.call("selected") == picked,
		"save: espaços e escolhido voltam (%s)" % [belt.get("equipped")])
	inv.call("set_count", NEEDLES, 4)
	belt.call("from_dict", {"selected": NEEDLES})
	check(belt.get("equipped") == [AMBER, NEEDLES, HOLY, LAMP, ""], "save antigo: âmbar + o que tinha, na ordem de antes (%s)" % [belt.get("equipped")])
	belt.call("from_dict", {"equipped": [AMBER, "coisa_velha", AMBER, NEEDLES]})
	check(belt.get("equipped") == [AMBER, "", "", NEEDLES, ""], "save com item desconhecido ou repetido: espaço vazio")

	print("FALHAS: %d" % fails)
	quit(fails)
