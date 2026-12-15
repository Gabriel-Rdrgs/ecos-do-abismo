extends Control
class_name TitleScreen

## Tela de título: logotipo, "Continuar" (só se houver save), "Novo jogo", "Créditos" e "Sair".
## Funciona com mouse e teclado (setas + Enter/Espaço, as ações padrão ui_* do Godot).
## Nós: Menu/ContinueButton, Menu/NewGameButton, Menu/CreditsButton, Menu/QuitButton, Fade (ColorRect preto por cima de tudo).

## Primeira cena ao apertar "Novo jogo": a intro, que leva à sala 0.
@export_file("*.tscn") var first_scene: String = "res://scenes/cutscenes/intro.tscn"
@export_file("*.tscn") var credits_scene: String = "res://scenes/ui/credits_screen.tscn"
@export var fade_in_time: float = 0.8
@export var fade_out_time: float = 0.5

@onready var continue_button: Button = $Menu/ContinueButton
@onready var new_game_button: Button = $Menu/NewGameButton
@onready var credits_button: Button = $Menu/CreditsButton
@onready var quit_button: Button = $Menu/QuitButton
@onready var fade: ColorRect = $Fade

func _ready() -> void:
	continue_button.visible = SaveManager.has_save()
	MenuButtons.setup(_buttons())
	continue_button.pressed.connect(_fade_out_then.bind(_continue_game))
	new_game_button.pressed.connect(_fade_out_then.bind(_start_new_game))
	credits_button.pressed.connect(_fade_out_then.bind(_open_credits))
	quit_button.pressed.connect(_on_quit_pressed)
	(continue_button if continue_button.visible else new_game_button).grab_focus()
	AudioManager.play_ambience(&"ruinas", 3.0) # o vento das Ruínas já sopra no título

	fade.color.a = 1.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(fade, "color:a", 0.0, fade_in_time)

func _buttons() -> Array[Button]:
	return [continue_button, new_game_button, credits_button, quit_button]

## Trava os botões, escurece a tela e só então troca de cena.
func _fade_out_then(action: Callable) -> void:
	for button: Button in _buttons():
		button.disabled = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, fade_out_time)
	tween.finished.connect(action)

func _continue_game() -> void:
	if not GameManager.continue_game():
		_start_new_game() # o save sumiu ou estragou entre abrir a tela e apertar o botão

func _start_new_game() -> void:
	GameManager.new_game()
	get_tree().change_scene_to_file(first_scene)

func _open_credits() -> void:
	get_tree().change_scene_to_file(credits_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()
