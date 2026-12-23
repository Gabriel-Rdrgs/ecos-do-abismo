extends RefCounted
class_name DifficultyTiers

## Faixas de dificuldade do jogo (diretrizes Hollow Knight, seção 4). Só números: quem usa é o
## CombatCalculator.enemy_damage() e o teste tests/difficulty_check.gd.
##
## A ideia: cada faixa tem uma vida esperada do jogador e uma meta de "golpes para morrer" por
## classe de inimigo. Dano-alvo = vida esperada / golpes. Assim, quem sobe Vigor sente o efeito,
## e cada área nova fica um passo mais dura que a anterior.

## Faixa da área onde o inimigo vive.
enum Tier { F1, F2, F3, F4, OPTIONAL }
## Papel do inimigo: fraco (aparece em grupo), comum (a base da área), forte/elite, chefe.
enum Threat { WEAK, COMMON, STRONG, BOSS }

## Vida esperada do jogador em cada faixa (seção 4.2).
const EXPECTED_HP: Array[int] = [340, 460, 600, 740, 740]

## Golpes para morrer: [faixa][classe] (seção 4.3). Metas "5–6" e "4–5" viram o meio (5,5 e 4,5).
const HITS: Array = [
	[9.0, 7.0, 6.0, 5.5],   # F1 Ruínas
	[8.0, 6.0, 5.0, 5.0],   # F2 Santuário, Vila, Cavernas
	[7.0, 5.0, 4.5, 4.5],   # F3 Vale, Fortaleza, Cidade
	[6.0, 4.5, 4.0, 4.0],   # F4 Abismo Ígneo e fim
	[5.0, 3.5, 3.0, 3.25],  # Opcional
]

## Peso de um golpe "de varredura" (feixe longo, golpe que pega a tela): mais difícil de evitar.
const SWEEP_WEIGHT := 0.8
## Limites do peso de um golpe: o mais forte de um chefe passa até 25% da linha (doc: ~20%);
## golpes de apoio (tremor, pulso, estilhaço) podem ir até a metade.
const MIN_WEIGHT := 0.5
const MAX_WEIGHT := 1.25

static func hits_to_die(tier: Tier, threat: Threat) -> float:
	return float(HITS[tier][threat])

## Dano-alvo de um golpe com peso 1,0 nesta faixa e classe.
static func base_damage(tier: Tier, threat: Threat) -> float:
	return float(EXPECTED_HP[tier]) / hits_to_die(tier, threat)

## Faixa da área de uma sala, pela pasta da cena (scenes/world/<área>/...). Usada por quem nasce em
## qualquer sala (a Sombra do Eco). Áreas sem pasta conhecida (sala de teste) ficam na F1.
const AREA_TIERS: Dictionary = {
	"ruinas": Tier.F1,
	"santuario": Tier.F2, "vila": Tier.F2, "cavernas": Tier.F2,
	"pantano": Tier.F2, # dev, 23/12: abre junto com a Vila e as Cavernas
	"vale": Tier.F3, "fortaleza": Tier.F3, "cidade": Tier.F3,
	"abismo": Tier.F4,
}

static func tier_of_scene(scene_path: String) -> Tier:
	var parts := scene_path.split("/")
	for i: int in range(parts.size() - 1, -1, -1):
		if AREA_TIERS.has(parts[i]):
			return AREA_TIERS[parts[i]]
	return Tier.F1
