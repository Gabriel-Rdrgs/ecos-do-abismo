extends EnemyBase
class_name PantanoPrimeira

## A Primeira da Turma (elite do Pântano, M3, na galeria do alto da biblioteca). A melhor aluna: apagou todos os
## erros, e por isso NÃO ERRA DUAS VEZES. Resposta: variar os golpes. Números: docs/01_game_design/inimigos_pantano.md (5).
## - Anda de um lado para o outro na galeria (`walk_speed`, dentro de `leash` px de onde nasceu); vendo o jogador na
##   mesma altura, vai atrás (`chase_speed`) e escolhe um golpe:
##   - Régua (TEAL, aparável): ergue a régua (`ruler_windup` s, som pantano_primeira_regua_aviso) e desce. 92.
##     O parry tira 1/4 da postura e cancela o golpe.
##   - Página (LARANJA, de longe): arranca uma folha (`page_windup` s, som de papel rasgando) e a joga em linha reta
##     (PantanoPagina). 74. Pula-se ou dá-se dash.
##   - Avanço com o livro (LARANJA): fecha o livro na frente do corpo (`charge_windup` s) e avança `charge_distance` px
##     empurrando. 92. Pula-se por cima.
## - A REGRA: ela conta os golpes do jogador por tipo (leve, pesado, para cima, para baixo, magia; `hit_kind`). O mesmo
##   tipo `repeat_limit` vezes seguidas: o último é aparado e devolvido (sem dano nela; o jogador leva 74 e recua).
##   As marcas de giz no livro (o visual) mostram quantos iguais já vieram.
## - Abaixo de `book_drop_ratio` da vida: LARGA O LIVRO. Perde a regra, os avisos ganham `clumsy_extra` s e, depois do
##   avanço, tropeça (`trip_time` s parada: a hora de bater).
## - Vencida uma vez, não volta (DEFEATED_FLAG). O prêmio (a Memória Lição Decorada) fica na sala (build_pantano.gd).
## Visual: PantanoPrimeiraVisuals. Nós extras: DetectionArea, RulerHitbox, ChargeHitbox, WallRay, LedgeRay, StateTimer.

signal ai_state_changed(state: AiState)
## Aparou e devolveu o golpe repetido (para o visual e os testes).
signal countered(kind: StringName)
## Largou o livro (abaixo da metade da vida).
signal book_dropped
## Saiu uma página (para os testes).
signal page_thrown(page: PantanoPagina)

enum AiState { PATROL, CHASE, RULER_WINDUP, RULER_STRIKE, PAGE_WINDUP, PAGE_THROW, CHARGE_WINDUP, CHARGE, RECOVER,
	COUNTER, DROP_BOOK, TRIP, LOOK }

const DEFEATED_FLAG := "primeira_da_turma_vencida"
## Tipos de golpe do jogador que ela conta.
const KINDS: Array[StringName] = [&"leve", &"pesado", &"cima", &"baixo", &"magia"]
## Peso dos golpes (DifficultyTiers 4.6, ameaça forte: 92 na F2): régua e avanço 1,0; página e devolução 0,8 (74).
const RULER_WEIGHT := 1.0
const CHARGE_WEIGHT := 1.0
const PAGE_WEIGHT := 0.8
const COUNTER_WEIGHT := 0.8
## Estados em que ela está golpeando (não recua com os golpes leves do jogador).
const ATTACKING := [AiState.RULER_WINDUP, AiState.RULER_STRIKE, AiState.PAGE_WINDUP, AiState.PAGE_THROW,
	AiState.CHARGE_WINDUP, AiState.CHARGE, AiState.COUNTER, AiState.DROP_BOOK]

@export var walk_speed: float = 45.0
@export var chase_speed: float = 75.0
@export var leash: float = 300.0
@export var ruler_range: float = 64.0
## Mais longe que isso ela joga a página; entre a régua e isso, avança com o livro.
@export var page_min_range: float = 150.0
@export var ruler_windup: float = 0.45
@export var ruler_time: float = 0.16
@export var page_windup: float = 0.5
@export var page_time: float = 0.3
@export var charge_windup: float = 0.5
@export var charge_speed: float = 330.0
@export var charge_distance: float = 128.0
@export var recover_time: float = 0.55
@export var counter_time: float = 0.5
@export var drop_book_time: float = 0.9
@export var trip_time: float = 0.8
## Sem o livro, cada aviso dura isto a mais (s).
@export var clumsy_extra: float = 0.1
@export var repeat_limit: int = 3
@export_range(0.0, 1.0) var book_drop_ratio: float = 0.5
## Diferença de altura (px) até onde ela vê o jogador (de baixo ela não desce: fica na galeria).
@export var sight_height: float = 72.0

