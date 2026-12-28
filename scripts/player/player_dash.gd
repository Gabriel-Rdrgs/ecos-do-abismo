extends Node

var player: CharacterBody2D
var dash_duration_timer: Timer
var dash_cooldown_timer: Timer

## Esteira da Passada (Vale dos Colossos): o vento que o gigante deixa leva o dash mais longe, só para o lado da
## corrida. A pegada (ValeFootprint) chama set_wake a cada quadro em que o player está no trecho empurrado.
const WAKE_SPEED := 620.0
const WAKE_DURATION := 0.36
const WAKE_HOLD := 3 # quadros de física que uma chamada vale
## Buffer curto (s): apertar dash um instante antes do cooldown acabar ainda executa no 1º quadro livre.
const DASH_BUFFER_TIME := 0.10
var _wake_direction: int = 0
var _wake_until: int = 0
var _buffer_left: float = 0.0
var _buffer_dir: float = 0.0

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

    if player.claw != null and player.claw.has_signal("clung"):
        if not player.claw.clung.is_connected(_on_clung):
            player.claw.clung.connect(_on_clung)

func _on_clung(_wall_dir: int) -> void:
    restore()

func restore() -> void:
    dash_cooldown_timer.stop()
    player.can_dash = true

func set_wake(direction: int) -> void:
    _wake_direction = direction
    _wake_until = Engine.get_physics_frames() + WAKE_HOLD

func has_wake(direction: int) -> bool:
    return direction == _wake_direction and Engine.get_physics_frames() <= _wake_until

## Atualiza o buffer de dash (chamado no _physics_process do player quando pode agir).
func update_buffer(delta: float, input_direction: float, can_act: bool) -> void:
    if _buffer_left <= 0.0:
        return
    _buffer_left -= delta
    if can_act and not player.is_dashing:
        var dir := input_direction if input_direction != 0.0 else _buffer_dir
        if _execute_dash(dir):
            _buffer_left = 0.0

## Cancela o dash imediatamente no meio da animação (para pulo, pulo duplo, ataque/pogo ou parede — estilo Hollow Knight).
func cancel(restore_move_dir: float = 0.0) -> void:
    if not player.is_dashing:
        return
    player.is_dashing = false
    dash_duration_timer.stop()
    dash_cooldown_timer.start()
    player.velocity.x = restore_move_dir * player.move_speed
    if restore_move_dir != 0.0:
        var new_facing := int(signf(restore_move_dir))
        if new_facing != player.facing_direction:
            player.facing_direction = new_facing
            player.facing_changed.emit(player.facing_direction)

func try_dash(input_direction: float) -> void:
    if not player.abilities.has(PlayerAbilities.DASH):
        return # ainda não ganhou o Dash
    if not _execute_dash(input_direction):
        # Guarda o comando por um instante se o cooldown está quase acabando
        _buffer_left = DASH_BUFFER_TIME
        _buffer_dir = input_direction

func _execute_dash(input_direction: float) -> bool:
    if not player.can_dash or player.is_dashing:
        return false
    # Golpe pesado mantém compromisso; golpe leve pode ser cancelado pelo dash na hora (estilo Hollow Knight)
    if player.is_attacking:
        if player.combat.is_heavy:
            return false
        player.combat.cancel_light_for_dash()
    if player.current_stamina < player.dash_stamina_cost:
        return false

    _buffer_left = 0.0
    player.can_dash = false
    player.is_dashing = true
    player._set_stamina(player.current_stamina - player.dash_stamina_cost)

    var dash_direction: int
    if input_direction != 0:
        dash_direction = int(sign(input_direction))
    else:
        dash_direction = player.facing_direction
    if dash_direction != player.facing_direction:
        player.facing_direction = dash_direction
        player.facing_changed.emit(player.facing_direction)

    player.combat.on_dash_started() # Lâminas Gêmeas: o dash corta a recuperação do golpe
    var carried := has_wake(dash_direction)
    player.velocity.x = dash_direction * (WAKE_SPEED if carried else player.dash_speed)
    player.velocity.y = 0
    player.jump.end_jump()

    dash_duration_timer.start(WAKE_DURATION if carried else player.dash_duration)
    return true

func _on_dash_duration_timeout() -> void:
    player.is_dashing = false
    dash_cooldown_timer.start()

func _on_dash_cooldown_timeout() -> void:
    player.can_dash = true