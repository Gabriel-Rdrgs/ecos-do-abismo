extends Resource
class_name MemoryData

## Uma "memória" que o Eco-Vagante carrega (GDD 7.5): magia ou relíquia.
## Cada uma ocupa de 1 a 3 espaços de memória. Só troca numa Âncora de Eco.
## Os arquivos ficam em data/memories/<id>.tres (o id é o nome do arquivo e vai no save).

enum Kind { SPELL, RELIC }

@export var id: String = ""
@export var display_name: String = ""
@export var kind: Kind = Kind.RELIC
@export_range(1, 3) var slot_cost: int = 1
@export_multiline var description: String = ""
## Lore: um trecho curto, poético, sobre a origem da memória (a tela de Memórias mostra em outra cor,
## abaixo da descrição). A descrição diz o que faz; a lore diz o que ela é.
@export_multiline var lore: String = ""
## Ícone 64x64 (assets/ui/memorias/icone_<id>.png).
@export var icon: Texture2D

@export_group("Magia")
## Cena do projétil (um EcoProjectile; dano e velocidade ficam nos exports dele).
@export var spell_scene: PackedScene
@export var mana_cost: int = 0
@export var stamina_cost: float = 0.0
@export var required_intelligence: int = 0
@export var required_faith: int = 0
## Quantos projéteis saem de uma vez (Leque de Eco: 3) e a abertura total do leque, em graus.
@export_range(1, 7) var projectile_count: int = 1
@export var spread_degrees: float = 0.0
## Magia em si mesmo (ritos, encantamentos), no lugar do projétil: &"regen" (cura aos poucos)
## ou &"enchant" (a espada ganha dano extra do tipo self_damage_type). Ver PlayerBuffs.
@export var self_effect: StringName = &""
## Segundos que o efeito dura.
@export var self_duration: float = 0.0
## regen: vida total curada no tempo todo. enchant: fração do dano da espada que vira dano extra.
@export var self_amount: float = 0.0
## enchant: tipo do dano extra (sagrado escala com FÉ, mágico com INT).
@export var self_damage_type: Damage.Type = Damage.Type.SACRED

@export_group("Relíquia")
## Efeito multiplicador: eco_gain (Eco dos inimigos), stamina_regen, amber_heal, mana_cost e spell_stamina (magias),
## spell_damage e spell_size (projéteis de magia), melee_damage (golpes de arma).
## melee_mana (Sede da Lâmina): multiplica a mana por golpe da arma; duas não somam, vale a maior.
## amber_mana (Âmbar Arcano): mana que cada lasca devolve ao curar (soma, não multiplica).
## parry_window (Lição Decorada): multiplica a janela do parry.
## parry_mana (Promessa do Parry): mana de um parry certo. full_mana_wave (Eco Transbordante): com a mana cheia, o golpe
## leve de lado solta uma onda com esta fração do dano dele.
@export var effect: StringName = &""
@export var effect_value: float = 1.0
## Outros efeitos da mesma relíquia (Coração de Eco: magia mais forte, projétil maior, golpe mais fraco).
@export var more_effects: Dictionary[StringName, float] = {}

## Todos os efeitos da relíquia: { efeito: valor }.
func effects() -> Dictionary[StringName, float]:
	var all: Dictionary[StringName, float] = more_effects.duplicate()
	if effect != &"":
		all[effect] = effect_value
	return all

## Atende os requisitos de atributo para equipar?
func meets_requirements(stats: PlayerStats) -> bool:
	return stats.intelligence >= required_intelligence and stats.faith >= required_faith

## Texto curto do requisito ("INT 14"), vazio se não houver.
func requirement_text() -> String:
	var parts: Array[String] = []
	if required_intelligence > 0:
		parts.append(Lang.t("INT %d") % required_intelligence)
	if required_faith > 0:
		parts.append(Lang.t("FÉ %d") % required_faith)
	return " · ".join(parts)
