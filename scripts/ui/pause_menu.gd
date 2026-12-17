extends CanvasLayer
class_name PauseMenu

## Menu de pausa: Start no controle / Esc no teclado (ação "pause") abre e fecha. Pausa a árvore
## inteira (get_tree().paused); este nó roda mesmo pausado (process_mode = Always).
## Nós: Root/Shade, Root/Title, Root/Menu/{ContinueButton, SoundButton, TitleButton, QuitButton},
## Root/Volume (VolumePanel: os controles de volume, abre no lugar do Menu).
## O inventário é outra tela (InventoryScreen, filho desta cena): abre com Select / Tab.
## Com o jogo pausado, o som do jogo fica mais baixo e abafado (AudioManager.set_paused_mix).
## Animada (UiAnim): ao abrir, o fundo escurece, o título e o menu sobem e os botões entram em cascata;
## ao fechar, o jogo volta na hora e a tela some descendo. Aberto = is_open() (não a visibilidade, que dura
## até o fim da saída).

const TITLE_SCENE: String = "res://scenes/ui/title_screen.tscn"

@onready var root: Control = $Root
@onready var continue_button: Button = $Root/Menu/ContinueButton
@onready var sound_button: Button = $Root/Menu/SoundButton
@onready var title_button: Button = $Root/Menu/TitleButton
@onready var menu: Control = $Root/Menu
@onready var volume: VolumePanel = $Root/Volume
@onready var quit_button: Button = $Root/Menu/QuitButton
@onready var shade: Control = $Root/Shade
@onready var title: Control = $Root/Title
var _open := false
var _shade_tween: Tween

func _ready() -> void:
	root.visible = false
	MenuButtons.setup([continue_button, sound_button, title_button, quit_button])
	continue_button.pressed.connect(close)
	sound_button.pressed.connect(_open_volume)
	volume.closed.connect(_on_volume_closed)
	title_button.pressed.connect(_on_title_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	# Jogo já pausado por outro menu (ex.: o da Âncora de Eco): o Esc é dele.
	var other_menu_open := get_tree().paused and not _open
	if event.is_action_pressed("pause") and not other_menu_open and not volume.visible:
		get_viewport().set_input_as_handled()
		if _open:
			close()
		else:
			open()

## Aberto (a tela pode continuar visível um instante depois de fechar, sumindo).
func is_open() -> bool:
	return _open

func open() -> void:
	_open = true
	root.visible = true
	menu.visible = true
	get_tree().paused = true
	AudioManager.set_paused_mix(true)
	AudioManager.play(&"ui_open")
	_fade_shade(1.0, 0.2)
	UiAnim.enter(title, 14.0)
	UiAnim.enter(menu, UiAnim.RISE, 0.05)
	UiAnim.cascade([continue_button, sound_button, title_button, quit_button], 0.1)
	continue_button.grab_focus()

func close() -> void:
	if not _open:
		return
	_open = false
	AudioManager.play(&"ui_back")
	get_tree().paused = false
	AudioManager.set_paused_mix(false)
	root.get_viewport().gui_release_focus() # durante a saída, nenhum botão pega o Espaço do jogo
	_fade_shade(0.0, UiAnim.OUT_TIME)
	UiAnim.leave(title)
	UiAnim.leave(menu, _hide_root)

func _hide_root() -> void:
	if not _open:
		root.visible = false

func _fade_shade(alpha: float, time: float) -> void:
	if _shade_tween != null:
		_shade_tween.kill()
	if alpha > 0.0:
		shade.modulate.a = 0.0
	_shade_tween = create_tween()
	_shade_tween.tween_property(shade, "modulate:a", alpha, time)

func _open_volume() -> void:
	menu.visible = false
	volume.open()
	UiAnim.enter(volume, 14.0, 0.0, 0.2)

func _on_volume_closed() -> void:
	menu.visible = true
	UiAnim.enter(menu, 14.0, 0.0, 0.2)
	sound_button.grab_focus()

## O jogo salva antes: ao continuar, você volta no último altar com o eco que tinha.
func _on_title_pressed() -> void:
	GameManager.save_progress()
	get_tree().paused = false
	AudioManager.set_paused_mix(false, 0.0)
	get_tree().change_scene_to_file(TITLE_SCENE)

func _on_quit_pressed() -> void:
	GameManager.save_progress()
	get_tree().quit()
