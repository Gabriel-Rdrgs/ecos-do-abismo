extends RefCounted
class_name MenuButtons

## Comportamento comum dos botões de menu (título, pausa, descanso):
## - mouse por cima dá foco ao botão (um único "selecionado" na tela, mouse ou teclado);
## - o botão com foco ganha a placa clara (o estilo "hover" vira o "normal").

static func setup(buttons: Array[Button]) -> void:
	for button in buttons:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_highlight.bind(button))
		button.focus_exited.connect(_unhighlight.bind(button))

static func _highlight(button: Button) -> void:
	button.add_theme_stylebox_override("normal", button.get_theme_stylebox("hover"))

static func _unhighlight(button: Button) -> void:
	button.remove_theme_stylebox_override("normal")
