extends Area2D
class_name EcoProjectile

## Dardo de Eco — GDD 6.3: "Dano base: 35 + INT * 0.7. Projétil rápido, alcance médio."
## Acerta HurtBoxes (Layer 8) e some ao tocar o cenário (Layer 16).
## Não perfura: acerta no máximo um alvo.

const IMPACT_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var speed: float = 500.0
@export var lifetime: float = 1.5 # alcance = speed * lifetime (~750 px)
@export var base_damage: int = 35
@export var intelligence_scaling: float = 0.7
@export var faith_scaling: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var lifetime_timer: Timer = $LifetimeTimer

var direction: int = 1
var caster_stats: PlayerStats

var _has_hit: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	lifetime_timer.timeout.connect(queue_free)

	if caster_stats == null:
		push_warning("[EcoProjectile] caster_stats não foi atribuído — dano usará apenas base_damage, sem scaling de INT/FTH.")

	sprite.flip_h = direction < 0

	lifetime_timer.start(lifetime)

func _physics_process(delta: float) -> void:
	position.x += speed * delta * direction

## Só o cenário chega aqui (a mask não inclui o player nem corpos de inimigos).
func _on_body_entered(_body: Node2D) -> void:
	_impact()

func _on_area_entered(area: Area2D) -> void:
	if _has_hit or not area is HurtBox:
		return

	var final_damage := CombatCalculator.calculate_spell_damage(
		caster_stats, base_damage, intelligence_scaling, faith_scaling
	)
	(area as HurtBox).take_damage(final_damage, global_position)
	_impact()

## Some com a explosão de eco (acertou um alvo ou o cenário).
func _impact() -> void:
	if _has_hit:
		return
	_has_hit = true
	var vfx := IMPACT_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
	queue_free()
