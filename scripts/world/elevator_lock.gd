extends Node2D
class_name ElevatorLock

## Trava de um elevador: enquanto ela existir, ele não anda (atalho que abre de um lado só).
## O painel com `can_unlock` a solta (`release()`): vai para o save como "coletada" e, ao voltar à sala,
## ela não existe mais. Arte (A1): grampo de ferro com corrente, preso na parede À DIREITA da origem
## (a placa da parede fica em x = +10; a base, no chão).

signal released

## Som ao soltar. O monta-cargas da Torre usa o som dele, ouvido na sala inteira.
@export var release_sound: StringName = &"door_open"
@export var release_everywhere: bool = false

const ART: Texture2D = preload("res://assets/sprites/world/santuario/elevador_trava.png")
const ART_HEIGHT := 48.0

var _releasing: bool = false

func release() -> void:
	if _releasing:
		return
	_releasing = true
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	AudioManager.play(release_sound, Vector2.INF if release_everywhere else global_position)
	released.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)

func is_releasing() -> bool:
	return _releasing

func _draw() -> void:
	var w := ART_HEIGHT * ART.get_width() / ART.get_height()
	draw_texture_rect(ART, Rect2(10.0 - w, -ART_HEIGHT, w, ART_HEIGHT), false)
