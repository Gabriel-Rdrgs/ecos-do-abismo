extends Node2D
class_name PantanoCap

## Chapéu de cogumelo sobre o lodo (layout_pantano.md, 2.2 e 5 M6; letra `O` no mapa): aceita pogo com qualquer arma
## (grupo `pogo_obstacle`, sem colisão de chão) e incha/murcha suavemente no ritmo da respiração do Pântano.
## Origem: centro do pé do chapéu (na linha do lodo/chão da célula).

const TILE := 32.0
const ART: Texture2D = preload("res://assets/sprites/world/pantano/pantano_chapeu.png")
const STALK_FALLBACK: Texture2D = preload("res://assets/sprites/world/pantano/pantano_gaiola_raiz.png")
const STALK_CUSTOM_PATH := "res://assets/sprites/world/pantano/pantano_chapeu_caule.png"

@export_range(1, 6) var width_tiles: int = 2
## Ponto local (relativo à origem do chapéu) onde o caule se prende na parede ou no chão firme.
@export var stem_anchor: Vector2 = Vector2.ZERO
## Normal da superfície onde o caule nasce (UP = chão, LEFT/RIGHT = parede).
@export var stem_normal: Vector2 = Vector2.UP

var _sprite: Sprite2D
var _stalk: Line2D
var _base_scale := Vector2(0.5, 0.5)
var _breath_scale := 1.0
var _bounce_tween: Tween
var _flex: float = 0.0

func _ready() -> void:
	if stem_anchor.length_squared() > 4.0:
		_stalk = Line2D.new()
		_stalk.name = "Caule"
		# z_index 0 (mesmo nível do chapéu, adicionado antes do Sprite): fica SEMPRE atrás do chapéu
		# e SEMPRE na frente do parallax/DecorBack, nunca sumindo quando a câmera sobe/desce.
		_stalk.z_index = 0
		_stalk.antialiased = true
		_stalk.joint_mode = Line2D.LINE_JOINT_ROUND
		_stalk.begin_cap_mode = Line2D.LINE_CAP_NONE
		_stalk.end_cap_mode = Line2D.LINE_CAP_NONE
		var has_custom := ResourceLoader.exists(STALK_CUSTOM_PATH)
		_stalk.texture = load(STALK_CUSTOM_PATH) if has_custom else STALK_FALLBACK
		_stalk.texture_mode = Line2D.LINE_TEXTURE_TILE
		_stalk.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_stalk.default_color = Color.WHITE if has_custom else Color(1.05, 0.98, 0.84, 1.0)
		_stalk.width = 22.0
		var wcurve := Curve.new()
		wcurve.add_point(Vector2(0.0, 0.78))
		wcurve.add_point(Vector2(0.65, 0.92))
		wcurve.add_point(Vector2(1.0, 1.18))
		_stalk.width_curve = wcurve
		add_child(_stalk)
		_update_stalk_points()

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
	if _stalk != null:
		_bounce_tween.tween_method(_set_flex, 0.0, 1.0, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(0.88, 1.18), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _stalk != null:
		_bounce_tween.parallel().tween_method(_set_flex, 1.0, -0.35, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.chain().tween_property(_sprite, "scale", _base_scale * Vector2(_breath_scale, _breath_scale), 0.14).set_trans(Tween.TRANS_SINE)
	if _stalk != null:
		_bounce_tween.parallel().tween_method(_set_flex, -0.35, 0.0, 0.14).set_trans(Tween.TRANS_SINE)

func _set_flex(v: float) -> void:
	_flex = v
	_update_stalk_points()

## Atualiza os pontos Bézier do caule texturizado (Line2D), saindo verticalmente de trás do colarinho do chapéu até a parede/chão firme.
func _update_stalk_points() -> void:
	if _stalk == null:
		return
	var p0 := Vector2(0.0, -16.0)
	var p3 := stem_anchor
	var dist := p0.distance_to(p3)
	if dist < 4.0:
		_stalk.clear_points()
		return
	var n := stem_normal.normalized() if stem_normal.length_squared() > 0.01 else Vector2.UP
	var handle := clampf(dist * 0.42, 24.0, 85.0)
	# Sai estritamente na vertical para continuar o caule pintado de pantano_chapeu.png sem costura
	var p1 := p0 + Vector2(0.0, handle + _flex * 6.0)
	var p2 := p3 + n * minf(dist * 0.40, 80.0) + Vector2(0.0, _flex * 4.0)

	const SEGS := 16
	var pts := PackedVector2Array()
	for i in range(SEGS + 1):
		var t := float(i) / float(SEGS)
		var u := 1.0 - t
		pts.append((u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3)
	_stalk.points = pts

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
