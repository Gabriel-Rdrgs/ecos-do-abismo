extends StaticBody2D
class_name VilaCrumblingSlab

## Laje de pedra rachada da Ponte Partida (V5): ao pisar, treme com poeira e estalo por `shake_time` s,
## desaba no vale de névoa e se recompõe após `respawn_time` s.
## Fica no grupo "hazard" com danger_rect() para que o PlayerHazard nunca salve esta laje como chão seguro.
## A origem é o canto SUPERIOR ESQUERDO da laje (alinhado à grade de 32 px).

const TILE := 32.0
const SLAB_H := 20.0
const DUST_SCENE: PackedScene = preload("res://scenes/vfx/vfx_dust.tscn")

@export_range(1, 8) var width_tiles: int = 3
@export var shake_time: float = 0.65
@export var respawn_time: float = 3.0

enum State { SOLID, SHAKING, GONE }
var _state: State = State.SOLID
var _timer: float = 0.0
var _fall_y: float = 0.0
var _alpha: float = 1.0
var _shake_offset: Vector2 = Vector2.ZERO
var _col: CollisionShape2D
var _detector: Area2D

func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	add_to_group(&"hazard")
	var w := width_tiles * TILE

	_col = CollisionShape2D.new()
	_col.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, SLAB_H)
	_col.shape = rect
	_col.position = Vector2(w * 0.5, SLAB_H * 0.5)
	_col.one_way_collision = true
	add_child(_col)

	_detector = Area2D.new()
	_detector.name = "StepDetector"
	_detector.collision_layer = 0
	_detector.collision_mask = 1
	_detector.monitorable = false
	var dshape := CollisionShape2D.new()
	var drect := RectangleShape2D.new()
	drect.size = Vector2(w - 4.0, 10.0)
	dshape.shape = drect
	dshape.position = Vector2(w * 0.5, -3.0)
	_detector.add_child(dshape)
	add_child(_detector)
	_detector.body_entered.connect(_on_body_entered)

## Retângulo para o PlayerHazard não gravar chão seguro em cima da laje que cede.
func danger_rect() -> Rect2:
	return Rect2(global_position + Vector2(-4.0, -24.0), Vector2(width_tiles * TILE + 8.0, 44.0))

func _on_body_entered(body: Node2D) -> void:
	if _state != State.SOLID or not (body is Player):
		return
	trigger_crumble()

func trigger_crumble() -> void:
	if _state != State.SOLID:
		return
	_state = State.SHAKING
	_timer = shake_time
	AudioManager.play(&"slab_creak", global_position + Vector2(width_tiles * TILE * 0.5, 0.0), -3.0)
	_spawn_dust(0.55)

func _process(delta: float) -> void:
	match _state:
		State.SHAKING:
			_timer -= delta
			var t := 1.0 - clampf(_timer / maxf(shake_time, 0.01), 0.0, 1.0)
			var amp := lerpf(1.2, 3.6, t)
			_shake_offset = Vector2(sin(_timer * 65.0) * amp, cos(_timer * 53.0) * amp * 0.45)
			if _timer <= 0.0:
				_collapse()
			queue_redraw()
		State.GONE:
			_timer -= delta
			if _alpha > 0.0:
				_fall_y += 220.0 * delta
				_alpha = maxf(0.0, _alpha - delta * 2.8)
				queue_redraw()
			elif _timer <= 0.0:
				_reform()

func _collapse() -> void:
	_state = State.GONE
	_timer = respawn_time
	_shake_offset = Vector2.ZERO
	_col.set_deferred("disabled", true)
	collision_layer = 0
	_spawn_dust(0.85)
	queue_redraw()

func _reform() -> void:
	_state = State.SOLID
	_fall_y = 0.0
	_alpha = 1.0
	_shake_offset = Vector2.ZERO
	_col.set_deferred("disabled", false)
	collision_layer = 16
	queue_redraw()

func _spawn_dust(strength: float) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var dust := DUST_SCENE.instantiate() as Node2D
	dust.position = position + Vector2(width_tiles * TILE * 0.5, SLAB_H * 0.6)
	dust.set("strength", strength)
	parent.add_child(dust)

func _draw() -> void:
	if _alpha <= 0.01:
		return
	var w := width_tiles * TILE
	var o := _shake_offset + Vector2(0.0, _fall_y)
	var stone := Color(0.53, 0.48, 0.42, _alpha)
	var stone_top := Color(0.66, 0.60, 0.52, _alpha)
	var stone_dark := Color(0.28, 0.25, 0.22, _alpha)
	var outline := Color(0.10, 0.09, 0.08, _alpha * 0.95)
	var crack := Color(0.12, 0.10, 0.09, _alpha * 0.9)
	var warn := Color(0.96, 0.64, 0.26, _alpha * (0.65 if _state == State.SHAKING else 0.0))

	# Blocos quebradiços da laje
	var seg_w := w / float(width_tiles)
	for i in width_tiles:
		var r := Rect2(o.x + i * seg_w + 1.0, o.y, seg_w - 2.0, SLAB_H - (3.0 if i % 2 == 1 else 1.0))
		draw_rect(r, stone)
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 4.0), stone_top)
		draw_rect(Rect2(r.position.x, r.end.y - 4.0, r.size.x, 4.0), stone_dark)
		draw_rect(r, outline, false, 1.5)
		# Rachadura diagonal bem legível (sinaliza visualmente que cede ao pisar)
		var cx := r.position.x + r.size.x * 0.48
		var pts := PackedVector2Array([
			Vector2(cx - 3.0, r.position.y + 1.0),
			Vector2(cx + 2.0, r.position.y + 8.0),
			Vector2(cx - 2.0, r.end.y - 2.0),
		])
		draw_polyline(pts, crack, 1.8, true)
		if warn.a > 0.01:
			draw_polyline(pts, warn, 1.1, true)
