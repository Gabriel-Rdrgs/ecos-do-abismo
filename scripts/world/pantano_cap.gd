extends Node2D
class_name PantanoCap

## Chapéu de cogumelo sobre o lodo (layout_pantano.md, 2.2 e 5 M6; letra `O` no mapa): aceita pogo com qualquer arma
## (grupo `pogo_obstacle`, sem colisão de chão) e incha/murcha suavemente no ritmo da respiração do Pântano.
## Origem: centro do pé do chapéu (na linha do lodo/chão da célula).

const TILE := 32.0
const ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_chapeu.png")

@export_range(1, 6) var width_tiles: int = 2

var _sprite: Sprite2D
var _base_scale := Vector2(0.5, 0.5)
var _breath_scale := 1.0
var _bounce_tween: Tween

func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = ART
	_sprite.scale = _base_scale
	# pé do caule na origem (0, 0), chapéu subindo ~48 px
	_sprite.offset = Vector2(0.0, -ART.get_height() / 2.0)
	add_child(_sprite)

	var hurt := Area2D.new()
	hurt.name = "PogoBox"
	hurt.set_script(load("res://scripts/systems/hurt_box.gd"))
	hurt.collision_layer = 8
	hurt.collision_mask = 2
	hurt.add_to_group(&"pogo_obstacle")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width_tiles * TILE - 4.0, 26.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -34.0)
	hurt.add_child(shape)
	add_child(hurt)
	hurt.hurt.connect(_on_pogo_hit)
	_connect_breath.call_deferred()

func _connect_breath() -> void:
	var breath := PantanoBreath.of(self)
	if breath == null:
		return
	breath.phase_changed.connect(_on_phase_changed)

func _on_phase_changed(phase: PantanoBreath.Phase) -> void:
	var target := 1.08 if phase == PantanoBreath.Phase.INHALE else (1.04 if phase == PantanoBreath.Phase.EXHALE else 1.0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_set_breath_scale, _breath_scale, target, 0.5)

func _set_breath_scale(v: float) -> void:
	_breath_scale = v
	if _bounce_tween == null or not _bounce_tween.is_running():
		_sprite.scale = _base_scale * Vector2(v, v)

## Velocidade vertical do super-quique no chapéu (mais alto que o pogo comum, estilo cogumelos elásticos).
func pogo_bounce_velocity() -> float:
	return -490.0

## Devolve 100% da stamina do golpe ao quicar no chapéu para manter o fluxo divertido.
func pogo_stamina_refund() -> float:
	return 1.0

func _on_pogo_hit(_amount: int, _source: Vector2) -> void:
	AudioManager.play(&"pantano_cap", global_position)
	_spawn_spores()
	if _bounce_tween != null:
		_bounce_tween.kill()
	_sprite.modulate = Color(1.22, 1.32, 1.08, 1.0)
	_bounce_tween = create_tween()
	_bounce_tween.set_parallel(true)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(1.28, 0.66), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "modulate", Color.WHITE, 0.22)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(0.88, 1.18), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(_breath_scale, _breath_scale), 0.14).set_trans(Tween.TRANS_SINE)

func _spawn_spores() -> void:
	var burst := CPUParticles2D.new()
	burst.emitting = true
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.amount = 14
	burst.lifetime = 0.55
	burst.position = Vector2(0.0, -34.0)
	burst.direction = Vector2(0.0, -1.0)
	burst.spread = 72.0
	burst.initial_velocity_min = 45.0
	burst.initial_velocity_max = 120.0
	burst.gravity = Vector2(0.0, 90.0)
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 4.0
	burst.color = Color(0.84, 0.92, 0.56, 0.85)
	add_child(burst)
	get_tree().create_timer(0.7).timeout.connect(func() -> void: if is_instance_valid(burst): burst.queue_free())
