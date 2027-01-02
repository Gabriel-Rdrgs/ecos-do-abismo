extends Node

## Ataque corpo a corpo do player, em três direções:
## - lado (padrão), para onde ele está olhando;
## - cima (segurando W/↑), no chão ou no ar;
## - baixo (segurando S/↓), só no ar. Acertar algo com o golpe para baixo dá um
##   "pogo": o player quica para cima, ganha o dash de volta e pode continuar no ar.
## Golpe pesado (L / RT): só de lado, com preparo (o corpo ergue a espada), mais alcance, dano e
## stamina; no chão o player quase para. Apanhar durante o preparo cancela o golpe.
## Números (stamina, tempos, alcance, dano, postura, pogo): da arma equipada, `weapon` (WeaponData,
## player.weapons.current). O dano passa pelo CombatCalculator com a arma.
## Extras de arma (o Machado de Ásper usa todos; a espada nenhum): preparo no golpe leve (`windup`), combo
## (`combo_length`: o último golpe tem recuperação maior), armadura no preparo (`has_armor`), parede rachada
## num golpe (`breaks_walls`) e a onda do pesado no chão (`heavy_ground_wave`, HeavyGroundWave).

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
## Golpe leve com preparo (arma com `windup`): começou o preparo (a lâmina sai com attack_started).
signal light_windup_started
## A armadura do preparo aguentou um golpe (o visual pisca; o golpe continua).
signal armor_held
## Técnica Impacto (segurar golpe pesado no chão ou S+K no ar): começou a carregar, pronto para soltar, acertou o chão.
signal impact_charge_started
signal impact_charged
signal impact_struck(pos: Vector2)
signal impact_dive_started
signal impact_dive_landed(pos: Vector2)

const IMPACT_ABILITY: StringName = &"impacto"
const DIVE_HANG_TIME: float = 0.14
const DIVE_SPEED: float = 960.0
const DIVE_RADIUS: float = 118.0
const TEX_ONDA: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_FAISCA: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")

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
@export var heavy_hit_stop_time: float = 0.09
@export var heavy_shake: float = 6.0
@export var impact_extra_charge: float = 0.42
@export var impact_damage_mult: float = 1.35
@export var impact_posture_mult: float = 2.0
@export_group("")

@export_group("Recuo no ar")
## Golpe de lado que acerta uma criatura no ar empurra o player um pouco para trás (o "pogo de lado", diretrizes HK 1.13):
## começa nesta velocidade (px/s) e some neste tempo (s). ~11 px ao todo. 0 = desligado. O pesado empurra mais.
@export var air_recoil_speed: float = 190.0
@export var air_recoil_time: float = 0.12
@export var air_recoil_heavy: float = 1.4
@export_group("")

## Hitboxes de cima e de baixo (a do lado vem da cena: AttackArea/CollisionShape2D, × side_reach da arma).
## Posição relativa ao centro do corpo (o corpo tem 20x56, de -28 a +28 no y). Tamanho: da arma.
const UP_OFFSET := Vector2(0, -50)
const DOWN_OFFSET := Vector2(0, 46)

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
## Este golpe já devolveu mana (Sede da Lâmina: uma vez por golpe, mesmo acertando vários).
var _mana_given: bool = false
## Último inimigo em que quicou neste salto (0 = nenhum). Zera ao tocar o chão.
var _last_pogo_enemy: int = 0
## O golpe atual é o pesado (do preparo até o fim da recuperação).
var is_heavy: bool = false
## Está no preparo do golpe pesado (a lâmina ainda não saiu).
var is_heavy_windup: bool = false
## Está no preparo do golpe leve (só armas com `windup`).
var is_light_windup: bool = false
## Golpe do combo (0 = primeiro). O PlayerVisuals espelha o corte nos golpes ímpares.
var combo_index: int = 0
## O pesado está avançando (arma com heavy_lunge): o player.gd usa lunge_velocity() no lugar do andar.
var is_lunging: bool = false
var _lunge_from: float = 0.0
var _recoil_left: float = 0.0
var _recoil_velocity: float = 0.0
var _recoil_used: bool = false
## Até quando (ms, Time.get_ticks_msec) o próximo golpe leve continua o combo.
var _combo_until: int = 0
var _windup_timer: Timer
## Técnica Impacto (segurar golpe pesado no chão): carregando, pronto, e se o golpe atual é Impacto.
var is_impact_charging: bool = false
var impact_ready: bool = false
var is_impact_strike: bool = false
var is_impact_diving: bool = false
var _dive_hang: float = 0.0
var _dive_active: bool = false
var _impact_held: float = 0.0
var _impact_glow: CPUParticles2D

