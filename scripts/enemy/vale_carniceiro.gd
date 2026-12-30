extends EnemyBasic
class_name ValeCarniceiro

## Carniceiro de Pedra (Vale dos Colossos): o duelista da área (inimigos_vale.md, seção 2).
## - Fica roendo a pedra até notar o jogador.
## - Três mordidas, todas teal (dá para aparar): duas seguidas, uma pausa em que ele fica parado ROSNANDO
##   (`growl_time`), e a terceira, com o corpo inteiro. Quem aperta o parry no ritmo das duas primeiras erra a terceira.
## - Aparar a terceira quebra a postura na hora; aparar as outras só tira um pedaço, e ele não para.

## Dano das duas primeiras mordidas (a terceira é `attack_damage`).
@export var bite_damage: int = 84
@export var second_windup: float = 0.35
@export var growl_time: float = 0.7
## Quanto ele avança em cada mordida (px/s, nos primeiros 0,12 s).
@export var lunge_speed: float = 190.0
@export var heavy_lunge_speed: float = 260.0
## Parte da postura que um parry tira nas duas primeiras.
@export_range(0.0, 1.0) var bite_parry_ratio: float = 0.3

## 0, 1 e 2: qual mordida da sequência.
var bite: int = 0
var is_growling: bool = false
var _first_windup: float = 0.45
var _anti_pogo_cd: float = 0.0

func _ready() -> void:
	_first_windup = windup_time
	super._ready()

func _start_windup() -> void:
	bite = 0
	_begin_bite()

func _begin_bite() -> void:
	is_growling = false
	windup_time = second_windup if bite == 1 else _first_windup
	parry_posture_ratio = 1.0 if bite == 2 else bite_parry_ratio
	_set_ai_state(AiState.WINDUP)
	velocity.x = 0.0
	state_timer.start(windup_time)

func _ai_process(delta: float) -> void:
	_anti_pogo_cd = maxf(_anti_pogo_cd - delta, 0.0)
	super._ai_process(delta)
	if ai_state == AiState.ATTACK:
		var speed := heavy_lunge_speed if bite == 2 else lunge_speed
		velocity.x = facing_direction * speed if _state_time < 0.12 and not _blocked_ahead() else 0.0

func _on_state_timer_timeout() -> void:
	if ai_state == AiState.ATTACK and bite < 2:
		attack_hitbox.set_deferred("monitoring", false)
		bite += 1
		if bite == 1:
			_begin_bite()
		else:
			is_growling = true
			_set_ai_state(AiState.RECOVER)
			state_timer.start(growl_time)
	elif ai_state == AiState.RECOVER and is_growling:
		if target != null:
			set_facing(1 if target.global_position.x > global_position.x else -1)
		_begin_bite()
	else:
		super._on_state_timer_timeout()

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	strike(area, attack_damage if bite == 2 else bite_damage)

func _on_damaged(source_position: Vector2) -> void:
	super._on_damaged(source_position)
	if not is_dead and not is_stunned and _anti_pogo_cd <= 0.0 and source_position.y < global_position.y - 18.0:
		_anti_pogo_cd = 1.8
		_trigger_anti_pogo()

## Reação anti-pogo: estilhaços de pedra/dente disparados para cima ao ser atacado de cima.
func _trigger_anti_pogo() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin := global_position + Vector2(0, -28.0)
	AudioManager.play(&"vale_pedra_quebra", origin)
	for deg: float in [-118.0, -90.0, -62.0]:
		var shard := Area2D.new()
		shard.set_script(preload("res://scripts/projectiles/golem_crystal_shard.gd"))
		shard.set("damage", bite_damage)
		shard.set("speed", 400.0)
		shard.set("lifetime", 0.44)
		shard.set("tint", Color(1.0, 0.56, 0.24, 0.96))
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = origin
		parent.add_child(shard)

## No meio da sequência, um golpe leve não o tira do lugar.
func _apply_knockback(source_position: Vector2) -> void:
	if is_growling or ai_state in [AiState.WINDUP, AiState.ATTACK]:
		return
	super._apply_knockback(source_position)

func _on_stunned() -> void:
	is_growling = false
	super._on_stunned()

func _on_died() -> void:
	is_growling = false
	super._on_died()
