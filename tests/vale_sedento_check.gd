extends "res://tests/vale_route_check.gd"

## Elite O Sedento (Vale, C6 Ombro) e o prêmio Sede da Lâmina.
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/vale_sedento_check.gd

func _checks() -> void:
	await _sedento_mechanics_and_drop()

func _sedento_mechanics_and_drop() -> void:
	await _enter_vale("vale_06_ombro.tscn", "porta_esq")
	var beast := current_scene.get_node_or_null("OSedento") as Node2D
	var prize := current_scene.get_node_or_null("Items/SedeDaLamina") as Node2D
	check(beast != null, "C6: O Sedento existe na cova da clavícula")
	check(prize != null and not prize.visible, "Sede da Lâmina começa escondida enquanto ele vive")
	if beast == null:
		return
	# Números F3 de inimigos_vale.md seção 5
	check(int(beast.get("max_hp")) == 780 and int(beast.get("eco_reward")) == 350, "vida 780 e 350 de Eco")
	check(int(beast.get("bite1_damage")) == 106 and int(beast.get("attack_damage")) == 133 and int(beast.get("pounce_damage")) == 133,
		"danos da tabela F3 (106 / 133)")

	# Coloca o player na cova perto dele para testar Farejar o Âmbar
	await _put(48, 22)
	await _wait(0.25)
	p.set("current_hp", 100) # abaixo do máximo para permitir curar
	beast.set("ai_state", 1) # CHASE
	beast.set("target", p)
	beast.call("_hook_player_amber")
	p.get_node("Amber").call("try_use")
	await _wait(0.1)
	check(int(beast.get("move")) == 2 and bool(beast.call("is_unparryable_windup")),
		"farejar âmbar: usar Lasca perto dele dispara bote laranja imediato")

	# Roubo de vida (8% = 62 HP) quando acerta o player
	beast.set("current_hp", 500)
	var before_beast := int(beast.get("current_hp"))
	p.set("current_hp", 300)
	beast.call("_on_attack_hitbox_area_entered", p.get_node("HurtBox"))
	check(int(beast.get("current_hp")) == before_beast + 62,
		"roubo de vida: acertar o player cura 8%% (%d -> %d)" % [before_beast, int(beast.get("current_hp"))])

	# Fase 2 (<50% vida): vaza poça, lambe e levar golpe interrompe a cura
	beast.set("current_hp", 300)
	beast.call("_leak_puddle")
	var puddles: Array = beast.get("_puddles")
	check(puddles.size() == 1, "fase 2: vaza poça de âmbar no chão")
	beast.call("_start_lick")
	check(bool(beast.get("is_licking")), "começa a lamber a poça")
	beast.call("_on_damaged", p.global_position)
	check(not bool(beast.get("is_licking")) and (beast.get("_puddles") as Array).is_empty(),
		"bater enquanto lambe interrompe a cura e destrói a poça")

	# Morte: salva flag, libera Sede da Lâmina e não volta ao recarregar a sala
	beast.get_node("HurtBox").call("take_damage", 9999, p.global_position)
	await _wait(1.5)
	check(bool(root.get_node("GameManager").call("has_flag", "vale_sedento_vencido")),
		"morte grava vale_sedento_vencido")
	check(prize.visible, "Sede da Lâmina aparece depois que ele cai")

	# Recarrega a C6 sem zerar o save: ele não volta
	var gm := root.get_node("GameManager")
	gm.set("_pending_entry", &"porta_esq")
	gm.set("_arrival", ARRIVAL_ENTRY)
	change_scene_to_file(VALE + "vale_06_ombro.tscn")
	await _settle_room()
	check(current_scene.get_node_or_null("OSedento") == null, "ao voltar à C6, O Sedento não renasce")
