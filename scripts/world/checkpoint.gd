extends Area2D
class_name Checkpoint

## Âncora de Eco (o "checkpoint"). Com o player perto, aperte "interact" (tecla E) para descansar:
## vida, stamina, mana e âmbar cheios, vira o ponto de renascimento e os inimigos da fase
## voltam à vida. Depois abre o menu da Âncora (RestMenu, grupo "rest_menu"): subir de nível
## e, no futuro, trocar a build. rest() sozinho só descansa, sem abrir o menu.
## Nós: SpawnPoint (Marker2D, onde o player renasce), Prompt (placa + tecla + texto),
## Visual (Altar e Flame, a chama de eco animada), FlashTimer.

signal rested_here

const REST_VFX: PackedScene = preload("res://scenes/vfx/vfx_descanso.tscn")

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var prompt: Node2D = $Prompt
@onready var visual: Node2D = $Visual
@onready var flame: SpriteVfx = $Visual/Flame
@onready var flash_timer: Timer = $FlashTimer

var is_lit: bool = false
var _player: Player = null

func _ready() -> void:
	prompt.visible = false
	flame.visible = false # só aparece depois do primeiro descanso
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	flash_timer.timeout.connect(_on_flash_timeout)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _player.is_dead:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		rest()
		get_tree().call_group("rest_menu", "open", _player)

func rest() -> void:
	if _player == null:
		return
	GameManager.rest_at(_player, spawn_point.global_position, self)
	light()
	visual.modulate = Color(1.6, 1.6, 1.6, 1.0) # clarão do descanso
	flash_timer.start()
	_spawn_rest_vfx()
	rested_here.emit()

## Acende a chama sem clarão nem efeito (usado também ao carregar o save).
func light() -> void:
	is_lit = true
	flame.visible = true

func _spawn_rest_vfx() -> void:
	var vfx := REST_VFX.instantiate() as Node2D
	vfx.position = Vector2(0, -26)
	add_child(vfx)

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
