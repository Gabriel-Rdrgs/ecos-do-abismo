extends Area2D
class_name LastEchoPickup

## Último Eco (LastEchoes): o que ficou de um Vagante que parou aqui, um vulto teal que respira e se ouve de perto.
## Ao tocar: ele percebe, fica de pé virando luz, e a luz vai para o player: +10 de vida máxima, letreiro e a frase
## dele (LastEchoWords). O jogo não pausa. Pega uma vez só (vai no save).
## Origem: 23 px acima do chão. Nós: Visual/Figure (o quadro atual), Visual/Over (o próximo, para trocar sem pulo),
## Visual/Glow (partículas), Presence (o som em laço). Figuras: tools/art/build_last_echoes.py.

enum Pose { STILL, BREATH, NOTICE, STAND }

const PICKUP_VFX: PackedScene = preload("res://scenes/vfx/vfx_eco_impact.tscn")
const PRESENCE: AudioStreamWAV = preload("res://assets/audio/sfx/ia_eco_presenca.wav")

## Qual Vagante (LastEchoes.ALL).
@export var echo_id: String = ""
## Se preenchido, o Último Eco só aparece depois que essa marca existir no save (ex.: cova da M6 após o Rei).
@export var needs_flag: String = ""
@export_enum("Esquerda:-1", "Direita:1") var facing: int = 1
@export var breath_time: float = 1.5
## Do toque até ficar de pé, e quanto fica de pé antes de virar luz.
@export var notice_time: float = 0.35
@export var stand_time: float = 0.45
@export var fly_time: float = 0.4
@export var pose_blend: float = 0.12

@onready var visual: Node2D = $Visual
@onready var figure: Sprite2D = $Visual/Figure
@onready var over: Sprite2D = $Visual/Over
@onready var presence: AudioStreamPlayer2D = $Presence

var _breath: Tween

func _ready() -> void:
	if not needs_flag.is_empty() and not GameManager.has_flag(needs_flag):
		queue_free()
		return
	for sprite: Sprite2D in [figure, over]:
		sprite.texture = LastEchoes.sheet(echo_id)
		sprite.flip_h = facing < 0
	figure.frame = Pose.STILL
	over.frame = Pose.BREATH
	over.modulate.a = 0.0
	body_entered.connect(_on_body_entered)
	_start_presence()
	_breath = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breath.tween_property(over, "modulate:a", 0.85, breath_time)
	_breath.tween_property(over, "modulate:a", 0.0, breath_time)

func _start_presence() -> void:
	var loop := PRESENCE.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	presence.stream = loop
	presence.play()

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	var player := body as Player
	set_deferred("monitoring", false)
	player.add_last_echo(echo_id)
	GameManager.register_collected(self, player)
	_breath.kill()
	AudioManager.play(&"ultimo_eco_levanta")
	create_tween().tween_property(presence, "volume_db", -60.0, notice_time + stand_time)
	var tween := create_tween()
	_to_pose(tween, Pose.NOTICE)
	tween.tween_interval(notice_time - pose_blend)
	_to_pose(tween, Pose.STAND)
	tween.tween_interval(stand_time - pose_blend)
	tween.tween_property(figure, "modulate", Color(1.6, 1.9, 1.9, 0.95), 0.2)
	tween.tween_callback(_spawn_vfx.bind(visual))
	tween.tween_method(_fly_to.bind(player, visual.global_position), 0.0, 1.0, fly_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(visual, "scale", Vector2(0.25, 0.25), fly_time)
	tween.parallel().tween_property(figure, "modulate:a", 0.25, fly_time)
	tween.tween_callback(_on_absorbed.bind(player))

## Troca de quadro: o novo aparece por cima enquanto o antigo some.
func _to_pose(tween: Tween, pose: Pose) -> void:
	tween.tween_callback(func() -> void:
		over.frame = pose
		over.modulate.a = 0.0)
	tween.tween_property(over, "modulate:a", 1.0, pose_blend)
	tween.parallel().tween_property(figure, "modulate:a", 0.0, pose_blend)
	tween.tween_callback(func() -> void:
		figure.frame = pose
		figure.modulate.a = 1.0
		over.modulate.a = 0.0)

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
		AudioManager.play(&"ultimo_eco_absorve")
		get_tree().call_group("rest_menu", "show_banner", "Último Eco", "+%d de vida máxima" % PlayerStats.HP_PER_ECHO)
		LastEchoWords.show_for(player, echo_id)
	queue_free()
