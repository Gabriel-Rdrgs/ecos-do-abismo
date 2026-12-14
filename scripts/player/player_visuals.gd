extends Node

## Visual do player: escuta os sinais do Player e toca as animações.
## Não decide nada de jogabilidade — só mostra o estado que o player.gd calculou.

const CORPSE_SCENE: PackedScene = preload("res://scenes/player/player_corpse.tscn")
const SLASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_slash.tscn")
const DASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_dash.tscn")
const HEAL_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura.tscn")
## Brilho âmbar enquanto bebe o frasco.
const DRINK_TINT := Color(1.25, 1.1, 0.85)

## Onde o corte aparece, relativo ao player olhando para a direita (mesma altura da hitbox).
const SLASH_OFFSET := Vector2(30, -8)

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
	Player.State.HEAL: &"idle", # provisório até existir a arte de beber o frasco
}

@onready var player: Player = get_parent() as Player
@onready var sprite: Sprite2D = player.get_node("Sprite2D")
@onready var animation_player: AnimationPlayer = player.get_node("AnimationPlayer")
@onready var blink_timer: Timer = $BlinkTimer

func _ready() -> void:
	player.state_changed.connect(_on_state_changed)
	player.facing_changed.connect(_on_facing_changed)
	player.get_node("Defense").invulnerability_changed.connect(_on_invulnerability_changed)
	blink_timer.timeout.connect(_on_blink_timer_timeout)
	# get_node e não player.flask: este _ready roda antes do _ready (e dos @onready) do player
	var flask := player.get_node("Flask") as PlayerFlask
	flask.drink_started.connect(_on_drink_started)
	flask.drink_finished.connect(_on_drink_finished)
	flask.drink_interrupted.connect(_on_drink_interrupted)
	_on_facing_changed(player.facing_direction)

func _on_state_changed(_previous: Player.State, current: Player.State) -> void:
	if current == Player.State.DEAD:
		_spawn_corpse()
		return
	animation_player.play(ANIMATION_BY_STATE[current])

	match current:
		Player.State.ATTACK:
			_spawn_slash()
		Player.State.DASH:
			_spawn_dash_trail()

func _on_drink_started() -> void:
	sprite.self_modulate = DRINK_TINT

func _on_drink_finished(_healed: int) -> void:
	sprite.self_modulate = Color(1, 1, 1)
	var vfx := HEAL_VFX.instantiate() as Node2D
	vfx.position = Vector2(0, 4) # centro do corpo
	player.add_child(vfx) # acompanha o player

func _on_drink_interrupted() -> void:
	sprite.self_modulate = Color(1, 1, 1)

func _on_facing_changed(direction: int) -> void:
	sprite.flip_h = direction < 0

## Pisca enquanto o player está invulnerável depois de levar dano.
func _on_invulnerability_changed(active: bool) -> void:
	if active:
		blink_timer.start()
	else:
		blink_timer.stop()
		sprite.modulate.a = 1.0

func _on_blink_timer_timeout() -> void:
	sprite.modulate.a = 0.35 if sprite.modulate.a > 0.5 else 1.0

## O corte acompanha o player (é filho dele) e dura só ~0,17 s.
## A arte foi desenhada com a curva para a esquerda, por isso espelha ao olhar para a direita.
func _spawn_slash() -> void:
	var slash := SLASH_VFX.instantiate() as Sprite2D
	slash.position = Vector2(SLASH_OFFSET.x * player.facing_direction, SLASH_OFFSET.y)
	slash.flip_h = player.facing_direction > 0
	player.add_child(slash)

## O rastro fica no mundo, onde o dash começou (atrás do player).
func _spawn_dash_trail() -> void:
	var trail := DASH_VFX.instantiate() as Sprite2D
	trail.global_position = player.global_position
	trail.flip_h = player.facing_direction < 0
	player.get_tree().current_scene.add_child(trail)

## O player some e vai para o spawn na hora da morte (ver player.gd/move_to_spawn).
## A animação de morte roda num "corpo" separado que fica no lugar e some sozinho.
func _spawn_corpse() -> void:
	var corpse := CORPSE_SCENE.instantiate() as Node2D
	corpse.global_position = player.global_position
	corpse.get_node("Sprite2D").flip_h = sprite.flip_h
	player.get_tree().current_scene.add_child(corpse)
