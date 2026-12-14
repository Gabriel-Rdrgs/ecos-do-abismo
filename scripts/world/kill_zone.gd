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

## Desenha a névoa e as brasas nos buracos que dão aqui (AbyssHaze). Desligue para um abismo sem aviso.
@export var show_haze: bool = true

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if show_haze:
		_add_haze.call_deferred()

func _add_haze() -> void:
	var terrain := get_parent().get_node_or_null("Terrain") as TileMapLayer
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if terrain == null or shape == null or not shape.shape is RectangleShape2D:
		return
	var size := (shape.shape as RectangleShape2D).size * shape.global_scale
	var center := shape.global_position
	var haze := AbyssHaze.new()
	haze.name = "AbyssHaze"
	get_parent().add_child(haze)
	haze.setup(terrain, center.y - size.y / 2.0, center.y + size.y / 2.0, center.x - size.x / 2.0, center.x + size.x / 2.0)

func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	if lethal:
		player.kill()
	else:
		player.hazard.hit(CombatCalculator.calculate_hazard_damage(player.max_hp, damage_ratio, min_damage))
