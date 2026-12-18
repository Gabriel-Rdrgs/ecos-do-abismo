extends Node

## Recebe os golpes que chegam pela HurtBox do player e decide se eles contam:
## - i-frames: invulnerável durante o dash inteiro e por um tempo depois de levar dano;
## - knockback: empurra o player para longe de quem bateu;
## - o dano em si (HP, morte) continua em player.take_damage().

signal invulnerability_changed(active: bool)

@export var invulnerability_time: float = 0.6
## x = velocidade horizontal do empurrão; y = pulinho para cima (negativo = sobe).
@export var knockback_velocity: Vector2 = Vector2(220.0, -160.0)
@export var knockback_time: float = 0.18

var player: Player
var hurt_box: HurtBox
var invulnerability_timer: Timer
var knockback_timer: Timer

func setup(
	p_player: Player,
	p_hurt_box: HurtBox,
	p_invulnerability_timer: Timer,
	p_knockback_timer: Timer
) -> void:
	player = p_player
	hurt_box = p_hurt_box
	invulnerability_timer = p_invulnerability_timer
	knockback_timer = p_knockback_timer

	hurt_box.hurt.connect(_on_hurt)
	invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
	knockback_timer.timeout.connect(_on_knockback_timeout)

func is_invulnerable() -> bool:
	return player.is_dead or player.is_dashing or not invulnerability_timer.is_stopped()

## Liga os i-frames normais sem empurrão (usado ao voltar dos espinhos).
func start_invulnerability() -> void:
	invulnerability_timer.start(invulnerability_time)
	invulnerability_changed.emit(true)

## Limpa i-frames e knockback (usado ao renascer).
func reset() -> void:
	if not invulnerability_timer.is_stopped():
		invulnerability_timer.stop()
		invulnerability_changed.emit(false)
	knockback_timer.stop()
	player.is_knocked_back = false

func _on_hurt(amount: int, source_position: Vector2) -> void:
	if is_invulnerable():
		return

	# armadura do preparo (Machado): perde a vida, mas não é empurrado nem perde o golpe
	if player.combat.has_armor(amount):
		player.take_damage(amount, true)
		if player.is_dead:
			return
		GameFeel.hitstop(0.05)
		GameFeel.shake(3.0, 0.15)
		invulnerability_timer.start(invulnerability_time)
		invulnerability_changed.emit(true)
		player.combat.armor_held.emit()
		return

	player.take_damage(amount)
	GameFeel.hitstop(0.09)
	GameFeel.shake(6.0, 0.25)
	if player.is_dead:
		return

	invulnerability_timer.start(invulnerability_time)
	invulnerability_changed.emit(true)
	_apply_knockback(source_position)

func _apply_knockback(source_position: Vector2) -> void:
	var direction := -player.facing_direction
	if source_position != Vector2.INF and not is_equal_approx(source_position.x, player.global_position.x):
		direction = 1 if player.global_position.x > source_position.x else -1

	player.velocity = Vector2(knockback_velocity.x * direction, knockback_velocity.y)
	player.is_knocked_back = true
	player.jump.end_jump() # o empurrão manda no movimento: soltar o pulo não corta
	knockback_timer.start(knockback_time)

func _on_knockback_timeout() -> void:
	player.is_knocked_back = false

func _on_invulnerability_timeout() -> void:
	invulnerability_changed.emit(false)
