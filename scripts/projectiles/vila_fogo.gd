extends Area2D
class_name VilaFogo

## Chão em chamas deixado pelo frasco do Lanterneiro (Vila Cerrada): 2 tiles de largura, dura 3 s,
## 15 de dano por toque. Quem fica em cima apanha de novo a cada `tick_time` s (a HurtBox do player tem a
## invencibilidade curta depois do dano, como nos espinhos). A origem é o ponto do chão (pé do fogo).
## Layer 32 (ataque inimigo) / Mask 4 (HurtBox do player). Visual: partículas laranja (provisório).

@export var damage: int = 15
@export var duration: float = 3.0
@export var tick_time: float = 0.6

@onready var life_timer: Timer = $LifeTimer
@onready var tick_timer: Timer = $TickTimer
@onready var flames: CPUParticles2D = $Flames

var _fading: bool = false

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	life_timer.timeout.connect(_on_life_timeout)
	tick_timer.timeout.connect(_on_tick)
	life_timer.start(duration)
	tick_timer.start(tick_time)

func _on_area_entered(area: Area2D) -> void:
	_burn(area)

func _on_tick() -> void:
	for area in get_overlapping_areas():
		_burn(area)

func _burn(area: Area2D) -> void:
	if _fading or not area is HurtBox:
		return
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)

## Acabou o tempo: para de queimar e as chamas somem.
func _on_life_timeout() -> void:
	_fading = true
	set_deferred("monitoring", false)
	tick_timer.stop()
	flames.emitting = false
	var tween := create_tween()
	tween.tween_interval(flames.lifetime)
	tween.tween_callback(queue_free)

## Está queimando (para o teste e para a IA).
func is_burning() -> bool:
	return not _fading