@onready var detection_area: Area2D = $DetectionArea
@onready var ruler_hitbox: Area2D = $RulerHitbox
@onready var ruler_shape: CollisionShape2D = $RulerHitbox/CollisionShape2D
@onready var charge_hitbox: Area2D = $ChargeHitbox
@onready var charge_shape: CollisionShape2D = $ChargeHitbox/CollisionShape2D
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var state_timer: Timer = $StateTimer

var ai_state: AiState = AiState.PATROL
var target: Player = null
var has_book: bool = true
## Tipo do último golpe recebido e quantos iguais seguidos (as marcas de giz).
var last_kind: StringName = &""
var streak: int = 0
var _home: Vector2
var _walk_dir: int = 1
## Parada na beira, olhando o jogador lá embaixo. O visual lê isto.
var looking: bool = false
## Beira da galeria, à direita de onde ela nasce (a ponta de tábuas).
const LOOK_EDGE := 250.0
var _charge_left: float = 0.0
var _ruler_offset: Vector2
var _charge_offset: Vector2
var _wall_offset: Vector2
var _ledge_offset: Vector2

func _ready() -> void:
	if GameManager.has_flag(DEFEATED_FLAG):
		is_dead = true # o prêmio já fica na sala (VilaBossDrop)
		queue_free()
		return
	super._ready()
	tier = DifficultyTiers.Tier.F2
	threat = DifficultyTiers.Threat.STRONG
	parry_posture_ratio = 0.25
	state_sounds = { AiState.RULER_WINDUP: &"pantano_primeira_regua_aviso", AiState.RULER_STRIKE: &"pantano_primeira_regua",
		AiState.PAGE_WINDUP: &"pantano_primeira_rasga", AiState.PAGE_THROW: &"pantano_primeira_pagina",
		AiState.CHARGE_WINDUP: &"pantano_primeira_livro_aviso", AiState.CHARGE: &"pantano_primeira_avanco",
		AiState.COUNTER: &"pantano_primeira_devolve", AiState.DROP_BOOK: &"pantano_primeira_livro_cai",
		AiState.TRIP: &"pantano_primeira_tropeca" }
	_home = global_position
	_ruler_offset = ruler_shape.position
	_charge_offset = charge_shape.position
	_wall_offset = wall_ray.target_position
	_ledge_offset = ledge_ray.position
	ruler_hitbox.monitoring = false
	charge_hitbox.monitoring = false
	detection_area.body_entered.connect(func(b: Node2D) -> void: if b is Player: target = b as Player)
	detection_area.body_exited.connect(func(b: Node2D) -> void: if b == target: target = null)
	ruler_hitbox.area_entered.connect(_on_ruler_area_entered)
	charge_hitbox.area_entered.connect(_on_charge_area_entered)
	state_timer.timeout.connect(_on_state_timer_timeout)
	health_changed.connect(_on_health_changed)
	if visual.has_method("setup"):
		visual.call("setup", self)
	_on_facing_changed()

## O jogador está à vista: na galeria, na mesma altura.
func _sees_target() -> bool:
	return target != null and absf(target.global_position.y - global_position.y) <= sight_height

## O jogador está no pátio ou na biblioteca, abaixo da galeria, perto o bastante para ela notar.
func _player_below() -> bool:
	var player := GameManager.current_player()
	if player == null:
		return false
	var dy := player.global_position.y - global_position.y
	return dy > sight_height and dy < 520.0 and absf(player.global_position.x - global_position.x) < 420.0

## Vai até a beira e para, olhando para baixo. Sem fala e sem golpe.
func _look_down(delta: float) -> void:
	var edge := _home.x + LOOK_EDGE
	if global_position.x < edge - 8.0 and not _blocked(1):
		looking = false
		_set_state(AiState.PATROL)
		set_facing(1)
		_ease_x(walk_speed, delta)
		return
	looking = true
	_set_state(AiState.LOOK)
	if not GameManager.has_flag("pantano_viu_primeira"):
		GameManager.set_flag("pantano_viu_primeira")
	var player := GameManager.current_player()
	if player != null:
		set_facing(1 if player.global_position.x >= global_position.x else -1)
	_ease_x(0.0, delta)