## A arma equipada (atalho para player.weapons.current).
var weapon: WeaponData:
    get:
        return (player as Player).weapons.current if player != null else WeaponData.default_weapon()

## Tempos do golpe pesado da arma (o PlayerVisuals monta a animação com eles).
var heavy_windup: float:
    get:
        return weapon.heavy_windup
var heavy_active: float:
    get:
        return weapon.heavy_active
var heavy_recovery: float:
    get:
        return weapon.heavy_recovery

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
        _windup_timer.timeout.connect(_on_windup_timeout)
        add_child(_windup_timer)

    if _impact_glow == null:
        _impact_glow = CPUParticles2D.new()
        _impact_glow.name = "ImpactGlow"
        _impact_glow.texture = preload("res://assets/vfx/vfx_faisca_pintada.png")
        _impact_glow.emitting = false
        _impact_glow.amount = 20
        _impact_glow.lifetime = 0.4
        _impact_glow.position = Vector2(0, 12)
        _impact_glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
        _impact_glow.emission_rect_extents = Vector2(20, 12)
        _impact_glow.direction = Vector2.UP
        _impact_glow.spread = 35.0
        _impact_glow.gravity = Vector2(0, -110)
        _impact_glow.initial_velocity_min = 18.0
        _impact_glow.initial_velocity_max = 55.0
        _impact_glow.angle_max = 360.0
        _impact_glow.scale_amount_min = 0.04
        _impact_glow.scale_amount_max = 0.09
        _impact_glow.color = Color(0.95, 0.84, 0.50, 0.9)
        player.add_child.call_deferred(_impact_glow)

func try_attack() -> void:
    if not player.can_attack:
        return

    if player.current_stamina < weapon.stamina_cost:
        return

    # Estilo Hollow Knight: atacar (ou dar pogo) no meio do dash cancela o dash na hora
    if player.is_dashing:
        (player as Player).dash.cancel(Input.get_axis("move_left", "move_right"))

    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - weapon.stamina_cost)

    is_heavy = false
    attack_direction = _read_attack_direction()
    _pogo_used = false
    _recoil_used = false
    _mana_given = false
    var continues := weapon.combo_length > 1 and combo_index < weapon.combo_length - 1 \
        and Time.get_ticks_msec() <= _combo_until
    combo_index = combo_index + 1 if continues else 0
    update_attack_area_direction()

    var windup := weapon.windup_for(attack_direction)
    if windup > 0.0:
        is_light_windup = true
        _windup_timer.start(windup)
        light_windup_started.emit()
        return
    _release_light()

## A lâmina do golpe leve sai (na hora, ou no fim do preparo).
func _release_light() -> void:
    attack_area.monitoring = true
    attack_duration_timer.start(weapon.active_time)
    var last := weapon.combo_length > 1 and combo_index >= weapon.combo_length - 1
    attack_cooldown_timer.wait_time = weapon.combo_end_recovery if last else weapon.recovery
    attack_started.emit(attack_direction)
    _release_eco_wave()

## Eco Transbordante: mana cheia e golpe leve de lado soltam uma onda curta de eco à frente.
func _release_eco_wave() -> void:
    var p := player as Player
    var ratio := p.memories.strongest(&"full_mana_wave")
    if ratio <= 0.0 or attack_direction.y != 0 or p.current_mana < p.max_mana:
        return
    var damage := p.memories.melee_damage(CombatCalculator.calculate_physical_damage(p.stats, weapon))
    EcoWave.spawn(p, absf(_attack_shape.position.x) + _rect.size.x / 2.0, maxi(roundi(damage * ratio), 1))

