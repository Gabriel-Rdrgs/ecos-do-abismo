extends Area2D
class_name MemoryPickup

## Memória perdida no mundo (GDD 7.5): ao tocar, o Eco-Vagante aprende uma magia/relíquia
## (memory_id) ou, com memory_id vazio, ganha um Fragmento de Memória (+1 espaço).
## Não equipa sozinha: isso é feito no menu da Âncora de Eco. Pega uma vez só (vai no save).
## Arte provisória: o redemoinho do despertar da Âncora, tingido pelo tipo.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const TINT_SPELL: Color = Color(0.8, 1.2, 1.2)
const TINT_RELIC: Color = Color(1.3, 1.05, 0.7)
const TINT_FRAGMENT: Color = Color(1.4, 1.4, 1.4)

## id em data/memories (ex.: "lanca_cristalina"). Vazio = Fragmento de Memória.
@export var memory_id: String = ""
@export var bob_height: float = 4.0
@export var bob_time: float = 1.2

@onready var visual: Node2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	visual.modulate = _tint()
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(visual, "position:y", -bob_height, bob_time)
	tween.tween_property(visual, "position:y", 0.0, bob_time)
	var spin := create_tween().set_loops()
	spin.tween_property($Visual/Sprite2D, "rotation", -TAU, 3.0).from(0.0)

func _tint() -> Color:
	var data := MemoryCatalog.find(memory_id) if memory_id != "" else null
	if data == null:
		return TINT_FRAGMENT
	return TINT_SPELL if data.kind == MemoryData.Kind.SPELL else TINT_RELIC

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	var title: String
	var subtitle: String
	if memory_id == "":
		player.memories.add_slot()
		title = "Fragmento de Memória"
		subtitle = "+1 espaço de memória"
	else:
		player.memories.learn(memory_id)
		title = "Nova memória: %s" % MemoryCatalog.find(memory_id).display_name
		subtitle = "Equipe numa Âncora de Eco"
	GameManager.register_collected(self, player)
	get_tree().call_group("rest_menu", "show_banner", title, subtitle)
	var vfx := PICKUP_VFX.instantiate() as Node2D
	vfx.global_position = global_position
	get_parent().add_child.call_deferred(vfx)
	queue_free()