func _ai_process(delta: float) -> void:
	match ai_state:
		AiState.PATROL:
			if _sees_target():
				looking = false
				_set_state(AiState.CHASE)
				return
			if _player_below():
				_look_down(delta)
				return
			looking = false
			if ai_state == AiState.LOOK:
				_set_state(AiState.PATROL)
			if _blocked(_walk_dir) or absf(global_position.x + _walk_dir * 4.0 - _home.x) > leash:
				_walk_dir = -_walk_dir
			set_facing(_walk_dir)
			_ease_x(walk_speed * float(_walk_dir), delta)
		AiState.LOOK:
			if _sees_target():
				looking = false
				var arrived := GameManager.current_player()
				if arrived != null:
					set_facing(1 if arrived.global_position.x >= global_position.x else -1)
				_set_state(AiState.CHASE)
				return
			if not _player_below():
				looking = false
				_set_state(AiState.PATROL)
				return
			_look_down(delta)
		AiState.CHASE:
			if not _sees_target():
				_set_state(AiState.PATROL)
				return
			var to := target.global_position - global_position
			set_facing(1 if to.x > 0.0 else -1)
			var dist := absf(to.x)
			if dist <= ruler_range:
				_attack(AiState.RULER_WINDUP, delta)
			elif dist >= page_min_range:
				_attack(AiState.PAGE_WINDUP, delta)
			elif dist <= charge_distance + ruler_range and not _blocked(facing_direction):
				_attack(AiState.CHARGE_WINDUP, delta)
			elif _blocked(facing_direction) or absf(global_position.x + facing_direction * 4.0 - _home.x) > leash:
				_ease_x(0.0, delta)
				if dist > ruler_range:
					_attack(AiState.PAGE_WINDUP, delta)
			else:
				_ease_x(chase_speed * float(facing_direction), delta)
		AiState.CHARGE:
			var step := charge_speed * delta
			if _charge_left <= 0.0 or _blocked(facing_direction):
				_end_charge()
				return
			_charge_left -= step
			velocity.x = charge_speed * facing_direction
		_:
			_ease_x(0.0, delta)

## O passo entra e sai com inércia. O avanço com o livro continua seco: é o golpe.
func _ease_x(want: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, want, 520.0 * delta)

## Parede na frente ou buraco no próximo passo.
func _blocked(dir: int) -> bool:
	if dir != facing_direction:
		set_facing(dir)
	wall_ray.force_raycast_update()
	ledge_ray.force_raycast_update()
	return wall_ray.is_colliding() or (is_on_floor() and not ledge_ray.is_colliding())

## Começa um golpe pelo aviso (sem o livro, o aviso dura `clumsy_extra` s a mais).
func _attack(windup: AiState, delta: float) -> void:
	_ease_x(0.0, delta)
	var time: float = { AiState.RULER_WINDUP: ruler_windup, AiState.PAGE_WINDUP: page_windup,
		AiState.CHARGE_WINDUP: charge_windup }[windup]
	_start(windup, time + (0.0 if has_book else clumsy_extra))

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
		AiState.RULER_WINDUP:
			ruler_hitbox.monitoring = true
			_start(AiState.RULER_STRIKE, ruler_time)
		AiState.RULER_STRIKE:
			ruler_hitbox.set_deferred("monitoring", false)
			_start(AiState.RECOVER, recover_time)
		AiState.PAGE_WINDUP:
			_throw_page()
			_start(AiState.PAGE_THROW, page_time)
		AiState.PAGE_THROW:
			_start(AiState.RECOVER, recover_time)
		AiState.CHARGE_WINDUP:
			_charge_left = charge_distance
			charge_hitbox.monitoring = true
			_set_state(AiState.CHARGE) # acaba pela distância (_ai_process), não pelo tempo
		AiState.RECOVER, AiState.COUNTER, AiState.DROP_BOOK, AiState.TRIP:
			_set_state(AiState.CHASE if _sees_target() else AiState.PATROL)

func _end_charge() -> void:
	velocity.x = 0.0
	charge_hitbox.set_deferred("monitoring", false)
	if has_book:
		_start(AiState.RECOVER, recover_time)
	else:
		_start(AiState.TRIP, trip_time)

func _throw_page() -> void:
	var page := PantanoPagina.new()
	page.damage = CombatCalculator.enemy_damage(tier, threat, PAGE_WEIGHT)
	page.launch(get_parent(), global_position + Vector2(24.0 * facing_direction, -44.0), facing_direction)
	page_thrown.emit(page)

func _on_ruler_area_entered(area: Area2D) -> void:
	if ai_state == AiState.RULER_STRIKE:
		strike(area, CombatCalculator.enemy_damage(tier, threat, RULER_WEIGHT))

