extends SceneTree

## Teste automático da Sobrecarga de Memórias (diretrizes HK, 1.7).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/overload_check.gd
## Confere: passa do limite só em 1 espaço, só com a confirmação; o dano recebido vira ×1,5 e volta ao normal ao tirar;
## a HUD racha e conserta; o save guarda; na tela, o 1º aperto avisa, o 2º força, e mudar de linha desiste.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRAYER := "prece_breve" # 2 espaços
const THIRST := "sede_da_lamina" # 2 espaços
const ONE := "promessa_do_parry" # 1 espaço
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _hit(amount: int) -> int:
	p.set("current_hp", p.get("max_hp"))
	p.call("take_damage", amount)
	return int(p.get("max_hp")) - int(p.get("current_hp"))

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file("res://scenes/world/test_level.tscn")
	await create_timer(0.8).timeout
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var mem: Node = p.get("memories")
	var bar: Node = current_scene.find_child("HPBar", true, false)
	for id: String in [PRAYER, THIRST, ONE]:
		mem.call("learn", id)
	mem.call("equip", PRAYER) # Dardo (1) + Prece (2) = 3 de 3
	check(not mem.call("is_overloaded") and _hit(21) == 21, "no limite: dano normal")
	check(not mem.call("can_overload", THIRST) and not mem.call("equip", THIRST, true), "2 espaços além do limite: nunca")
	check(not mem.call("equip", ONE), "1 além, sem confirmar: não entra")
	check(not bar.call("is_cracked"), "HUD inteira")
	check(mem.call("equip", ONE, true) and mem.call("is_overloaded"), "1 além, forçando: entra (4 de 3)")
	check(_hit(21) == 32, "dano recebido ×1,5 (21 vira 32)")
	check(bar.call("is_cracked"), "a moldura da vida racha")
	mem.call("unequip", ONE)
	check(not mem.call("is_overloaded") and _hit(21) == 21 and not bar.call("is_cracked"), "tirou: dano e moldura voltam")
	mem.call("equip", ONE, true)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(mem.call("to_dict")))
	mem.call("unequip", ONE)
	mem.call("from_dict", saved)
	check(mem.call("is_overloaded") and bar.call("is_cracked"), "o save guarda a Sobrecarga")
	mem.call("add_slot")
	check(not mem.call("is_overloaded") and not bar.call("is_cracked"), "um Fragmento de Memória dá o espaço: acaba sozinha")
	mem.set("extra_slots", 0)
	mem.call("unequip", ONE)

	var panel: Node = (load("res://scenes/ui/memory_panel.tscn") as PackedScene).instantiate()
	current_scene.get_node("HUD").add_child(panel)
	panel.set("visible", true)
	panel.call("open", p)
	var rows: Dictionary = panel.get("_rows")
	var status := panel.get("status_label") as Label
	(rows[THIRST] as Button).grab_focus()
	panel.call("_toggle", THIRST)
	panel.call("_toggle", THIRST)
	check(not mem.call("is_equipped", THIRST) and not status.text.contains("forçar"), "tela: a de 2 espaços só avisa que não cabe")
	(rows[ONE] as Button).grab_focus()
	panel.call("_toggle", ONE)
	check(not mem.call("is_equipped", ONE) and status.text.contains("forçar"), "tela: o 1º aperto avisa")
	(rows[PRAYER] as Button).grab_focus()
	(rows[ONE] as Button).grab_focus()
	panel.call("_toggle", ONE)
	check(not mem.call("is_equipped", ONE), "tela: mudar de linha desiste")
	panel.call("_toggle", ONE)
	check(mem.call("is_equipped", ONE), "tela: o 2º aperto força")
	check((panel.get("pips") as Node).get_child_count() == 4 and (panel.get("slots_label") as Label).text.begins_with("4/3"), "tela: 4/3, com o losango rachado")
	panel.call("_toggle", ONE)
	check(not mem.call("is_overloaded") and (panel.get("slots_label") as Label).text == "3/3", "tela: um aperto tira")
	root.get_node("SaveManager").call("delete_save")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
