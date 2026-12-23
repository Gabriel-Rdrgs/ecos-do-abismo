extends SceneTree

## Teste automático da loja da Liriel e dos ritos dela (lojas_santuario.md, seções 2 e 10).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/shop_check.gd
## Confere:
## - Shop: sem Eco não compra; compra gasta o Eco e ensina a Memória; não compra duas vezes;
## - Liriel: depois do encontro, falar abre Conversar / Comprar / Sair; Comprar abre a tela com os
##   dois ritos e os preços (350 e 500); comprar pede confirmação (1ª vez não compra, 2ª compra);
##   Esc fecha e o jogo despausa;
## - Luz Reconfortante: cura 60 em ~6 s (aos poucos), gasta 20 de mana;
## - Lâmina Sagrada: encanta a espada por 20 s; o golpe no Oco leva dano sagrado extra
##   (20% + FÉ × 0,5); um Oco imune a físico ainda sente a parte sagrada; passa para outra sala; morrer apaga.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file(PRACA)
	await wait(0.6)
	var p: Node2D = current_scene.get_node("Player")
	await _check_shop(p, gm)
	await _check_regen(p)
	await _check_blade(p, gm)
	print("FALHAS: %d" % fails)
	quit(fails)

func _liriel() -> Node2D:
	for n: Node in current_scene.find_children("*", "Node2D", true, false):
		if n.get("npc_id") == "liriel" and n.has_method("can_talk"):
			return n as Node2D
	return null

func _check_shop(p: Node2D, gm: Node) -> void:
	var liriel := _liriel()
	check(liriel != null and str(liriel.get("shop_id")) == "liriel", "Liriel tem a loja dela")
	if liriel == null:
		return
	gm.call("set_flag", "liriel_encontro")
	p.global_position = liriel.global_position + Vector2(40, -20)
	await wait(1.4)
	liriel.call("talk")
	var menu := current_scene.get_node_or_null("NpcMenu")
	check(menu != null and paused, "falar abre o menu e pausa")
	if menu == null:
		return
	var labels: Array[String] = []
	for b: Button in menu.get("buttons"):
		labels.append(b.text)
	check(labels == ["Conversar", "Comprar", "Sair"], "opções: %s" % ", ".join(labels))
	menu.call("_choose", &"shop")
	await wait(0.1)
	var shop := current_scene.get_node_or_null("ShopScreen")
	check(shop != null and paused, "Comprar abre a tela da loja (jogo pausado)")
	if shop == null:
		return
	var items: Array = shop.get("items")
	check(items.size() == 5 and items[0].item_id == "luz_reconfortante" and items[0].price == 350
		and items[1].item_id == "lamina_sagrada" and items[1].price == 500
		and items[2].item_id == "sebo_consagrado" and items[2].price == 150, "à venda: Luz 350, Lâmina 500, Sebo 150 (e o Último Eco)")
	check(items[4].item_id == "prece_breve" and items[4].price == 900, "à venda: Prece Breve 900")

	p.call("_set_eco", 300)
	shop.call("press", 0)
	shop.call("press", 0)
	check(not (p.get("memories").get("known") as Array).has("luz_reconfortante") and int(p.get("eco")) == 300,
		"300 de Eco: não compra a Luz (350)")
	p.call("_set_eco", 1000)
	shop.call("press", 1)
	check(not (p.get("memories").get("known") as Array).has("lamina_sagrada"), "1º aperto só pede confirmação")
	shop.call("press", 1)
	check((p.get("memories").get("known") as Array).has("lamina_sagrada") and int(p.get("eco")) == 500,
		"2º aperto compra a Lâmina: 1000 -> %d" % int(p.get("eco")))
	shop.call("press", 1)
	shop.call("press", 1)
	check(int(p.get("eco")) == 500, "não compra a mesma duas vezes")
	shop.call("press", 0)
	shop.call("press", 0)
	check((p.get("memories").get("known") as Array).has("luz_reconfortante") and int(p.get("eco")) == 150,
		"compra a Luz: sobra 150")
	shop.call("close")
	await wait(0.4)
	check(not paused and current_scene.get_node_or_null("ShopScreen") == null, "fechar despausa")

func _equip(p: Node2D, id: String) -> void:
	var stats: Resource = p.get("stats")
	stats.set("faith", 12)
	var mem: Node = p.get("memories")
	for e: String in (mem.get("equipped") as Array).duplicate():
		mem.call("unequip", e)
	check(bool(mem.call("equip", id)), "equipa %s com FÉ 12" % id)

func _check_regen(p: Node2D) -> void:
	_equip(p, "luz_reconfortante")
	p.call("_set_mana", 100)
	var mana0: int = p.get("current_mana")
	p.set("current_hp", int(p.get("max_hp")) - 100)
	var hp0: int = p.get("current_hp")
	p.get("magic").call("try_cast_spell")
	check(mana0 - int(p.get("current_mana")) == 20, "Luz gasta 20 de mana")
	await wait(1.0)
	var hp1: int = p.get("current_hp")
	check(hp1 > hp0 and hp1 < hp0 + 30, "cura aos poucos (+%d em 1 s)" % (hp1 - hp0))
	await wait(5.6)
	check(int(p.get("current_hp")) == hp0 + 60, "cura 60 no total (+%d)" % (int(p.get("current_hp")) - hp0))
	check(not bool(p.get("buffs").call("is_regenerating")), "a cura acaba")

func _check_blade(p: Node2D, gm: Node) -> void:
	_equip(p, "lamina_sagrada")
	p.call("_set_mana", 100)
	var mana0: int = p.get("current_mana")
	await wait(0.6)
	p.get("magic").call("try_cast_spell")
	var buffs: Node = p.get("buffs")
	check(int(buffs.call("enchant_type")) == 2 and mana0 - int(p.get("current_mana")) == 25, "Lâmina: espada sagrada, gasta 25 de mana")
	check(absf(float(buffs.call("enchant_time_left")) - 20.0) < 0.5, "dura 20 s")
	check(p.has_node("BuffAura") and (p.get_node("BuffAura").get("enchant_fx") as CPUParticles2D).emitting, "brilho na espada")

	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	current_scene.add_child(oco)
	oco.global_position = p.global_position + Vector2(300, -10)
	await wait(0.3)
	var stats: Resource = p.get("stats")
	var sword: int = load("res://scripts/systems/combat_calculator.gd").call("calculate_physical_damage", stats)
	var bonus := int(sword * 0.2 + 12 * 0.5)
	var hp: int = oco.get("current_hp")
	p.get("combat").call("_on_attack_area_area_entered", oco.get_node("HurtBox"))
	check(hp - int(oco.get("current_hp")) == sword + bonus, "golpe encantado: %d físico + %d sagrado (tirou %d)" % [sword, bonus, hp - int(oco.get("current_hp"))])
	await wait(0.5)
	oco.set("affinity_physical", 3)
	hp = oco.get("current_hp")
	p.get("combat").call("_on_attack_area_area_entered", oco.get_node("HurtBox"))
	check(hp - int(oco.get("current_hp")) == bonus, "imune a físico: só a parte sagrada (%d)" % (hp - int(oco.get("current_hp"))))

	var data: Dictionary = gm.call("_player_data", p, true)
	check((data.get("buffs", {}) as Dictionary).has("enchant"), "o encantamento vai junto para a próxima sala")
	p.call("kill")
	await wait(0.1)
	check(int(buffs.call("enchant_type")) == -1, "morrer apaga o encantamento")
