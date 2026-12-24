extends Node

var player: CharacterBody2D
var dash_duration_timer: Timer
var dash_cooldown_timer: Timer

## Esteira da Passada (Vale dos Colossos): o vento que o gigante deixa leva o dash mais longe, só para o lado da
## corrida. A pegada (ValeFootprint) chama set_wake a cada quadro em que o player está no trecho empurrado.
const WAKE_SPEED := 620.0
const WAKE_DURATION := 0.36
const WAKE_HOLD := 3 # quadros de física que uma chamada vale
var _wake_direction: int = 0
var _wake_until: int = 0

func setup(
    p_player: CharacterBody2D,
    p_dash_duration_timer: Timer,
    p_dash_cooldown_timer: Timer
) -> void:
    player = p_player
    dash_duration_timer = p_dash_duration_timer
    dash_cooldown_timer = p_dash_cooldown_timer

    if not dash_duration_timer.timeout.is_connected(_on_dash_duration_timeout):
        dash_duration_timer.timeout.connect(_on_dash_duration_timeout)

    if not dash_cooldown_timer.timeout.is_connected(_on_dash_cooldown_timeout):
        dash_cooldown_timer.timeout.connect(_on_dash_cooldown_timeout)

func set_wake(direction: int) -> void:
    _wake_direction = direction
    _wake_until = Engine.get_physics_frames() + WAKE_HOLD

func has_wake(direction: int) -> bool:
    return direction == _wake_direction and Engine.get_physics_frames() <= _wake_until

func try_dash(input_direction: float) -> void:
    if not player.can_dash or player.is_attacking:
        return
    if not player.abilities.has(PlayerAbilities.DASH):
        return # ainda não ganhou o Dash
    if player.current_stamina < player.dash_stamina_cost:
        return

    player.can_dash = false
    player.is_dashing = true
    player._set_stamina(player.current_stamina - player.dash_stamina_cost)

    var dash_direction: int
    if input_direction != 0:
        dash_direction = int(sign(input_direction))
    else:
        dash_direction = player.facing_direction

    player.combat.on_dash_started() # Lâminas Gêmeas: o dash corta a recuperação do golpe
    var carried := has_wake(dash_direction)
    player.velocity.x = dash_direction * (WAKE_SPEED if carried else player.dash_speed)
    player.velocity.y = 0
    player.jump.end_jump()

    dash_duration_timer.start(WAKE_DURATION if carried else player.dash_duration)

func _on_dash_duration_timeout() -> void:
    player.is_dashing = false
    dash_cooldown_timer.start()

func _on_dash_cooldown_timeout() -> void:
    player.can_dash = true