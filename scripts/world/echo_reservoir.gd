extends Node2D
class_name EchoReservoir

## Reservatório de Eco: um cofre de pedra. Cada golpe solta uma parte do Eco.
## O último abre o cofre. Os golpes ficam no save, para não render de novo ao sair da sala.

@export var amount: int = 320
@export var flag_id: String = "eco_reservatorio"

const HITS := 6
const PER_HIT := 40
const ART := "res://assets/sprites/world/pantano/pantano_reservatorio_eco.png"
const ART_OPEN := "res://assets/sprites/world/pantano/pantano_reservatorio_eco_aberto.png"

var _hits: int = 0
var _opened: bool = false
var _sprite: Sprite2D
var _hurt: HurtBox
var _hummed: bool = false

func _ready() -> void:
	_hits = _saved_hits()
	_opened = GameManager.has_flag(flag_id) or _hits >= HITS
	_sprite = Sprite2D.new()
	_sprite.name = "Arte"
	_sprite.texture = load(ART_OPEN if _opened else ART)
	_sprite.centered = true
	_sprite.offset = Vector2(0, -_sprite.texture.get_height() / 2.0)
	_sprite.scale = Vector2(0.5, 0.5)
	add_child(_sprite)
	if _opened:
		return
	if _hits >= 3:
		_sprite.modulate = Color(0.82, 0.86, 0.84)
	_hurt = HurtBox.new()
	_hurt.name = "HurtBox"
	_hurt.collision_layer = 8
	_hurt.collision_mask = 0
	_hurt.monitoring = false
	_hurt.add_to_group(&"pogo_obstacle")
	_hurt.add_to_group(&"breakable_prop")
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(52, 40)
	shape.shape = box
	shape.position = Vector2(0, -20)
	_hurt.add_child(shape)
	add_child(_hurt)
	_hurt.hurt.connect(_on_hurt)
	set_process(true)

func _process(_delta: float) -> void:
	if _hummed or _opened:
		return
	var player := GameManager.current_player()
	if player == null:
		return
	if player.global_position.distance_to(global_position) <= 200.0:
		_hummed = true
		AudioManager.play(&"pantano_inspira", global_position, -10.0)

func _on_hurt(_damage: int, source_position: Vector2) -> void:
	if _opened:
		return
	_hits += 1
	GameManager.set_flag(_hit_flag(_hits))
	var last := _hits >= HITS
	var payout := amount - PER_HIT * (HITS - 1) if last else PER_HIT
	var player := GameManager.current_player()
	if player != null:
		player.add_eco(payout)
	var push := 1.0
	if source_position != Vector2.INF and global_position.x < source_position.x:
		push = -1.0
	AudioManager.play(&"hit_stone", global_position)
	GameFeel.hitstop(0.03)
	GameFeel.shake(2.0 if last else 1.4, 0.1)
	_burst(payout, push)
	_sprite.position.x = push * 3.0
	var tween := create_tween()
	tween.tween_property(_sprite, "position:x", 0.0, 0.08)
	if _hits >= 3 and not last:
		_sprite.modulate = Color(0.82, 0.86, 0.84)
	if last:
		_opened = true
		GameManager.set_flag(flag_id)
		_hurt.set_deferred("monitorable", false)
		_sprite.texture = load(ART_OPEN)
		_sprite.offset = Vector2(0, -_sprite.texture.get_height() / 2.0)
		_sprite.modulate = Color.WHITE
		get_tree().call_group("rest_menu", "show_banner", "Reservatório de Eco", "+%d" % amount)
	GameManager.save_progress()

func _saved_hits() -> int:
	var n := 0
	for i in range(1, HITS + 1):
		if GameManager.has_flag(_hit_flag(i)):
			n = i
	return n

func _hit_flag(hit: int) -> String:
	return "%s_%d" % [flag_id, hit]

func _burst(payout: int, push: float) -> void:
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = global_position + Vector2(0, -22)
	p.z_index = 7
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = clampi(payout / 8, 6, 16)
	p.lifetime = 0.55
	p.direction = Vector2(push * 0.4, -1.0).normalized()
	p.spread = 50.0
	p.gravity = Vector2(0, -30)
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(0.55, 0.98, 0.94, 1.0), Color(0.2, 0.55, 0.6, 0.0)])
	p.color_ramp = grad
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.8, false).timeout.connect(p.queue_free)
	AudioManager.play(&"pickup", global_position, -4.0)
