extends Area2D
class_name AmberVein

## Veio de Âmbar (GDD 7.4): pedaço de colosso com âmbar escorrendo. Ao tocar, o player ganha
## +1 Lasca de Âmbar máxima, para sempre. Cada veio só pode ser pego uma vez: o GameManager
## guarda no save quais já foram coletados e os apaga da fase ao continuar o jogo.
## Item raro (um por nível): a coleta tem cerimônia (ItemGetSequence: o jogo pausa, o âmbar sobe,
## brilha e entra no player) e depois o letreiro.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura_ambar.tscn")
const GLOW: Color = Color(1.0, 0.62, 0.2)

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
	var seq := ItemGetSequence.play(self, visual, player, GLOW, PICKUP_VFX)
	seq.finished.connect(_on_absorbed.bind(player))
	hide()

## O âmbar entrou no player: +1 lasca máxima e o letreiro.
func _on_absorbed(player: Player) -> void:
	if is_instance_valid(player):
		player.amber.add_upgrade()
		GameManager.register_collected(self, player) # salva já com a lasca nova
	get_tree().call_group("rest_menu", "show_banner", "Veio de Âmbar", "+1 Lasca de Âmbar: mais uma cura (Q)")
	queue_free()
