extends CPUParticles2D
class_name ParticleBurst

## Explosão única de partículas que se apaga sozinha quando termina.
## Use com one_shot = true na cena.

func _ready() -> void:
	finished.connect(queue_free)
	emitting = true
