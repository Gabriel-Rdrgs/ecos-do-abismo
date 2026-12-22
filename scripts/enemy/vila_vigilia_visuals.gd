extends Node2D
class_name VilaVigiliaVisuals

## Visual da Última Vigília: quadros da folha vila_vigilia_sheet.png (tools/levels/vila/process_enemy_art.py).
## Só escuta sinais do VilaVigilia; não decide nada de jogo.
## Nós filhos: Sprite2D (6 colunas; quadro = linha x 6 + coluna) e Lantern (PointLight2D).

enum Row { COSTAS, VIRA, WALK, WINDUP, HOLD, ATTACK, RECOVER, LANTERNA_AVISO, LANTERNA, ACENDE,
	FOGO_WALK, FOGO_WINDUP, FOGO_ATTACK, HURT, STUN, MERCY_FALL, DEATH }

## Segundos de cada quadro da morte: ajoelha, pousa a lanterna, vira cinza, desaba... e a luz apaga por último.
const DEATH_TIMES: Array[float] = [0.45, 0.55, 0.6, 1.4, 1.2]
const RAISE_TIME := 0.3
const UNPARRYABLE_TINT := Color(1.9, 1.15, 0.55)
const LIGHT_ENERGY := 0.35

@onready var sprite: Sprite2D = $Sprite2D
@onready var lantern: PointLight2D = $Lantern

var _enemy: VilaVigilia
var _frames: Array[int] = [0]
var _times: Array[float] = [1.0]
var _loop: bool = true
var _index: int = 0
var _left: float = 1.0
var _hurt_left: float = 0.0
var _tint_tween: Tween

func setup(enemy: VilaVigilia) -> void:
	_enemy = enemy
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.stunned.connect(_on_stunned)
	enemy.stun_ended.connect(_on_back)
	enemy.mercy_hit.connect(_on_mercy_hit)
	enemy.getting_up.connect(_on_getting_up)
	enemy.got_up.connect(_on_back)
	enemy.died.connect(_on_died)
	_on_ai_state_changed(enemy.ai_state)

## Toca as colunas `cols` da linha `row`, `seconds` no total. Sem laço, para no último quadro.
func _play(row: Row, cols: Array, seconds: float, loop: bool = false) -> void:
	_frames.clear()
	_times.clear()
	for c: int in cols:
		_frames.append(row * 6 + c)
		_times.append(maxf(seconds, 0.05) / cols.size())
	_restart(loop)

func _then(row: Row, col: int, seconds: float) -> void:
	_frames.append(row * 6 + col)
	_times.append(seconds)

func _restart(loop: bool) -> void:
	_loop = loop
	_index = 0
	_left = _times[0]
	sprite.frame = _frames[0]

func _on_ai_state_changed(state: VilaVigilia.AiState) -> void:
	var lit := _enemy.is_lit
	match state:
		VilaVigilia.AiState.WATCH:
			_play(Row.COSTAS, [0, 1], 1.8, true)
		VilaVigilia.AiState.TURN:
			_play(Row.VIRA, [0, 1, 2], _enemy.turn_time)
			_sound(&"vigilia_voz")
		VilaVigilia.AiState.WALK:
			_play(Row.FOGO_WALK if lit else Row.WALK, [0, 1, 2, 3, 4, 5], 0.7 if lit else 0.9, true)
		VilaVigilia.AiState.CUT_WINDUP:
			_play(Row.FOGO_WINDUP if lit else Row.WINDUP, [0, 1, 2], RAISE_TIME)
			_sound(&"vigilia_windup")
		VilaVigilia.AiState.CUT:
			_play(Row.FOGO_ATTACK if lit else Row.ATTACK, [0, 1, 2], _enemy.cut_active)
			_sound(&"vigilia_fogo_corte" if lit else &"vigilia_attack")
		VilaVigilia.AiState.LANTERN_WINDUP:
			_play(Row.LANTERNA_AVISO, [0, 1, 2], _enemy.lantern_windup * 0.6)
			_sound(&"vigilia_lanterna_warn")
			_warn()
		VilaVigilia.AiState.LANTERN:
			_play(Row.LANTERNA, [0], 0.05)
			_then(Row.LANTERNA, 1, 0.3)
			_then(Row.LANTERNA, 2, 0.4)
			_sound(&"vigilia_lanterna_slam")
		VilaVigilia.AiState.IGNITE:
			_play(Row.ACENDE, [0, 1, 2, 3], _enemy.ignite_time)
			_sound(&"vigilia_acende")
		VilaVigilia.AiState.RECOVER:
			if lit: # não há tira de recuperar com fogo: fica no fim do golpe e volta à postura
				_play(Row.FOGO_ATTACK, [2], _enemy.recover_time * 0.6)
				_then(Row.FOGO_WALK, 2, 1.0)
			else:
				_play(Row.RECOVER, [0, 1], _enemy.recover_time)

