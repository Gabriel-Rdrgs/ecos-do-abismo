extends CanvasLayer
class_name PauseMenu

## Menu de pausa: Esc (ação "pause") abre e fecha. Pausa a árvore inteira
## (get_tree().paused); este nó roda mesmo pausado (process_mode = Always).
## Nós: Root/Shade, Root/Title, Root/Menu/{ContinueButton, InventoryButton, SoundButton, TitleButton,
## QuitButton}, Root/Volume (VolumePanel: os controles de volume, abre no lugar do Menu) e
## Root/Inventory (InventoryPanel: itens, habilidades e memórias com lore; tela inteira, esconde o título).
## Com o jogo pausado, o som do jogo fica mais baixo e abafado (AudioManager.set_paused_mix).

const TITLE_SCENE: String = "res://scenes/ui/title_screen.tscn"

@onready var root: Control = $Root
@onready var continue_button: Button = $Root/Menu/ContinueButton
@onready var inventory_button: Button = $Root/Menu/InventoryButton
@onready var sound_button: Button = $Root/Menu/SoundButton
@onready var title_button: Button = $Root/Menu/TitleButton
@onready var menu: Control = $Root/Menu
@onready var volume: VolumePanel = $Root/Volume
@onready var inventory: InventoryPanel = $Root/Inventory
@onready var title_label: Label = $Root/Title
@onready var quit_button: Button = $Root/Menu/QuitButton

func _ready() -> void:
	root.visible = false
	MenuButtons.setup([continue_button, inventory_button, sound_button, title_button, quit_button])
	continue_button.pressed.connect(close)
	inventory_button.pressed.connect(_open_inventory)
	inventory.closed.connect(_on_inventory_closed)
	sound_button.pressed.connect(_open_volume)
	volume.closed.connect(_on_volume_closed)
	title_button.pressed.connect(_on_title_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	# Jogo já pausado por outro menu (ex.: o da Âncora de Eco): o Esc é dele.
	var other_menu_open := get_tree().paused and not root.visible
	if event.is_action_pressed("pause") and not other_menu_open and not volume.visible \
			and not inventory.visible:
		get_viewport().set_input_as_handled()
		if root.visible:
			close()
		else:
			open()

func open() -> void:
	root.visible = true
	menu.visible = true
	title_label.visible = true
	get_tree().paused = true
	AudioManager.set_paused_mix(true)
	AudioManager.play(&"ui_open")
	continue_button.grab_focus()

func close() -> void:
	AudioManager.play(&"ui_back")
	root.visible = false
	get_tree().paused = false
	AudioManager.set_paused_mix(false)

func _open_volume() -> void:
	menu.visible = false
	volume.open()

func _open_inventory() -> void:
	menu.visible = false
	title_label.visible = false
	inventory.open(get_tree().current_scene.get_node_or_null("Player") as Player)

func _on_inventory_closed() -> void:
	menu.visible = true
	title_label.visible = true
	inventory_button.grab_focus()

func _on_volume_closed() -> void:
	menu.visible = true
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
