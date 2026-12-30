extends EnemyBase
class_name CavernasEcoRetido

## Eco Retido (Cavernas de Cristal): o duelista. Resposta principal: PARRY no golpe verdadeiro.
## - Flutua (sem gravidade) atrás do jogador; atravessa o jogador, não atravessa parede.
## - Golpe com eco: aviso `windup_time` (teal), corte; `echo_delay` s depois do corte um eco repete o
##   mesmo corte no mesmo lugar.
## - Parry no corte verdadeiro: o eco se desfaz e ele fica ATORDOADO na hora.
## - Parry no eco: só tira metade da postura (parry_posture_ratio = 0,5).
## - Some e volta: depois de 2 golpes seguidos (ou a cada `fade_every` s perseguindo) fica
##   transparente `fade_time` s (golpes e magia passam) e reaparece a `reappear_distance` px do
##   jogador, de frente, já no aviso.
## Números: docs/01_game_design/inimigos_cavernas.md (seção 2). Visual: CavernasEcoRetidoVisuals.
##
## Nós extras: DetectionArea, AttackHitbox, StateTimer, FadeTimer.

signal ai_state_changed(state: AiState)
## O eco do corte saiu (true) ou foi desfeito pelo parry (false). Para testes e visual.
signal echo_resolved(happened: bool)

enum AiState { HOVER, CHASE, WINDUP, CUT, ECHO_WAIT, ECHO, RECOVER, FADE }

@export var float_speed: float = 70.0
## Altura em que ele flutua acima dos pés do jogador (px).
@export var float_height: float = 6.0
@export var attack_range: float = 48.0
@export var windup_time: float = 0.4
@export var cut_active_time: float = 0.1
@export var echo_delay: float = 0.45
@export var recover_time: float = 0.5
@export var attack_damage: int = 77
@export var echo_damage: int = 61
@export var fade_time: float = 0.6
@export var fade_every: float = 4.0
@export var reappear_distance: float = 64.0
## Golpes levados seguidos (sem pausa maior que `combo_window` s) que o fazem sumir.
@export var hits_to_fade: int = 2
@export var combo_window: float = 1.2
@export var death_fall_gravity: float = 700.0

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var state_timer: Timer = $StateTimer
@onready var fade_timer: Timer = $FadeTimer

var ai_state: AiState = AiState.HOVER
var target: Player = null
var _hits_in_row: int = 0
var _last_hit_time: float = -100.0
var _attack_offset: Vector2
var _home: Vector2

func _ready() -> void:
	super._ready()
	state_sounds = { AiState.WINDUP: &"eco_retido_windup", AiState.CUT: &"eco_retido_cut", AiState.ECHO: &"eco_retido_echo" }
	affinity_physical = Damage.Affinity.RESISTANT
	gravity = 0.0
	_home = global_position
	_attack_offset = attack_shape.position
	attack_hitbox.monitoring = false
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	attack_hitbox.area_entered.connect(_on_attack_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	fade_timer.timeout.connect(_on_fade_timer_timeout)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_dead:
		return
	if ai_state in [AiState.WINDUP, AiState.CUT, AiState.ECHO_WAIT, AiState.ECHO, AiState.RECOVER] or is_stunned:
		velocity.y = move_toward(velocity.y, 0.0, 600.0 * delta)

func _ai_process(_delta: float) -> void:
	match ai_state:
		AiState.HOVER:
			if target != null:
				_set_state(AiState.CHASE)
				fade_timer.start(fade_every)
				return
			velocity = (_home - global_position).limit_length(float_speed * 0.5)
		AiState.CHASE:
			if target == null:
				fade_timer.stop()
				_set_state(AiState.HOVER)
				return
			var goal := target.global_position + Vector2(0, -float_height)
			var to := goal - global_position
			set_facing(1 if to.x > 0.0 else -1)
			if absf(to.x) <= attack_range and absf(to.y) < 40.0:
				_start(AiState.WINDUP, windup_time)
			else:
				velocity = to.normalized() * float_speed
		_:
			velocity.x = 0.0

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	velocity = Vector2.ZERO
	_set_state(state)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			attack_hitbox.monitoring = true
			_start(AiState.CUT, cut_active_time)
		AiState.CUT:
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.ECHO_WAIT, maxf(echo_delay - cut_active_time, 0.01))
		AiState.ECHO_WAIT:
			attack_hitbox.monitoring = true
			echo_resolved.emit(true)
			_start(AiState.ECHO, cut_active_time)
		AiState.ECHO:
			attack_hitbox.set_deferred("monitoring", false)
			_start(AiState.RECOVER, recover_time)
		AiState.RECOVER:
			_back_to_chase()
		AiState.FADE:
			_reappear()