func _on_charge_area_entered(area: Area2D) -> void:
	if ai_state == AiState.CHARGE:
		strike(area, CombatCalculator.enemy_damage(tier, threat, CHARGE_WEIGHT), false)

## Régua aparada (a postura aguentou): cancela e se recompõe.
func _on_parried() -> void:
	ruler_hitbox.set_deferred("monitoring", false)
	_start(AiState.RECOVER, recover_time)

# ---------------------------------------------------------------- a regra: "não erra duas vezes"
## Que tipo de golpe é este, olhando a arma do jogador agora (magia: só dano de magia ou sagrado, sem físico).
static func hit_kind(parts: Dictionary, heavy: bool, player: Player) -> StringName:
	if not parts.has(Damage.Type.PHYSICAL):
		return &"magia"
	if heavy:
		return &"pesado"
	if player != null and player.combat != null:
		var dir: Vector2i = player.combat.get("attack_direction")
		if dir == Vector2i.UP:
			return &"cima"
		if dir == Vector2i.DOWN:
			return &"baixo"
	return &"leve"

## Conta o golpe. true = é o repetido: ela apara e devolve.
func count_hit(kind: StringName) -> bool:
	streak = streak + 1 if kind == last_kind else 1
	last_kind = kind
	if streak >= repeat_limit:
		streak = 0
		last_kind = &""
		return true
	return false

func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if is_dead or _ignores_hits():
		return
	# atordoada ou caída, a regra não vale: é a hora do golpe de misericórdia
	if has_book and not is_stunned and not is_knocked_down:
		var player := GameManager.current_player()
		if count_hit(hit_kind(parts, heavy, player)):
			_counter(player)
			return
	super._on_hit(parts, source_position, posture_damage, heavy)

## Apara o golpe repetido com o livro e devolve: o jogador leva 74 e recua.
func _counter(player: Player) -> void:
	state_timer.stop()
	ruler_hitbox.set_deferred("monitoring", false)
	charge_hitbox.set_deferred("monitoring", false)
	velocity.x = 0.0
	if player != null:
		set_facing(1 if player.global_position.x > global_position.x else -1)
		player.hurt_box.take_damage(CombatCalculator.calculate_enemy_damage(
			CombatCalculator.enemy_damage(tier, threat, COUNTER_WEIGHT)), global_position)
	_start(AiState.COUNTER, counter_time)
	countered.emit(last_kind)

## Abaixo da metade: larga o livro (uma vez). Interrompe o que estiver fazendo.
func _on_health_changed(current: int, maximum: int) -> void:
	if not has_book or is_dead or current <= 0 or current > maximum * book_drop_ratio:
		return
	has_book = false
	streak = 0
	last_kind = &""
	state_timer.stop()
	ruler_hitbox.set_deferred("monitoring", false)
	charge_hitbox.set_deferred("monitoring", false)
	book_dropped.emit()
	if not is_stunned:
		_start(AiState.DROP_BOOK, drop_book_time)

## Golpeando, não recua (o pesado e a misericórdia seguem as regras da base).
func _apply_knockback(source_position: Vector2) -> void:
	if not ai_state in ATTACKING:
		super._apply_knockback(source_position)

func _on_damaged(source_position: Vector2) -> void:
	if ai_state in [AiState.PATROL, AiState.CHASE] and source_position != Vector2.INF:
		set_facing(1 if source_position.x > global_position.x else -1)

func _on_facing_changed() -> void:
	ruler_shape.position = Vector2(_ruler_offset.x * facing_direction, _ruler_offset.y)
	charge_shape.position = Vector2(_charge_offset.x * facing_direction, _charge_offset.y)
	wall_ray.target_position = Vector2(_wall_offset.x * facing_direction, _wall_offset.y)
	ledge_ray.position = Vector2(_ledge_offset.x * facing_direction, _ledge_offset.y)

func _cancel() -> void:
	state_timer.stop()
	ruler_hitbox.set_deferred("monitoring", false)
	charge_hitbox.set_deferred("monitoring", false)
	velocity.x = 0.0

func _on_stunned() -> void:
	_cancel()
	_set_state(AiState.RECOVER)

func _on_stun_ended() -> void:
	streak = 0
	last_kind = &""
	_set_state(AiState.CHASE if _sees_target() else AiState.PATROL)

func _on_died() -> void:
	_cancel()
	GameManager.set_flag(DEFEATED_FLAG)
