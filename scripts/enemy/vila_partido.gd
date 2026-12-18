extends EnemyBasic
class_name VilaPartido

## Vagante Partido (Vila Cerrada): outro Eco-Vagante que perdeu as memórias e virou casca. O duelista.
## Mesma IA do Oco (EnemyBasic), com três diferenças (docs/01_game_design/inimigos_vila.md, seção 1):
##   - golpe SEGURADO: o aviso dura um tempo sorteado (windup_min..windup_max, no EnemyBase) e a pose treme;
##   - 1 vez em 3, um segundo corte `second_cut_delay` s depois do primeiro, sem segurar;
##   - depois de levar 2 golpes seguidos, um dash curto para trás com rastro cinza (ele também se mexe).
## Resposta: parry no tempo certo (o parry atordoa como no Oco).

## Chance de emendar o segundo corte.
@export_range(0.0, 1.0) var second_cut_chance: float = 1.0 / 3.0
## Tempo entre o fim do primeiro corte e o segundo (s).
@export var second_cut_delay: float = 0.25
## Golpes seguidos para recuar, e o intervalo máximo entre eles (s).
@export var hits_to_backstep: int = 2
@export var hit_chain_window: float = 0.9
## Velocidade inicial do recuo (px/s) e quanto tempo ele dura.
@export var backstep_speed: float = 380.0
@export var backstep_time: float = 0.28

## Começou o recuo (o visual toca a animação do dash para trás).
signal backstepped

const TRAIL_TINT := Color(0.62, 0.64, 0.68, 0.55)

var _second_cut_pending: bool = false
## Está no segundo corte (o visual troca o aviso + golpe pela animação própria dele).
var in_second_cut: bool = false
var _hits_in_row: int = 0
var _last_hit_msec: int = -100000
var _knockback_default: float = 0.15

func _ready() -> void:
	super._ready()
	_knockback_default = knockback_timer.wait_time

func _start_windup() -> void:
	in_second_cut = false
	_set_ai_state(AiState.WINDUP)
	velocity.x = 0.0
	_second_cut_pending = randf() < second_cut_chance
	var hold := roll_windup(windup_time)
	state_timer.start(hold)
	start_hold_tremor(hold)

func _on_state_timer_timeout() -> void:
	if ai_state == AiState.WINDUP:
		stop_hold_tremor()
	if ai_state == AiState.ATTACK and _second_cut_pending:
		# o segundo corte: aviso curto, sem segurar
		_second_cut_pending = false
		in_second_cut = true
		attack_hitbox.set_deferred("monitoring", false)
		_set_ai_state(AiState.WINDUP)
		state_timer.start(second_cut_delay)
		return
	super._on_state_timer_timeout()

func _on_damaged(source_position: Vector2) -> void:
	super._on_damaged(source_position)
	var now := Time.get_ticks_msec()
	_hits_in_row = _hits_in_row + 1 if now - _last_hit_msec <= int(hit_chain_window * 1000.0) else 1
	_last_hit_msec = now
	if _hits_in_row >= hits_to_backstep and _can_backstep():
		_backstep(source_position)

## Só recua andando ou se recuperando (no aviso e no golpe ele aguenta firme).
func _can_backstep() -> bool:
	return ai_state in [AiState.PATROL, AiState.CHASE, AiState.RECOVER] and not is_stunned

## Dash curto para longe de quem bateu (reaproveita o knockback: a velocidade cai sozinha até parar).
func _backstep(source_position: Vector2) -> void:
	_hits_in_row = 0
	var away := 1 if global_position.x >= source_position.x else -1
	set_facing(-away) # recua de frente para o player
	state_timer.stop()
	_set_ai_state(AiState.CHASE)
	velocity.x = backstep_speed * away
	is_knocked_back = true
	knockback_timer.start(backstep_time)
	backstepped.emit()
	_spawn_trail()

func _on_knockback_timeout() -> void:
	super._on_knockback_timeout()
	knockback_timer.wait_time = _knockback_default # start(t) troca o tempo: volta ao do recuo comum

## Rastro cinza do dash: três cópias da pose que somem.
func _spawn_trail() -> void:
	var sprite := visual.get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	for i in 3:
		var ghost := Sprite2D.new()
		ghost.texture = sprite.texture
		ghost.hframes = sprite.hframes
		ghost.vframes = sprite.vframes
		ghost.frame = sprite.frame
		ghost.offset = sprite.offset
		ghost.scale = Vector2(sprite.scale.x * visual.scale.x, sprite.scale.y)
		ghost.modulate = TRAIL_TINT
		ghost.global_position = sprite.global_position + Vector2(-velocity.x * 0.03 * i, 0.0)
		get_parent().add_child(ghost)
		var tween := ghost.create_tween()
		tween.tween_property(ghost, "modulate:a", 0.0, 0.25 + 0.08 * i)
		tween.tween_callback(ghost.queue_free)

func _on_stunned() -> void:
	stop_hold_tremor()
	_second_cut_pending = false
	super._on_stunned()

func _on_parried() -> void:
	# aparado sem quebrar a postura: cancela o golpe (e o segundo corte) e se recupera
	stop_hold_tremor()
	_second_cut_pending = false
	state_timer.stop()
	attack_hitbox.set_deferred("monitoring", false)
	_set_ai_state(AiState.RECOVER)
	state_timer.start(recover_time)

func _on_died() -> void:
	stop_hold_tremor()
	super._on_died()
