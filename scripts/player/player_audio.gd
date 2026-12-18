extends Node
class_name PlayerAudio

## Sons do player: só escuta os sinais dele e pede ao AudioManager (não decide nada de jogo).
## Passos: um Timer que só roda enquanto o estado é RUN (2 passos por volta da animação "run").

## Abaixo desta velocidade de queda o pouso não faz som (descer um degrau).
const LAND_MIN_SPEED := 200.0
## Acima desta, pouso pesado (mesmo limite do tremor em player_visuals.gd).
const LAND_HEAVY_SPEED := 640.0

@onready var player: Player = get_parent() as Player
@onready var step_timer: Timer = $StepTimer

var _last_hp := -1

func _ready() -> void:
	# get_node: este _ready roda antes dos @onready do player
	player.state_changed.connect(_on_state_changed)
	player.landed.connect(_on_landed)
	player.jumped.connect(_on_jumped)
	player.hp_changed.connect(_on_hp_changed)
	var combat := player.get_node("Combat")
	combat.attack_started.connect(_on_attack_started)
	combat.pogo_bounced.connect(_on_pogo_bounced)
	combat.heavy_windup_started.connect(_on_heavy_windup_started)
	var mercy := player.get_node("Mercy") as PlayerMercy
	mercy.started.connect(_on_mercy_started)
	(player.get_node("Parry") as PlayerParry).succeeded.connect(_on_parry_succeeded)
	var amber := player.get_node("Amber") as PlayerAmber
	amber.heal_applied.connect(_on_heal_applied)
	var hazard := player.get_node("Hazard") as PlayerHazard
	hazard.return_started.connect(_on_hazard_return_started)
	step_timer.timeout.connect(_on_step_timer_timeout)

func _on_state_changed(previous: Player.State, current: Player.State) -> void:
	if current == Player.State.RUN:
		step_timer.start(0.15) # primeiro pé toca o chão logo depois de começar a correr
	elif previous == Player.State.RUN:
		step_timer.stop()
	match current:
		Player.State.DASH:
			_play(&"dash")
		Player.State.CAST:
			_play(&"cast")
		Player.State.DEAD:
			_play(&"player_death")

func _on_step_timer_timeout() -> void:
	_play(&"step")
	step_timer.start(0.3)

## Numa laje pendurada é o mesmo som do chão, só que "seco" (menos reverberação): a laje é
## uma pedra solta no ar, sem o salão inteiro ecoando embaixo dela.
func _on_landed(fall_speed: float) -> void:
	var bus := &"SFXSeco" if _on_hanging_slab() else &"SFX"
	if fall_speed >= LAND_HEAVY_SPEED:
		_play(&"land_heavy", 0.0, bus)
	elif fall_speed >= LAND_MIN_SPEED:
		# pousos médios um pouco mais fortes que os leves
		var k := (fall_speed - LAND_MIN_SPEED) / (LAND_HEAVY_SPEED - LAND_MIN_SPEED)
		_play(&"land", -4.0 + 4.0 * k, bus)

func _on_hanging_slab() -> bool:
	var hit := player.get_last_slide_collision()
	return hit != null and hit.get_collider() is Node and (hit.get_collider() as Node).is_in_group(&"hanging_slab_body")

func _on_jumped() -> void:
	_play(&"jump")

func _on_attack_started(_direction: Vector2i) -> void:
	var weapon := (player.get_node("Weapons") as PlayerWeapons).current
	_play(weapon.sfx_heavy_swing if bool(player.get_node("Combat").is_heavy) else weapon.sfx_swing)

func _on_heavy_windup_started() -> void:
	_play(&"heavy_windup")

func _on_pogo_bounced(_point: Vector2, precise: bool) -> void:
	_play(&"pogo" if precise else &"pogo_soft")

## Qualquer perda de vida (inimigo, espinhos, abismo) faz o som de dano; a morte tem o seu.
func _on_hp_changed(current: int, _maximum: int) -> void:
	if _last_hp >= 0 and current < _last_hp and current > 0:
		_play(&"player_hurt")
	_last_hp = current

func _on_heal_applied(_healed: int) -> void:
	_play(&"heal")

func _on_hazard_return_started() -> void:
	_play(&"hazard_return")

func _play(id: StringName, volume_offset: float = 0.0, bus: StringName = &"SFX") -> void:
	AudioManager.play(id, player.global_position, volume_offset, bus)

## Parry: lâmina contra lâmina.
func _on_parry_succeeded(_attacker: Node2D) -> void:
	AudioManager.play(&"parry", player.global_position)

## Golpe de misericórdia: o preparo do pesado no começo da cena (o impacto toca "mercy_strike").
func _on_mercy_started(_enemy: EnemyBase) -> void:
	_play(&"heavy_windup")
