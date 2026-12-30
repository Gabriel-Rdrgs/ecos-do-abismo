extends Node
class_name BreakableProp

## Torna o Sprite2D pai destrutível por golpes de espada/machado/magia (estilo Hollow Knight).
## Usa HurtBox na Layer 8 + grupo `pogo_obstacle` (permite pogo e não conta como inimigo).
## Suporta 2 modos:
## - Prop comum (hits_to_break = 1, persistent_deposit = false): estilhaça em partículas na cor do
##   material e opcionalmente solta 1-2 Ecos (volta ao recarregar a sala).
## - Depósito de Eco (hits_to_break = 3, persistent_deposit = true, estilo Geo Rock): cada golpe dá
##   hitstop, faíscas e solta Ecos; ao quebrar de vez, fica salvo como coletado no GameManager.

const MATERIAL_COLORS: Dictionary = {
	"stone": [Color(0.56, 0.55, 0.52, 0.95), Color(0.36, 0.35, 0.34, 0.0)],
	"crystal": [Color(0.45, 0.92, 0.98, 1.0), Color(0.22, 0.65, 0.85, 0.0)],
	"wood": [Color(0.54, 0.38, 0.24, 0.95), Color(0.32, 0.22, 0.14, 0.0)],
	"books": [Color(0.84, 0.78, 0.62, 0.95), Color(0.48, 0.52, 0.38, 0.0)],
	"pottery": [Color(0.68, 0.44, 0.32, 0.95), Color(0.42, 0.26, 0.18, 0.0)],
	"glass": [Color(0.76, 0.9, 0.96, 0.95), Color(0.45, 0.68, 0.78, 0.0)],
}

const MATERIAL_HIT_SFX: Dictionary = {
	"stone": &"hit_stone",
	"crystal": &"hit_stone",
	"wood": &"axe_hit",
	"books": &"pantano_prop_quebra",
	"pottery": &"vila_frasco",
	"glass": &"vila_frasco",
}

const MATERIAL_BREAK_SFX: Dictionary = {
	"stone": &"hit_stone",
	"crystal": &"crystal_break",
	"wood": &"axe_heavy_hit",
	"books": &"pantano_prop_quebra",
	"pottery": &"vila_frasco",
	"glass": &"vila_frasco",
}

@export var material_kind: String = "stone"
@export var hits_to_break: int = 1
@export var eco_drop: int = 1
@export var eco_per_hit: int = 0
@export var persistent_deposit: bool = false
@export var hit_rect: Rect2 = Rect2()

var _parent: Node2D
var _hurt_box: HurtBox
var _hits: int = 0
var _broken: bool = false
var _rest_position := Vector2.ZERO
var _shake_tween: Tween

func _ready() -> void:
	_parent = get_parent() as Node2D
	if _parent == null:
		return
	_rest_position = _parent.position
	var rect := hit_rect
	if rect.size == Vector2.ZERO and _parent is Sprite2D:
		var spr := _parent as Sprite2D
		if spr.texture != null:
			rect = spr.get_rect()
	if rect.size == Vector2.ZERO:
		rect = Rect2(-16, -32, 32, 32)
	_hurt_box = HurtBox.new()
	_hurt_box.name = "HurtBox"
	_hurt_box.collision_layer = 8
	_hurt_box.collision_mask = 0
	_hurt_box.monitoring = false
	_hurt_box.add_to_group(&"pogo_obstacle")
	_hurt_box.add_to_group(&"breakable_prop")
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	_hurt_box.add_child(shape)
	_parent.add_child.call_deferred(_hurt_box)
	_hurt_box.hurt.connect(_on_hurt)
	if persistent_deposit:
		_setup_deposit_glint(rect)

func _setup_deposit_glint(rect: Rect2) -> void:
	var motes := CPUParticles2D.new()
	motes.name = "BrilhoDeposito"
	motes.position = rect.get_center()
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = rect.size * 0.45
	motes.amount = 4
	motes.lifetime = 1.6
	motes.preprocess = 0.8
	motes.direction = Vector2(0, -1)
	motes.spread = 35.0
	motes.gravity = Vector2(0, -14.0)
	motes.initial_velocity_min = 6.0
	motes.initial_velocity_max = 16.0
	motes.scale_amount_min = 2.0
	motes.scale_amount_max = 3.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	grad.colors = PackedColorArray([
		Color(0.45, 0.95, 1.0, 0.0),
		Color(0.55, 0.98, 1.0, 0.85),
		Color(0.3, 0.78, 0.95, 0.0),
	])
	motes.color_ramp = grad
	_parent.add_child.call_deferred(motes)

