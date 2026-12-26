extends SceneTree

## Teste automático dos Vestígios (FallenMemories; Fase 7A).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/fallen_memories_check.gd
## Confere: textos e retratos; todo inimigo tem o seu `memory_id`; vitória só mostra a figura; misericórdia mostra a
## frase uma vez; objetivos (vencer, aparar, ouvir outros, marca) abrem a 2ª frase e a 2ª dica, e vão para o save; chefe e quem não tem postura falam ao cair; a aba do inventário; a Elowen quando a área se completa.
## Sem tipos do jogo que citam o GameManager (ver room_transition_check.gd).

const SCENES := {
	"oco": "enemy_basic", "mariposa": "enemy_moth", "guardiao": "boss_guardiao",
	"partido": "vila_partido", "lanterneiro": "vila_lanterneiro", "carrasco": "vila_carrasco", "vigilia": "vila_vigilia",
	"golem": "cavernas_golem", "golem_espelhado": "cavernas_golem_espelhado", "eco_retido": "cavernas_eco_retido", "prisma": "cavernas_prisma",
	"reflexo": "cavernas_reflexo", "lapidario": "cavernas_lapidario", "cristal_vivo": "cavernas_cristal_vivo",
	"pantano_fungo": "pantano_fungo", "pantano_sapo": "pantano_sapo", "pantano_aluno": "pantano_aluno",
	"pantano_folhas": "pantano_folhas", "pantano_primeira": "pantano_primeira",
	"pantano_libelula": "pantano_libelula",
	"pantano_rei": "pantano_rei",
}
const TAB_FALLEN := 4
var fails := 0
var gm: Node
var p: Node2D
var data: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _words() -> String:
	var screen := p.get_node_or_null("LastEchoWords")
	return "" if screen == null else str((screen.get("words") as Label).text)

func _clear_words() -> void:
	var screen := p.get_node_or_null("LastEchoWords")
	if screen != null:
		screen.free()

func _spawn(id: String) -> Node2D:
	var enemy: Node2D = (load("res://scenes/enemy/%s.tscn" % SCENES[id]) as PackedScene).instantiate()
	enemy.position = p.position + Vector2(400, -40)
	current_scene.add_child(enemy)
	return enemy

func _entries(screen: Node) -> Array:
	screen.call("set_tab", TAB_FALLEN)
	return screen.get("inventory").get("_entries")

