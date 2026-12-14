extends CPUParticles2D
class_name DustPuff

## Nuvem de poeira de uma vez só (pouso, pulo, laje que balança). Solta as partículas ao entrar
## na cena e se apaga quando elas acabam (FreeTimer). `strength` (0..1+) aumenta a quantidade
## e a força: defina ANTES de adicionar à cena.

@export var strength: float = 1.0

@onready var free_timer: Timer = $FreeTimer

func _ready() -> void:
	amount = maxi(int(round(amount * clampf(strength, 0.3, 2.0))), 2)
	initial_velocity_max *= clampf(strength, 0.5, 1.6)
	one_shot = true
	emitting = true
	free_timer.wait_time = lifetime + 0.1
	free_timer.timeout.connect(queue_free)
	free_timer.start()
