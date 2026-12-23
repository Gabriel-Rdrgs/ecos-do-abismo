extends Area2D
class_name ScrollPickup

## Pergaminho no chão (lojas_santuario.md, seção 4): ao tocar, marca `flag_id` na história (vai no
## save) e mostra o letreiro. Quem reage à marca: a loja da Elowen (o Dardo Errante passa a aparecer,
## ShopItem.required_flag) e a própria Elowen, que comenta na próxima conversa (TalkingNpc.reaction_flags).
## Pega uma vez só (some da sala, como as Memórias). Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow.

const ART_HEIGHT: float = 30.0
const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")

@export var flag_id: String = "pergaminho_dardo_errante"
@export var title: String = "Pergaminho Selado"
@export var subtitle: String = "Leve para a Sábia Elowen"
## Outro desenho no lugar do pergaminho (ex.: o diapasão da Marta). Vazio = o da cena.
@export var art: Texture2D
@export var bob_height: float = 3.0
@export var bob_time: float = 1.4

@onready var visual: Node2D = $Visual

func _ready() -> void:
	if GameManager.has_flag(flag_id):
		queue_free() # já pego (também se o pergaminho mudou de sala: saves de quando ele ficava na Fenda)
		return
	if art != null:
		($Visual/Sprite2D as Sprite2D).texture = art
		($Visual/Sprite2D as Sprite2D).scale = Vector2.ONE * ART_HEIGHT / art.get_height()
	body_entered.connect(_on_body_entered)
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(visual, "position:y", -bob_height, bob_time)
	tween.tween_property(visual, "position:y", 0.0, bob_time)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	GameManager.set_flag(flag_id)
	GameManager.register_collected(self, body as Player)
	set_deferred("monitoring", false)
	var seq := ItemGetSequence.play(self, visual, body, Color(0.95, 0.85, 0.6), PICKUP_VFX)
	seq.finished.connect(_on_absorbed)
	hide()

func _on_absorbed() -> void:
	get_tree().call_group("rest_menu", "show_banner", title, subtitle)
	queue_free()
