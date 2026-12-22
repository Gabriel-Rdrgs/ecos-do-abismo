extends Area2D
class_name ShellShardPickup

## Estilhaço de Casca (diretrizes HK, seção 9.2): cada 4 fecham uma casca, +40 de vida máxima.
## Pega uma vez só (vai no save). Coleta: ItemGetSequence (o jogo para por um instante) e depois a
## ShellShardCeremony (os quatro pedaços acendendo em volta do player; o quarto fecha a casca).
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var bob_height: float = 4.0
@export var bob_time: float = 1.2

@onready var visual: Node2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(visual, "position:y", -bob_height, bob_time)
	tween.tween_property(visual, "position:y", 0.0, bob_time)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	player.add_shell_shard()
	GameManager.register_collected(self, player)
	var seq := ItemGetSequence.play(self, visual, player, ShellShardCeremony.COLOR, PICKUP_VFX)
	seq.finished.connect(_on_absorbed.bind(player))
	hide()

func _on_absorbed(player: Player) -> void:
	if is_instance_valid(player):
		ShellShardCeremony.play(player)
	queue_free()
