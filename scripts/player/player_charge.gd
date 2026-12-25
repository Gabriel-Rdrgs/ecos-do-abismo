extends Node
class_name PlayerCharge

## Investida do Colosso (habilidade "investida", ganha do Colosso Veloz no Vale): baixo + SEGURAR o dash.
## - No chão ou agarrado numa parede lisa: carrega `charge_time` s, parado. Soltou antes: nada acontece, e não gasta nada.
## - Soltou carregada: corre em linha reta até `max_tiles`, sem cair. Cada inimigo no caminho leva um golpe pesado, uma vez.
## - Para na parede, no pulo, no dash, num golpe levado antes de sair, ou no fim da distância.
## Correndo, conta como dash (`is_dashing`): os mesmos i-frames, a mesma pose, e nenhuma outra ação começa.
## O dash comum não muda: sem "baixo" apertado, ou sem a habilidade, o dash sai na hora, como sempre.
## O player chama `try_start()` no aperto do dash e `update()` a cada quadro de física, antes do move_and_slide.

signal charge_started
signal charged
signal launched(direction: int)
signal ended

const ABILITY: StringName = &"investida"
const TILE := 32.0
const PRINT: Texture2D = preload("res://assets/sprites/world/vale/vale_pegada.png")
const TEAL := Color(0.45, 1.0, 0.92)

enum Phase { IDLE, CHARGING, RUNNING }

@export var charge_time: float = 0.6
@export var speed: float = 640.0
@export var max_tiles: float = 18.0
@export var stamina_cost: float = 30.0

var player: Player
var phase: Phase = Phase.IDLE
var _held: float = 0.0
var _direction: int = 1
var _start_x: float = 0.0
var _steps: int = 0
var _area: Area2D
var _glow: CPUParticles2D

var is_active: bool:
	get:
		return phase != Phase.IDLE

func setup(p_player: Player) -> void:
	player = p_player
	_area = Area2D.new()
	_area.name = "ChargeArea"
	_area.collision_layer = 2
	_area.collision_mask = 8
	_area.monitoring = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, 48)
	shape.shape = rect
	_area.add_child(shape)
	_area.area_entered.connect(_on_area_entered)
	player.add_child.call_deferred(_area)
	_glow = _make_glow()
	player.add_child.call_deferred(_glow)

## true = o aperto do dash virou o começo da Investida.
func try_start() -> bool:
	if not player.abilities.has(ABILITY) or not Input.is_action_pressed("move_down") or is_active:
		return false
	if not (player.is_on_floor() or player.claw.is_clinging) or player.is_attacking or player.is_dashing:
		return false
	if player.current_stamina < stamina_cost:
		return false
	phase = Phase.CHARGING
	_held = 0.0
	_glow.emitting = true
	AudioManager.play(&"investida_carga", player.global_position)
	charge_started.emit()
	return true

func update(delta: float) -> void:
	match phase:
		Phase.CHARGING:
			player.velocity = Vector2.ZERO # agarrado na parede, também não escorrega
			var before := _held
			_held += delta
			if before < charge_time and _held >= charge_time:
				_glow.speed_scale = 2.0
				AudioManager.play(&"investida_pronta", player.global_position)
				charged.emit()
			if player.is_knocked_back or player.is_dead:
				_end()
			elif Input.is_action_just_pressed("jump"):
				_end()
			elif not Input.is_action_pressed("dash"):
				if _held >= charge_time:
					_launch()
				else:
					_end()
		Phase.RUNNING:
			_break_crystals()
			var ran := absf(player.global_position.x - _start_x)
			if ran >= max_tiles * TILE or player.is_dead or player.hazard.is_returning \
					or (ran > 4.0 and player.is_on_wall()) \
					or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("dash"):
				if player.is_on_wall():
					GameFeel.shake(4.0, 0.2)
				_end()
				return
			player.velocity = Vector2(_direction * speed, 0.0)
			if ran >= _steps * 64.0:
				_leave_print()
				_steps += 1

## Quebra qualquer cristal grosso logo à frente antes do move_and_slide: o player atravessa sem parar.
func _break_crystals() -> void:
	var reach := 26.0
	var x0 := player.global_position.x - 10.0 + (0.0 if _direction > 0 else -reach)
	var probe := Rect2(x0, player.global_position.y - 26.0, 20.0 + reach, 52.0)
	for node: Node in player.get_tree().get_nodes_in_group(CavernasTileArt.CRYSTAL_GROUP):
		if node is CavernasTileArt and not (node as CavernasTileArt).is_crystal_broken():
			if probe.intersects((node as CavernasTileArt).crystal_global_rect()):
				(node as CavernasTileArt).shatter(_direction, player)

## Levou um golpe carregando: a corrida não sai (player.take_damage).
func interrupt() -> void:
	if phase == Phase.CHARGING:
		_end()

func _launch() -> void:
	phase = Phase.RUNNING
	_direction = player.facing_direction
	_start_x = player.global_position.x
	_steps = 0
	player._set_stamina(player.current_stamina - stamina_cost)
	player.jump.end_jump()
	player.is_dashing = true
	player.can_dash = false
	player.global_position.y -= 3.0 # sai do chão: senão agarra na quina do outro lado do vão
	player.velocity = Vector2(_direction * speed, 0.0)
	_area.monitoring = true
	AudioManager.play(&"investida_corre", player.global_position)
	GameFeel.shake(4.0, 0.25)
	launched.emit(_direction)

func _end() -> void:
	var was_running := phase == Phase.RUNNING
	phase = Phase.IDLE
	_glow.emitting = false
	_glow.speed_scale = 1.0
	if was_running:
		_area.set_deferred("monitoring", false)
		player.is_dashing = false
		player.velocity.x = 0.0
		if player.test_move(player.global_transform, Vector2(0, 8)): # corre 3 px acima do chão: volta a pisar
			player.move_and_collide(Vector2(0, 8))
		player.dash_cooldown_timer.start()
	ended.emit()

func _on_area_entered(area: Area2D) -> void:
	var box := area as HurtBox
	if box == null or box == player.hurt_box:
		return
	var weapon := player.weapons.current
	var damage := player.memories.melee_damage(CombatCalculator.calculate_heavy_damage(player.stats, weapon))
	box.take_damage(damage, player.global_position, CombatCalculator.calculate_posture_damage(true, weapon), true)
	AudioManager.play(weapon.sfx_hit if box.get_parent() is EnemyBase else &"hit_stone", box.global_position)
	GameFeel.hitstop(0.05)

## A pegada acesa que fica no ar a cada passo.
func _leave_print() -> void:
	var s := Sprite2D.new()
	s.texture = PRINT
	s.region_enabled = true
	s.region_rect = Rect2(280, 0, 280, 79)
	s.scale = Vector2(0.24 * _direction, 0.24)
	s.modulate = Color(TEAL, 0.95)
	s.position = player.position + Vector2(0, 30)
	player.get_parent().add_child(s)
	var t := s.create_tween()
	t.tween_interval(0.25)
	t.tween_property(s, "modulate:a", 0.0, 0.6)
	t.tween_callback(s.queue_free)

func _make_glow() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "ChargeGlow"
	p.emitting = false
	p.amount = 26
	p.lifetime = 0.45
	p.position = Vector2(0, 24)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(30, 3)
	p.direction = Vector2.UP
	p.spread = 12.0
	p.gravity = Vector2(0, -160)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.6
	p.color = Color(TEAL, 0.85)
	return p
