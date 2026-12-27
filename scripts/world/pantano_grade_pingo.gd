extends Node2D

## A grade do Canal pinga enquanto o brejo respira. Com o Rei morto, o túnel fica seco.

var _drops: CPUParticles2D

func _ready() -> void:
	_drops = CPUParticles2D.new()
	_drops.amount = 10
	_drops.lifetime = 1.4
	_drops.direction = Vector2.DOWN
	_drops.spread = 8.0
	_drops.gravity = Vector2(0, 80)
	_drops.initial_velocity_min = 12.0
	_drops.initial_velocity_max = 28.0
	_drops.color = Color(0.55, 0.75, 0.7, 0.7)
	add_child(_drops)
	_sync()
	var breath := PantanoBreath.of(self)
	if breath != null:
		breath.phase_changed.connect(func(_p: int) -> void: _sync())

func _sync() -> void:
	var breath := PantanoBreath.of(self)
	_drops.emitting = breath == null or not breath.stopped
