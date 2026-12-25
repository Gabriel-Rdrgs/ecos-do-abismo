extends EnemyBase
class_name EnemyMoth

## Mariposa de Cinza: inimigo voador das Ruínas Cinzentas (layout v2).
## Inspirada nos voadores que fazem "aviso + investida" (Hollow Knight): pressão constante,
## mira que acompanha o player e ataques que vêm de ângulos diferentes.
## IA:
## - HOVER: sem alvo, flutua em onda perto de casa (onde nasceu).
## - CHASE: viu o player → voa (com inércia) até um ponto de ataque AO LADO e ACIMA dele,
##   do lado em que já está. Fica rondando ali, sem voltar para casa.
## - WINDUP (aviso, `windup_time`): ergue as asas e recua devagar (acompanhando a corrida
##   do player), **mirando nele**;
##   a mira só trava nos últimos `aim_lock_time` segundos. Depois de começar, o mergulho
##   SEMPRE sai (não desiste no meio).
## - DIVE: investida em linha reta (`dive_speed`, até `dive_time`), passando do ponto mirado.
##   Só machuca no mergulho. Para ao bater em parede/chão ou ao levar um golpe.
## - RECOVER: tonta um instante (janela para bater nela) e volta a perseguir, de onde estiver.
## - RETURN: só se o player fugir para longe (`lose_distance`) ou morrer: volta para casa.
## Não tem gravidade; ao morrer, cai.
## As animações ficam em EnemyMothVisuals (nó Visual), que escuta ai_state_changed.
##
## Nós extras: DetectionArea, AttackHitbox, SightRay, StateTimer, CooldownTimer.

signal ai_state_changed(state: AiState)

enum AiState { HOVER, WINDUP, DIVE, RECOVER, RETURN, CHASE }

@export_group("Flutuar")
## Onda do voo parado: altura (px) e duração de uma volta (s).
@export var hover_amplitude: float = 10.0
@export var hover_period: float = 1.6
## Passeio para os lados enquanto flutua sem alvo (px a partir de casa) e velocidade.
@export var hover_drift: float = 40.0
@export var hover_speed: float = 30.0

@export_group("Perseguir")
## Ponto de ataque em relação ao player: distância para o lado e altura acima dele.
@export var attack_offset: Vector2 = Vector2(80.0, -120.0)
## Um pouco mais rápida que o player andando (180): não dá para só fugir.
@export var chase_speed: float = 200.0
## Quanto a velocidade muda por segundo (inércia de inseto voando).
@export var chase_acceleration: float = 520.0
## Perto do ponto de ataque (px) já pode avisar.
@export var attack_point_radius: float = 36.0
## Distância mínima entre o ponto de ataque e o teto/parede que estiver no caminho (px).
@export var ceiling_margin: float = 22.0
## Se não chegar no ponto em tanto tempo (parede no caminho etc.), ataca de onde estiver.
@export var max_chase_time: float = 1.4
## Longe assim do player, desiste e volta para casa.
@export var lose_distance: float = 420.0
## Intervalo mínimo entre o fim de um ataque e o próximo aviso.
@export var attack_cooldown: float = 0.45

@export_group("Atacar")
@export var windup_time: float = 0.5
## A mira acompanha o player até faltar este tempo para o mergulho.
@export var aim_lock_time: float = 0.12
## Mira à frente de quem corre: prevê onde o player estará quando ela chegar (tempo da trava
## + tempo de voo) e usa esta fração da previsão (1 = previsão inteira; 0 = mira no player).
## Correr reto não basta para desviar; é preciso mudar de direção, pular ou dar dash na hora.
@export_range(0.0, 1.5) var aim_lead: float = 1.0
## Velocidade do recuo durante o aviso.
@export var recoil_speed: float = 25.0
## Mergulho aparado (sem quebrar a postura): é empurrada para trás a esta velocidade (px/s).
@export var parried_push_speed: float = 260.0
@export var dive_speed: float = 520.0
## Duração máxima do mergulho (520 px/s × 0,5 s ≈ 260 px ≈ 8 tiles): passa do ponto mirado.
@export var dive_time: float = 0.5
@export var recover_time: float = 0.35
@export var return_speed: float = 110.0
@export var attack_damage: int = 38
## Gravidade da queda ao morrer.
@export var death_gravity: float = 700.0

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var sight_ray: RayCast2D = $SightRay
@onready var state_timer: Timer = $StateTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var ai_state: AiState = AiState.HOVER
## Player perseguido. Uma vez visto, só é esquecido longe (lose_distance) ou morto.
var target: Player = null
## Direção do mergulho (acompanha o player no aviso e trava no fim).
var dive_direction: Vector2 = Vector2.DOWN

## Quem luta em bando num Cerco pergunta antes de atacar (função sem argumentos -> bool). Vazio = ataca quando quiser.
var may_attack: Callable

