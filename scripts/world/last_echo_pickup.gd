extends Area2D
class_name LastEchoPickup

## Último Eco (LastEchoes): o que ficou de um Vagante que parou aqui, um vulto teal ajoelhado que respira.
## Ao tocar: ele se levanta, se desfaz em luz e a luz vai para o player: +10 de vida máxima, letreiro e a frase dele
## (LastEchoWords). O jogo não pausa. Pega uma vez só (vai no save).
## Origem: 23 px acima do chão. Nós: Visual/Sprite2D (folha do player, quadros de descanso), Visual/Glow (partículas).

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const KNEEL_FRAMES: Array[int] = [52, 53]
const STAND_FRAMES: Array[int] = [51, 50, 49, 48]
const TINT := Color(0.45, 1.15, 1.1, 0.62)

## Qual Vagante (LastEchoes.ALL).
@export var echo_id: String = ""
@export_enum("Esquerda:-1", "Direita:1") var facing: int = 1
@export var breath_time: float = 1.3
@export var stand_time: float = 0.6
@export var fly_time: float = 0.35

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite2D

var _breath: Tween

func _ready() -> void:
	sprite.flip_h = facing < 0
	sprite.modulate = TINT
	body_entered.connect(_on_body_entered)
	_breath = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_breath.tween_callback(sprite.set_frame.bind(KNEEL_FRAMES[0]))
	_breath.tween_property(sprite, "modulate:a", TINT.a * 0.65, breath_time)
	_breath.tween_callback(sprite.set_frame.bind(KNEEL_FRAMES[1]))
	_breath.tween_property(sprite, "modulate:a", TINT.a, breath_time)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	player.add_last_echo(echo_id)
	GameManager.register_collected(self, player)
	_breath.kill()
	AudioManager.play(&"item_get")
	var tween := create_tween()
	for frame in STAND_FRAMES:
		tween.tween_callback(sprite.set_frame.bind(frame))
		tween.tween_interval(stand_time / STAND_FRAMES.size())
	tween.tween_property(sprite, "modulate", Color(1.6, 2.2, 2.1, 0.9), 0.2)
	tween.tween_callback(_spawn_vfx.bind(visual))
	tween.tween_method(_fly_to.bind(player, visual.global_position), 0.0, 1.0, fly_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(visual, "scale", Vector2(0.25, 0.25), fly_time)
	tween.parallel().tween_property(sprite, "modulate:a", 0.25, fly_time)
	tween.tween_callback(_on_absorbed.bind(player))

## Voa até o player (que pode estar andando: o destino é atualizado a cada passo).
func _fly_to(t: float, player: Player, from: Vector2) -> void:
	if is_instance_valid(player):
		visual.global_position = from.lerp(player.global_position, t)

func _spawn_vfx(at: Node2D) -> void:
	var fx := PICKUP_VFX.instantiate() as Node2D
	get_parent().add_child(fx)
	fx.global_position = at.global_position

func _on_absorbed(player: Player) -> void:
	if is_instance_valid(player):
		_spawn_vfx(player)
		GameFeel.shake(3.0, 0.2)
		AudioManager.play(&"eco_recover")
		get_tree().call_group("rest_menu", "show_banner", "Último Eco", "+%d de vida máxima" % PlayerStats.HP_PER_ECHO)
		LastEchoWords.show_for(player, echo_id)
	queue_free()
