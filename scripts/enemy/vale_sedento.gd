extends EnemyBasic
class_name ValeSedento

## O Sedento (elite do Vale dos Colossos, C6 Ombro; inimigos_vale.md, seção 5):
## Um Carniceiro que roeu âmbar demais. Grande como um boi, pele rachada, âmbar aceso por dentro.
## - Mordida dupla (teal, aparável): 106 -> segura 0,3..0,8 s -> 133.
## - Bote (laranja, não aparável): encolhe 0,6 s e salta em arco, 133 (dash por baixo).
## - Farejar o âmbar (laranja, não aparável): se o player usa uma Lasca perto dele, salta em 0,5 s (106).
## - Roubo de vida: cada golpe que acerta o player devolve 8% da vida máxima dele (62 HP).
## - Abaixo de 50% de vida: vaza poças de âmbar no chão; se deixarem, lambe por 1,5 s e cura 5% (39 HP).
##   Bater nele enquanto lambe interrompe a cura e destrói a poça.
## - Uma vez vencido (flag `vale_sedento_vencido`), não volta; libera a relíquia Sede da Lâmina.

signal healed(amount: int)
signal puddle_created(puddle: Node2D)
signal lick_interrupted

const DEFEATED_FLAG := "vale_sedento_vencido"
const MAX_PUDDLES := 2

enum Move { BITE, POUNCE, SNIFF, LICK }

@export var bite1_damage: int = 106
@export var pounce_damage: int = 133
@export var sniff_damage: int = 106
@export var hold_min: float = 0.3
@export var hold_max: float = 0.8
@export var pounce_windup: float = 0.6
@export var sniff_windup: float = 0.5
@export var lick_time: float = 1.5
@export var pounce_range: float = 240.0
@export var sniff_range: float = 340.0
@export var pounce_speed: Vector2 = Vector2(360.0, -230.0)
@export var lifesteal_ratio: float = 0.08
@export var puddle_heal_ratio: float = 0.05
@export var puddle_cooldown: float = 7.0

var move: Move = Move.BITE
var bite_step: int = 0
var is_holding: bool = false
var is_licking: bool = false

var _amber_hooked: PlayerAmber = null
var _puddles: Array[Node2D] = []
var _active_puddle: Node2D = null
var _puddle_timer: Timer
var _action_timer: Timer
var _anti_pogo_cd: float = 0.0

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		queue_free()
		return
	_puddle_timer = Timer.new()
	_puddle_timer.name = "PuddleTimer"
	_puddle_timer.one_shot = true
	add_child(_puddle_timer)
	_action_timer = Timer.new()
	_action_timer.name = "ActionTimer"
	_action_timer.one_shot = true
	add_child(_action_timer)
	super._ready()

func is_unparryable_windup() -> bool:
	return ai_state == AiState.WINDUP and (move == Move.POUNCE or move == Move.SNIFF)

func _ai_process(delta: float) -> void:
	_anti_pogo_cd = maxf(_anti_pogo_cd - delta, 0.0)
	_hook_player_amber()
	if ai_state == AiState.CHASE and target != null and not is_dead and not is_stunned:
		var dist := absf(target.global_position.x - global_position.x)
		if _action_timer.is_stopped():
			if _pick_puddle() != null and dist > attack_range * 1.1:
				_start_lick()
				return
			if dist > attack_range and dist <= pounce_range and is_on_floor():
				_start_pounce(false)
				return
	super._ai_process(delta)
	if ai_state == AiState.ATTACK:
		if move == Move.BITE:
			var spd := 250.0 if bite_step == 1 else 180.0
			velocity.x = facing_direction * spd if _state_time < 0.14 and not _blocked_ahead() else 0.0
		elif move == Move.POUNCE or move == Move.SNIFF:
			if _blocked_ahead():
				velocity.x = 0.0

