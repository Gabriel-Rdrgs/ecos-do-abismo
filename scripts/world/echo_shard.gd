extends Area2D
class_name EchoShard

## Lasca de Eco (ou Lasca Pura) no mundo: o material da Marta (WeaponTuning). Ao tocar, vai para a bolsa (Inventory),
## sem pausar o jogo, e aparece o letreiro. Cada uma só pode ser pega uma vez (GameManager.collected_items).
## - `needs_flag`: só existe depois dessa marca da história (a Lasca Pura espera o chefe opcional cair).
## - `guard_path`: o inimigo que a guarda; quando ele morre com o player na sala, ela aparece `reveal_delay` s depois.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow, RevealTimer.

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const ICONS: Dictionary = {
	"lasca_de_eco": preload("res://assets/ui/objetos/icone_lasca_de_eco.png"),
	"lasca_pura": preload("res://assets/ui/objetos/icone_lasca_pura.png"),
}

@export var item_id: String = "lasca_de_eco"
@export var needs_flag: String = ""
@export var guard_path: NodePath
@export var height: float = 26.0
@export var bob_height: float = 3.0
@export var bob_time: float = 1.3
@export var reveal_delay: float = 1.4
@export var pop_time: float = 0.14
@export var fly_time: float = 0.22

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite2D
@onready var reveal_timer: Timer = $RevealTimer

var _bob: Tween

func _ready() -> void:
	sprite.texture = ICONS[item_id]
	sprite.scale = Vector2.ONE * height / sprite.texture.get_height()
	body_entered.connect(_on_body_entered)
	reveal_timer.timeout.connect(_reveal)
	_bob = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_bob.tween_property(visual, "position:y", -bob_height, bob_time)
	_bob.tween_property(visual, "position:y", 0.0, bob_time)
	var guard := get_node_or_null(guard_path) as EnemyBase
	if guard != null:
		guard.died.connect(reveal_timer.start.bind(reveal_delay))
	if needs_flag != "" and not GameManager.has_flag(needs_flag):
		visible = false
		monitoring = false

func _reveal() -> void:
	visible = true
	monitoring = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.5)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	Inventory.add(item_id)
	GameManager.set_flag(item_id) # a 1ª de cada tipo: a Marta comenta
	GameManager.register_collected(self, player) # salva já com ela na bolsa
	_bob.kill()
	AudioManager.play(&"lasca_pega", global_position)
	var tween := create_tween()
	tween.tween_property(visual, "position:y", visual.position.y - 14.0, pop_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(visual, "scale", Vector2.ONE * 1.4, pop_time)
	tween.tween_method(_fly_to.bind(player, visual.global_position - Vector2(0, 14)), 0.0, 1.0, fly_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(visual, "scale", Vector2.ONE * 0.3, fly_time)
	tween.tween_callback(_on_collected.bind(player))

## Voa até o player (que pode estar andando: o destino é atualizado a cada passo).
func _fly_to(t: float, player: Player, from: Vector2) -> void:
	if is_instance_valid(player):
		visual.global_position = from.lerp(player.global_position, t)

func _on_collected(player: Player) -> void:
	if is_instance_valid(player):
		var vfx := PICKUP_VFX.instantiate() as Node2D
		get_parent().add_child(vfx)
		vfx.global_position = player.global_position
	var knows_marta := GameManager.has_flag("marta_encontro")
	get_tree().call_group("rest_menu", "show_banner", ItemData.find(item_id).display_name,
		"Marta sabe o que fazer com ela" if knows_marta else "Ainda ressoa. Alguém deve saber usar isto")
	queue_free()