## Golpe pesado: sempre de lado (no chão ou no ar), nunca quica. O dano entra no fim do preparo.
## Com a Técnica Impacto, segurar Baixo + Pesado no ar dispara a Queda de Impacto (estilo Desolate Dive / Stomp).
func try_heavy_attack() -> void:
    if not player.can_attack:
        return
    if player.current_stamina < weapon.heavy_stamina_cost:
        return
    var p := player as Player
    if not player.is_on_floor() and p.abilities.has(IMPACT_ABILITY) and Input.is_action_pressed("move_down"):
        if player.is_dashing:
            p.dash.cancel(0.0)
        _start_impact_dive()
        return
    if player.is_dashing:
        return

    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - weapon.heavy_stamina_cost)

    is_heavy = true
    is_heavy_windup = true
    _combo_until = 0 # o pesado quebra o combo
    attack_direction = Vector2i(player.facing_direction, 0)
    _pogo_used = true
    _recoil_used = false
    _mana_given = false
    update_attack_area_direction()
    _windup_timer.start(heavy_windup)
    heavy_windup_started.emit()

func _on_windup_timeout() -> void:
    if is_light_windup:
        is_light_windup = false
        update_attack_area_direction()
        _release_light()
        return
    if (player as Player).abilities.has(IMPACT_ABILITY) and player.is_on_floor() and Input.is_action_pressed("heavy_attack"):
        is_impact_charging = true
        impact_ready = false
        _impact_held = 0.0
        if _impact_glow != null:
            _impact_glow.emitting = true
            _impact_glow.speed_scale = 1.0
        impact_charge_started.emit()
        return
    _release_heavy(false)

## Inicia a Queda de Impacto no ar: breve pausa de carga e mergulho vertical que quebra pisos rachados.
func _start_impact_dive() -> void:
    player.can_attack = false
    player.is_attacking = true
    player._set_stamina(player.current_stamina - weapon.heavy_stamina_cost)
    is_heavy = true
    is_heavy_windup = false
    is_impact_charging = false
    is_impact_strike = true
    is_impact_diving = true
    _dive_hang = DIVE_HANG_TIME
    _dive_active = false
    _combo_until = 0
    attack_direction = Vector2i.DOWN
    _pogo_used = true
    _recoil_used = false
    _mana_given = false
    player.velocity = Vector2(0.0, -50.0)
    if _impact_glow != null:
        _impact_glow.emitting = true
        _impact_glow.speed_scale = 2.4
    AudioManager.play(&"investida_pronta", player.global_position)
    impact_dive_started.emit()

## Chamado todo quadro de física pelo player.gd: acompanha a carga da Técnica Impacto e a Queda de Impacto.
func update_impact(delta: float) -> void:
    if is_impact_diving:
        if player.is_dead:
            is_impact_diving = false
            _dive_active = false
            is_impact_strike = false
            is_heavy = false
            player.is_attacking = false
            if _impact_glow != null:
                _impact_glow.emitting = false
            return
        if _dive_hang > 0.0:
            _dive_hang = maxf(_dive_hang - delta, 0.0)
            player.velocity = Vector2(0.0, -24.0 * (_dive_hang / DIVE_HANG_TIME))
            if _dive_hang <= 0.0:
                _dive_active = true
                AudioManager.play(&"dash", player.global_position)
        else:
            player.velocity = Vector2(0.0, DIVE_SPEED)
        return
    if not is_impact_charging:
        return
    if not player.is_on_floor() or player.is_dead:
        _release_heavy(impact_ready)
        return
    _impact_held += delta
    if not impact_ready and _impact_held >= impact_extra_charge:
        impact_ready = true
        if _impact_glow != null:
            _impact_glow.speed_scale = 2.2
        AudioManager.play(&"investida_pronta", player.global_position)
        impact_charged.emit()
    if not Input.is_action_pressed("heavy_attack"):
        _release_heavy(impact_ready)

## Chamado pelo player.gd no quadro em que a Queda de Impacto toca o chão.
func on_impact_dive_landed() -> void:
    if not is_impact_diving:
        return
    is_impact_diving = false
    _dive_active = false
    is_heavy = false
    player.is_attacking = false
    if _impact_glow != null:
        _impact_glow.emitting = false
        _impact_glow.speed_scale = 1.0
    # Pequena janela de invulnerabilidade no pouso (estilo Desolate Dive) para não tomar dano de contato
    var p := player as Player
    if p.invulnerability_timer != null:
        p.invulnerability_timer.start(maxf(p.invulnerability_timer.time_left, 0.24))
    _break_impact_floors()
    _deal_dive_shockwave()
    _spawn_dive_shockwave_vfx()
    AudioManager.play(&"vale_pedra_quebra", player.global_position)
    GameFeel.hitstop(0.07)
    GameFeel.shake(9.0, 0.32)
    GameFeel.punch_zoom(0.06, 0.24)
    is_impact_strike = false
    attack_cooldown_timer.wait_time = heavy_recovery * 0.75
    attack_cooldown_timer.start()
    impact_struck.emit(player.global_position)
    impact_dive_landed.emit(player.global_position)

