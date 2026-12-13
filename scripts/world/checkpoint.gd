extends Area2D
class_name Checkpoint

## Altar de descanso. Com o player perto, aperte "interact" (tecla E) para descansar:
## HP e stamina cheios, vira o ponto de renascimento e os inimigos da fase voltam à vida.
## Nós: SpawnPoint (Marker2D, onde o player renasce), Prompt (Label), Visual (Node2D com Flame), FlashTimer.

signal rested_here

## Chama apagada (nunca descansou aqui) e acesa.
@export var flame_unlit: Color = Color(0.3, 0.3, 0.32, 0.9)
@export var flame_lit: Color = Color(0.25, 0.9, 0.85, 1.0)

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var prompt: Label = $Prompt
@onready var visual: Node2D = $Visual
@onready var flame: Polygon2D = $Visual/Flame
@onready var flash_timer: Timer = $FlashTimer

var is_lit: bool = false
var _player: Player = null

func _ready() -> void:
	prompt.visible = false
	flame.color = flame_unlit
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	flash_timer.timeout.connect(_on_flash_timeout)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _player.is_dead:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		rest()

func rest() -> void:
	if _player == null:
		return
	GameManager.rest_at(_player, spawn_point.global_position)
	is_lit = true
	flame.color = flame_lit
	visual.modulate = Color(2.0, 2.0, 2.0, 1.0) # clarão do descanso
	flash_timer.start()
	rested_here.emit()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		prompt.visible = false

func _on_flash_timeout() -> void:
	visual.modulate = Color(1, 1, 1, 1)