var _home: Vector2
var _hover_time: float = 0.0
var _drift_direction: int = 1
var _chase_time: float = 0.0
## Frames desde o início do mergulho (o 1º frame ainda vê as colisões do aviso).
var _dive_frames: int = 0

func _ready() -> void:
	gravity = 0.0
	super._ready()
	_home = global_position
	_hover_time = randf() * hover_period # várias mariposas não batem asas juntas
	attack_hitbox.monitoring = false
	(visual as EnemyMothVisuals).setup(self)

	detection_area.body_entered.connect(_on_detection_body_entered)
	attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	cooldown_timer.wait_time = attack_cooldown

func _ai_process(delta: float) -> void:
	if _should_give_up():
		target = null
		if ai_state == AiState.CHASE:
			_set_ai_state(AiState.RETURN)

	match ai_state:
		AiState.HOVER:
			_hover(delta)
			if target != null:
				_start_chase()

		AiState.CHASE:
			_chase(delta)

		AiState.WINDUP:
			_aim()
			_windup_drift()

		AiState.DIVE:
			# bateu DE FRENTE em algo no passo anterior: o mergulho acaba
			_dive_frames += 1
			if _dive_frames > 1 and _hit_head_on():
				_start_recover()
				return
			velocity = dive_direction * dive_speed

		AiState.RECOVER:
			velocity = velocity.move_toward(Vector2.ZERO, 1200.0 * delta)

		AiState.RETURN:
			if target != null:
				_start_chase()
				return
			var to_home := _home - global_position
			if to_home.length() < 6.0:
				_set_ai_state(AiState.HOVER)
				return
			velocity = to_home.normalized() * return_speed
			set_facing(1 if to_home.x > 0.0 else -1)

## Onda vertical (seno) + passeio lento de um lado para o outro em volta de casa.
func _hover(delta: float) -> void:
	_hover_time += delta
	var wave := sin(_hover_time * TAU / hover_period) * hover_amplitude
	if global_position.x > _home.x + hover_drift:
		_drift_direction = -1
	elif global_position.x < _home.x - hover_drift:
		_drift_direction = 1
	var target_y := _home.y + wave
	velocity = Vector2(_drift_direction * hover_speed, (target_y - global_position.y) * 6.0)
	set_facing(_drift_direction)

## Voa (com inércia) até o ponto de ataque do lado em que está; lá, se vê o player, avisa.
func _chase(delta: float) -> void:
	_chase_time += delta
	_hover_time += delta
	var side := 1.0 if global_position.x >= target.global_position.x else -1.0
	var wave := sin(_hover_time * TAU / hover_period) * hover_amplitude
	var point := _attack_point(side, wave)
	var to_point := point - global_position
	var desired := to_point.limit_length(chase_speed) if to_point.length() > 4.0 else Vector2.ZERO
	velocity = velocity.move_toward(desired, chase_acceleration * delta)
	set_facing(1 if target.global_position.x > global_position.x else -1)

	var rested := cooldown_timer.is_stopped()
	var in_place := to_point.length() <= attack_point_radius
	if rested and (in_place or _chase_time >= max_chase_time) and _can_see_target() \
			and (not may_attack.is_valid() or bool(may_attack.call())):
		_start_windup()

## Mira no centro do player, até faltar aim_lock_time para o mergulho.
func _aim() -> void:
	if target == null or target.is_dead:
		return
	if state_timer.time_left <= aim_lock_time:
		return
	dive_direction = (_aim_point() - global_position).normalized()
	set_facing(1 if dive_direction.x > 0.0 else -1)

## No aviso ela recua devagar, mas acompanha a corrida do player (até chase_speed):
## fugir em linha reta não aumenta a distância; é preciso desviar na hora certa.
func _windup_drift() -> void:
	var follow_x := 0.0
	if target != null and not target.is_dead:
		follow_x = clampf(target.velocity.x, -chase_speed, chase_speed)
	velocity = Vector2(follow_x, 0.0) - dive_direction * recoil_speed
	_slide_off_surfaces()

## Encostada no teto ou numa parede, não continua empurrando contra ela (só desliza).
func _slide_off_surfaces() -> void:
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		var into := velocity.dot(normal)
		if into < 0.0:
			velocity -= normal * into

## O mergulho bateu de frente (chão, parede ou teto à frente)? Raspar no teto ao sair do aviso
## não conta: só colisões contra a direção do mergulho.
func _hit_head_on() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(dive_direction) < -0.5:
			return true
	return false

## Ponto de ataque ao lado e acima do player, mas sempre ABAIXO do teto: debaixo de um teto baixo
## ela ataca de onde couber (senão ficaria espremida contra a pedra, só ameaçando).
func _attack_point(side: float, wave: float) -> Vector2:
	var point := target.global_position + Vector2(attack_offset.x * side, attack_offset.y + wave)
	var query := PhysicsRayQueryParameters2D.create(target.global_position + Vector2(0, -20), point, collision_mask)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		point = (hit.position as Vector2) - (point - target.global_position).normalized() * ceiling_margin
	return point

