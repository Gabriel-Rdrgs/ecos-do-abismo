extends RefCounted
class_name MenuButtons

## Comportamento comum dos botões de menu (título, pausa, descanso):
## - mouse por cima dá foco ao botão (um único "selecionado" na tela, mouse ou teclado);
## - o botão com foco ganha a placa clara (o estilo "hover" vira o "normal");
## - trocar de botão faz um tique e apertar faz o som de confirmar.

static func setup(buttons: Array[Button]) -> void:
	for button in buttons:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_highlight.bind(button))
		button.focus_exited.connect(_unhighlight.bind(button))
		button.pressed.connect(AudioManager.play.bind(&"ui_confirm"))

static func _highlight(button: Button) -> void:
	# guarda a placa "normal" própria do botão (se tiver) para devolver ao perder o foco
	if button.has_theme_stylebox_override("normal") and not button.has_meta(&"menu_normal"):
		button.set_meta(&"menu_normal", button.get_theme_stylebox("normal"))
	button.add_theme_stylebox_override("normal", button.get_theme_stylebox("hover"))
	AudioManager.play(&"ui_move")

static func _unhighlight(button: Button) -> void:
	if button.has_meta(&"menu_normal"):
		button.add_theme_stylebox_override("normal", button.get_meta(&"menu_normal") as StyleBox)
	else:
		button.remove_theme_stylebox_override("normal")

## A placa do tema tem margem interna grande (feita para botões de 58 px). Linhas de lista
## (atributos, memórias) são mais baixas: cópia do estilo `state` de Button com margem menor.
static func compact_style(from: Control, state: String) -> StyleBox:
	var style := from.get_theme_stylebox(state, "Button").duplicate() as StyleBox
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.content_margin_left = 10
	style.content_margin_right = 10
	return style
