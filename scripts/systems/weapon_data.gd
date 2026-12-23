extends Resource
class_name WeaponData

## Uma arma do Eco-Vagante (planejamento_futuro.md, seção 3). Cada arma é um .tres em data/weapons/
## (o nome do arquivo é o id: data/weapons/<id>.tres). O PlayerCombat, o PlayerParry e o PlayerVisuals leem
## a arma equipada (PlayerWeapons.current) em vez de números fixos; o dano passa pelo CombatCalculator.
## Os valores padrão abaixo SÃO a Espada Longa Cinzenta (a arma de referência, 1,0× em tudo).
## Lore: a espada do Vagante é espectral; ao tocar outra arma o eco "aprende a forma" dela. Todas brilham no
## mesmo teal e só se trocam na Âncora (lá o eco lembra a forma que quer usar).

const DIR := "res://data/weapons/"
## A arma de todo começo de jogo (e de saves antigos, que não guardavam arma).
const DEFAULT_ID := &"espada_longa_cinzenta"

@export var id: StringName = DEFAULT_ID
@export var display_name: String = "Espada Longa Cinzenta"
## O que ela faz no jogo (mostrado na Âncora). O lore vai em `lore`.
@export_multiline var description: String = ""
@export_multiline var lore: String = ""
@export var icon: Texture2D
## Arte grande da tela "NOVA ARMA" (o emblema). Vazio = usa `icon`.
@export var emblem: Texture2D

## Afinação da Marta (0 a WeaponTuning.MAX_LEVEL). Não fica no .tres: a arma empunhada é uma cópia com o nível dela
## (`tuned`; quem guarda os níveis é o PlayerWeapons).
var tuning: int = 0
## Cada nível de afinação soma isto ao dano base (+5 = ×1,5).
const TUNING_BONUS := 0.10

@export_group("Dano")
## Dano do golpe leve = (FOR × strength_scaling + DES × dexterity_scaling) × damage_multiplier.
@export var strength_scaling: float = 1.5
@export var dexterity_scaling: float = 1.0
@export var damage_multiplier: float = 1.0
## Golpe pesado = dano leve × isto (decisão do dev, 16/12: 1,35 na espada).
@export var heavy_multiplier: float = 1.35
## Postura que cada golpe leve tira do inimigo (o pesado tira × heavy_posture_multiplier).
@export var posture: float = 12.0
@export var heavy_posture_multiplier: float = 2.5
## Multiplicador do golpe de misericórdia sobre o dano pesado (espada 2,5; machado 2,0; lâminas 3,2).
@export var mercy_multiplier: float = 2.5
## Escala do dano fixo de sebos por golpe (espada 1,0; machado 1,4; lâminas 0,6), equilibrando DPS de sebo.
@export var enchant_flat_scale: float = 1.0

@export_group("Mana por golpe")
## Mana devolvida por golpe que acerta um inimigo, só com a Sede da Lâmina equipada (PlayerCombat, PlayerMercy).
## Ajustado pelo TEMPO: batendo sem parar, as três armas devolvem ~9 de mana por segundo.
@export var mana_light: int = 4
@export var mana_heavy: int = 8
@export var mana_mercy: int = 15

@export_group("Golpe leve")
@export var stamina_cost: float = 12.0
## Preparo (s) do golpe leve antes de a lâmina sair (espada: 0, sai na hora).
@export var windup: float = 0.0
## Preparo (s) do golpe para BAIXO (pogo). Negativo = igual a `windup`. Arma lenta precisa de um menor: o tempo de
## apertar o pogo tem que ser quase o mesmo com todas (dev, 22/12; tests/weapon_pogo_check.gd).
@export var down_windup: float = -1.0
## Tempo (s) com a hitbox ligada.
@export var active_time: float = 0.15
## Recuperação (s) até poder atacar de novo (entre os golpes do combo).
@export var recovery: float = 0.30
## Golpes leves seguidos que formam um combo (1 = sem combo). O último tem `combo_end_recovery`.
@export var combo_length: int = 1
@export var combo_end_recovery: float = 0.30
## Depois da recuperação, o próximo aperto até este tempo (s) continua o combo; depois recomeça.
@export var combo_window: float = 0.45
## Hitbox de lado = a da cena (AttackArea) × isto. Cima e baixo: tamanho próprio.
@export var side_reach: Vector2 = Vector2.ONE
@export var up_size: Vector2 = Vector2(48, 48)
@export var down_size: Vector2 = Vector2(40, 48)

@export_group("Golpe pesado")
@export var heavy_stamina_cost: float = 20.0
## Preparo (s) antes de a lâmina sair.
@export var heavy_windup: float = 0.28
@export var heavy_active: float = 0.16
@export var heavy_recovery: float = 0.42
## Hitbox do pesado = hitbox de lado × isto (a borda perto do corpo fica no lugar).
@export var heavy_reach: Vector2 = Vector2(1.5, 1.4)
## No chão, durante o preparo e o golpe, anda a esta fração da velocidade.
@export var heavy_move_factor: float = 0.15