## Dano em área da Queda de Impacto: atinge inimigos e paredes rachadas próximos do ponto de impacto.
func _deal_dive_shockwave() -> void:
    var p := player as Player
    var origin := p.global_position
    var damage := roundi(CombatCalculator.calculate_heavy_damage(p.stats, weapon) * impact_damage_mult)
    damage = p.memories.melee_damage(damage)
    var posture := CombatCalculator.calculate_posture_damage(true, weapon) * impact_posture_mult
    var parts := { Damage.Type.PHYSICAL: damage }
    parts.merge(p.buffs.enchant_parts(damage))
    var hit_any := false
    var scene := p.get_tree().current_scene
    if scene == null:
        return
    var queue: Array[Node] = [scene]
    while not queue.is_empty():
        var n: Node = queue.pop_back()
        if n is HurtBox and n != p.hurt_box and (n as HurtBox).monitorable:
            var hb := n as HurtBox
            if hb.is_in_group(&"pogo_obstacle"):
                continue
            var delta_pos := hb.global_position - origin
            if absf(delta_pos.x) <= DIVE_RADIUS and absf(delta_pos.y) <= 72.0:
                if hb.get_parent() is BreakableWall:
                    _crack_open(hb.get_parent() as BreakableWall)
                hb.take_mixed_damage(parts, origin, posture, true)
                hit_any = true
        for ch: Node in n.get_children():
            queue.append(ch)
    if hit_any:
        AudioManager.play(weapon.sfx_heavy_hit, origin)

