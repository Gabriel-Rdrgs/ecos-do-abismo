extends Node2D
class_name VilaLanterneiroVisuals

## Visual do Lanterneiro Oco: toca os quadros da folha vila_lanterneiro_sheet.png (gerada por
## tools/levels/vila/process_enemy_art.py, a lanterna já vem desenhada em cada quadro).
## Só escuta sinais do VilaLanterneiro; não decide nada de jogo.
## Nó filho: Sprite2D (6 colunas x 11 linhas; quadro = linha x 6 + coluna).

const WALK: Array[int] = [0, 1, 2, 3, 4, 5]
const IDLE: Array[int] = [0]
const THROW_WINDUP: Array[int] = [6, 7, 8]    # ergue a lanterna, acende o frasco, braço para trás
const THROW: Array[int] = [12, 13, 14]        # arremesso e o corpo indo atrás
const SWING_WINDUP: Array[int] = [18, 19]     # a lanterna por cima do ombro, tremendo
const SWING: Array[int] = [24, 25, 26]        # o arco curto da lanterna
const RECOVER: Array[int] = [30, 31]
const HURT: Array[int] = [36, 37]
const DEATH: Array[int] = [42, 43, 44, 45, 46] # vira cinza; a lanterna fica no chão e apaga
const STUN: Array[int] = [48, 49, 50, 51]
const MERCY_FALL: Array[int] = [54, 55, 56, 57, 58]
const MERCY_GETUP: Array[int] = [60, 61, 62, 63]

@onready var sprite: Sprite2D = $Sprite2D

var _enemy: VilaLanterneiro
var _frames: Array[int] = WALK
var _fps: float = 8.0
var _loop: bool = true
var _time: float = 0.0
var _fluid_time: float = 0.0
var _hurt_left: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0

func setup(enemy: VilaLanterneiro) -> void:
	_enemy = enemy
	_base_scale = sprite.scale
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.died.connect(_play.bind(DEATH, 5.0, false))
	enemy.stunned.connect(_play.bind(STUN, 6.0, true))
	enemy.stun_ended.connect(_on_back)
	enemy.mercy_hit.connect(_play.bind(MERCY_FALL, 8.0, false))
	enemy.getting_up.connect(_play.bind(MERCY_GETUP, 4.0 / maxf(enemy.getup_time, 0.1), false))
	enemy.got_up.connect(_on_back)
	_on_ai_state_changed(enemy.ai_state)

## Toca `frames` a `fps` quadros por segundo (sem laço, para no último).
func _play(frames: Array[int], fps: float, loop: bool) -> void:
	_frames = frames
	_fps = fps
	_loop = loop
	_time = 0.0

## O mesmo, encaixando todos os quadros em `seconds` (o tempo do estado na IA).
func _play_in(frames: Array[int], seconds: float) -> void:
	_play(frames, frames.size() / maxf(seconds, 0.05), false)

func _on_back() -> void:
	_on_ai_state_changed(_enemy.ai_state)

func _on_ai_state_changed(state: VilaLanterneiro.AiState) -> void:
	match state:
		VilaLanterneiro.AiState.IDLE:
			_play(IDLE, 1.0, true)
		VilaLanterneiro.AiState.WALK:
			_play(WALK, 7.0, true)
		VilaLanterneiro.AiState.THROW_WINDUP:
			_sx = 0.92
			_sy = 1.08
			_play_in(THROW_WINDUP, _enemy.throw_windup)
		VilaLanterneiro.AiState.THROW_RECOVER:
			_sx = 1.14
			_sy = 0.89
			_play_in(THROW, _enemy.throw_recover)
		VilaLanterneiro.AiState.SWING_WINDUP:
			_sx = 0.9
			_sy = 1.1
			_play(SWING_WINDUP, 12.0, true) # os dois quadros alternando: o tremor
		VilaLanterneiro.AiState.SWING:
			_sx = 1.18
			_sy = 0.86
			_play_in(SWING, _enemy.swing_active)
		VilaLanterneiro.AiState.RECOVER:
			_play_in(RECOVER, _enemy.swing_recover)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0:
		_hurt_left = 0.25

func _process(delta: float) -> void:
	if _enemy == null:
		return
	_time += delta
	_fluid_time += delta
	var i := int(_time * _fps)
	i = i % _frames.size() if _loop else mini(i, _frames.size() - 1)
	var frame := _frames[i]
	if _hurt_left > 0.0 and not _enemy.is_dead and not _enemy.is_stunned and not _enemy.in_mercy:
		_hurt_left -= delta
		frame = HURT[0] if _hurt_left > 0.12 else HURT[1]
	sprite.frame = frame

	if _enemy.is_dead:
		sprite.rotation = lerpf(sprite.rotation, 0.0, minf(delta * 10.0, 1.0))
		sprite.scale = sprite.scale.lerp(_base_scale, minf(delta * 10.0, 1.0))
		return
	var target_rot := 0.0
	if not _enemy.is_stunned and not _enemy.in_mercy:
		match _enemy.ai_state:
			VilaLanterneiro.AiState.WALK:
				target_rot = clampf(_enemy.velocity.x * float(_enemy.facing_direction) * 0.0005, -0.08, 0.10)
			VilaLanterneiro.AiState.THROW_WINDUP, VilaLanterneiro.AiState.SWING_WINDUP:
				target_rot = -0.09
			VilaLanterneiro.AiState.THROW_RECOVER, VilaLanterneiro.AiState.SWING:
				target_rot = 0.11
	sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 12.0, 1.0))
	_sx = lerpf(_sx, 1.0, minf(delta * 10.0, 1.0))
	_sy = lerpf(_sy, 1.0, minf(delta * 10.0, 1.0))
	var b := sin(_fluid_time * 2.3) * 0.015
	sprite.scale = Vector2(_base_scale.x * _sx * (1.0 - b * 0.55), _base_scale.y * _sy * (1.0 + b))
