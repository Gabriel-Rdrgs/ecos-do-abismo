extends Area2D
class_name VilaFogo

## Chão em chamas deixado pelo frasco do Lanterneiro (Vila Cerrada): 2 tiles de largura, dura 3 s,
## 15 de dano por toque. Quem fica em cima apanha de novo a cada `tick_time` s (a HurtBox do player tem a
## invencibilidade curta depois do dano, como nos espinhos). A origem é o ponto do chão (pé do fogo).
## Layer 32 (ataque inimigo) / Mask 4 (HurtBox do player). Visual: Sprite2D com a folha vila_fogo_sheet.png:
## linha 0 = o frasco quebrando (uma vez), linha 1 = as chamas (em laço); no fim elas apagam.

@export var damage: int = 22
@export var duration: float = 3.0
## Dano de quem é pego pela chama nascendo (a onda da Última Vigília); 0 = só `damage`.
@export var burst: int = 0
@export var burst_time: float = 0.3
@export var tick_time: float = 0.6

@onready var life_timer: Timer = $LifeTimer
@onready var tick_timer: Timer = $TickTimer
## Quadros por segundo da quebra e das chamas, e quanto tempo elas levam para apagar no fim (s).
@export var break_fps: float = 14.0
@export var flame_fps: float = 10.0
@export var fade_time: float = 0.4

const BREAK_FRAMES := 5
const FLAME_FIRST := 6
const FLAME_FRAMES := 6

@onready var flames: Sprite2D = $Flames

var _time: float = 0.0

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
	(area as HurtBox).take_damage(CombatCalculator.calculate_enemy_damage(burst if burst > 0 and _time < burst_time else damage), global_position)

## Acabou o tempo: para de queimar e as chamas somem.
func _on_life_timeout() -> void:
	_fading = true
	set_deferred("monitoring", false)
	tick_timer.stop()
	var tween := create_tween()
	tween.tween_property(flames, "modulate:a", 0.0, fade_time)
	tween.tween_callback(queue_free)

## Quebra uma vez e depois as chamas em laço.
func _process(delta: float) -> void:
	_time += delta
	var i := int(_time * break_fps)
	if i < BREAK_FRAMES:
		flames.frame = i
	else:
		var t := _time - BREAK_FRAMES / break_fps
		flames.frame = FLAME_FIRST + int(t * flame_fps) % FLAME_FRAMES

## Está queimando (para o teste e para a IA).
func is_burning() -> bool:
	return not _fading
