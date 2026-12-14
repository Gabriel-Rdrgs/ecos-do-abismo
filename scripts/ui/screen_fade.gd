extends CanvasLayer
class_name ScreenFade

## Tela preta das transições entre salas. É filha do GameManager (autoload),
## por isso continua existindo enquanto a cena troca por baixo dela.
## fade_out(): escurece e emite faded_out no fim. fade_in(): clareia.

signal faded_out

@onready var rect: ColorRect = $Rect

var _tween: Tween

func _ready() -> void:
	clear()

## Escurece a tela em `duration` segundos; no fim emite faded_out.
func fade_out(duration: float) -> void:
	_animate_to(1.0, duration)
	_tween.finished.connect(_on_fade_out_finished)

## Clareia a tela em `duration` segundos.
func fade_in(duration: float) -> void:
	if rect.color.a <= 0.0:
		return # já está clara (ex.: primeira fase do jogo)
	_animate_to(0.0, duration)

## Some na hora (Novo jogo, Continuar).
func clear() -> void:
	if _tween != null:
		_tween.kill()
	rect.color.a = 0.0
	rect.visible = false

func _animate_to(alpha: float, duration: float) -> void:
	if _tween != null:
		_tween.kill()
	rect.visible = true
	_tween = create_tween()
	_tween.tween_property(rect, "color:a", alpha, duration)

func _on_fade_out_finished() -> void:
	faded_out.emit()
