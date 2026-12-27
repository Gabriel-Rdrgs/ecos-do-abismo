extends SceneTree

## Teste do chefe Rei dos Esporos e da sala M8 (Trono dos Esporos).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/pantano_rei_check.gd
## Confere:
## - M8 abre com Rei, Trono, PortaoDaArena, NevoaDaArena, PuloDuplo, FragmentoDaChama1 e Recompensa;
## - antes de acordar: portão aberto e recompensas escondidas;
## - ao acordar: portão fecha;
## - Fase 1: esporo teal nasce e, ao ser devolvido (reflect), tira 1/3 da postura do Rei;
## - Fase 2 (<= 50% vida): entra em PHASE_CHANGE invulnerável e racha o trono;
## - morte do Rei: grava rei_dos_esporos_vencido + pantano_respiracao_parada, abre o portão e revela Pulo Duplo + Fragmento I.

const M8 := "res://scenes/world/pantano/pantano_08_trono.tscn"
const SAVE := "user://saves/save_01.json"
const BACKUP := "user://saves/save_01.json.rei_bak"

var fails := 0
var orb_ref: Node = null

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var had_save := FileAccess.file_exists(SAVE)
	if had_save:
		DirAccess.copy_absolute(SAVE, BACKUP)

	var gm: Node = root.get_node("GameManager")
	gm.new_game()
	change_scene_to_file(M8)
	for i in 25:
		await physics_frame

	var boss: Node = current_scene.get_node_or_null("Enemies/Rei")
	var gate: Node = current_scene.get_node_or_null("PortaoDaArena")
	var throne: Sprite2D = current_scene.find_child("Trono", true, false) as Sprite2D
	var mist: Node = current_scene.get_node_or_null("NevoaDaArena")
	var pd: Node = current_scene.get_node_or_null("Items/PuloDuplo")
	var frag: Node = current_scene.get_node_or_null("Items/FragmentoDaChama1")
	var p: Node = current_scene.get_node_or_null("Player")

	check(boss != null and gate != null and throne != null and mist != null and pd != null and frag != null,
		"M8 tem Rei, PortaoDaArena, Trono, NevoaDaArena, PuloDuplo e FragmentoDaChama1")
	if boss == null:
		quit(1)
		return

	check(int(boss.get("ai_state")) == 0, "Rei começa DORMANT no trono")
	var gate_shape: CollisionShape2D = gate.get_node("CollisionShape2D")
	check(gate.visible and gate_shape.disabled, "antes da luta, o portão aparece aberto e sem colisão")
	check(not pd.visible and not frag.visible, "antes da vitória, Pulo Duplo e Fragmento I ficam escondidos")

	# Acorda o chefe
	boss.call("awaken", p)
	await physics_frame
	check(int(boss.get("ai_state")) != 0 and not gate_shape.disabled, "ao acordar, Rei sai de DORMANT e fecha o portão")

	# Fase 1: esporo teal devolvido tira 1/3 da postura
	boss.connect("teal_orb_spawned", func(o: Node) -> void: orb_ref = o)
	var posture: Node = boss.get_node("Posture")
	var post_before: float = float(posture.get("current"))
	boss.call("start_teal_orb")
	await create_timer(0.65).timeout
	check(orb_ref != null and is_instance_valid(orb_ref), "start_teal_orb lança PantanoEsporo")
	if orb_ref != null and is_instance_valid(orb_ref):
		orb_ref.call("reflect")
		await create_timer(0.45).timeout
		var post_after: float = float(posture.get("current"))
		check(post_before - post_after >= 40.0 or bool(boss.get("is_stunned")),
			"esporo teal devolvido tira 1/3 da postura do Rei (%.1f -> %.1f)" % [post_before, post_after])

	# Fase 2: <= 2/3 de vida -> invulnerável em PHASE_CHANGE e trono rachado
	var hb: Node = boss.get_node("HurtBox")
	hb.call("take_damage", 900, p.global_position)
	await physics_frame
	check(int(boss.get("ai_state")) == 14, "a <= 2/3 da vida, Rei começa o ritual antes da Fase 2")
	hb.call("take_damage", 20, p.global_position)
	await physics_frame
	check(bool(boss.get("in_phase2")), "cortar o ritual leva o Rei à Fase 2")
	var hp_during_change: int = int(boss.get("current_hp"))
	hb.call("take_damage", 100, p.global_position)
	check(int(boss.get("current_hp")) == hp_during_change, "durante PHASE_CHANGE (2 s), Rei fica invulnerável")
	check(throne.texture.resource_path.ends_with("pantano_trono_rachado.png"),
		"na Fase 2, o trono troca para pantano_trono_rachado.png")

	# Fase 3: <= 1/3, ainda invulnerável na troca curta
	boss.call("_set_state", 1, 0.5)
	hb.call("take_damage", 460, p.global_position)
	await physics_frame
	await physics_frame
	hb.call("take_damage", 20, p.global_position)
	await physics_frame
	check(bool(boss.get("in_phase3")), "a <= 1/3 da vida, cortar o ritual leva o Rei à Fase 3")
	boss.call("_set_state", 1, 0.5)
	hb.call("take_damage", 9999, p.global_position)
	await physics_frame
	check(bool(boss.get("is_dead")), "Rei morre ao zerar a vida")
	check(bool(gm.call("has_flag", "rei_dos_esporos_vencido")), "morte grava flag rei_dos_esporos_vencido")
	check(bool(gm.call("has_flag", "pantano_respiracao_parada")), "morte para a respiração do Pântano para sempre")
	check(gate_shape.disabled, "após a vitória, o portão da arena reabre")

	# Recompensa aparece após reveal_delay
	await create_timer(2.4).timeout
	check(pd.visible and frag.visible, "após a vitória, Pulo Duplo e Fragmento da Chama I aparecem na arena")

	root.get_node("SaveManager").delete_save()
	if had_save:
		DirAccess.rename_absolute(BACKUP, SAVE)
	print("FALHAS: %d" % fails)
	quit(1 if fails > 0 else 0)
