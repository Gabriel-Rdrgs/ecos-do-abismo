extends Area2D
class_name VilaCaixa17

## Caixa 17 no Porão do Coletor (V4): guarda o Cavalinho de Madeira do arco da Dália.
## Antes de ouvir o pedido dela (marca "vila_dalia_pedido"), a caixa é só cenário (sem prompt).
## Depois do pedido e antes de pegar ("dalia_cavalinho_pego"), mostra "Pegar" e entrega o item (KEY por marca).
## Layer 0 / Mask 1: só detecta o player.

const REQUIRED_FLAG := "vila_dalia_pedido"
const COLLECTED_FLAG := "dalia_cavalinho_pego"
const EMPTY_TEX := preload("res://assets/sprites/world/vila/caixa_17_vazia.png")

@export var box_sprite: NodePath
@export var empty_texture: Texture2D = EMPTY_TEX

@onready var prompt: WorldPrompt = $Prompt

var _player: Player = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_sync_visual()

func _sync_visual() -> void:
	if not GameManager.has_flag(COLLECTED_FLAG) or empty_texture == null:
		return
	var spr := get_node_or_null(box_sprite) as Sprite2D
	if spr != null:
		spr.texture = empty_texture

func can_take() -> bool:
	return GameManager.has_flag(REQUIRED_FLAG) and not GameManager.has_flag(COLLECTED_FLAG)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not can_take() or not _player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		take()

## Pega o Cavalinho de Madeira (também usado pelos testes).
func take() -> bool:
	if not can_take():
		return false
	GameManager.set_flag(COLLECTED_FLAG)
	_sync_visual()
	prompt.hide()
	var menu := get_tree().get_first_node_in_group("rest_menu")
	if menu != null and menu.has_method("show_banner"):
		menu.call("show_banner", "Cavalinho de Madeira", "Da caixa 17. A Dália mora no número 17, na rua das casas.")
	GameManager.save_progress()
	return true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		if can_take():
			prompt.show_text("Pegar", true)

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.hide()