func _on_hurt(_amount: int, source_position: Vector2) -> void:
	if _broken or _parent == null:
		return
	_hits += 1
	var center := _world_center()
	var push := 1.0
	if source_position != Vector2.INF:
		push = 1.0 if center.x >= source_position.x else -1.0

	if _hits < hits_to_break:
		AudioManager.play(MATERIAL_HIT_SFX.get(material_kind, &"hit_stone"), center)
		GameFeel.hitstop(0.025)
		GameFeel.shake(1.5, 0.08)
		_spawn_shards(center, push, 8, false)
		if eco_per_hit > 0:
			_give_eco(eco_per_hit, center, push)
		_flash_and_rattle(push)
		return

	_broken = true
	if _hurt_box != null:
		_hurt_box.set_deferred("monitorable", false)
	var break_sfx: StringName = MATERIAL_BREAK_SFX.get(material_kind, &"hit_stone")
	AudioManager.play(break_sfx, center)
	if persistent_deposit:
		GameFeel.hitstop(0.04)
		GameFeel.shake(3.0, 0.16)
	else:
		GameFeel.shake(1.8, 0.09)
	_spawn_shards(center, push, 18 if persistent_deposit else 14, true)
	var total_eco := eco_drop + eco_per_hit
	if total_eco > 0:
		_give_eco(total_eco, center, push)
	if persistent_deposit:
		var player := GameManager.current_player()
		if player != null:
			GameManager.register_collected(self, player)
	_parent.visible = false

func apply_collected() -> void:
	_broken = true
	if is_instance_valid(_parent):
		_parent.queue_free()

func _world_center() -> Vector2:
	if _parent is Sprite2D and (_parent as Sprite2D).texture != null:
		return _parent.to_global((_parent as Sprite2D).get_rect().get_center())
	return _parent.global_position

func _flash_and_rattle(push: float) -> void:
	if _shake_tween != null:
		_shake_tween.kill()
	var base_mod := _parent.modulate
	_parent.modulate = Color(1.85, 1.9, 1.95, base_mod.a)
	_shake_tween = _parent.create_tween()
	_shake_tween.set_parallel(true)
	_shake_tween.tween_property(_parent, "modulate", base_mod, 0.12)
	var seq := _parent.create_tween()
	seq.tween_property(_parent, "position", _rest_position + Vector2(push * 4.0, 0.0), 0.035)
	seq.tween_property(_parent, "position", _rest_position + Vector2(-push * 2.5, 0.0), 0.04)
	seq.tween_property(_parent, "position", _rest_position, 0.04)

func _give_eco(amount: int, origin: Vector2, push: float) -> void:
	var player := GameManager.current_player()
	if player != null:
		player.add_eco(amount)
	AudioManager.play(&"pickup", origin)
	_spawn_eco_sparks(origin, push, clampi(amount + 3, 4, 10))

func _spawn_shards(origin: Vector2, push: float, count: int, is_break: bool) -> void:
	var host := _parent.get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = origin
	p.z_index = 6
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = count
	p.lifetime = 0.65 if is_break else 0.45
	p.direction = Vector2(push * 0.75, -0.85).normalized()
	p.spread = 58.0
	p.gravity = Vector2(0, 420.0)
	p.initial_velocity_min = 70.0 if is_break else 45.0
	p.initial_velocity_max = 175.0 if is_break else 115.0
	p.angular_velocity_min = -260.0
	p.angular_velocity_max = 260.0
	p.scale_amount_min = 2.5
	p.scale_amount_max = 5.5 if is_break else 4.0
	var cols: Array = MATERIAL_COLORS.get(material_kind, MATERIAL_COLORS["stone"])
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([cols[0], cols[1]])
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	var t := p.get_tree().create_timer(p.lifetime + 0.15)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())

func _spawn_eco_sparks(origin: Vector2, push: float, count: int) -> void:
	var host := _parent.get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = origin
	p.z_index = 7
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = count
	p.lifetime = 0.5
	p.direction = Vector2(push * 0.4, -1.0).normalized()
	p.spread = 55.0
	p.gravity = Vector2(0, -45.0)
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = 110.0
	p.scale_amount_min = 2.5
	p.scale_amount_max = 4.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	grad.colors = PackedColorArray([
		Color(0.7, 1.0, 1.0, 1.0),
		Color(0.32, 0.88, 0.96, 0.85),
		Color(0.2, 0.65, 0.85, 0.0),
	])
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	var t := p.get_tree().create_timer(p.lifetime + 0.15)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
