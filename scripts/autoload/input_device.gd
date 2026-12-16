extends Node

## Autoload "InputDevice": sabe se o jogador está usando teclado ou controle agora.
## Troca no primeiro botão/analógico do controle e volta na primeira tecla/clique do teclado.
## Quem mostra teclas na tela (placas, Âncora, telas) escuta `device_changed` e redesenha.

signal device_changed(using_gamepad: bool)

## Analógico precisa passar disso para contar (evita troca por deriva do controle parado).
const AXIS_THRESHOLD: float = 0.5

var using_gamepad: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		set_gamepad(true)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > AXIS_THRESHOLD:
		set_gamepad(true)
	elif event is InputEventKey and event.pressed:
		set_gamepad(false)
	elif event is InputEventMouseButton and event.pressed:
		set_gamepad(false)

## Também usado pelos testes para forçar um dos modos.
func set_gamepad(value: bool) -> void:
	if value == using_gamepad:
		return
	using_gamepad = value
	device_changed.emit(using_gamepad)
