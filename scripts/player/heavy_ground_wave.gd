extends Area2D
class_name HeavyGroundWave

## A onda curta do golpe pesado que afunda no chão (armas com WeaponData.heavy_ground_wave: o Machado de
## Ásper). Sai da ponta da hitbox do pesado e corre rente ao chão por `reach` px: acerta quem está no chão à
## frente (HurtBox, Layer 2 / Mask 8, como a AttackArea). Cada alvo leva o golpe uma vez. Some sozinha.
## Visual em código: poeira e lascas de pedra subindo, com um fio teal (o eco), enquanto a frente avança.
## Criada pelo PlayerCombat (spawn); fica na sala (irmã do player), não acompanha o player.

const HEIGHT := 22.0
const TRAVEL_TIME := 0.22
const FADE_TIME := 0.3
const TEAL := Color(0.45, 0.95, 0.9)
const DUST := Color(0.55, 0.5, 0.44)

var _damage: int = 1
## Quem soltou a onda: acertar inimigo enche a lasca de âmbar dele.
var _amber: PlayerAmber
var _posture: float = 0.0
var _direction: int = 1
var _start: float = 0.0
var _reach: float = 96.0
var _front: float = 0.0
var _alpha: float = 1.0
var _shape: RectangleShape2D
var _hit: Array[Area2D] = []


## Começa a onda à frente do `player` (a `tip` px do centro dele, no lado em que olha).
static func spawn(player: Node2D, tip: float, reach: float, damage: int, posture: float) -> HeavyGroundWave:
	var wave := HeavyGroundWave.new()
	wave._damage = damage
	wave._amber = player.get_node_or_null("Amber") as PlayerAmber
	wave._posture = posture
	wave._direction = int(player.get("facing_direction"))
	wave._start = tip
	wave._reach = reach
	player.get_parent().add_child(wave)
	# o pé do player: o corpo tem 56 px, centro no meio
	wave.global_position = player.global_position + Vector2(0, 28)
	return wave


func _ready() -> void:
	collision_layer = 2
	collision_mask = 8
	monitorable = false
	_shape = RectangleShape2D.new()
	var col := CollisionShape2D.new()
	col.shape = _shape
	add_child(col)
	_set_front(0.0)
	area_entered.connect(_on_area_entered)
	AudioManager.play(&"carrasco_impact", global_position)
	GameFeel.shake(5.0, 0.22)
	var tween := create_tween()
	tween.tween_method(_set_front, 0.0, _reach, TRAVEL_TIME).set_ease(Tween.EASE_OUT)
	tween.tween_callback(set_deferred.bind("monitoring", false))
	tween.tween_property(self, "_alpha", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)


## A frente da onda andou até `front` px depois da ponta: a forma cobre da ponta até a frente.
func _set_front(front: float) -> void:
	_front = front
	_shape.size = Vector2(maxf(front, 4.0), HEIGHT)
	(get_child(0) as CollisionShape2D).position = Vector2((_start + front / 2.0) * _direction, -HEIGHT / 2.0)
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _on_area_entered(area: Area2D) -> void:
	if not area is HurtBox or _hit.has(area):
		return
	_hit.append(area)
	(area as HurtBox).take_damage(_damage, global_position, _posture, false)
	if _amber != null and is_instance_valid(_amber) and PlayerAmber.is_charge_target(area):
		_amber.add_charge(_damage)


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var count := 9
	for i in count:
		var x := _start + _front * (float(i) + 0.5) / count
		var h := (6.0 + rng.randf() * 12.0) * (1.0 - float(i) / count * 0.5)
		var base := Vector2(x * _direction, 0)
		draw_line(base, base + Vector2(rng.randf_range(-3, 3), -h), Color(DUST, 0.8 * _alpha), 3.0)
		draw_circle(base + Vector2(0, -h), 2.2, Color(DUST, 0.6 * _alpha))
	# o fio teal rente ao chão, até a frente
	draw_line(Vector2(_start * _direction, -1), Vector2((_start + _front) * _direction, -1), Color(TEAL, 0.7 * _alpha), 2.0)
