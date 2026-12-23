extends Sprite2D
class_name RescuedVagante

## Um Vagante das Três Batidas que já chegou ao Santuário: só aparece depois de achado (LostVagantes.is_found).
## Respira devagar. Só visual. Origem no chão (a arte tem o pé 6 px acima da borda, como a do KnockingWall).

@export var lost_id: String = ""
@export var breath_amount: float = 0.012

var _time: float = 0.0

func _ready() -> void:
	visible = LostVagantes.is_found(lost_id)
	set_process(visible)
	_time = fmod(absf(global_position.x) * 0.017, TAU)

func _process(delta: float) -> void:
	_time += delta
	scale.y = scale.x * (1.0 + breath_amount * sin(_time * 1.6))
