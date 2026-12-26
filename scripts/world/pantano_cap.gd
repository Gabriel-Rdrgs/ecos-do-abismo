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

func _on_pogo_hit(_amount: int, _source: Vector2) -> void:
	AudioManager.play(&"pantano_cap", global_position)
	if _bounce_tween != null:
		_bounce_tween.kill()
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(1.22, 0.72), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(0.92, 1.12), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bounce_tween.tween_property(_sprite, "scale", _base_scale * Vector2(_breath_scale, _breath_scale), 0.12).set_trans(Tween.TRANS_SINE)
