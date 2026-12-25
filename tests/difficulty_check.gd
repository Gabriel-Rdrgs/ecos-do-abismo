extends SceneTree

## Teste automático do dano por faixa (diretrizes Hollow Knight, seção 4).
## Como rodar (na raiz do projeto):
##     godot --headless --path . -s res://tests/difficulty_check.gd
## Confere: a tabela de faixas dá os danos-alvo do documento; cada inimigo declara faixa e classe;
## todo golpe dele fica entre 50% e 125% do dano-alvo; o golpe principal (o mais forte) mata o
## jogador com a vida esperada da faixa em "meta − 1" até "meta + 1" golpes (ou meta ÷ 0,8, se o golpe
## principal for de varredura); as mariposas da Vila usam a F2.
## Quem cria inimigo novo: ponha a cena em ENEMIES e rode este teste.
## Sem tipos do jogo (ver room_transition_check.gd): a tabela é lida pelo script.

const TIERS := "res://scripts/systems/difficulty_tiers.gd"
const CALC := "res://scripts/systems/combat_calculator.gd"
## Toda cena de inimigo do jogo (o boneco de treino fica de fora).
const ENEMIES: Array[String] = [
	"res://scenes/enemy/enemy_basic.tscn",
	"res://scenes/enemy/enemy_moth.tscn",
	"res://scenes/enemy/boss_guardiao.tscn",
	"res://scenes/enemy/vila_partido.tscn",
	"res://scenes/enemy/vila_lanterneiro.tscn",
	"res://scenes/enemy/vila_carrasco.tscn",
	"res://scenes/enemy/vila_vigilia.tscn",
	"res://scenes/enemy/cavernas_eco_retido.tscn",
	"res://scenes/enemy/cavernas_prisma.tscn",
	"res://scenes/enemy/cavernas_golem.tscn",
	"res://scenes/enemy/cavernas_golem_espelhado.tscn",
	"res://scenes/enemy/cavernas_reflexo.tscn",
	"res://scenes/enemy/cavernas_lapidario.tscn",
	"res://scenes/enemy/cavernas_cristal_vivo.tscn",
	"res://scenes/enemy/vale_seguidor.tscn",
	"res://scenes/enemy/vale_gralha.tscn",
	"res://scenes/enemy/vale_carniceiro.tscn",
	"res://scenes/enemy/vale_eco_colosso.tscn",
	"res://scenes/enemy/vale_veloz.tscn",
]
## Salas da Vila (faixa F2) onde a mariposa das Ruínas aparece.
const VILA_ROOMS := "res://scenes/world/vila/"
const WEAK := 0
const F2 := 1

