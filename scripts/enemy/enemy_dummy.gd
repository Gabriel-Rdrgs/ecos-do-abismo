extends CharacterBody2D

## Dummy de treino. O corpo (CharacterBody2D) não recebe dano:
## quem recebe é o filho HurtBox, que emite o sinal "hurt".

signal died

@export var max_hp: int = 40
@export var hit_flash_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurt_box: HurtBox = $HurtBox
@onready var hit_flash_timer: Timer = $HitFlashTimer

var current_hp: int
var _base_modulate: Color

func _ready() -> void:
	current_hp = max_hp
	_base_modulate = sprite.modulate
	hurt_box.hurt.connect(_on_hurt)
	hit_flash_timer.timeout.connect(_on_hit_flash_timeout)

func _on_hurt(amount: int) -> void:
	if current_hp <= 0:
		return

	current_hp = maxi(current_hp - amount, 0)
	print("[EnemyDummy] Levou %d de dano. HP: %d / %d" % [amount, current_hp, max_hp])
	_play_hit_flash()

	if current_hp <= 0:
		_die()

func _play_hit_flash() -> void:
	sprite.modulate = hit_flash_color * 2.0 # valores acima de 1 "estouram" para branco
	hit_flash_timer.start()

func _on_hit_flash_timeout() -> void:
	sprite.modulate = _base_modulate

func _die() -> void:
	died.emit()
	queue_free()
