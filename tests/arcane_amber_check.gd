extends SceneTree

## Teste automático do Âmbar Arcano (diretrizes HK, seção 13; relíquia amber_mana).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/arcane_amber_check.gd
## Confere: a lasca que cura devolve 20 de mana; sem a relíquia, nada; interrompida, nada; não passa da máxima.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const ID := "ambar_arcano"
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

## Usa uma lasca com 50 de vida e `mana` de mana; devolve quanta mana ganhou.
func use_shard(mana: int, hurt: bool = false) -> int:
	p.set("current_hp", 50)
	p.call("_set_mana", mana)
	var amber: Node = p.get("amber")
	amber.call("refill")
	amber.call("try_use")
	check(bool(amber.get("is_healing")), "usa a lasca")
	await create_timer(0.3).timeout
	if hurt:
		amber.call("interrupt")
	await create_timer(1.3).timeout
	return int(p.get("current_mana")) - mana

func _run() -> void:
	root.get_node("GameManager").call("new_game")
	change_scene_to_file("res://scenes/world/test_level.tscn")
	await create_timer(1.0).timeout
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var mem: Node = p.get("memories")
	mem.call("learn", ID)
	check(await use_shard(10) == 0, "sem equipar: só cura")
	check(mem.call("equip", ID), "equipa com o Dardo (2 + 1 espaços)")
	var shines := [0]
	p.connect("mana_gained", func(amount: int) -> void: shines[0] = amount)
	check(await use_shard(10) == 20, "equipada: +20 de mana")
	check(shines[0] == 20, "a barra de mana brilha")
	check(int(p.get("current_hp")) > 50, "e a cura continua")
	check(await use_shard(10, true) == 0, "interrompida: não devolve nada")
	var full: int = p.get("max_mana")
	check(await use_shard(full - 5) == 5, "não passa da mana máxima")
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
