extends Node2D
class_name ElevatorLock

## Trava de um elevador: enquanto ela existir, ele não anda (atalho que abre de um lado só).
## O painel com `can_unlock` a solta (`release()`): vai para o save como "coletada" e, ao voltar à sala,
## ela não existe mais. Visual provisório: grampo de ferro preso na parede, com corrente.

signal released

const IRON := Color(0.22, 0.22, 0.24)
const RUST := Color(0.45, 0.3, 0.2)

var _releasing: bool = false

func release() -> void:
	if _releasing:
		return
	_releasing = true
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	AudioManager.play(&"door_open", global_position)
	released.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)

func is_releasing() -> bool:
	return _releasing

func _draw() -> void:
	draw_rect(Rect2(-10, -40, 20, 40), IRON)
	draw_rect(Rect2(-18, -8, 36, 10), RUST)
	draw_rect(Rect2(-10, -40, 20, 40), Color(0.06, 0.06, 0.07), false, 2.0)
