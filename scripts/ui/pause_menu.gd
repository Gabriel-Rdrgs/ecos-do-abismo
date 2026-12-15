extends CanvasLayer
class_name PauseMenu

## Menu de pausa: Esc (ação "pause") abre e fecha. Pausa a árvore inteira
## (get_tree().paused); este nó roda mesmo pausado (process_mode = Always).
## Nós: Root/Shade, Root/Title, Root/Menu/{ContinueButton, TitleButton, QuitButton}.

const TITLE_SCENE: String = "res://scenes/ui/title_screen.tscn"

@onready var root: Control = $Root
@onready var continue_button: Button = $Root/Menu/ContinueButton
@onready var title_button: Button = $Root/Menu/TitleButton
@onready var quit_button: Button = $Root/Menu/QuitButton

func _ready() -> void:
	root.visible = false
	MenuButtons.setup([continue_button, title_button, quit_button])
	continue_button.pressed.connect(close)
	title_button.pressed.connect(_on_title_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	# Jogo já pausado por outro menu (ex.: o da Âncora de Eco): o Esc é dele.
	var other_menu_open := get_tree().paused and not root.visible
	if event.is_action_pressed("pause") and not other_menu_open:
		get_viewport().set_input_as_handled()
		if root.visible:
			close()
		else:
			open()

func open() -> void:
	root.visible = true
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	continue_button.grab_focus()

func close() -> void:
	AudioManager.play(&"ui_back")
	root.visible = false
	get_tree().paused = false

## O jogo salva antes: ao continuar, você volta no último altar com o eco que tinha.
func _on_title_pressed() -> void:
	GameManager.save_progress()
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)

func _on_quit_pressed() -> void:
	GameManager.save_progress()
	get_tree().quit()