func _run() -> void:
	gm = root.get_node("GameManager")
	data = load("res://scripts/systems/fallen_memories.gd")
	var all: Dictionary = data.get("ALL")
	gm.call("new_game")
	check(all.keys().size() == SCENES.size(), "todo inimigo do registro tem a sua cena no teste")
	for id: String in all:
		var info: Dictionary = all[id]
		check((info["words"] as String).length() <= 120 and not (info["tip"] as String).is_empty()
			and data.call("portrait", id) != null and data.call("area_name", id) != "", "%s: frase, dica, retrato e área" % id)
		check((info["words2"] as String).length() <= 120 and not (info["tip2"] as String).is_empty()
			and not (info["goal"]["text"] as String).is_empty() and (data.call("progress", id) as Vector2i).x == 0, "%s: objetivo, 2ª frase e 2ª dica" % id)
		check(not info.has("defeated") or info["goal"]["kind"] in ["hear", "flag"], "%s: objetivo sempre possível" % id)
		var scene: Node = (load("res://scenes/enemy/%s.tscn" % SCENES[id]) as PackedScene).instantiate()
		check(scene.get("memory_id") == id, "%s: a cena aponta para ele" % id)
		var hears_on_victory: bool = info.has("defeated") or info.get("on_victory", false)
		check(hears_on_victory or scene.has_node("Posture"), "%s: há como ouvir a lembrança" % id)
		scene.free()
	change_scene_to_file("res://scenes/world/santuario/santuario_02_praca.tscn")
	await create_timer(0.4).timeout
	p = current_scene.get_node("Player")
	p.set_physics_process(false)
	var screen: Node = null
	for node in current_scene.find_children("*", "CanvasLayer", true, false):
		if node.get_script() == load("res://scripts/ui/inventory_screen.gd"):
			screen = node
	screen.call("open", p, TAB_FALLEN)
	check(_entries(screen).is_empty() and screen.get("inventory").get("_empty").visible, "aba vazia no começo")
	screen.call("_close_current")
	await create_timer(0.5).timeout

	# vitória sem misericórdia: só a figura
	_spawn("oco").call("die_by_hazard")
	check(gm.call("has_flag", "visto_oco") and not gm.call("has_flag", "lembranca_oco") and _words() == "", "Oco vencido: entra na aba, sem frase")
	screen.call("open", p, TAB_FALLEN)
	var entry: Dictionary = _entries(screen)[0]
	check(entry["title"] == "Oco Cinzento" and entry["lore"] == "" and entry["desc"] == "" and entry["badge"] == "1/30" and (entry["status"] as String).contains("Derrote 30"), "aba: figura, nome e o objetivo")
	screen.call("_close_current")
	await create_timer(0.5).timeout

	# misericórdia: a frase, uma vez
	var oco := _spawn("oco")
	oco.call("receive_mercy", 1)
	check(_words().contains("Varri o chão") and gm.call("has_flag", "lembranca_oco"), "misericórdia: a lembrança aparece")
	_clear_words()
	oco.call("receive_mercy", 1)
	check(_words() == "", "a segunda misericórdia não repete")
	oco.queue_free()

	# quem não tem postura fala ao cair
	_spawn("prisma").call("die_by_hazard")
	var prisma_ok := _words().contains("Meu trabalho era olhar")
	if not prisma_ok: # imune a perigos: cai pelo dano
		data.call("on_defeated", "prisma")
		prisma_ok = _words().contains("Meu trabalho era olhar")
	check(prisma_ok, "Prisma: a lembrança vem na vitória")

	# chefe: misericórdia no meio da luta não fala; a queda fala. Uma frase por vez.
	_clear_words()
	data.call("on_mercy", "guardiao")
	check(_words() == "" and not data.call("is_heard", "guardiao"), "chefe: calado no meio da luta")
	data.call("on_mercy", "mariposa")
	check(not gm.call("has_flag", "lembrancas_ruinas"), "Ruínas ainda incompletas")
	data.call("on_defeated", "guardiao")
	check(_words().contains("protegi a porta"), "chefe: fala ao cair, no lugar da frase anterior")
	check(gm.call("has_flag", "lembrancas_ruinas"), "Ruínas completas: a Elowen fica sabendo")

	# save antigo: chefe já vencido conta como ouvido
	gm.call("set_flag", "carrasco_vencido")
	check(data.call("is_met", "carrasco") and data.call("is_heard", "carrasco"), "save antigo: o Carrasco vencido já está na aba")
	screen.call("open", p, TAB_FALLEN)
	var list := _entries(screen)
	check(list.size() == 5 and (list[0]["lore"] as String).contains("Varri"), "aba: os cinco, com a frase do Oco")
	screen.call("_close_current")

	# objetivos: vencer 30 Ocos (o 1º já caiu)
	_clear_words()
	for i in 28:
		data.call("on_defeated", "oco")
	check(not data.call("is_goal_done", "oco") and _words() == "", "29 Ocos: ainda falta um")
	data.call("on_defeated", "oco")
	check(data.call("is_goal_done", "oco") and _words().contains("primeiro a sair"), "30 Ocos: a 2ª lembrança aparece")
	_clear_words()
	data.call("on_defeated", "oco")
	check(_words() == "" and int(gm.get("enemy_counts")["oco"]) == 30, "depois disso, não conta nem repete")
	var partido := _spawn("partido")
	partido.call("receive_parry")
	check(data.call("progress", "partido") == Vector2i(1, 15), "aparar o Partido conta; vencer, não")
	data.call("on_defeated", "partido")
	check(data.call("progress", "partido") == Vector2i(1, 15), "vencer o Partido não conta como aparar")
	partido.queue_free()
	check(data.call("is_goal_done", "guardiao"), "Guardião: aberto por quem ouviu o Oco e a Mariposa")
	gm.call("set_flag", "laminas_gemeas")
	check(data.call("is_goal_done", "lapidario"), "Lapidário: aberto pelas Lâminas")
	check(not data.call("is_heard", "reflexo"), "Reflexo ainda calado")
	gm.call("set_flag", "cristal_vivo_vencido")
	check(data.call("is_heard", "reflexo"), "Cristal Vivo vencido: o Reflexo não se perde")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(gm.call("_build_save_data", p)))
	gm.get("enemy_counts").clear()
	gm.call("_load_save_state", saved)
	check(int(gm.get("enemy_counts")["oco"]) == 30 and int(gm.get("enemy_counts")["partido"]) == 1, "a contagem vai e volta no save")

	# a Elowen
	for area: String in data.get("AREAS"):
		check(ResourceLoader.exists("res://data/dialog/elowen_lembrancas_%s.tres" % area), "Elowen tem o comentário: " + area)
	var elowen: Node = (load("res://scenes/npc/elowen.tscn") as PackedScene).instantiate()
	check(elowen.call("pending_reaction") == "elowen_lembrancas_ruinas", "Elowen: comenta as Ruínas")
	elowen.free()
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