func _start_windup() -> void:
	move = Move.BITE
	bite_step = 0
	is_holding = false
	is_licking = false
	windup_time = 0.5
	parry_posture_ratio = 0.35
	_set_ai_state(AiState.WINDUP)
	velocity.x = 0.0
	state_timer.start(windup_time)

func _start_pounce(from_sniff: bool) -> void:
	move = Move.SNIFF if from_sniff else Move.POUNCE
	bite_step = 0
	is_holding = false
	is_licking = false
	if target != null:
		set_facing(1 if target.global_position.x >= global_position.x else -1)
	windup_time = sniff_windup if from_sniff else pounce_windup
	_set_ai_state(AiState.WINDUP)
	velocity.x = 0.0
	state_timer.start(windup_time)

func _start_lick() -> void:
	var puddle := _pick_puddle()
	if puddle == null:
		return
	_active_puddle = puddle
	move = Move.LICK
	is_holding = false
	is_licking = true
	set_facing(1 if puddle.global_position.x >= global_position.x else -1)
	_set_ai_state(AiState.RECOVER)
	velocity.x = 0.0
	state_timer.start(lick_time)

func _on_state_timer_timeout() -> void:
	if ai_state == AiState.WINDUP and (move == Move.POUNCE or move == Move.SNIFF):
		_set_ai_state(AiState.ATTACK)
		velocity = Vector2(facing_direction * pounce_speed.x, pounce_speed.y)
		attack_hitbox.monitoring = true
		state_timer.start(0.45)
		return
	if ai_state == AiState.ATTACK and move == Move.BITE and bite_step == 0:
		attack_hitbox.set_deferred("monitoring", false)
		bite_step = 1
		is_holding = true
		_set_ai_state(AiState.RECOVER)
		velocity.x = 0.0
		state_timer.start(randf_range(hold_min, hold_max))
		return
	if ai_state == AiState.RECOVER and is_holding:
		is_holding = false
		if target != null:
			set_facing(1 if target.global_position.x >= global_position.x else -1)
		windup_time = 0.25
		parry_posture_ratio = 0.55
		_set_ai_state(AiState.WINDUP)
		state_timer.start(windup_time)
		return
	if ai_state == AiState.RECOVER and is_licking:
		is_licking = false
		if is_instance_valid(_active_puddle):
			_puddles.erase(_active_puddle)
			_active_puddle.queue_free()
			_active_puddle = null
			_heal_self(roundi(max_hp * puddle_heal_ratio))
		_action_timer.start(1.2)
		_set_ai_state(AiState.CHASE if target != null else AiState.PATROL)
		return
	var ended_attack := ai_state == AiState.ATTACK
	super._on_state_timer_timeout()
	if ended_attack:
		_action_timer.start(1.1)
	if ended_attack and not is_dead and current_hp <= max_hp / 2 and _puddle_timer.is_stopped():
		_leak_puddle()

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	var parryable := move == Move.BITE
	var dmg := attack_damage
	if move == Move.BITE and bite_step == 0:
		dmg = bite1_damage
	elif move == Move.SNIFF:
		dmg = sniff_damage
	elif move == Move.POUNCE:
		dmg = pounce_damage
	var p := area.get_parent() as Player
	var before := p.current_hp if p != null else -1
	strike(area, dmg, parryable)
	if p != null and p.current_hp < before:
		_heal_self(roundi(max_hp * lifesteal_ratio))

func _heal_self(amount: int) -> void:
	if is_dead or amount <= 0:
		return
	var before := current_hp
	current_hp = mini(current_hp + amount, max_hp)
	var gained := current_hp - before
	if gained > 0:
		health_changed.emit(current_hp, max_hp)
		healed.emit(gained)
		AudioManager.play(&"sedento_cura", global_position)