var fails := 0
var tiers: GDScript

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _initialize() -> void:
	tiers = load(TIERS)
	var calc: GDScript = load(CALC)
	# 1) a tabela bate com o documento (seção 4.3)
	var expected := {[0, 1]: 49, [0, 0]: 38, [0, 3]: 62, [1, 1]: 77, [1, 2]: 92, [1, 3]: 92, [1, 0]: 58,
		[2, 1]: 120, [3, 3]: 185}
	for key: Array in expected:
		var got: int = calc.call("enemy_damage", key[0], key[1], 1.0)
		check(got == expected[key], "faixa %d, classe %d: dano-alvo %d (esperado %d)" % [key[0], key[1], got, expected[key]])
	check(calc.call("enemy_damage", 1, 1, 0.8) == 61, "golpe de varredura da F2 comum: 80% = 61")

	# 2) cada inimigo
	for path in ENEMIES:
		_check_enemy(path)

	# 3) as mariposas da Vila dão o dano da F2
	var moths := 0
	for file in DirAccess.get_files_at(VILA_ROOMS):
		if file.get_extension() != "tscn":
			continue
		var state := (load(VILA_ROOMS + file) as PackedScene).get_state()
		for i in state.get_node_count():
			if not String(state.get_node_name(i)).begins_with("Mariposa"):
				continue
			moths += 1
			var props := {}
			for j in state.get_node_property_count(i):
				props[state.get_node_property_name(i, j)] = state.get_node_property_value(i, j)
			var dmg: int = props.get(&"attack_damage", -1)
			check(props.get(&"tier", 0) == F2 and dmg == calc.call("enemy_damage", F2, WEAK, 1.0),
				"%s/%s: mariposa da Vila na F2 (dano %d)" % [file, state.get_node_name(i), dmg])
	check(moths >= 5, "achou as mariposas da Vila (%d)" % moths)

	# 4) nenhuma sala guarda um dano antigo do Vagante Partido por cima do da cena dele (aconteceu até 22/12)
	var husks := 0
	for file in DirAccess.get_files_at(VILA_ROOMS):
		if file.get_extension() != "tscn":
			continue
		var room := (load(VILA_ROOMS + file) as PackedScene).instantiate()
		if not room.has_node("Enemies"): # as cenas de fundo e de frente ficam na mesma pasta
			room.free()
			continue
		for e: Node in room.get_node("Enemies").get_children():
			if e.scene_file_path.ends_with("vila_partido.tscn"):
				husks += 1
				var dmg: int = e.get("attack_damage")
				check(dmg == calc.call("enemy_damage", F2, 1, 1.0), "%s/%s: dano da tabela (%d)" % [file, e.name, dmg])
		room.free()
	check(husks >= 7, "achou os Vagantes Partidos da Vila (%d)" % husks)

	print("FALHAS: %d" % fails)
	quit(fails)

func _check_enemy(path: String) -> void:
	var e: Node = (load(path) as PackedScene).instantiate()
	var tier: int = e.get("tier")
	var threat: int = e.get("threat")
	var base: float = tiers.call("base_damage", tier, threat)
	var damages := _damages(e)
	var label := path.get_file().get_basename()
	check(not damages.is_empty(), "%s: tem golpes (faixa %d, classe %d)" % [label, tier, threat])
	var strongest := 0
	for name: String in damages:
		var d: int = damages[name]
		strongest = maxi(strongest, d)
		var w := d / base
		check(w >= tiers.get("MIN_WEIGHT") - 0.01 and w <= tiers.get("MAX_WEIGHT") + 0.01,
			"%s.%s = %d (%.0f%% do alvo %.0f)" % [label, name, d, w * 100.0, base])
	var hp: int = tiers.get("EXPECTED_HP")[tier]
	var hits := float(hp) / maxf(strongest, 1.0)
	var goal: float = tiers.call("hits_to_die", tier, threat)
	# o limite de cima aceita inimigo cujo golpe principal é de varredura (feixe do Prisma: 80%)
	var most: float = maxf(goal + 1.0, goal / float(tiers.get("SWEEP_WEIGHT")) + 0.1) # +0,1: arredondamento do dano
	check(hits >= goal - 1.0 and hits <= most, "%s: golpe mais forte (%d) mata em %.1f golpes (meta %.1f; de %.1f a %.1f)"
		% [label, strongest, hits, goal, goal - 1.0, most])
	e.free()

## Todo dano de golpe do inimigo: variáveis do script "damage" e "*_damage" (int) e "*_damages" (lista);
## mais a Mão de Cristal do Cristal Vivo (nó Mao).
func _damages(e: Node) -> Dictionary:
	var out := {}
	for prop in e.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var name: String = prop.name
		if prop.type == TYPE_INT and (name == "damage" or name.ends_with("_damage")):
			out[name] = int(e.get(name))
		elif prop.type == TYPE_ARRAY and name.ends_with("_damages"):
			var list: Array = e.get(name)
			for i in list.size():
				out["%s[%d]" % [name, i]] = int(list[i])
	var hand := e.get_node_or_null("Mao")
	if hand != null:
		out["Mao.damage"] = int(hand.get("damage"))
	return out
