extends Area2D
class_name FlaskShard

## Fragmento de Frasco: ao tocar, o player ganha +1 frasco de cura máximo, para sempre.
## Cada fragmento só pode ser pego uma vez: o GameManager guarda no save quais já foram
## coletados e os apaga da fase ao continuar o jogo.
## Nós: Visual (flutua), Sparkles (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura.tscn")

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
	player.flask.add_upgrade()
	GameManager.register_collected(self, player)
	var vfx := PICKUP_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
	queue_free()
