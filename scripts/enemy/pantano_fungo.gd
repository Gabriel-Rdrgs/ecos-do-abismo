extends EnemyBase
class_name PantanoFungo

## Fungo Cuspidor (Pântano da Podridão): um aluno que virou raiz. Não anda: cospe de longe e se fecha de perto.
## Resposta principal: DASH para chegar, POGO no chapéu, magia. Números: docs/01_game_design/inimigos_pantano.md (1).
## - Vê o jogador a até `sight_range` px, em linha reta (paredes bloqueiam o RayCast "Sight").
## - Cuspe (laranja, não aparável): o chapéu incha `windup_time` s (som pantano_fungo_aviso) e ele cospe uma bola
##   de esporos em arco onde o jogador ESTÁ (PantanoCuspe); ela estoura numa poça de 2 tiles por 2 s (PantanoNuvem).
## - Intervalo entre cuspes: `spit_interval` s; `mist_interval` s quando uma névoa do Pântano (PantanoMist) que
##   cobre o pé dele está ligada (a respiração da área).
## - De perto (`close_range` px): fecha o chapéu (`close_time` s). Fechado não cospe e fica invulnerável a golpe
##   de FRENTE (nem vida, nem postura); por CIMA (golpe para cima, pogo) o dano é normal. O ataque pesado ABRE
##   o chapéu, sem tirar vida enquanto ele está fechado.
## Visual: PantanoFungoVisuals. Nós extras: DetectionArea, Sight (RayCast2D), StateTimer, SpitTimer.

signal ai_state_changed(state: AiState)
## Saiu um cuspe (para testes e para o visual).
signal spat(projectile: PantanoCuspe)

enum AiState { IDLE, WINDUP, SPIT, CLOSING, CLOSED, OPENING }

@export var sight_range: float = 320.0
@export var windup_time: float = 0.6
@export var spit_time: float = 0.35
@export var spit_interval: float = 2.6
@export var mist_interval: float = 1.6
## Tempo de voo da bola (s): o arco é mais alto quanto mais longe.
@export var flight_time: float = 0.8
@export var close_range: float = 64.0
@export var close_time: float = 0.2
@export var open_time: float = 0.25
## Golpes de frente com o chapéu fechado não tiram vida (dev, 27/12).
## Peso dos golpes (DifficultyTiers 4.6): cuspe de longe 0,8; poça por tique ~0,29 (22 na F2).
const SPIT_WEIGHT := 0.8
const POOL_WEIGHT := 0.285
## Boca (de onde sai a bola), virado para a direita.
const MOUTH := Vector2(10, -30)

@onready var detection_area: Area2D = $DetectionArea
@onready var sight: RayCast2D = $Sight
@onready var state_timer: Timer = $StateTimer
@onready var spit_timer: Timer = $SpitTimer

var ai_state: AiState = AiState.IDLE
var target: Player = null

