extends SceneTree

## Teste automático das Velas da Liriel (EchoCandles, Fase 7).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/echo_candles_check.gd
## Confere:
## - sem Últimos Ecos nenhuma vela acende; com um, acende ao chegar perto e fica na história (save);
## - pegar outro ali do lado (comprar da Liriel) acende na hora;
## - parado diante da vela acesa aparece a frase daquele Vagante; longe, some;
## - ao voltar à Praça, as mesmas velas estão acesas, nos mesmos lugares;
## - a Liriel comenta a 1ª e a 4ª vela, uma vez cada; todas as falas existem e cabem na caixa;
## - o degrau fica entre o altar e o pilar, no chão.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const PRACA := "res://scenes/world/santuario/santuario_02_praca.tscn"
const FLOOR_Y := 11.0 + 32.0 * 24.0
var fails := 0
var gm: Node
var p: Node2D
var candles: Node2D

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _open(echoes: Array[String]) -> void:
	change_scene_to_file("res://scenes/world/santuario/santuario_03_passagem.tscn")
	await create_timer(0.3).timeout
	change_scene_to_file(PRACA)
	await create_timer(0.5).timeout
	p = current_scene.get_node("Player")
	p.set_physics_process(false)
	p.get("stats").set("last_echoes", echoes)
	candles = current_scene.get_node("Decor/VelasDosEcos")

func _stand(offset: float) -> void:
	p.global_position = Vector2(candles.global_position.x + offset, FLOOR_Y - 28.0)
	await create_timer(0.8).timeout

func _run() -> void:
	gm = root.get_node("GameManager")
	gm.call("new_game")
	gm.call("set_flag", "liriel_encontro")
	await _open([])
	var liriel := current_scene.find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n.get("npc_id") == "liriel" and n.has_method("pending_reaction"))[0] as Node
	check(is_equal_approx(candles.global_position.y, FLOOR_Y), "o degrau fica no chão da Praça")
	check(candles.global_position.x - 96.0 > 505.0 and candles.global_position.x + 96.0 < 24 * 32, "entre o altar e o pilar")
	await _stand(0.0)
	check((candles.get("lit") as Array).is_empty(), "sem Últimos Ecos, tudo apagado")
	check(liriel.call("pending_reaction") == "", "e a Liriel não comenta velas")

	p.call("add_last_echo", "ruinas_despertar")
	await create_timer(0.9).timeout
	check(candles.get("lit") == ["ruinas_despertar"], "um eco novo ali do lado acende na hora")
	check(gm.call("has_flag", "vela_ruinas_despertar"), "a vela fica na história")
	check(liriel.call("pending_reaction") == "liriel_velas_1", "a Liriel tem o que dizer da primeira")
	gm.call("set_flag", "liriel_velas_1")
	check(liriel.call("pending_reaction") == "", "uma vez só")

	await _open(["ruinas_despertar", "vila_muralha", "cavernas_espelhos", "santuario_liriel"])
	check(candles.get("lit") == ["ruinas_despertar"], "de volta à Praça, de longe: só a que já estava acesa")
	await _stand(0.0)
	await create_timer(1.6).timeout
	var lit: Array = (candles.get("lit") as Array).duplicate()
	check(lit == ["ruinas_despertar", "vila_muralha", "cavernas_espelhos", "santuario_liriel"], "de perto, as outras acendem uma a uma %s" % [lit])
	liriel = current_scene.find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n.get("npc_id") == "liriel" and n.has_method("pending_reaction"))[0] as Node
	check(liriel.call("pending_reaction") == "liriel_velas_4", "a Liriel comenta a quarta")

	var echoes: GDScript = load("res://scripts/systems/last_echoes.gd")
	var order: Array = candles.get("ORDER")
	for i in lit.size():
		await _stand(candles.call("slot_x", order[i]))
		check(candles.get("near_echo") == lit[i] and (candles.get("words") as Label).text.contains(echoes.call("words", lit[i])), "diante da vela %d: a frase de \"%s\"" % [i, echoes.call("who", lit[i])])
	await _stand(-260.0)
	check(candles.get("near_echo") == "", "longe, a frase some")

	await _open(["santuario_liriel", "cavernas_espelhos", "vila_muralha", "ruinas_despertar"])
	check(candles.get("lit") == lit, "ao voltar, cada eco na mesma vela")
	var sorted := order.duplicate()
	sorted.sort()
	check(sorted == range(16), "16 lugares, sem repetir")
	for n: int in candles.get("MILESTONES"):
		var d: Resource = load("res://data/dialog/liriel_velas_%d.tres" % n)
		check(d != null and Array(d.get("lines")).all(func(l: String) -> bool: return l.length() <= 120), "fala das %d velas" % n)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
