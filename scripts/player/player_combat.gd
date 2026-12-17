extends Node

## Ataque corpo a corpo do player, em três direções:
## - lado (padrão), para onde ele está olhando;
## - cima (segurando W/↑), no chão ou no ar;
## - baixo (segurando S/↓), só no ar. Acertar algo com o golpe para baixo dá um
##   "pogo": o player quica para cima, ganha o dash de volta e pode continuar no ar.
## Golpe pesado (L / RT): só de lado, com preparo (o corpo ergue a espada), mais alcance, dano e
## stamina; no chão o player quase para. Apanhar durante o preparo cancela o golpe.

## Disparado quando um golpe começa. direction: (±1, 0) lado, (0, -1) cima, (0, 1) baixo.
signal attack_started(direction: Vector2i)
## Disparado quando o golpe para baixo acerta algo e o player quica.
## point = posição global da ponta da espada (onde o visual cria o anel de ressonância).
## precise = o golpe acertou logo depois de começar (pogo bem executado: devolve stamina).
signal pogo_bounced(point: Vector2, precise: bool)
## Golpe pesado: começou o preparo (o golpe sai em heavy_windup s, com attack_started).
signal heavy_windup_started
## Golpe pesado cancelado no preparo (apanhou).
signal heavy_interrupted

## Velocidade vertical do quique do pogo (negativa = para cima). 0 desliga o pogo.
@export var pogo_velocity: float = -400.0
## Pogo bem executado: o golpe para baixo acertou até este tempo (s) depois de começar,
## ou seja, o jogador apertou perto de encostar no alvo. Ver CombatCalculator.calculate_pogo_refund.
@export var pogo_precise_window: float = 0.08
## Fração do custo do golpe devolvida num pogo preciso em obstáculo (espinhos, parede rachada).
@export var pogo_obstacle_refund: float = 0.85
## Fração devolvida num pogo preciso em inimigo (só o 1º quique em cada inimigo por salto).
@export var pogo_enemy_refund: float = 0.5
## Impacto ao acertar uma criatura: pausa curtinha (s) e tremor da câmera (px).
@export var hit_stop_time: float = 0.045
@export var hit_shake: float = 2.5

@export_group("Golpe pesado")
@export var heavy_stamina_cost: float = 20.0
## Preparo (s) antes de a lâmina sair: o aviso para o inimigo e o risco para o jogador.
@export var heavy_windup: float = 0.28
## Tempo (s) com a hitbox ligada.
@export var heavy_active: float = 0.16
## Recuperação (s) depois do golpe, antes de poder atacar de novo (o golpe leve tem 0,30).
@export var heavy_recovery: float = 0.42
## Hitbox do golpe pesado = hitbox de lado × isto (a borda perto do corpo fica no lugar).
@export var heavy_reach: Vector2 = Vector2(1.5, 1.4)
## No chão, durante o preparo e o golpe, anda a esta fração da velocidade.
@export var heavy_move_factor: float = 0.15
@export var heavy_hit_stop_time: float = 0.09
@export var heavy_shake: float = 6.0
@export_group("")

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
## Último inimigo em que quicou neste salto (0 = nenhum). Zera ao tocar o chão.
var _last_pogo_enemy: int = 0
## O golpe atual é o pesado (do preparo até o fim da recuperação).
var is_heavy: bool = false
## Está no preparo do golpe pesado (a lâmina ainda não saiu).
var is_heavy_windup: bool = false
var _windup_timer: Timer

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

    if _windup_timer == null:
        _windup_timer = Timer.new()
        _windup_timer.name = "HeavyWindupTimer"
        _windup_timer.one_shot = true
        _windup_timer.timeout.connect(_on_heavy_windup_timeout)
        add_child(_windup_timer)

