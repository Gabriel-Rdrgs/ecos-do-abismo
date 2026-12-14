extends Node

## Ataque corpo a corpo do player, em três direções:
## - lado (padrão), para onde ele está olhando;
## - cima (segurando W/↑), no chão ou no ar;
## - baixo (segurando S/↓), só no ar. Acertar algo com o golpe para baixo dá um
##   "pogo": o player quica para cima, ganha o dash de volta e pode continuar no ar.

## Disparado quando um golpe começa. direction: (±1, 0) lado, (0, -1) cima, (0, 1) baixo.
signal attack_started(direction: Vector2i)
## Disparado quando o golpe para baixo acerta algo e o player quica.
## point = posição global da ponta da espada (onde o visual cria o anel de ressonância).
signal pogo_bounced(point: Vector2)

## Velocidade vertical do quique do pogo (negativa = para cima). 0 desliga o pogo.
@export var pogo_velocity: float = -400.0

## Hitboxes de cima e de baixo (a do lado vem da cena: AttackArea/CollisionShape2D).
## Posição relativa ao centro do corpo (o corpo tem 20x56, de -28 a +28 no y).
const UP_OFFSET := Vector2(0, -50)
const UP_SIZE := Vector2(48, 48)
const DOWN_OFFSET := Vector2(0, 46)
const DOWN_SIZE := Vector2(40, 48)

var player: CharacterBody2D
var attack_area: Area2D
var attack_duration_timer: Timer
var attack_cooldown_timer: Timer

## Direção do golpe atual (vale do início ao fim do golpe).
var attack_direction: Vector2i = Vector2i.RIGHT

## Forma da hitbox e sua posição na cena (lado direito). Espelhada quando o player olha para a esquerda.
var _attack_shape: CollisionShape2D
var _rect: RectangleShape2D
var _side_offset: Vector2
var _side_size: Vector2
## Cada golpe para baixo quica no máximo uma vez (mesmo acertando dois inimigos).
var _pogo_used: bool = false

func setup(
    p_player: CharacterBody2D,
    p_attack_area: Area2D,
    p_attack_duration_timer: Timer,
    p_attack_cooldown_timer: Timer
) -> void:
    player = p_player
    attack_area = p_attack_area
    attack_duration_timer = p_attack_duration_timer
    attack_cooldown_timer = p_attack_cooldown_timer

    _attack_shape = attack_area.get_node("CollisionShape2D") as CollisionShape2D
    # Cópia própria: vamos mudar o tamanho da forma, e o recurso da cena é compartilhado.
    _rect = (_attack_shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
    _attack_shape.shape = _rect
    _side_offset = _attack_shape.position
    _side_size = _rect.size

    attack_area.monitoring = false

    if not attack_area.area_entered.is_connected(_on_attack_area_area_entered):
        attack_area.area_entered.connect(_on_attack_area_area_entered)

    if not attack_duration_timer.timeout.is_connected(_on_attack_duration_timeout):
        attack_duration_timer.timeout.connect(_on_attack_duration_timeout)

    if not attack_cooldown_timer.timeout.is_connected(_on_attack_cooldown_timeout):
        attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)

func try_attack() -> void:
    if not player.can_attack or player.is_dashing:
        return

    if player.current_stamina < player.attack_stamina_cost:
        return

    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - player.attack_stamina_cost)

    attack_direction = _read_attack_direction()
    _pogo_used = false
    update_attack_area_direction()

    attack_area.monitoring = true
    attack_duration_timer.start()
    attack_started.emit(attack_direction)

## Cima vence baixo; baixo só vale no ar (no chão, S + ataque é um golpe normal).
func _read_attack_direction() -> Vector2i:
    if Input.is_action_pressed("move_up"):
        return Vector2i.UP
    if Input.is_action_pressed("move_down") and not player.is_on_floor():
        return Vector2i.DOWN
    return Vector2i(player.facing_direction, 0)

## Chamado todo frame pelo player: o golpe de lado acompanha a direção em que ele olha.
func update_attack_area_direction() -> void:
    if attack_direction == Vector2i.UP:
        _attack_shape.position = UP_OFFSET
        _rect.size = UP_SIZE
    elif attack_direction == Vector2i.DOWN:
        _attack_shape.position = DOWN_OFFSET
        _rect.size = DOWN_SIZE
    else:
        attack_direction = Vector2i(player.facing_direction, 0)
        _attack_shape.position = Vector2(_side_offset.x * player.facing_direction, _side_offset.y)
        _rect.size = _side_size

func _on_attack_duration_timeout() -> void:
    attack_area.monitoring = false
    player.is_attacking = false
    attack_cooldown_timer.start()

func _on_attack_cooldown_timeout() -> void:
    player.can_attack = true
    # Entre golpes a hitbox volta a ser a do lado (é a que o editor mostra).
    attack_direction = Vector2i(player.facing_direction, 0)

## Só HurtBoxes recebem dano (Layer 8). Cada golpe atinge cada HurtBox uma vez,
## porque area_entered só dispara quando a área entra (ou quando o monitoring liga).
func _on_attack_area_area_entered(area: Area2D) -> void:
    if not area is HurtBox:
        return
    var damage := CombatCalculator.calculate_physical_damage(player.stats)
    (area as HurtBox).take_damage(damage, player.global_position)
    # Eco Residual: acertar logo depois de apanhar devolve parte da vida perdida
    # (só criatura conta: bater em parede rachada não cura)
    if not area.get_parent() is BreakableWall:
        (player as Player).residual.on_hit_dealt(damage)
    if attack_direction == Vector2i.DOWN:
        _pogo()

## Quique do golpe para baixo: sobe de novo e recupera o dash (como se tivesse tocado o chão).
## Para desligar o pogo no jogo todo, ponha pogo_velocity = 0 no Inspector do nó Combat.
func _pogo() -> void:
    if _pogo_used or pogo_velocity >= 0.0:
        return
    _pogo_used = true
    player.velocity.y = pogo_velocity
    player.can_dash = true
    pogo_bounced.emit(player.global_position + DOWN_OFFSET)
