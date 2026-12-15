extends CanvasLayer
class_name InventoryScreen

## Tela do inventário: abre com a ação "inventory" (Select no controle; Tab ou I no teclado).
## Pausa o jogo e abafa o som, como o menu de pausa (Start/Esc), que agora só tem
## Continuar / Som / Voltar ao título / Sair. No futuro o mapa também abre por aqui.
## Select de novo, Esc/B ou "Voltar" fecham. Não abre por cima de outro menu (jogo já pausado).
## Nós: Shade (fundo escuro) e Inventory (InventoryPanel, que monta a lista e o detalhe).
## Fica dentro da cena do PauseMenu, então toda sala que tem o menu de pausa também tem o inventário.

@onready var shade: ColorRect = $Shade
@onready var inventory: InventoryPanel = $Inventory

func _ready() -> void:
	shade.visible = false
	inventory.closed.connect(_on_inventory_closed)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("inventory"):
		return
	if is_open():
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		inventory.close()
	elif not get_tree().paused:
		var player := get_tree().current_scene.get_node_or_null("Player") as Player
		if player == null or player.is_dead:
			return
		get_viewport().set_input_as_handled()
		open(player)

func is_open() -> bool:
	return inventory.visible

func open(player: Player) -> void:
	shade.visible = true
	get_tree().paused = true
	AudioManager.set_paused_mix(true)
	AudioManager.play(&"ui_open")
	inventory.open(player)

func _on_inventory_closed() -> void:
	shade.visible = false
	get_tree().paused = false
	AudioManager.set_paused_mix(false)