func try_attack() -> void:
    if not player.can_attack or player.is_dashing:
        return

    if player.current_stamina < player.attack_stamina_cost:
        return

    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - player.attack_stamina_cost)

    is_heavy = false
    attack_direction = _read_attack_direction()
    _pogo_used = false
    update_attack_area_direction()

    attack_area.monitoring = true
    attack_duration_timer.start(player.attack_duration)
    attack_cooldown_timer.wait_time = player.attack_cooldown
    attack_started.emit(attack_direction)

## Golpe pesado: sempre de lado (no chão ou no ar), nunca quica. O dano entra no fim do preparo.
func try_heavy_attack() -> void:
    if not player.can_attack or player.is_dashing:
        return
    if player.current_stamina < heavy_stamina_cost:
        return

    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - heavy_stamina_cost)

    is_heavy = true
    is_heavy_windup = true
    attack_direction = Vector2i(player.facing_direction, 0)
    _pogo_used = true
    update_attack_area_direction()
    _windup_timer.start(heavy_windup)
    heavy_windup_started.emit()

func _on_heavy_windup_timeout() -> void:
    is_heavy_windup = false
    update_attack_area_direction()
    attack_area.monitoring = true
    attack_duration_timer.start(heavy_active)
    attack_cooldown_timer.wait_time = heavy_recovery
    attack_started.emit(attack_direction)

## Apanhou no preparo: o golpe pesado não sai (a stamina já foi gasta: é o risco).
func interrupt_heavy() -> void:
    if not is_heavy_windup:
        return
    _windup_timer.stop()
    is_heavy_windup = false
    player.is_attacking = false
    attack_cooldown_timer.wait_time = heavy_recovery
    attack_cooldown_timer.start()
    heavy_interrupted.emit()

## Andando no chão durante o golpe pesado: velocidade × heavy_move_factor.
func move_factor() -> float:
    if is_heavy and player.is_attacking and player.is_on_floor():
        return heavy_move_factor
    return 1.0

## Cima vence baixo; baixo só vale no ar (no chão, S + ataque é um golpe normal).
func _read_attack_direction() -> Vector2i:
    if Input.is_action_pressed("move_up"):
        return Vector2i.UP
    if Input.is_action_pressed("move_down") and not player.is_on_floor():
        return Vector2i.DOWN
    return Vector2i(player.facing_direction, 0)

## Chamado todo frame pelo player: o golpe de lado acompanha a direção em que ele olha.
func update_attack_area_direction() -> void:
    if _last_pogo_enemy != 0 and player.is_on_floor():
        _last_pogo_enemy = 0
    if attack_direction == Vector2i.UP:
        _attack_shape.position = UP_OFFSET
        _rect.size = UP_SIZE
    elif attack_direction == Vector2i.DOWN:
        _attack_shape.position = DOWN_OFFSET
        _rect.size = DOWN_SIZE
    else:
        attack_direction = Vector2i(player.facing_direction, 0)
        var size := _side_size
        var offset_x := _side_offset.x
        if is_heavy:
            # maior, mas a borda perto do corpo fica onde estava
            size = _side_size * heavy_reach
            offset_x = _side_offset.x - _side_size.x / 2.0 + size.x / 2.0
        _attack_shape.position = Vector2(offset_x * player.facing_direction, _side_offset.y)
        _rect.size = size

func _on_attack_duration_timeout() -> void:
    attack_area.monitoring = false
    player.is_attacking = false
    attack_cooldown_timer.start()

func _on_attack_cooldown_timeout() -> void:
    player.can_attack = true
    is_heavy = false
    # Entre golpes a hitbox volta a ser a do lado (é a que o editor mostra).
    attack_direction = Vector2i(player.facing_direction, 0)

