extends Node2D
class_name Room

## Script padrão de uma sala (as Ruínas são várias salas ligadas por RoomExit/RoomEntry).
## Liga a HUD ao player, registra a sala no GameManager (que põe o player na entrada,
## na Âncora ou no PlayerSpawn) e só então manda a câmera seguir.
## Nós obrigatórios: Player, HUD, PlayerSpawn (Marker2D), GameCamera.

## Som de fundo da sala (ids em AudioManager.AMBIENCE). Salas vizinhas com o mesmo id
## continuam o mesmo laço, sem recomeçar.
@export var ambience: StringName = &"ruinas"

@onready var player: Player = $Player
@onready var hud: Hud = $HUD
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var camera: GameCamera = $GameCamera

func _ready() -> void:
	hud.connect_to_player(player)
	# antes da câmera: o GameManager pode mover o player (entrada, Âncora do save)
	GameManager.begin_level(self, player, player_spawn.global_position)
	camera.follow(player)
	AudioManager.play_ambience(ambience)
