extends Area2D
class_name EcoProjectile

## Dardo de Eco — GDD 6.3: "Dano base: 35 + INT * 0.7. Projétil rápido, alcance médio."
## Acerta HurtBoxes (Layer 8) e some ao tocar o cenário (Layer 16).
## Não perfura: acerta no máximo um alvo.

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
	lifetime_timer.timeout.connect(_despawn)

	if caster_stats == null:
		push_warning("[EcoProjectile] caster_stats não foi atribuído — dano usará apenas base_damage, sem scaling de INT/FTH.")

	_create_placeholder_visual()
	sprite.flip_h = direction < 0

	lifetime_timer.start(lifetime)

func _physics_process(delta: float) -> void:
	position.x += speed * delta * direction

## Só o cenário chega aqui (a mask não inclui o player nem corpos de inimigos).
func _on_body_entered(_body: Node2D) -> void:
	_despawn()

func _on_area_entered(area: Area2D) -> void:
	if _has_hit or not area is HurtBox:
		return

	var final_damage := CombatCalculator.calculate_spell_damage(
		caster_stats, base_damage, intelligence_scaling, faith_scaling
	)
	(area as HurtBox).take_damage(final_damage)
	_despawn()

func _despawn() -> void:
	_has_hit = true
	queue_free()

func _create_placeholder_visual() -> void:
	if sprite.texture != null:
		return
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.4, 0.9, 1.0, 0.9))
	sprite.texture = ImageTexture.create_from_image(image)
