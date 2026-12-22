extends SceneTree

## Teste automático da Prece Breve (diretrizes HK, seção 13; relíquia mana_cost).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/brief_prayer_check.gd
## Confere: toda magia custa 25% menos (projétil e rito), com mana justa ela sai, sem a mana não sai; desequipar
## volta ao normal; não cabe com a Sede no começo, cabe com mais 2 espaços.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const ID := "prece_breve"
const SPELLS := {"dardo_de_eco": 18, "leque_de_eco": 23, "dardo_errante": 24, "lanca_cristalina": 36,
	"gume_de_eco": 19, "lamina_sagrada": 19, "luz_reconfortante": 15}
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file("res://scenes/world/test_level.tscn")
	await create_timer(0.8).timeout
	var p: Node2D = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var mem: Node = p.get("memories")
	mem.call("learn", ID)
	mem.call("learn", "sede_da_lamina")
	check(mem.call("equip", ID) and not mem.call("equip", "sede_da_lamina"), "no começo: cabe com o Dardo, mas não com a Sede junto")
	var ok := true
	for id: String in SPELLS:
		var spell: Resource = load("res://data/memories/%s.tres" % id)
		var cost: int = mem.call("mana_cost", spell)
		if cost != SPELLS[id]:
			ok = false
			print("  ", id, " custa ", cost)
	check(ok, "as sete magias custam 25% menos")
	p.call("_set_mana", 17)
	p.get("magic").call("try_cast_spell")
	check(int(p.get("current_mana")) == 17, "17 de mana: o Dardo (18) não sai")
	p.call("_set_mana", 18)
	p.get("magic").call("try_cast_spell")
	check(int(p.get("current_mana")) == 0, "18 de mana: o Dardo sai e gasta 18")
	await create_timer(1.0).timeout
	p.get("stats").set("faith", 12)
	mem.call("learn", "luz_reconfortante")
	mem.call("unequip", "dardo_de_eco")
	mem.call("equip", "luz_reconfortante")
	p.set("current_hp", 50)
	p.call("_set_mana", 40)
	p.get("magic").call("try_cast_spell")
	check(int(p.get("current_mana")) == 25, "o rito também: a Luz gasta 15")
	mem.call("unequip", ID)
	check(int(mem.call("mana_cost", load("res://data/memories/dardo_de_eco.tres"))) == 24, "sem ela, o Dardo volta a custar 24")
	mem.call("unequip", "luz_reconfortante")
	mem.call("add_slot")
	mem.call("add_slot")
	check(mem.call("equip", "dardo_de_eco") and mem.call("equip", ID) and mem.call("equip", "sede_da_lamina"), "com 2 Fragmentos de Memória: Dardo + Prece + Sede")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
