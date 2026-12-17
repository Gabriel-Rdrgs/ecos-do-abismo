extends Area2D
class_name EcoProjectile

## Dardo de Eco — GDD 6.3: "Dano base: 35 + INT * 0.7. Projétil rápido, alcance curto."
## O alcance é limitado (`max_range`): no fim, o projétil se desfaz (faísca), para a magia não
## servir para acertar de longe, sem risco, o que nem está na tela.
## Acerta HurtBoxes (Layer 8) e some ao tocar o cenário (Layer 16).
## Sem `pierce` acerta no máximo um alvo. Com `pierce` (Lança Cristalina) atravessa:
## acerta cada alvo uma vez e só some no cenário ou no fim do alcance.
## Os números de cada magia ficam nos exports da cena (eco_projectile.tscn, lanca_cristalina.tscn).

const IMPACT_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var speed: float = 500.0
## Distância máxima, em px (280 = ~9 tiles; a tela tem 768 px de largura).
@export var max_range: float = 280.0
@export var base_damage: int = 35
@export var intelligence_scaling: float = 0.7
@export var faith_scaling: float = 0.0
@export var pierce: bool = false
## Tipo do dano (Damage.Type). Magias de INT: mágico; um projétil de rito (FÉ) usaria sagrado.
@export var damage_type: Damage.Type = Damage.Type.MAGIC

@onready var sprite: Sprite2D = $Sprite2D
@onready var lifetime_timer: Timer = $LifetimeTimer

var direction: int = 1
var caster_stats: PlayerStats

var _has_hit: bool = false
## Alvos já acertados (só importa com pierce).
var _hit_targets: Array[Area2D] = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	lifetime_timer.timeout.connect(_impact) # fim do alcance: se desfaz

	if caster_stats == null:
		push_warning("[EcoProjectile] caster_stats não foi atribuído — dano usará apenas base_damage, sem scaling de INT/FTH.")

	sprite.flip_h = direction < 0

	lifetime_timer.start(max_range / speed)

func _physics_process(delta: float) -> void:
	position.x += speed * delta * direction

## Só o cenário chega aqui (a mask não inclui o player nem corpos de inimigos).
func _on_body_entered(_body: Node2D) -> void:
	_impact()

func _on_area_entered(area: Area2D) -> void:
	if _has_hit or not area is HurtBox or _hit_targets.has(area):
		return
	_hit_targets.append(area)

	var final_damage := CombatCalculator.calculate_spell_damage(
		caster_stats, base_damage, intelligence_scaling, faith_scaling
	)
	(area as HurtBox).take_damage(final_damage, global_position, 0.0, false, damage_type)
	if pierce:
		_spawn_impact_vfx() # atravessa: só a faísca
	else:
		_impact()

## Some com a explosão de eco (acertou um alvo, o cenário ou chegou ao fim do alcance).
func _impact() -> void:
	if _has_hit:
		return
	_has_hit = true
	_spawn_impact_vfx()
	queue_free()

func _spawn_impact_vfx() -> void:
	AudioManager.play(&"spell_impact", global_position)
	var vfx := IMPACT_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