func _ready() -> void:
	super._ready()
	tier = DifficultyTiers.Tier.F2
	sight_range = maxf(sight_range, 420.0)
	state_sounds = { AiState.WINDUP: &"pantano_fungo_aviso", AiState.CLOSING: &"pantano_fungo_fecha" }
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	# Do alto ele precisa ver o jogador embaixo. A área antiga só descia ~70 px.
	var sight_shape := detection_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if sight_shape != null and sight_shape.shape is RectangleShape2D:
		var box := (sight_shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
		box.size = Vector2(660, 560)
		sight_shape.shape = box
		sight_shape.position = Vector2(0, 40)
	state_timer.timeout.connect(_on_state_timer_timeout)
	spit_timer.one_shot = true
	if visual.has_method("setup"):
		visual.call("setup", self)

func _ai_process(_delta: float) -> void:
	velocity.x = 0.0
	if target == null:
		if ai_state == AiState.CLOSED:
			_start(AiState.OPENING, open_time)
		return
	var to := target.global_position - global_position
	# No mesmo andar, fecha o chapéu assim que o jogador chega: sobra tempo para a vingança.
	var same_floor := absf(to.y) < 40.0
	var near := absf(to.x) <= close_range and absf(to.y) < 56.0
	if same_floor and absf(to.x) <= close_range + 36.0:
		near = true
	match ai_state:
		AiState.IDLE:
			set_facing(1 if to.x > 0.0 else -1)
			if near:
				_start(AiState.CLOSING, close_time)
			elif spit_timer.is_stopped() and _can_see(target):
				_start(AiState.WINDUP, windup_time)
		AiState.CLOSED:
			if absf(to.x) > close_range + 16.0 or absf(to.y) >= 72.0:
				_start(AiState.OPENING, open_time)

## Linha reta até o jogador, sem parede no meio, dentro do alcance.
func _can_see(p: Player) -> bool:
	var to := p.global_position + Vector2(0, -20) - (global_position + Vector2(0, -24))
	if to.length() > sight_range:
		return false
	sight.target_position = to
	sight.force_raycast_update()
	if not sight.is_colliding():
		return true
	# A própria plataforma tapa o raio. Se o jogador está embaixo, o cuspe sai pela beira.
	return p.global_position.y > global_position.y + 24.0

func _set_state(state: AiState) -> void:
	if state == ai_state:
		return
	ai_state = state
	ai_state_changed.emit(state)
	play_state_sound(state)

func _start(state: AiState, time: float) -> void:
	_set_state(state)
	state_timer.start(time)

func _on_state_timer_timeout() -> void:
	match ai_state:
		AiState.WINDUP:
			_spit()
			_start(AiState.SPIT, spit_time)
		AiState.SPIT:
			spit_timer.start(_interval())
			_set_state(AiState.IDLE)
		AiState.CLOSING:
			_set_state(AiState.CLOSED)
		AiState.OPENING:
			_set_state(AiState.IDLE)

## Intervalo até o próximo cuspe: mais curto dentro de uma névoa ligada.
func _interval() -> float:
	for mist in get_tree().get_nodes_in_group(&"pantano_mist"):
		var m := mist as PantanoMist
		if m != null and m.active and m.covers(global_position + Vector2(0, -4)):
			return mist_interval
	return spit_interval

func _spit() -> void:
	var from := global_position + Vector2(MOUTH.x * facing_direction, MOUTH.y)
	var aim := target.global_position if target != null else from + Vector2(96.0 * facing_direction, 0)
	var ball := PantanoCuspe.new()
	ball.damage = CombatCalculator.enemy_damage(tier, threat, SPIT_WEIGHT)
	ball.pool_damage = CombatCalculator.enemy_damage(tier, threat, POOL_WEIGHT)
	ball.launch(get_parent(), from, aim, flight_time)
	AudioManager.play(&"pantano_fungo_cuspe", from)
	spat.emit(ball)

func is_closed() -> bool:
	return ai_state in [AiState.CLOSING, AiState.CLOSED]

## Fechado: golpe de frente não entra. Por cima (pogo, golpe para cima), o dano é normal.
## O pesado de frente só abre o chapéu.
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	# No alto, golpe de quem está embaixo (pulo + seta para cima) não alcança. A vingança pede subir.
	var player := GameManager.current_player()
	if player != null and player.global_position.y > global_position.y + 36.0:
		return
	if is_closed() and not is_dead and not _from_above(source_position):
		if heavy:
			_start(AiState.OPENING, open_time)
		return
	super._on_hit(parts, source_position, posture_damage, heavy)

func _from_above(source_position: Vector2) -> bool:
	if source_position != Vector2.INF and source_position.y < global_position.y - 40.0:
		return true
	return target != null and target.combat != null and int(target.combat.get("attack_direction").y) != 0

## Raiz: não recua com os golpes.
func _apply_knockback(_source_position: Vector2) -> void:
	pass

func _on_stunned() -> void:
	state_timer.stop()
	_set_state(AiState.IDLE)

func _on_stun_ended() -> void:
	spit_timer.start(spit_interval * 0.5)

func _on_died() -> void:
	state_timer.stop()
	spit_timer.stop()
