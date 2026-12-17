extends RefCounted
class_name CombatCalculator

static func calculate_physical_damage(stats: PlayerStats) -> int:
	if stats == null:
		push_warning("CombatCalculator recebeu stats nulo.")
		return 1

	var base_damage := (stats.strength * 1.5) + stats.dexterity
	return maxi(int(base_damage), 1)

## Golpe pesado: o dano físico × HEAVY_MULTIPLIER (arredondado para baixo, mínimo 1).
## Proporcional ao leve (decisão do dev, 16/12): quem cai com 4 leves cai com 3 pesados (~4/3; 1,35 para
## o arredondamento não virar 4 pesados). O pesado compensa na postura (2,5×), não no dano: sem "spam".
const HEAVY_MULTIPLIER := 1.35

static func calculate_heavy_damage(stats: PlayerStats) -> int:
	return maxi(int(calculate_physical_damage(stats) * HEAVY_MULTIPLIER), 1)

## Postura (combate_v2.md, seção 2). Quanto cada golpe de espada tira da postura do inimigo
## (por enquanto não depende dos atributos; cada arma terá o seu valor). O pesado tira 2,5×.
const SWORD_POSTURE := 12.0
const HEAVY_POSTURE_MULTIPLIER := 2.5
## Inimigo atordoado (postura zerada) leva +50% de dano...
const STUN_DAMAGE_MULTIPLIER := 1.5
## ...e o golpe pesado nele é o golpe de misericórdia: dano do pesado × 2,5.
const MERCY_MULTIPLIER := 2.5

static func calculate_posture_damage(heavy: bool) -> float:
	return SWORD_POSTURE * (HEAVY_POSTURE_MULTIPLIER if heavy else 1.0)

## Parry: tira `ratio` da postura máxima do inimigo (1 = quebra na hora). Oco e Mariposa usam 1;
## o Guardião ~1/3 (3 parries). Arredonda para cima para 3 × 1/3 sempre quebrar.
static func calculate_parry_posture(max_posture: float, ratio: float) -> float:
	return ceilf(max_posture * clampf(ratio, 0.0, 1.0))

## Golpe de misericórdia encaixado (cena com o inimigo atordoado): dano do pesado × MERCY_MULTIPLIER.
static func calculate_mercy_damage(stats: PlayerStats) -> int:
	return maxi(int(calculate_heavy_damage(stats) * MERCY_MULTIPLIER), 1)

## Dano final num inimigo: igual fora do atordoamento; × 1,5 atordoado; × 2,5 no golpe de misericórdia.
static func calculate_stagger_damage(amount: int, stunned: bool, heavy: bool) -> int:
	if not stunned:
		return amount
	return maxi(int(amount * (MERCY_MULTIPLIER if heavy else STUN_DAMAGE_MULTIPLIER)), 1)

static func calculate_spell_damage(
	stats: PlayerStats,
	base_damage: int,
	intelligence_scaling: float = 0.7,
	faith_scaling: float = 0.0
) -> int:
	if stats == null:
		push_warning("CombatCalculator recebeu stats nulo.")
		return maxi(base_damage, 1)

	var scaled_damage := (
		base_damage
		+ stats.intelligence * intelligence_scaling
		+ stats.faith * faith_scaling
	)

	return maxi(int(scaled_damage), 1)

## Afinidade (tipos de dano, seção 9 de lojas_santuario.md): fraco × 1,5, resistente × 0,5, imune × 0.
const AFFINITY_MULTIPLIER := {
	Damage.Affinity.NORMAL: 1.0,
	Damage.Affinity.WEAK: 1.5,
	Damage.Affinity.RESISTANT: 0.5,
	Damage.Affinity.IMMUNE: 0.0,
}

## Dano de um golpe num alvo com afinidades. parts = { Damage.Type: quantidade };
## affinities = { Damage.Type: Damage.Affinity } (tipo que falta = normal). Cada parte usa a sua
## afinidade e as partes somam: a espada com Sebo ainda fere quem é imune a físico (só a parte mágica).
## Mínimo 1, a não ser que TODAS as partes tenham sido anuladas (imune): aí 0.
static func calculate_affinity_damage(parts: Dictionary, affinities: Dictionary) -> int:
	var total := 0.0
	var any_through := false
	for type: int in parts:
		var mult: float = AFFINITY_MULTIPLIER[affinities.get(type, Damage.Affinity.NORMAL)]
		if mult > 0.0 and int(parts[type]) > 0:
			any_through = true
		total += float(parts[type]) * mult
	if not any_through:
		return 0
	return maxi(int(total), 1)

## Como o golpe "soou" no alvo (para o feedback): imune se nada passou; fraco se alguma parte achou
## fraqueza; resistente se tudo o que passou foi resistido; senão normal.
static func classify_hit(parts: Dictionary, affinities: Dictionary) -> Damage.Affinity:
	var weak := false
	var normal := false
	var resisted := false
	for type: int in parts:
		if int(parts[type]) <= 0:
			continue
		match affinities.get(type, Damage.Affinity.NORMAL):
			Damage.Affinity.WEAK: weak = true
			Damage.Affinity.NORMAL: normal = true
			Damage.Affinity.RESISTANT: resisted = true
	if weak:
		return Damage.Affinity.WEAK
	if normal:
		return Damage.Affinity.NORMAL
	if resisted:
		return Damage.Affinity.RESISTANT
	return Damage.Affinity.IMMUNE

## Encantamento da lâmina (lojas_santuario.md, seção 10). Dano extra por golpe:
## - rito/magia (ratio > 0): ratio × dano do golpe + atributo × ENCHANT_STAT_SCALING
##   (sagrado usa FÉ, mágico usa INT);
## - sebo (ratio = 0): só o valor fixo `flat` (+12), para qualquer build.
const ENCHANT_STAT_SCALING := 0.5

static func calculate_enchant_bonus(stats: PlayerStats, hit_damage: int, ratio: float, flat: int,
		damage_type: Damage.Type) -> int:
	var bonus := float(flat) + float(hit_damage) * ratio
	if ratio > 0.0 and stats != null:
		var stat := stats.faith if damage_type == Damage.Type.SACRED else stats.intelligence
		bonus += stat * ENCHANT_STAT_SCALING
	return maxi(int(bonus), 0)

## Stamina devolvida por um pogo (golpe para baixo que quicou). Regras:
## - só pogo **preciso** devolve (acertou logo depois de apertar, ver pogo_precise_window);
## - devolve refund_ratio do custo do golpe (obstáculo 0,85; inimigo 0,5);
## - quicar de novo no MESMO inimigo sem tocar o chão não devolve nada (evita "spam").
## Contas com o Vagante inicial (stamina 160, golpe 12) em docs/01_game_design/combate_v2.md.
static func calculate_pogo_refund(attack_cost: float, precise: bool, refund_ratio: float, repeated_target: bool) -> float:
	if not precise or repeated_target:
		return 0.0
	return roundf(attack_cost * clampf(refund_ratio, 0.0, 1.0))

## Dano de perigo que não mata (espinhos, queda no abismo): valor FIXO, não fração da vida
## (decisão de 15/12: quem sobe Vigor aguenta mais espinhos). 85 = 25% do Vagante inicial (340).
## Quando houver defesa/armadura, a redução entra aqui.
static func calculate_hazard_damage(base_damage: int) -> int:
	return maxi(base_damage, 1)

## Dano que um ataque inimigo causa no player.
## Por enquanto é o próprio dano base; quando houver armaduras/defesa (GDD 5.2),
## a redução entra aqui.
static func calculate_enemy_damage(base_damage: int) -> int:
	return maxi(base_damage, 1)
