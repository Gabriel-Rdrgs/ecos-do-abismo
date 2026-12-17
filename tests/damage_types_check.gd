extends SceneTree

## Teste automático dos tipos de dano e das afinidades (lojas_santuario.md, seções 9 e 10).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/damage_types_check.gd
## Confere:
## - CombatCalculator: normal × 1, fraco × 1,5, resistente × 0,5, imune × 0; golpe misto soma as partes;
##   como o golpe é classificado (para o feedback);
## - Oco: começa neutro; imune a físico não perde vida nem postura; fraco leva 1,5×; magia resistida leva
##   metade; golpe misto num imune a físico ainda passa a parte mágica;
## - espada de verdade (golpe do player) num Oco imune: sem dano (e sem o som de carne);
## - magias saem como dano mágico; o golpe de misericórdia ignora a afinidade.
## Sem tipos do jogo (ver room_transition_check.gd).

const TEST_LEVEL := "res://scenes/world/test_level.tscn"
const OCO := "res://scenes/enemy/enemy_basic.tscn"
const PHYSICAL := 0 # Damage.Type
const MAGIC := 1
const SACRED := 2
const NORMAL := 0 # Damage.Affinity
const WEAK := 1
const RESISTANT := 2
const IMMUNE := 3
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
	_check_calculator()
	root.get_node("GameManager").new_game()
	change_scene_to_file(TEST_LEVEL)
	await wait(1.2)
	var p: Node2D = current_scene.get_node("Player")
	for e in current_scene.get_node("Enemies").get_children():
		e.queue_free()
	await wait(0.2)
	await _check_oco(p)
	await _check_sword(p)
	_check_spells()
	print("FALHAS: %d" % fails)
	quit(fails)

func _dmg(parts: Dictionary, aff: Dictionary) -> int:
	return load("res://scripts/systems/combat_calculator.gd").call("calculate_affinity_damage", parts, aff)

func _kind(parts: Dictionary, aff: Dictionary) -> int:
	return load("res://scripts/systems/combat_calculator.gd").call("classify_hit", parts, aff)

func _check_calculator() -> void:
	check(_dmg({PHYSICAL: 20}, {}) == 20, "sem afinidade = normal (20)")
	check(_dmg({PHYSICAL: 20}, {PHYSICAL: WEAK}) == 30, "fraco: × 1,5 (30)")
	check(_dmg({PHYSICAL: 20}, {PHYSICAL: RESISTANT}) == 10, "resistente: × 0,5 (10)")
	check(_dmg({PHYSICAL: 20}, {PHYSICAL: IMMUNE}) == 0, "imune: 0")
	check(_dmg({PHYSICAL: 1}, {PHYSICAL: RESISTANT}) == 1, "resistido nunca zera (mínimo 1)")
	check(_dmg({PHYSICAL: 20, MAGIC: 12}, {PHYSICAL: IMMUNE}) == 12, "misto num imune a físico: passa a parte mágica (12)")
	check(_dmg({PHYSICAL: 20, SACRED: 10}, {SACRED: WEAK}) == 35, "misto com fraqueza a sagrado: 20 + 15")
	check(_kind({PHYSICAL: 20}, {PHYSICAL: IMMUNE}) == IMMUNE, "classifica: imune")
	check(_kind({PHYSICAL: 20, MAGIC: 12}, {PHYSICAL: IMMUNE}) == NORMAL, "classifica: misto que passou = normal")
	check(_kind({PHYSICAL: 20, SACRED: 5}, {SACRED: WEAK}) == WEAK, "classifica: achou fraqueza")
	check(_kind({MAGIC: 20}, {MAGIC: RESISTANT}) == RESISTANT, "classifica: resistido")

func _spawn_oco(p: Node2D, dx: float) -> Node2D:
	var oco: Node2D = (load(OCO) as PackedScene).instantiate()
	current_scene.get_node("Enemies").add_child(oco)
	oco.global_position = p.global_position + Vector2(dx, -10)
	return oco

func _check_oco(p: Node2D) -> void:
	var oco := _spawn_oco(p, 260)
	await wait(0.3)
	check(int(oco.get("affinity_physical")) == NORMAL and int(oco.get("affinity_magic")) == NORMAL \
		and int(oco.get("affinity_sacred")) == NORMAL, "Oco começa neutro nos três tipos")
	var box: Area2D = oco.get_node("HurtBox")
	var posture: Node = oco.get_node("Posture")

	oco.set("affinity_physical", IMMUNE)
	var hp: int = oco.get("current_hp")
	var pos0: float = posture.get("current")
	box.call("take_damage", 20, Vector2.INF, 12.0, false)
	check(int(oco.get("current_hp")) == hp, "imune a físico: espada não tira vida")
	check(is_equal_approx(float(posture.get("current")), pos0), "imune: nem postura")

	box.call("take_mixed_damage", {PHYSICAL: 20, MAGIC: 12}, Vector2.INF, 0.0, false)
	check(int(oco.get("current_hp")) == hp - 12, "espada encantada num imune a físico: só a parte mágica (-%d)" % (hp - int(oco.get("current_hp"))))
	await wait(0.5)

	oco.set("affinity_physical", WEAK)
	hp = oco.get("current_hp")
	box.call("take_damage", 20, Vector2.INF, 0.0, false)
	check(int(oco.get("current_hp")) == hp - 30, "fraco a físico: 20 vira 30")
	await wait(0.5)

	oco.set("affinity_magic", RESISTANT)
	hp = oco.get("current_hp")
	box.call("take_damage", 20, Vector2.INF, 0.0, false, MAGIC)
	check(int(oco.get("current_hp")) == hp - 10, "resistente a mágico: 20 vira 10")
	oco.queue_free()
	await wait(0.2)

func _check_sword(p: Node2D) -> void:
	var oco := _spawn_oco(p, 26)
	oco.set("affinity_physical", IMMUNE)
	await wait(0.3)
	var hp: int = oco.get("current_hp")
	var combat: Node = p.get_node("Combat")
	combat.call("_on_attack_area_area_entered", oco.get_node("HurtBox"))
	check(int(oco.get("current_hp")) == hp, "golpe do player num imune: sem dano")
	check(bool(combat.call("_is_immune", oco.get_node("HurtBox"))), "o player sabe que o alvo é imune (sem som de carne)")
	# misericórdia ignora afinidade
	oco.call("receive_mercy", 50)
	check(int(oco.get("current_hp")) < hp, "golpe de misericórdia ignora a imunidade")
	oco.queue_free()
	await wait(0.2)

func _check_spells() -> void:
	for path in ["res://scenes/projectiles/eco_projectile.tscn", "res://scenes/projectiles/lanca_cristalina.tscn"]:
		var proj: Node = (load(path) as PackedScene).instantiate()
		check(int(proj.get("damage_type")) == MAGIC, "%s sai como dano mágico" % path.get_file())
		proj.free()
