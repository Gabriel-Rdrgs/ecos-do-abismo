extends Area2D
class_name EcoWave

## Onda curta de eco do Eco Transbordante (relíquia, efeito full_mana_wave): sai da ponta do golpe leve e corre
## REACH px à frente. Só fere inimigos (paredes, sinos e bonecos não contam), cada um uma vez, com dano mágico.
## Enche a lasca de âmbar como magia (metade). Visual em código. Criada pelo PlayerCombat; não acompanha o player.

const REACH := 72.0
const SIZE := Vector2(18, 44)
const TRAVEL_TIME := 0.16
const TEAL := Color(0.45, 0.95, 0.9)

var _damage: int = 1
var _amber: PlayerAmber
var _direction: int = 1
var _hit: Array[Area2D] = []

## A onda sai a `tip` px do centro do player, no lado em que ele olha.
static func spawn(player: Player, tip: float, damage: int) -> EcoWave:
	var wave := EcoWave.new()
	wave.name = "EcoWave"
	wave._damage = damage
	wave._amber = player.amber
	wave._direction = player.facing_direction
	player.get_parent().add_child(wave)
	wave.global_position = player.global_position + Vector2(tip * player.facing_direction, 0)
	return wave

func _ready() -> void:
	collision_layer = 2
	collision_mask = 8
	monitorable = false
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	var shape := CollisionShape2D.new()
	shape.shape = rect
	add_child(shape)
	area_entered.connect(_on_area_entered)
	var tween := create_tween()
	tween.tween_property(self, "position:x", REACH * _direction, TRAVEL_TIME).as_relative().set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, TRAVEL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)

func _on_area_entered(area: Area2D) -> void:
	if _hit.has(area) or not PlayerAmber.is_charge_target(area) or not area is HurtBox:
		return
	_hit.append(area)
	(area as HurtBox).take_damage(_damage, global_position, 0.0, false, Damage.Type.MAGIC)
	if is_instance_valid(_amber):
		_amber.add_magic_charge(_damage)

## Meia-lua que se abre para a frente, com um rastro mais claro atrás.
func _draw() -> void:
	var facing := 0.0 if _direction > 0 else PI
	for i in 3:
		var center := Vector2(-_direction * (12.0 + i * 9.0), 0)
		draw_arc(center, SIZE.y / 2.0, facing - 1.1, facing + 1.1, 16, Color(TEAL, 0.9 - i * 0.3), 4.0 - i)
