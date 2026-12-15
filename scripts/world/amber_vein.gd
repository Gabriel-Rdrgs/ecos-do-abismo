extends Area2D
class_name AmberVein

## Veio de Âmbar (GDD 7.4): pedaço de colosso com âmbar escorrendo. Ao tocar, o player pega um
## **Âmbar de Colosso** (PlayerAmber.raw), sem pausar o jogo: o âmbar dá um pulinho, brilha e voa
## para o player (coleta comum de item) e aparece o letreiro. A lasca a mais só vem quando ele é
## **queimado numa Âncora de Eco** (botão no menu da Âncora, efeito AmberOffering).
## Raro: um por nível. Cada veio só pode ser pego uma vez: o GameManager guarda no save quais já
## foram coletados e os apaga da fase ao continuar o jogo.
## Nós: Visual (flutua), Visual/Sprite2D, Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura_ambar.tscn")

@export var bob_height: float = 4.0
@export var bob_time: float = 1.2
## Pulinho antes de voar para o player e o tempo do voo.
@export var pop_time: float = 0.14
@export var fly_time: float = 0.22

@onready var visual: Node2D = $Visual

var _bob: Tween

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_bob = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_bob.tween_property(visual, "position:y", -bob_height, bob_time)
	_bob.tween_property(visual, "position:y", 0.0, bob_time)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	player.amber.add_raw()
	GameManager.register_collected(self, player) # salva já com o âmbar na bolsa
	_bob.kill()
	AudioManager.play(&"pickup", global_position)
	var tween := create_tween()
	tween.tween_property(visual, "position:y", visual.position.y - 14.0, pop_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(visual, "scale", Vector2.ONE * 1.4, pop_time)
	tween.parallel().tween_property(visual, "modulate", Color(1.8, 1.5, 1.1), pop_time)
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
	get_tree().call_group("rest_menu", "show_banner", "Âmbar de Colosso",
		"Queime numa Âncora de Eco: +1 Lasca de Âmbar")
	queue_free()
