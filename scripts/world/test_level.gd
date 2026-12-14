extends Node2D

@onready var player: Player = $Player
@onready var hud: Hud = $HUD
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var camera: GameCamera = $GameCamera

func _ready() -> void:
	hud.connect_to_player(player)
	# antes da câmera: ao continuar um save, o player já vai para o altar
	GameManager.begin_level(self, player, player_spawn.global_position)
	# cena de teste: Dash liberado para testar à vontade (depois do save, que poderia apagar)
	player.abilities.unlock(PlayerAbilities.DASH)
	camera.follow(player)