func _back_to_chase() -> void:
	_set_state(AiState.CHASE if target != null else AiState.HOVER)
	if target != null:
		fade_timer.start(fade_every)

func _on_attack_area_entered(area: Area2D) -> void:
	strike(area, attack_damage if ai_state == AiState.CUT else echo_damage)

## Parry no corte verdadeiro: o eco não sai e ele fica atordoado na hora. No eco: o normal
## (metade da postura, pelo parry_posture_ratio).
func receive_parry() -> void:
	if is_dead or _ignores_hits():
		return
	if ai_state != AiState.CUT or posture == null:
		super.receive_parry()
		return
	parried.emit()
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	echo_resolved.emit(false)
	posture.take(posture.max_posture * 2.0) # quebra: atordoado

func _on_parried() -> void:
	# parry no eco sem quebrar a postura: o golpe acaba e ele recua um instante
	if ai_state == AiState.ECHO:
		state_timer.stop()
		attack_hitbox.set_deferred("monitoring", false)
		_start(AiState.RECOVER, recover_time)

func _on_damaged(source_position: Vector2) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_hits_in_row = _hits_in_row + 1 if now - _last_hit_time <= combo_window else 1
	_last_hit_time = now
	# Anti-pogo: golpe vindo de cima dispara um pulso ascendente de eco acima do fantasma.
	var from_above := source_position != Vector2.INF and source_position.y < global_position.y - 18.0
	if from_above and not is_stunned and ai_state != AiState.FADE:
		_trigger_anti_pogo()
	if _hits_in_row >= hits_to_fade and not is_stunned and ai_state != AiState.FADE:
		_start_fade()

## Pulso ascendente não aparável que pune quem tenta matar o Eco Retido só no pogo.
func _trigger_anti_pogo() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var origin := global_position + Vector2(0, -34.0)
	AudioManager.play(&"eco_retido_echo", origin)
	for deg: float in [-115.0, -90.0, -65.0]:
		var shard := Area2D.new()
		shard.set_script(preload("res://scripts/projectiles/golem_crystal_shard.gd"))
		shard.set("damage", echo_damage)
		shard.set("speed", 390.0)
		shard.set("lifetime", 0.45)
		shard.set("direction", Vector2.RIGHT.rotated(deg_to_rad(deg)))
		shard.global_position = origin
		parent.add_child(shard)

func _on_fade_timer_timeout() -> void:
	if ai_state == AiState.CHASE and not is_stunned:
		_start_fade()

func _start_fade() -> void:
	_hits_in_row = 0
	fade_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	hurt_box.set_deferred("monitorable", false) # golpes e magia passam através
	_start(AiState.FADE, fade_time)

## Reaparece a `reappear_distance` px do jogador, de frente, já avisando o corte.
func _reappear() -> void:
	hurt_box.set_deferred("monitorable", true)
	if target == null:
		_back_to_chase()
		return
	var side := 1 if global_position.x >= target.global_position.x else -1
	var spot := target.global_position + Vector2(side * reappear_distance, -float_height)
	if test_move(Transform2D(0.0, spot), Vector2.ZERO):
		spot = target.global_position + Vector2(-side * reappear_distance, -float_height)
		if test_move(Transform2D(0.0, spot), Vector2.ZERO):
			spot = global_position # sem espaço dos dois lados: volta onde estava
	global_position = spot
	set_facing(1 if target.global_position.x > global_position.x else -1)
	_start(AiState.WINDUP, windup_time)

func _ignores_hits() -> bool:
	return in_mercy or ai_state == AiState.FADE

## Sem knockback no ar: flutua parado um instante (o golpe não o joga longe).
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_facing_changed() -> void:
	attack_shape.position = Vector2(_attack_offset.x * facing_direction, _attack_offset.y)

func _on_stunned() -> void:
	state_timer.stop()
	fade_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	hurt_box.set_deferred("monitorable", true)
	_set_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_back_to_chase()

func _on_died() -> void:
	state_timer.stop()
	fade_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	gravity = death_fall_gravity
