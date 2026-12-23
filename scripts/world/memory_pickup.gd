extends Area2D
class_name MemoryPickup

## Memória perdida no mundo (GDD 7.5): ao tocar, o Eco-Vagante aprende uma magia/relíquia
## (memory_id) ou, com memory_id vazio, ganha um Fragmento de Memória (+1 espaço).
## Não equipa sozinha: isso é feito no menu da Âncora de Eco. Pega uma vez só (vai no save).
## Arte: redemoinho de luz em loop (vfx_memoria_perdida), tingido pelo tipo.
## A coleta tem cerimônia (ItemGetSequence) e depois o letreiro.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const TINT_SPELL: Color = Color(1.0, 1.0, 1.0)
const TINT_RELIC: Color = Color(1.35, 1.15, 0.8)
const TINT_FRAGMENT: Color = Color(1.35, 1.35, 1.35)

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
		title = Lang.t("Fragmento de Memória")
		subtitle = Lang.t("+1 espaço de memória")
	else:
		player.memories.learn(memory_id)
		title = Lang.t("Nova memória: %s") % Lang.t(MemoryCatalog.find(memory_id).display_name)
		subtitle = Lang.t("Equipe numa Âncora de Eco")
	GameManager.register_collected(self, player)
	set_deferred("monitoring", false)
	var seq := ItemGetSequence.play(self, visual, player, Color(0.55, 1.0, 0.95), PICKUP_VFX)
	seq.finished.connect(_on_absorbed.bind(title, subtitle))
	hide()

## A memória entrou no player: letreiro.
func _on_absorbed(title: String, subtitle: String) -> void:
	get_tree().call_group("rest_menu", "show_banner", title, subtitle)
	queue_free()
