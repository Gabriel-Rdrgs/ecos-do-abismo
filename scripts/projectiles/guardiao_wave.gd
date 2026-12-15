extends Area2D
class_name GuardiaoWave

## Onda de energia do golpe largo carregado do Guardião das Sombras.
## Meia-lua de eco que corre rente ao chão (Layer 32 / Mask 4 + 16): machuca o player uma vez
## e se desfaz na parede ou no fim do alcance. Fuga: pular por cima ou dash através (i-frames).

@export var speed: float = 320.0
## Distância máxima, em px (~22 tiles: atravessa quase a arena toda).
@export var max_range: float = 700.0
@export var damage: int = 40

@onready var sprite: Sprite2D = $Sprite2D
@onready var trail: CPUParticles2D = $Trail
@onready var lifetime_timer: Timer = $LifetimeTimer

var direction: int = 1
var _fading: bool = false
var _has_hit: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	lifetime_timer.timeout.connect(_dissipate)
	lifetime_timer.start(max_range / speed)
	# espelha para a esquerda (escala negativa em Area2D não é confiável na física)
	sprite.flip_h = direction < 0
	trail.direction = Vector2(-direction, 0)
	var shape := $CollisionShape2D as CollisionShape2D
	shape.position.x *= direction
	sprite.modulate.a = 0.0
	create_tween().tween_property(sprite, "modulate:a", 1.0, 0.08)

func _physics_process(delta: float) -> void:
	if not _fading:
		position.x += speed * delta * direction

## Só o cenário chega aqui (a mask de corpos é só a Layer 5).
func _on_body_entered(_body: Node2D) -> void:
	_dissipate()

func _on_area_entered(area: Area2D) -> void:
	if _has_hit or _fading or not area is HurtBox:
		return
	_has_hit = true # passa pelo player, mas só machuca uma vez
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)

## Some: para, apaga e sai da cena.
func _dissipate() -> void:
	if _fading:
		return
	_fading = true
	set_deferred("monitoring", false)
	trail.emitting = false
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.2)
	tween.tween_interval(0.5) # o rastro termina de sumir
	tween.tween_callback(queue_free)
