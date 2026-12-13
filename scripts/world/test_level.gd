extends Node2D

@onready var player: Player = $Player
@onready var hud: Hud = $HUD
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var camera: GameCamera = $GameCamera

func _ready() -> void:
	hud.connect_to_player(player)
	camera.follow(player)
	GameManager.set_respawn_point(player_spawn.global_position)