## Golpe que não se apara: pisca laranja, como nos chefes.
func _warn() -> void:
	AudioManager.play(&"unparryable", _enemy.global_position)
	if _tint_tween != null:
		_tint_tween.kill()
	_tint_tween = create_tween()
	for i in 2:
		_tint_tween.tween_property(sprite, "modulate", UNPARRYABLE_TINT, 0.1)
		_tint_tween.tween_property(sprite, "modulate", Color.WHITE, 0.14)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0:
		_hurt_left = 0.22

func _on_stunned() -> void:
	_play(Row.STUN, [0, 1], 0.3)
	_then(Row.STUN, 2, 0.35)
	_then(Row.STUN, 3, 0.35)

func _on_mercy_hit() -> void:
	if not _enemy.is_dead: # morrendo, a queda dele é outra
		_play(Row.MERCY_FALL, [0, 1, 2, 3, 4], 0.6)

func _on_getting_up() -> void: # a mesma queda, de trás para a frente
	_play(Row.MERCY_FALL, [4, 3, 2, 0], _enemy.getup_time)

func _on_back() -> void:
	_on_ai_state_changed(_enemy.ai_state)

func _on_died() -> void:
	if _tint_tween != null:
		_tint_tween.kill()
	sprite.modulate = Color.WHITE
	_play(Row.DEATH, [0, 1, 2, 3, 4], 1.0)
	_times.assign(DEATH_TIMES)
	_left = _times[0]
	var total := 0.0
	for t in DEATH_TIMES:
		total += t
	var tween := create_tween()
	tween.tween_interval(total)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.8)

func _sound(id: StringName) -> void:
	AudioManager.play(id, _enemy.global_position)

func _process(delta: float) -> void:
	if _enemy == null:
		return
	_left -= delta
	while _left <= 0.0:
		if _index + 1 < _frames.size():
			_index += 1
		elif _loop:
			_index = 0
		else:
			_left = INF
			break
		_left += _times[_index]
	var frame := _frames[_index]
	_hurt_left = maxf(_hurt_left - delta, 0.0)
	if _hurt_left > 0.0 and _flinches():
		frame = Row.HURT * 6 + (0 if _hurt_left > 0.1 else 1)
	sprite.frame = frame
	var out := _enemy.is_dead and frame == Row.DEATH * 6 + 4
	lantern.energy = move_toward(lantern.energy, 0.0 if out else LIGHT_ENERGY, delta * 2.0)

## Só mostra o tranco andando ou de vigia sem fogo na lâmina: o aviso de um golpe nunca some da tela.
func _flinches() -> bool:
	return not (_enemy.is_dead or _enemy.is_stunned or _enemy.in_mercy or _enemy.is_knocked_down or _enemy.is_lit) \
		and _enemy.ai_state in [VilaVigilia.AiState.WALK, VilaVigilia.AiState.RECOVER]
