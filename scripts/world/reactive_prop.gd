extends Node
class_name ReactiveProp

## Torna o Sprite2D pai reativo à passagem do jogador e a golpes de espada (estilo Hollow Knight).
## - "banner": estandartes, fitas e lanternas penduradas; balançam como pêndulo ao passar correndo
##   por eles (Area2D na Layer 2 do Player) ou ao levar golpe (HurtBox na Layer 8).
## - "lamp": lampiões e postes; tremem ao levar golpe, soltam faíscas quentes, piscam a luz
##   próxima (se houver PointLight2D filho/irmão) e permitem pogo (`pogo_obstacle`).

@export var kind: String = "banner"
@export var strength: float = 0.28
@export var swing_time: float = 0.36
@export var sound: StringName = &"swing"
@export var hit_rect: Rect2 = Rect2()

var _parent: Node2D
var _hurt_box: HurtBox
var _brush_area: Area2D
var _tween: Tween
var _rest_position := Vector2.ZERO
var _rest_rotation := 0.0
var _brush_cooldown := 0.0

func _ready() -> void:
	_parent = get_parent() as Node2D
	if _parent == null:
		return
	_rest_position = _parent.position
	_rest_rotation = _parent.rotation
	var rect := hit_rect
	if rect.size == Vector2.ZERO and _parent is Sprite2D:
		var spr := _parent as Sprite2D
		if spr.texture != null:
			rect = spr.get_rect()
	if rect.size == Vector2.ZERO:
		rect = Rect2(-16, -16, 32, 32)

	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.monitoring = false
	_hurt_box.add_to_group(&"pogo_obstacle")
	_hurt_box.add_to_group(&"reactive_prop")
	var h_shape := CollisionShape2D.new()
	var h_box := RectangleShape2D.new()
	h_box.size = rect.size
	h_shape.shape = h_box
	h_shape.position = rect.get_center()
	_hurt_box.add_child(h_shape)
	_parent.add_child.call_deferred(_hurt_box)
	_hurt_box.hurt.connect(_on_hurt)

	if kind == "banner":
		_brush_area = Area2D.new()
		_brush_area.name = "BrushArea"
		_brush_area.collision_layer = 0
		_brush_area.collision_mask = 2 # Player
		_brush_area.monitorable = false
		var b_shape := CollisionShape2D.new()
		var b_box := RectangleShape2D.new()
		b_box.size = rect.size
		b_shape.shape = b_box
		b_shape.position = rect.get_center()
		_brush_area.add_child(b_shape)
		_parent.add_child.call_deferred(_brush_area)
		_brush_area.body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if _brush_cooldown > 0.0:
		_brush_cooldown -= delta

func _on_body_entered(body: Node) -> void:
	if _brush_cooldown > 0.0 or _parent == null:
		return
	var dir := 1.0
	if body is CharacterBody2D:
		var vx := (body as CharacterBody2D).velocity.x
		if absf(vx) > 20.0:
			dir = signf(vx)
		else:
			dir = 1.0 if body.global_position.x < _parent.global_position.x else -1.0
	_brush_cooldown = 0.28
	_swing(dir, strength * 0.65)
	_spawn_dust(dir, 4)

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	if _parent == null:
		return
	var dir := 1.0
	if source_position != Vector2.INF:
		dir = 1.0 if source_position.x < _parent.global_position.x else -1.0
	AudioManager.play(sound, _parent.global_position)
	if kind == "banner":
		_swing(dir, strength * 1.25)
		_spawn_dust(dir, 7)
	else:
		_rattle_lamp(dir)
		_spawn_sparks(dir)
		_flicker_nearby_light()

func _swing(dir: float, initial_amp: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = _parent.create_tween()
	var amp := initial_amp
	var t := swing_time
	for i: int in 5:
		var side := dir if i % 2 == 0 else -dir
		_tween.tween_property(_parent, "rotation", _rest_rotation - side * amp, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		amp *= 0.55
		t = swing_time * 0.88
	_tween.tween_property(_parent, "rotation", _rest_rotation, swing_time * 0.6).set_trans(Tween.TRANS_SINE)

func _rattle_lamp(dir: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = _parent.create_tween()
	var amp := 3.5
	for i: int in 6:
		var side := dir if i % 2 == 0 else -dir
		_tween.tween_property(_parent, "position", _rest_position + Vector2(side * amp, 0.0), 0.035)
		amp *= 0.68
	_tween.tween_property(_parent, "position", _rest_position, 0.04)

func _flicker_nearby_light() -> void:
	var host := _parent.get_parent()
	if host == null:
		return
	var origin := _parent.global_position
	var room_node := host.get_parent()
	if room_node == null:
		return
	for child: Node in room_node.get_children():
		if child is PointLight2D and (child as PointLight2D).global_position.distance_to(origin) < 110.0:
			var light := child as PointLight2D
			var base_e := light.energy
			var tw := light.create_tween()
			tw.tween_property(light, "energy", base_e * 0.45, 0.05)
			tw.tween_property(light, "energy", base_e * 1.25, 0.07)
			tw.tween_property(light, "energy", base_e, 0.14)
			break

func _spawn_dust(dir: float, count: int) -> void:
	var host := _parent.get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = _parent.global_position + Vector2(0, 18)
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = count
	p.lifetime = 0.55
	p.direction = Vector2(dir * 0.7, 0.35).normalized()
	p.spread = 45.0
	p.gravity = Vector2(0, 45.0)
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 1.8
	p.scale_amount_max = 3.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(0.68, 0.66, 0.62, 0.55), Color(0.55, 0.53, 0.5, 0.0)])
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	var t := p.get_tree().create_timer(p.lifetime + 0.15)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())

func _spawn_sparks(dir: float) -> void:
	var host := _parent.get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = _parent.global_position + Vector2(0, -32)
	p.z_index = 6
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 7
	p.lifetime = 0.4
	p.direction = Vector2(dir * 0.7, -0.7).normalized()
	p.spread = 65.0
	p.gravity = Vector2(0, 260.0)
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 125.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(1.0, 0.85, 0.45, 1.0), Color(0.95, 0.48, 0.18, 0.0)])
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	var t := p.get_tree().create_timer(p.lifetime + 0.15)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
