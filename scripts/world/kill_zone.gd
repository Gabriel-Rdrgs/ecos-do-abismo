extends Area2D
class_name KillZone

## Zona de morte instantânea (fundo de buracos, abismos).
## Layer 0 / Mask 1: só detecta o player.

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).kill()
