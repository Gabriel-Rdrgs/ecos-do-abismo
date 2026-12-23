extends RefCounted
class_name CombatCalculator

## Dano do golpe leve da arma `weapon` (WeaponData; null = a espada, a arma de referência):
## (FOR × escala de FOR + DES × escala de DES) × multiplicador da arma × afinação (Marta: +10% por nível).
## Espada: FOR × 1,5 + DES. Pesado, onda e misericórdia partem daqui: a afinação chega a todos.
static func calculate_physical_damage(stats: PlayerStats, weapon: WeaponData = null) -> int:
	if stats == null:
		push_warning("CombatCalculator recebeu stats nulo.")
		return 1
	var w := _weapon(weapon)
	var base_damage := (stats.strength * w.strength_scaling + stats.dexterity * w.dexterity_scaling) \
		* w.damage_multiplier * w.tuning_multiplier()
	return maxi(int(base_damage), 1)

static func _weapon(weapon: WeaponData) -> WeaponData:
	return weapon if weapon != null else WeaponData.default_weapon()

## Golpe pesado: o dano físico × heavy_multiplier da arma (arredondado para baixo, mínimo 1).
## Espada: 1,35. Proporcional ao leve (decisão do dev, 16/12): quem cai com 4 leves cai com 3 pesados (~4/3;
## 1,35 para o arredondamento não virar 4 pesados). O pesado compensa na postura (2,5×), não no dano.
static func calculate_heavy_damage(stats: PlayerStats, weapon: WeaponData = null) -> int:
	return maxi(int(calculate_physical_damage(stats, weapon) * _weapon(weapon).heavy_multiplier), 1)

## Postura (combate_v2.md, seção 2): quanto cada golpe tira da postura do inimigo. Não depende dos
## atributos; vem da arma (espada: 12, o pesado 2,5×).
## Inimigo atordoado (postura zerada) leva +50% de dano...
const STUN_DAMAGE_MULTIPLIER := 1.5
## ...e o golpe pesado nele é o golpe de misericórdia: dano do pesado × 2,5.
const MERCY_MULTIPLIER := 2.5

static func calculate_posture_damage(heavy: bool, weapon: WeaponData = null) -> float:
	var w := _weapon(weapon)
	return w.posture * (w.heavy_posture_multiplier if heavy else 1.0)

## Parry: tira `ratio` da postura máxima do inimigo (1 = quebra na hora). Oco e Mariposa usam 1;
## o Guardião ~1/3 (3 parries). Arredonda para cima para 3 × 1/3 sempre quebrar.
static func calculate_parry_posture(max_posture: float, ratio: float) -> float:
	return ceilf(max_posture * clampf(ratio, 0.0, 1.0))

## Onda do pesado no chão (arma com heavy_ground_wave, o Machado): dano do pesado × wave_damage_ratio.
static func calculate_wave_damage(stats: PlayerStats, weapon: WeaponData = null) -> int:
	return maxi(int(calculate_heavy_damage(stats, weapon) * _weapon(weapon).wave_damage_ratio), 1)

## Postura a mais que o parry tira com uma arma de parry "forte" (parry_posture_multiplier > 1, o Machado):
## (multiplicador − 1) × o que o parry já tira. Espada (1): 0.
static func calculate_parry_bonus_posture(max_posture: float, ratio: float, weapon: WeaponData = null) -> float:
	var extra := _weapon(weapon).parry_posture_multiplier - 1.0
	if extra <= 0.0:
		return 0.0
	return ceilf(calculate_parry_posture(max_posture, ratio) * extra)

## Arma de parry "fraco" (parry_posture_multiplier < 1, as Lâminas Gêmeas): a postura que o inimigo recupera
## logo depois do parry, (1 − multiplicador) × o que o parry tira. Espada (1) e Machado: 0.
static func calculate_parry_posture_refund(max_posture: float, ratio: float, weapon: WeaponData = null) -> float:
	var less := 1.0 - _weapon(weapon).parry_posture_multiplier
	if less <= 0.0:
		return 0.0
	return floorf(calculate_parry_posture(max_posture, ratio) * less)

## Golpe de misericórdia encaixado (cena com o inimigo atordoado): dano do pesado × mercy_multiplier da arma.
static func calculate_mercy_damage(stats: PlayerStats, weapon: WeaponData = null) -> int:
	return maxi(int(calculate_heavy_damage(stats, weapon) * _weapon(weapon).mercy_multiplier), 1)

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
		damage_type: Damage.Type, weapon: WeaponData = null) -> int:
	var bonus := float(flat) * _weapon(weapon).enchant_flat_scale + float(hit_damage) * ratio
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

## Dano de um perigo de ambiente (diretrizes HK, seção 8.1): um golpe "comum" da faixa (F1 49 ... F4 164).
static func hazard_tier_damage(tier: DifficultyTiers.Tier) -> int:
	return enemy_damage(tier, DifficultyTiers.Threat.COMMON)

## Dano que um ataque inimigo causa no player.
## Por enquanto é o próprio dano base; quando houver armaduras/defesa (GDD 5.2),
## a redução entra aqui.
static func calculate_enemy_damage(base_damage: int) -> int:
	return maxi(base_damage, 1)

## Dano-alvo de um golpe inimigo pela tabela de faixas (diretrizes HK, seção 4): vida esperada da
## faixa / golpes para morrer da classe, vezes o peso do golpe (1,0 normal; 0,8 varredura; até
## 1,25 o golpe mais forte de um chefe; 0,5 golpes de apoio). Use para escolher os números dos
## inimigos; o teste tests/difficulty_check.gd confere que cada inimigo está dentro da faixa.
static func enemy_damage(tier: DifficultyTiers.Tier, threat: DifficultyTiers.Threat, weight: float = 1.0) -> int:
	return maxi(roundi(DifficultyTiers.base_damage(tier, threat) * weight), 1)
