extends Area2D
class_name AbilityPickup

## Habilidade guardada no mundo (ex.: o Dash, na estátua do Colosso Veloz).
## Ao tocar, o Eco-Vagante ganha a habilidade na hora (PlayerAbilities), aparece o letreiro
## e ela vai para o save (pega uma vez só). Visual: o redemoinho da memória, maior e teal.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var ability_id: StringName = PlayerAbilities.DASH
@export var title: String = "Nova habilidade: Dash"
@export var subtitle: String = "Shift: um avanço rápido que cruza vãos e escapa de golpes"
@export var bob_height: float = 5.0
@export var bob_time: float = 1.4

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
	player.abilities.unlock(ability_id)
	GameManager.register_collected(self, player)
	get_tree().call_group("rest_menu", "show_banner", title, subtitle)
	var vfx := PICKUP_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
	queue_free()
