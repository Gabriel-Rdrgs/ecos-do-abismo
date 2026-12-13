extends Node

## Visual do player: escuta os sinais do Player e toca as animações.
## Não decide nada de jogabilidade — só mostra o estado que o player.gd calculou.

const CORPSE_SCENE: PackedScene = preload("res://scenes/player/player_corpse.tscn")

## Estado do player -> nome da animação no AnimationPlayer.
const ANIMATION_BY_STATE: Dictionary = {
	Player.State.IDLE: &"idle",
	Player.State.RUN: &"run",
	Player.State.JUMP: &"jump",
	Player.State.FALL: &"fall",
	Player.State.ATTACK: &"attack",
	Player.State.DASH: &"dash",
	Player.State.CAST: &"cast",
	Player.State.HURT: &"hurt",
}

@onready var player: Player = get_parent() as Player
@onready var sprite: Sprite2D = player.get_node("Sprite2D")
@onready var animation_player: AnimationPlayer = player.get_node("AnimationPlayer")

func _ready() -> void:
	player.state_changed.connect(_on_state_changed)
	player.facing_changed.connect(_on_facing_changed)
	_on_facing_changed(player.facing_direction)

func _on_state_changed(_previous: Player.State, current: Player.State) -> void:
	if current == Player.State.DEAD:
		_spawn_corpse()
		return
	animation_player.play(ANIMATION_BY_STATE[current])

func _on_facing_changed(direction: int) -> void:
	sprite.flip_h = direction < 0

## O player some e vai para o spawn na hora da morte (ver player.gd/move_to_spawn).
## A animação de morte roda num "corpo" separado que fica no lugar e some sozinho.
func _spawn_corpse() -> void:
	var corpse := CORPSE_SCENE.instantiate() as Node2D
	corpse.global_position = player.global_position
	corpse.get_node("Sprite2D").flip_h = sprite.flip_h
	player.get_tree().current_scene.add_child(corpse)
