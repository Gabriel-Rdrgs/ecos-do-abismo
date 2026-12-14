extends Area2D
class_name KillZone

## Fundo de abismo. Decisão de 14/12: o abismo NÃO mata — tira vida (como os espinhos) e devolve
## o player ao último chão seguro (PlayerHazard). Com pouca vida, a queda ainda mata.
## Para uma armadilha letal de verdade (ex.: fim de um chefe), ligue `lethal`.
## Layer 0 / Mask 1: só detecta o player.

@export var lethal: bool = false
## Fração da vida máxima que a queda tira e o mínimo (os mesmos números dos espinhos).
@export var damage_ratio: float = 0.25
@export var min_damage: int = 30

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	if lethal:
		player.kill()
	else:
		player.hazard.hit(CombatCalculator.calculate_hazard_damage(player.max_hp, damage_ratio, min_damage))
