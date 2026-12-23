extends SceneTree

## Teste automático da Sede da Lâmina (diretrizes HK, seção 13; relíquia melee_mana).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/blade_thirst_check.gd
## Confere: sem ela, golpe não dá mana; com ela, leve 4, pesado 8, misericórdia 15 (espada), uma vez por golpe mesmo
## em dois inimigos; boneco e Sombra não dão; para na mana máxima e no limite da Sombra viva; as três armas rendem
## parecido por segundo; duas irmãs não somam; cabe com o Dardo no começo; não está em nenhuma área
## de hoje. No Salão dos Espelhos (K6), atrás da parede rachada, está o Coração de Âmbar: dá para quebrar, pegar e sair.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const ID := "sede_da_lamina"
## O que está atrás da parede do beco do Golem Espelhado.
const PRIZE := "coracao_de_ambar"
const ESPELHOS := "res://scenes/world/cavernas/cavernas_06_espelhos.tscn"
var fails := 0
var p: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func wait(sec: float) -> void:
	await create_timer(sec).timeout

func _initialize() -> void:
	_run.call_deferred()

func _enemy(scene: String, offset: float) -> Node2D:
	var e: Node2D = (load("res://scenes/enemy/%s.tscn" % scene) as PackedScene).instantiate()
	e.set("max_hp", 99999)
	current_scene.add_child(e)
	e.set_physics_process(false)
	e.global_position = p.global_position + Vector2(offset, 0)
	return e

## Bate uma vez e devolve quanto de mana entrou.
func _hit(action: StringName, from: int = 0) -> int:
	p.call("_set_mana", from)
	p.call("_set_stamina", 100.0)
	p.set("facing_direction", 1)
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
	await wait(1.0)
	return int(p.get("current_mana")) - from

## Mana por segundo batendo só com o golpe leve.
func _rate(w: Resource) -> float:
	var hits: int = w.get("combo_length")
	var time: float = hits * (float(w.get("windup")) + float(w.get("active_time"))) + (hits - 1) * float(w.get("recovery"))
	time += float(w.get("combo_end_recovery"))
	return hits * int(w.get("mana_light")) / time

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.call("new_game")
	change_scene_to_file("res://scenes/world/test_level.tscn")
	await wait(0.8)
	p = current_scene.get_node("Player")
	var memories: Node = p.get("memories")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	var oco := _enemy("enemy_basic", 40)
	await wait(0.2)
	check(await _hit(&"attack") == 0, "sem a relíquia, o golpe não dá mana")
	memories.call("learn", ID)
	check(memories.call("equip", ID) and int(memories.call("used_slots")) == int(memories.call("capacity")), "cabe com o Dardo de Eco no começo do jogo (3 de 3 espaços)")
	check(await _hit(&"attack") == 4, "golpe leve: 4 de mana")
	check(await _hit(&"heavy_attack") == 8, "golpe pesado: 8 de mana")
	var second := _enemy("enemy_basic", 46)
	await wait(0.1)
	check(await _hit(&"attack") == 4, "dois inimigos no mesmo golpe: 4, não 8")
	second.free()
	var most: int = p.get("max_mana")
	check(await _hit(&"attack", most - 1) == 1 and int(p.get("current_mana")) == most, "para na mana máxima")
	p.call("set_mana_capped", true)
	check(await _hit(&"attack", int(p.get("max_mana"))) == 0 and int(p.get("max_mana")) < most, "Sombra do Eco viva: para em 2/3")
	p.call("set_mana_capped", false)
	p.call("_set_mana", 0)
	var mercy: Node = p.get("mercy")
	mercy.set("target", oco)
	mercy.call("_on_impact")
	check(int(p.get("current_mana")) == 15, "misericórdia: 15 de mana")
	mercy.set("target", null)
	oco.free()
	var dummy: Node2D = (load("res://scenes/enemy/EnemyDummy.tscn") as PackedScene).instantiate()
	current_scene.add_child(dummy)
	dummy.global_position = p.global_position + Vector2(40, 0)
	await wait(0.1)
	check(await _hit(&"attack") == 0, "boneco de treino não dá mana")
	dummy.free()
	var rates: Array[float] = []
	for id: String in ["espada_longa_cinzenta", "laminas_gemeas", "machado_de_asper"]:
		rates.append(_rate(load("res://data/weapons/%s.tres" % id)))
	check(rates.max() / rates.min() < 1.3, "as três armas rendem parecido: %s de mana por segundo" % str(rates.map(func(r: float) -> String: return "%.1f" % r)))
	check(is_equal_approx(float(memories.call("strongest", &"melee_mana")), 1.0) and float(memories.call("strongest", &"nada")) == 0.0, "efeito que não acumula: vale o maior")

	# no Salão dos Espelhos: a parede rachada quebra com golpes, a relíquia está atrás, e dá para voltar
	gm.call("new_game")
	change_scene_to_file(ESPELHOS)
	await wait(0.6)
	p = current_scene.get_node("Player")
	for e: Node in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	p.global_position = Vector2(32.0 * 6, 11.0 + 32.0 * 14 - 30.0)
	await wait(0.3)
	Input.action_press(&"move_left")
	await wait(0.8)
	check(p.global_position.x > 32.0 * 5, "Salão dos Espelhos: a parede fecha o beco")
	Input.action_release(&"move_left")
	for i in 3:
		p.call("_set_stamina", 100.0)
		Input.action_press(&"attack")
		await physics_frame
		await physics_frame
		Input.action_release(&"attack")
		await wait(0.6)
	Input.action_press(&"move_left")
	var left := 3.0
	while left > 0.0 and not (p.get("memories").get("known") as Array).has(PRIZE):
		await wait(0.1)
		left -= 0.1
	Input.action_release(&"move_left")
	check((p.get("memories").get("known") as Array).has(PRIZE), "três golpes abrem a parede e o Coração de Âmbar está atrás")
	await wait(3.5)
	Input.action_press(&"move_right")
	await wait(2.0)
	Input.action_release(&"move_right")
	check(p.global_position.x > 32.0 * 6, "e sai andando")
	var placed: Array[String] = []
	for area: String in DirAccess.get_directories_at("res://scenes/world"):
		for file: String in DirAccess.get_files_at("res://scenes/world/" + area):
			if file.ends_with(".tscn") and FileAccess.get_file_as_string("res://scenes/world/%s/%s" % [area, file]).contains('"%s"' % ID):
				placed.append(file)
	check(placed.is_empty(), "a Sede da Lâmina não está nas áreas de hoje (dev: vem com o Vale dos Colossos) %s" % [placed])
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