func _on_damaged(source_position: Vector2) -> void:
	var was_licking := is_licking
	if is_licking:
		is_licking = false
		state_timer.stop()
		if is_instance_valid(_active_puddle):
			_puddles.erase(_active_puddle)
			_active_puddle.queue_free()
			_active_puddle = null
		lick_interrupted.emit()
		_set_ai_state(AiState.CHASE if target != null else AiState.PATROL)
	super._on_damaged(source_position)
	if not is_dead and not is_stunned and not was_licking and _anti_pogo_cd <= 0.0 and source_position.y < global_position.y - 22.0:
		_anti_pogo_cd = 1.6
		_trigger_anti_pogo()

## Reação anti-pogo: espirra jato de 3 estilhaços de âmbar fervente para cima.
func _trigger_anti_pogo() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin := global_position + Vector2(0, -34.0)
	AudioManager.play(&"sedento_bote_warn", origin)
	for deg: float in [-120.0, -90.0, -60.0]:
		var shard := Area2D.new()
		shard.set_script(preload("res://scripts/projectiles/golem_crystal_shard.gd"))
		shard.set("damage", bite1_damage)
		shard.set("speed", 420.0)
		shard.set("lifetime", 0.48)
		shard.set("tint", Color(1.0, 0.68, 0.18, 0.96))
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = origin
		parent.add_child(shard)

func _apply_knockback(source_position: Vector2) -> void:
	if is_holding or ai_state in [AiState.WINDUP, AiState.ATTACK]:
		return
	super._apply_knockback(source_position)

func _leak_puddle() -> void:
	_puddles = _puddles.filter(func(n: Node2D) -> bool: return is_instance_valid(n))
	if _puddles.size() >= MAX_PUDDLES:
		return
	var puddle := Node2D.new()
	puddle.name = "PocaAmbar%d" % _puddles.size()
	puddle.position = global_position + Vector2(0, 24.0)
	puddle.z_index = 1
	var spr := Sprite2D.new()
	spr.texture = preload("res://assets/sprites/world/vale/sedento_poca_ambar.png")
	spr.scale = Vector2(0.4, 0.4)
	spr.position = Vector2(0, -10)
	puddle.add_child(spr)
	get_parent().add_child(puddle)
	_puddles.append(puddle)
	_puddle_timer.start(puddle_cooldown)
	puddle_created.emit(puddle)

func _pick_puddle() -> Node2D:
	_puddles = _puddles.filter(func(n: Node2D) -> bool: return is_instance_valid(n))
	for p: Node2D in _puddles:
		if absf(p.global_position.x - global_position.x) <= 96.0:
			return p
	return null

func _hook_player_amber() -> void:
	if target is Player:
		var amber: PlayerAmber = (target as Player).get_node_or_null("Amber") as PlayerAmber
		if amber != null and amber != _amber_hooked:
			_unhook_player_amber()
			_amber_hooked = amber
			_amber_hooked.heal_started.connect(_on_player_heal_started)
	elif _amber_hooked != null:
		_unhook_player_amber()

func _unhook_player_amber() -> void:
	if is_instance_valid(_amber_hooked) and _amber_hooked.heal_started.is_connected(_on_player_heal_started):
		_amber_hooked.heal_started.disconnect(_on_player_heal_started)
	_amber_hooked = null

func _on_player_heal_started() -> void:
	if is_dead or is_stunned or target == null:
		return
	if ai_state in [AiState.ATTACK, AiState.WINDUP]:
		return
	if absf(target.global_position.x - global_position.x) <= sniff_range and is_on_floor():
		_start_pounce(true)

func _on_stunned() -> void:
	is_holding = false
	is_licking = false
	super._on_stunned()

func _on_died() -> void:
	is_holding = false
	is_licking = false
	_unhook_player_amber()
	for p: Node2D in _puddles:
		if is_instance_valid(p):
			p.queue_free()
	_puddles.clear()
	GameManager.set_flag(DEFEATED_FLAG)
	var player := GameManager.current_player()
	if player != null:
		GameManager.register_collected(self, player)
	super._on_died()
