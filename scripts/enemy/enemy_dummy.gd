extends CharacterBody2D

## Dummy de treino. O corpo (CharacterBody2D) não recebe dano:
## quem recebe é o filho HurtBox, que emite o sinal "hurt".

signal died

const HIT_VFX: PackedScene = preload("res://scenes/vfx/vfx_hit.tscn")

@export var max_hp: int = 40
## Vida infinita: leva o golpe (flash, faísca, conta o dano) mas nunca morre.
## Bom para treinar combos e pogo. Desligue no Inspector para um dummy que quebra.
@export var infinite_hp: bool = true
@export var hit_flash_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurt_box: HurtBox = $HurtBox
@onready var hit_flash_timer: Timer = $HitFlashTimer

var current_hp: int
## Soma de todo o dano recebido (útil para medir combos e para os testes).
var total_damage_taken: int = 0
var _base_modulate: Color

func _ready() -> void:
	current_hp = max_hp
	_base_modulate = sprite.modulate
	hurt_box.hurt.connect(_on_hurt)
	hit_flash_timer.timeout.connect(_on_hit_flash_timeout)

func _on_hurt(amount: int, _source_position: Vector2) -> void:
	if current_hp <= 0:
		return

	_play_hit_flash()
	_spawn_hit_vfx()
	if infinite_hp:
		total_damage_taken += amount
		print("[EnemyDummy] Levou %d de dano (total %d)." % [amount, total_damage_taken])
		return

	current_hp = maxi(current_hp - amount, 0)
	print("[EnemyDummy] Levou %d de dano. HP: %d / %d" % [amount, current_hp, max_hp])

	if current_hp <= 0:
		_die()

func _play_hit_flash() -> void:
	sprite.modulate = hit_flash_color * 2.0 # valores acima de 1 "estouram" para branco
	hit_flash_timer.start()

func _spawn_hit_vfx() -> void:
	var vfx := HIT_VFX.instantiate() as Node2D
	vfx.global_position = hurt_box.global_position + Vector2(randf_range(-10, 10), randf_range(-12, 8))
	get_parent().add_child.call_deferred(vfx)

func _on_hit_flash_timeout() -> void:
	sprite.modulate = _base_modulate

func _die() -> void:
	died.emit()
	queue_free()