## Onda de choque pintada à mão (esquerda + direita) e estilhaços dourados no pouso da Queda de Impacto.
func _spawn_dive_shockwave_vfx() -> void:
    var parent := player.get_parent()
    if parent == null:
        return
    var feet := player.global_position + Vector2(0.0, 26.0)
    for dir: float in [-1.0, 1.0]:
        var wave := Sprite2D.new()
        wave.texture = TEX_ONDA
        wave.global_position = feet + Vector2(dir * 16.0, -8.0)
        wave.scale = Vector2(dir * 0.14, 0.16)
        wave.modulate = Color(0.98, 0.86, 0.54, 0.92)
        wave.z_index = 4
        parent.add_child(wave)
        var tw := wave.create_tween().set_parallel(true)
        tw.tween_property(wave, "global_position:x", feet.x + dir * DIVE_RADIUS, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
        tw.tween_property(wave, "scale", Vector2(dir * 0.34, 0.10), 0.24).set_ease(Tween.EASE_OUT)
        tw.tween_property(wave, "modulate:a", 0.0, 0.24).set_delay(0.04)
        tw.chain().tween_callback(wave.queue_free)
    var burst := CPUParticles2D.new()
    burst.texture = TEX_FAISCA
    burst.global_position = feet
    burst.emitting = true
    burst.one_shot = true
    burst.explosiveness = 0.92
    burst.amount = 18
    burst.lifetime = 0.38
    burst.direction = Vector2.UP
    burst.spread = 78.0
    burst.gravity = Vector2(0.0, 320.0)
    burst.initial_velocity_min = 90.0
    burst.initial_velocity_max = 230.0
    burst.scale_amount_min = 0.04
    burst.scale_amount_max = 0.10
    burst.color = Color(0.98, 0.88, 0.58, 0.95)
    burst.z_index = 4
    parent.add_child(burst)
    burst.finished.connect(burst.queue_free)

func _release_heavy(as_impact: bool) -> void:
    is_heavy_windup = false
    is_impact_charging = false
    impact_ready = false
    is_impact_strike = as_impact
    if _impact_glow != null:
        _impact_glow.emitting = false
        _impact_glow.speed_scale = 1.0
    update_attack_area_direction()
    attack_area.monitoring = true
    attack_duration_timer.start(heavy_active)
    attack_cooldown_timer.wait_time = heavy_recovery
    attack_started.emit(attack_direction)
    is_lunging = weapon.heavy_lunge > 0.0
    _lunge_from = player.global_position.x
    if weapon.heavy_ground_wave and player.is_on_floor():
        _spawn_ground_wave()
    if as_impact:
        _break_impact_floors()
        AudioManager.play(&"vale_pedra_quebra", player.global_position)
        GameFeel.shake(8.0, 0.3)
        GameFeel.punch_zoom(0.05, 0.22)
        impact_struck.emit(player.global_position)

## Quebra qualquer piso rachado (SealedFloor com required_ability == "impacto") sob os pés ou à frente do player.
func _break_impact_floors() -> void:
    var p := player as Player
    var feet_y := p.global_position.y + 28.0
    var strike_x := p.global_position.x + float(p.facing_direction) * 28.0
    for node: Node in p.get_tree().get_nodes_in_group(SealedFloor.IMPACT_GROUP):
        if node is SealedFloor and not (node as SealedFloor).is_broken():
            var f := node as SealedFloor
            if absf(f.global_position.y - feet_y) <= 28.0 and (f.covers_x(p.global_position.x) or f.covers_x(strike_x)):
                f.shatter(p)

## Apanhou no preparo: o golpe (pesado, Impacto ou leve com preparo) não sai (a stamina já foi gasta: é o risco).
func interrupt_heavy() -> void:
    if not is_heavy_windup and not is_light_windup and not is_impact_charging:
        return
    _windup_timer.stop()
    var was_heavy := is_heavy_windup or is_impact_charging
    is_heavy_windup = false
    is_light_windup = false
    is_impact_charging = false
    impact_ready = false
    is_impact_strike = false
    if _impact_glow != null:
        _impact_glow.emitting = false
        _impact_glow.speed_scale = 1.0
    is_lunging = false
    player.is_attacking = false
    attack_cooldown_timer.wait_time = heavy_recovery if was_heavy else weapon.recovery
    attack_cooldown_timer.start()
    _combo_until = 0
    if was_heavy:
        heavy_interrupted.emit()

## Estilo Hollow Knight: apertar dash no meio de um golpe leve cancela o golpe imediatamente.
func cancel_light_for_dash() -> void:
    if not player.is_attacking or is_heavy:
        return
    _windup_timer.stop()
    attack_duration_timer.stop()
    is_light_windup = false
    attack_area.monitoring = false
    player.is_attacking = false
    if weapon.dash_cancels_recovery:
        attack_cooldown_timer.stop()
        player.can_attack = true
    else:
        attack_cooldown_timer.wait_time = weapon.recovery
        attack_cooldown_timer.start()

## Armadura do preparo: arma com `windup_armor`, no preparo (leve ou pesado), golpe de até armor_max_damage.
## O PlayerDefense pergunta antes de empurrar o player.
func has_armor(amount: int) -> bool:
    return weapon.windup_armor and (is_light_windup or is_heavy_windup) and amount <= weapon.armor_max_damage

## O golpe pesado afundou no chão: a onda curta sai da ponta da hitbox, rente ao chão.
func _spawn_ground_wave() -> void:
    var tip := absf(_attack_shape.position.x) + _rect.size.x / 2.0
    var damage := (player as Player).memories.melee_damage(CombatCalculator.calculate_wave_damage(player.stats, weapon))
    HeavyGroundWave.spawn(player, tip, weapon.wave_reach, damage, CombatCalculator.calculate_posture_damage(false, weapon))

## Andando no chão durante o golpe pesado: velocidade × heavy_move_factor.
func move_factor() -> float:
    if is_heavy and player.is_attacking and player.is_on_floor():
        return weapon.heavy_move_factor
    return 1.0

## Velocidade do avanço do pesado: `heavy_lunge` px no tempo em que a lâmina está fora. Para quando já
## andou `heavy_lunge` px (ou quando a recuperação acaba, se uma parede segurou).
func lunge_velocity() -> float:
    if absf(player.global_position.x - _lunge_from) >= weapon.heavy_lunge:
        is_lunging = false
        return 0.0
    return player.facing_direction * weapon.heavy_lunge / maxf(weapon.heavy_active, 0.01)

## Empurrão do recuo no ar neste quadro (px/s): o player.gd soma ao andar. Acaba ao tocar o chão.
func take_recoil(delta: float) -> float:
    if _recoil_left <= 0.0:
        return 0.0
    if player.is_on_floor():
        _recoil_left = 0.0
        return 0.0
    var push := _recoil_velocity * _recoil_left / maxf(air_recoil_time, 0.01)
    _recoil_left -= delta
    return push

## Uma vez por golpe, só no ar, de lado e em criatura; o pesado que avança (Lâminas Gêmeas) não recua.
func _start_recoil() -> void:
    if _recoil_used or attack_direction.y != 0 or player.is_on_floor() or is_lunging or air_recoil_speed <= 0.0:
        return
    _recoil_used = true
    _recoil_left = air_recoil_time
    _recoil_velocity = -player.facing_direction * air_recoil_speed * (air_recoil_heavy if is_heavy else 1.0)

## O dash começou (PlayerDash avisa). Arma com `dash_cancels_recovery`: a recuperação do golpe acaba já,
## e o próximo ataque começa um combo novo.
func on_dash_started() -> void:
    if not weapon.dash_cancels_recovery or attack_cooldown_timer.is_stopped():
        return
    attack_cooldown_timer.stop()
    _on_attack_cooldown_timeout()
    _combo_until = 0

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
        _rect.size = weapon.up_size
    elif attack_direction == Vector2i.DOWN:
        _attack_shape.position = DOWN_OFFSET
        _rect.size = weapon.down_size
    else:
        attack_direction = Vector2i(player.facing_direction, 0)
        # maior (alcance da arma; o pesado mais ainda), mas a borda perto do corpo fica onde estava
        var size := _side_size * weapon.side_reach
        if is_heavy:
            size = _side_size * weapon.heavy_reach
        var offset_x := _side_offset.x - _side_size.x / 2.0 + size.x / 2.0
        _attack_shape.position = Vector2(offset_x * player.facing_direction, _side_offset.y)
        _rect.size = size

func _on_attack_duration_timeout() -> void:
    attack_area.monitoring = false
    player.is_attacking = false
    attack_cooldown_timer.start()

func _on_attack_cooldown_timeout() -> void:
    player.can_attack = true
    is_heavy = false
    is_impact_strike = false
    is_lunging = false
    _combo_until = Time.get_ticks_msec() + int(weapon.combo_window * 1000.0)
    # Entre golpes a hitbox volta a ser a do lado (é a que o editor mostra).
    attack_direction = Vector2i(player.facing_direction, 0)

## Só HurtBoxes recebem dano (Layer 8). Cada golpe atinge cada HurtBox uma vez,
## porque area_entered só dispara quando a área entra (ou quando o monitoring liga).
func _on_attack_area_area_entered(area: Area2D) -> void:
    if not area is HurtBox:
        return
    if (weapon.breaks_walls or is_impact_strike) and area.get_parent() is BreakableWall:
        _crack_open(area.get_parent() as BreakableWall)
    var damage := CombatCalculator.calculate_heavy_damage(player.stats, weapon) if is_heavy \
        else CombatCalculator.calculate_physical_damage(player.stats, weapon)
    if is_impact_strike:
        damage = roundi(damage * impact_damage_mult)
    damage = (player as Player).memories.melee_damage(damage)
    var posture := CombatCalculator.calculate_posture_damage(is_heavy, weapon)
    if is_impact_strike:
        posture *= impact_posture_mult
    # o inimigo ajusta pelo atordoamento e pela afinidade (EnemyBase._on_hit); a postura vai junto.
    # Lâmina encantada (rito, sebo): o golpe leva uma parte extra de outro tipo (PlayerBuffs).
    var parts := { Damage.Type.PHYSICAL: damage }
    parts.merge((player as Player).buffs.enchant_parts(damage))
    (area as HurtBox).take_mixed_damage(parts, player.global_position, posture, is_heavy)
    # imune a físico: o inimigo toca o "tinido" (EnemyBase), sem o som de carne e sem curar
    var immune := _is_immune(area) and parts.size() == 1
    if not area.is_in_group(BellRing.GROUP) and not immune: # o sino tem o som dele (BellRing)
        AudioManager.play(weapon.sfx_hit if _is_enemy_target(area) else &"hit_stone", area.global_position)
    if is_heavy:
        AudioManager.play(weapon.sfx_heavy_hit, area.global_position)
    # Eco Residual: acertar logo depois de apanhar devolve parte da vida perdida
    # (só criatura conta: bater em parede rachada ou espinhos não cura)
    if _is_enemy_target(area) and not immune:
        (player as Player).residual.on_hit_dealt(damage)
        if PlayerAmber.is_charge_target(area): # Lascas de Âmbar: bater enche a próxima
            var dealt := 0
            for amount: int in parts.values():
                dealt += amount
            (player as Player).amber.add_charge(dealt)
            if not _mana_given and not area.owner is EcoShade: # Sede da Lâmina; a Sombra não dá mana
                _mana_given = true
                (player as Player).gain_melee_mana(weapon.mana_heavy if is_heavy else weapon.mana_light)
        _start_recoil()
        GameFeel.hitstop(heavy_hit_stop_time if is_heavy else hit_stop_time)
        GameFeel.shake(heavy_shake if is_heavy else hit_shake, 0.18 if is_heavy else 0.12)
        if is_heavy:
            GameFeel.punch_zoom(0.028, 0.16)
    else:
        # pedra (parede rachada, espinhos): só treme
        GameFeel.shake((heavy_shake if is_heavy else hit_shake) * 0.5, 0.08)
    if attack_direction == Vector2i.DOWN and _allows_pogo(area):
        _pogo(area)

## Alguns inimigos recusam o quique (o Aluno, logo depois de um pogo). O golpe ainda acerta.
func _allows_pogo(target: Area2D) -> bool:
    var host := target.owner if target.owner != null else target.get_parent()
    return host == null or not host.has_method("allows_pogo") or bool(host.call("allows_pogo"))

## Quique do golpe para baixo: sobe de novo e recupera o dash (como se tivesse tocado o chão).
## Se foi bem executado, devolve parte da stamina do golpe (o cálculo fica no CombatCalculator).
## A altura do quique é da arma (pogo_velocity; 0 = a arma não quica).
func _pogo(target: Area2D) -> void:
    if _pogo_used or weapon.pogo_velocity >= 0.0:
        return
    _pogo_used = true
    var host := target.owner if target.owner != null else target.get_parent()
    var bounce_vel := weapon.pogo_velocity
    if host != null and host.has_method("pogo_bounce_velocity"):
        bounce_vel = minf(bounce_vel, float(host.call("pogo_bounce_velocity")))
    player.velocity.y = bounce_vel
    (player as Player).dash.restore()
    (player as Player).jump.end_jump() # soltar o espaço não corta o quique

    var hit_delay := attack_duration_timer.wait_time - attack_duration_timer.time_left
    var precise := hit_delay <= pogo_precise_window
    var is_enemy := _is_enemy_target(target)
    var repeated := is_enemy and target.get_instance_id() == _last_pogo_enemy
    if is_enemy:
        _last_pogo_enemy = target.get_instance_id()
    var refund := 0.0
    if host != null and host.has_method("pogo_stamina_refund"):
        refund = weapon.stamina_cost * float(host.call("pogo_stamina_refund"))
    else:
        var ratio := pogo_enemy_refund if is_enemy else pogo_obstacle_refund
        refund = CombatCalculator.calculate_pogo_refund(
            weapon.stamina_cost, precise, ratio, repeated)
    if refund > 0.0:
        player._set_stamina(player.current_stamina + refund)
    pogo_bounced.emit(player.global_position + DOWN_OFFSET, precise)

## Arma que abre parede rachada num golpe: este golpe conta como o último (a parede quebra com o dano dele).
## A contagem é interna da BreakableWall (_hits); fora do escopo da Vila, por isso lida aqui.
func _crack_open(wall: BreakableWall) -> void:
    wall.set("_hits", maxi(int(wall.get("_hits")), wall.hits_to_break - 1))

## Obstáculo = parede rachada ou qualquer área no grupo "pogo_obstacle" (espinhos, no futuro).
## O resto (HurtBox de criatura, inclusive o dummy) conta como inimigo.
## O alvo é um inimigo imune a dano físico? (O pogo continua valendo: dá para quicar nele.)
func _is_immune(target: Area2D) -> bool:
    var enemy := target.get_parent() as EnemyBase
    return enemy != null and enemy.affinity(Damage.Type.PHYSICAL) == Damage.Affinity.IMMUNE

func _is_enemy_target(target: Area2D) -> bool:
    return not (target.get_parent() is BreakableWall or target.is_in_group(&"pogo_obstacle"))
