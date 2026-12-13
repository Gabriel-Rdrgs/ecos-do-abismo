extends Sprite2D
class_name SpriteVfx

## Efeito visual simples: avança os quadros de uma folha horizontal (hframes)
## de first_frame até last_frame usando o nó FrameTimer. Sem loop, se apaga no fim.

@export var fps: float = 20.0
@export var first_frame: int = 0
## -1 = último quadro da folha.
@export var last_frame: int = -1
@export var loop: bool = false

@onready var frame_timer: Timer = $FrameTimer

func _ready() -> void:
	frame = first_frame
	frame_timer.wait_time = 1.0 / fps
	frame_timer.timeout.connect(_on_frame_timer_timeout)
	frame_timer.start()

func _on_frame_timer_timeout() -> void:
	var final_frame := last_frame if last_frame >= 0 else hframes - 1
	if frame < final_frame:
		frame += 1
	elif loop:
		frame = first_frame
	else:
		queue_free()
