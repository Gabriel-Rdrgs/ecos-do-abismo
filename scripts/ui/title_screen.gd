extends Control
class_name TitleScreen

## Tela de título: logotipo, "Começar" e "Sair".
## Funciona com mouse e teclado (setas + Enter/Espaço, as ações padrão ui_* do Godot).
## Nós: Menu/StartButton, Menu/QuitButton, Fade (ColorRect preto por cima de tudo).

## Primeira fase ao apertar "Começar".
@export_file("*.tscn") var first_scene: String = "res://scenes/world/test_level.tscn"
@export var fade_in_time: float = 0.8
@export var fade_out_time: float = 0.5

@onready var start_button: Button = $Menu/StartButton
@onready var quit_button: Button = $Menu/QuitButton
@onready var fade: ColorRect = $Fade

func _ready() -> void:
	for button: Button in [start_button, quit_button]:
		# mouse por cima = mesma seleção do teclado (um único "selecionado" na tela)
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_on_button_focus_entered.bind(button))
		button.focus_exited.connect(_on_button_focus_exited.bind(button))
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()

	fade.color.a = 1.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(fade, "color:a", 0.0, fade_in_time)

## Botão selecionado ganha a placa clara (a mesma do mouse por cima).
func _on_button_focus_entered(button: Button) -> void:
	button.add_theme_stylebox_override("normal", button.get_theme_stylebox("hover"))

func _on_button_focus_exited(button: Button) -> void:
	button.remove_theme_stylebox_override("normal")

func _on_start_pressed() -> void:
	start_button.disabled = true
	quit_button.disabled = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, fade_out_time)
	tween.finished.connect(_go_to_first_scene)

func _go_to_first_scene() -> void:
	get_tree().change_scene_to_file(first_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()