## Só HurtBoxes recebem dano (Layer 8). Cada golpe atinge cada HurtBox uma vez,
## porque area_entered só dispara quando a área entra (ou quando o monitoring liga).
func _on_attack_area_area_entered(area: Area2D) -> void:
    if not area is HurtBox:
        return
    var damage := CombatCalculator.calculate_heavy_damage(player.stats) if is_heavy \
        else CombatCalculator.calculate_physical_damage(player.stats)
    # o inimigo ajusta pelo atordoamento e pela afinidade (EnemyBase._on_hit); a postura vai junto.
    # Lâmina encantada (rito, sebo): o golpe leva uma parte extra de outro tipo (PlayerBuffs).
    var parts := { Damage.Type.PHYSICAL: damage }
    parts.merge((player as Player).buffs.enchant_parts(damage))
    (area as HurtBox).take_mixed_damage(parts, player.global_position,
        CombatCalculator.calculate_posture_damage(is_heavy), is_heavy)
    # imune a físico: o inimigo toca o "tinido" (EnemyBase), sem o som de carne e sem curar
    var immune := _is_immune(area) and parts.size() == 1
    if not area.is_in_group(BellRing.GROUP) and not immune: # o sino tem o som dele (BellRing)
        AudioManager.play(&"hit" if _is_enemy_target(area) else &"hit_stone", area.global_position)
    if is_heavy:
        AudioManager.play(&"heavy_hit", area.global_position)
    # Eco Residual: acertar logo depois de apanhar devolve parte da vida perdida
    # (só criatura conta: bater em parede rachada ou espinhos não cura)
    if _is_enemy_target(area) and not immune:
        (player as Player).residual.on_hit_dealt(damage)
        GameFeel.hitstop(heavy_hit_stop_time if is_heavy else hit_stop_time)
        GameFeel.shake(heavy_shake if is_heavy else hit_shake, 0.18 if is_heavy else 0.12)
    else:
        # pedra (parede rachada, espinhos): só treme
        GameFeel.shake((heavy_shake if is_heavy else hit_shake) * 0.5, 0.08)
    if attack_direction == Vector2i.DOWN:
        _pogo(area)

## Quique do golpe para baixo: sobe de novo e recupera o dash (como se tivesse tocado o chão).
## Se foi bem executado, devolve parte da stamina do golpe (o cálculo fica no CombatCalculator).
## Para desligar o pogo no jogo todo, ponha pogo_velocity = 0 no Inspector do nó Combat.
func _pogo(target: Area2D) -> void:
    if _pogo_used or pogo_velocity >= 0.0:
        return
    _pogo_used = true
    player.velocity.y = pogo_velocity
    player.can_dash = true
    (player as Player).jump.end_jump() # soltar o espaço não corta o quique

    var hit_delay := attack_duration_timer.wait_time - attack_duration_timer.time_left
    var precise := hit_delay <= pogo_precise_window
    var is_enemy := _is_enemy_target(target)
    var repeated := is_enemy and target.get_instance_id() == _last_pogo_enemy
    if is_enemy:
        _last_pogo_enemy = target.get_instance_id()
    var ratio := pogo_enemy_refund if is_enemy else pogo_obstacle_refund
    var refund := CombatCalculator.calculate_pogo_refund(
        player.attack_stamina_cost, precise, ratio, repeated)
    if refund > 0.0:
        player._set_stamina(player.current_stamina + refund)
    pogo_bounced.emit(player.global_position + DOWN_OFFSET, precise)

## Obstáculo = parede rachada ou qualquer área no grupo "pogo_obstacle" (espinhos, no futuro).
## O resto (HurtBox de criatura, inclusive o dummy) conta como inimigo.
## O alvo é um inimigo imune a dano físico? (O pogo continua valendo: dá para quicar nele.)
func _is_immune(target: Area2D) -> bool:
    var enemy := target.get_parent() as EnemyBase
    return enemy != null and enemy.affinity(Damage.Type.PHYSICAL) == Damage.Affinity.IMMUNE

func _is_enemy_target(target: Area2D) -> bool:
    return not (target.get_parent() is BreakableWall or target.is_in_group(&"pogo_obstacle"))
