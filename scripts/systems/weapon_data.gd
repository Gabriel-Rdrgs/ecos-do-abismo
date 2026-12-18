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

@export_group("Golpe leve")
@export var stamina_cost: float = 12.0
## Tempo (s) com a hitbox ligada.
@export var active_time: float = 0.15
## Recuperação (s) até poder atacar de novo.
@export var recovery: float = 0.30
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

@export_group("Pogo e parry")
## Velocidade do quique do golpe para baixo (negativa = para cima). 0 = esta arma não quica.
@export var pogo_velocity: float = -400.0
## Janela de aparar (s) a partir do aperto.
@export var parry_window: float = 0.12

@export_group("Visual")
## Folha do player com esta arma (caminho B: mesmas linhas da ecovagante_sheet). Vazio = a da cena.
@export var sheet: Texture2D
@export var anim_attack: StringName = &"attack"
@export var anim_attack_up: StringName = &"attack_up"
@export var anim_attack_down: StringName = &"attack_down"
@export var anim_attack_heavy: StringName = &"attack_heavy"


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