@export_group("Extras")
## Armadura no preparo (leve e pesado): golpe de até `armor_max_damage` tira vida, mas não empurra nem
## cancela o golpe. Mais forte que isso (chefes), cancela como sempre.
@export var windup_armor: bool = false
@export var armor_max_damage: int = 45
## Parede rachada abre num golpe só.
@export var breaks_walls: bool = false
## O pesado no chão afunda e solta uma onda curta à frente (HeavyGroundWave): dano = pesado × wave_damage_ratio.
@export var heavy_ground_wave: bool = false
@export var wave_damage_ratio: float = 0.5
## Comprimento (px) da onda, a partir da ponta da hitbox do pesado.
@export var wave_reach: float = 96.0
## O pesado avança esta distância (px) enquanto a lâmina está fora (as Lâminas Gêmeas: ~2 tiles). 0 = não avança.
@export var heavy_lunge: float = 0.0
## Dash na recuperação de um golpe zera a espera: dá para atacar logo depois do dash (Lâminas Gêmeas).
@export var dash_cancels_recovery: bool = false

@export_group("Pogo e parry")
## Velocidade do quique do golpe para baixo (negativa = para cima). 0 = esta arma não quica.
@export var pogo_velocity: float = -400.0
## Janela de aparar (s) a partir do aperto.
@export var parry_window: float = 0.12
## Aparar com esta arma tira esta fração da postura que o parry tiraria (1 = igual à espada; Machado > 1;
## Lâminas < 1: o inimigo recupera a diferença logo depois do parry).
@export var parry_posture_multiplier: float = 1.0

@export_group("Visual")
## Folha do player com esta arma (caminho B: mesmas linhas da ecovagante_sheet, mesma célula). Vazio = a da cena.
@export var sheet: Texture2D
## Quantas linhas a folha tem (a do Machado e a das Lâminas têm uma a mais, "attack_2"; a última de todas é a
## "cling" da Garra). Os números dos quadros não mudam.
@export var sheet_rows: int = 20
## Garra: quadros da pose agarrada (linha "cling", no fim da folha): 1 = agarra, 2–3 = escorrega (laço).
@export var cling_frames: Array[int] = [114, 115, 116]
## Tamanho do corte (VFX) do golpe.
@export var slash_scale: float = 1.0
## Nomes das animações. Para a espada são as animações da cena do player. Uma arma com quadros próprios
## (abaixo) usa nomes só dela: o PlayerVisuals monta essas animações nos tempos da arma.
@export var anim_attack: StringName = &"attack"
## 2º golpe do combo (vazio = repete `anim_attack`).
@export var anim_attack_2: StringName = &""
@export var anim_attack_up: StringName = &"attack_up"
@export var anim_attack_down: StringName = &"attack_down"
@export var anim_attack_heavy: StringName = &"attack_heavy"
## Quadros (números da folha) de cada golpe e qual deles (posição na lista) é o do impacto: os de antes
## se espalham no preparo, o do impacto entra quando a lâmina sai e os de depois na recuperação.
## Lista vazia = a animação já existe na cena (a espada).
@export var light_frames: Array[int] = []
@export var light_hit_index: int = 0
@export var light_frames_2: Array[int] = []
@export var light_hit_index_2: int = 0
@export var up_frames: Array[int] = []
@export var up_hit_index: int = 0
@export var down_frames: Array[int] = []
@export var down_hit_index: int = 0
## Sons (ids do AudioManager): golpe no ar, acerto em inimigo, e os do pesado.
@export var sfx_swing: StringName = &"swing"
@export var sfx_hit: StringName = &"hit"
@export var sfx_heavy_swing: StringName = &"heavy_swing"
@export var sfx_heavy_hit: StringName = &"heavy_hit"
## A cena de misericórdia do Guardião tem um salto (MERCY_LIFT no PlayerVisuals) feito para a espada.
## Falso = a arma ainda não tem a cena dela e usa a do chão, sem o salto.
@export var mercy_lift: bool = true

## Preparo (s) do golpe leve naquela direção.
func windup_for(direction: Vector2i) -> float:
	return down_windup if direction == Vector2i.DOWN and down_windup >= 0.0 else windup

## Quanto a afinação multiplica o dano base (o CombatCalculator aplica).
func tuning_multiplier() -> float:
	return 1.0 + TUNING_BONUS * tuning


## Esta arma no nível de afinação `level`: uma cópia, para o recurso do disco (a arma de referência) nunca mudar.
func tuned(level: int) -> WeaponData:
	if level <= 0:
		return self
	var copy := duplicate() as WeaponData
	copy.tuning = level
	return copy


## Nome na tela, traduzido, com o nível: "Lâminas Gêmeas +2".
func title() -> String:
	return Lang.t(display_name) + (" +%d" % tuning if tuning > 0 else "")


## A arma de id `weapon_id` (data/weapons/<id>.tres), ou null se não existe.
static func find(weapon_id: StringName) -> WeaponData:
	var path := DIR + String(weapon_id) + ".tres"
	if weapon_id == &"" or not ResourceLoader.exists(path):
		return null
	return load(path) as WeaponData


## A espada (a arma de referência). Nunca null: sem o .tres, os valores padrão desta classe.
static func default_weapon() -> WeaponData:
	var weapon := find(DEFAULT_ID)
	return weapon if weapon != null else WeaponData.new()