## Onde ela mira: o centro do player, adiantado pela corrida dele.
## O tempo de voo é recalculado duas vezes: quem foge aumenta a distância durante o mergulho.
func _aim_point() -> Vector2:
	var lead := Vector2(target.velocity.x * aim_lead, 0.0)
	var point := target.global_position
	for i in 2:
		var flight := aim_lock_time + global_position.distance_to(point) / dive_speed
		point = target.global_position + lead * flight
	return point

## Esquece o player: longe demais, morto ou passando por uma porta.
func _should_give_up() -> bool:
	if target == null:
		return false
	if not is_instance_valid(target) or target.is_dead:
		return true
	return global_position.distance_to(target.global_position) > lose_distance

## Não há parede entre ela e o player.
func _can_see_target() -> bool:
	if target == null or target.is_dead:
		return false
	sight_ray.target_position = target.global_position - global_position
	sight_ray.force_raycast_update()
	return not sight_ray.is_colliding()

func _set_ai_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)

func _start_chase() -> void:
	_chase_time = 0.0
	_set_ai_state(AiState.CHASE)

func _start_windup() -> void:
	velocity = Vector2.ZERO
	dive_direction = (_aim_point() - global_position).normalized()
	_set_ai_state(AiState.WINDUP)
	state_timer.start(windup_time)

func _start_dive() -> void:
	set_facing(1 if dive_direction.x > 0.0 else -1)
	_dive_frames = 0
	_set_ai_state(AiState.DIVE)
	attack_hitbox.monitoring = true
	state_timer.start(dive_time)

## Mergulho aparado: a postura aguentou (o parry tira 60%: falta um golpe para atordoar). O mergulho
## acaba e ela é empurrada para trás, tonta, no tempo da recuperação normal.
func _on_parried() -> void:
	_start_recover()
	velocity = -dive_direction * parried_push_speed

func _start_recover() -> void:
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.RECOVER)
	state_timer.start(recover_time)

## Depois de tonta: persegue de novo de onde estiver (ou volta para casa, se perdeu o player).
func _after_recover() -> void:
	cooldown_timer.start()
	if target != null:
		_start_chase()
	else:
		_set_ai_state(AiState.RETURN)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			_start_dive() # depois do aviso o mergulho sempre sai
		AiState.DIVE:
			_start_recover()
		AiState.RECOVER:
			_after_recover()

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	strike(area, attack_damage) # pode ser aparado (parry)

## Entrou na área de visão (e não há parede no meio): passa a perseguir.
func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player and target == null:
		target = body as Player
		if not _can_see_target():
			target = null # viu através da parede: ainda não

## A área de visão só serve para COMEÇAR a perseguição. Se o player entrou atrás de uma parede,
## enquanto flutua (ou volta para casa) ela confere de novo quem está dentro.
func _physics_process(delta: float) -> void:
	if target == null and not is_dead and detection_area.monitoring and (ai_state == AiState.HOVER or ai_state == AiState.RETURN):
		for body in detection_area.get_overlapping_bodies():
			if body is Player:
				_on_detection_body_entered(body)
	super._physics_process(delta)

## Voadora: o empurrão do golpe vale nos dois eixos (de baixo para cima no pogo, por exemplo).
func _apply_knockback(source_position: Vector2) -> void:
	if source_position == Vector2.INF:
		return
	var away := (global_position - source_position).normalized()
	velocity = away * knockback_speed
	is_knocked_back = true
	knockback_timer.start()

## Levou um golpe no aviso ou no mergulho: o ataque é cancelado (recompensa quem acerta antes).
## Apanhar sem estar perseguindo faz ela perseguir quem bateu.
func _on_damaged(source_position: Vector2) -> void:
	if ai_state == AiState.WINDUP or ai_state == AiState.DIVE:
		state_timer.stop()
		_start_recover()
	if target == null and source_position != Vector2.INF:
		for body in detection_area.get_overlapping_bodies():
			if body is Player:
				target = body as Player

## O empurrão termina: freia no ar (a base só freia o eixo x).
func _on_knockback_timeout() -> void:
	super._on_knockback_timeout()
	velocity.y = 0.0

## Postura quebrada: o mergulho é cancelado e ela fica tonta, parada no ar.
func _on_stunned() -> void:
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	velocity = Vector2.ZERO
	_set_ai_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	_after_recover()

## Golpe de misericórdia: cai até o chão; levantando, volta a voar subindo.
func _on_mercy_hit() -> void:
	gravity = death_gravity

func _on_getting_up() -> void:
	gravity = 0.0
	velocity.y = -110.0

func _on_died() -> void:
	state_timer.stop()
	cooldown_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	gravity = death_gravity # cai até o chão (a máscara já é o Mundo)
