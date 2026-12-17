extends Node2D
class_name VilaLanterneiroVisuals

## Visual do Lanterneiro Oco (provisório: a folha do Oco tingida de marrom, curvada, e a lanterna desenhada
## aqui). Só escuta sinais do VilaLanterneiro; não decide nada de jogo. A arte própria vem dos prompts L1–L12
## (docs/05_ai_handoffs/prompts_arte_vila.md).
## Nó filho: Sprite2D (folha oco_sheet.png, 6 x 9). A lanterna fica na mão (LANTERN, virado para a direita).

const LANTERN := Vector2(16, -20)
const LANTERN_COLOR := Color(1.0, 0.6, 0.2)
## Quadros da folha do Oco (linha x 6 + coluna).
const IDLE: Array[int] = [0]
const WALK: Array[int] = [0, 1, 2, 3, 4, 5]
const WINDUP: Array[int] = [6, 7, 8]
const ATTACK: Array[int] = [12, 13, 14]
const RECOVER: Array[int] = [18, 19]
const HURT: Array[int] = [24, 25]
const DEATH: Array[int] = [30, 31, 32, 33, 34]
const STUN: Array[int] = [36, 37, 38, 39, 40, 41]
const MERCY_FALL: Array[int] = [42, 43, 44, 45, 46]
const MERCY_GETUP: Array[int] = [48, 49, 50, 51]

@onready var sprite: Sprite2D = $Sprite2D

var _enemy: VilaLanterneiro
var _frames: Array[int] = WALK
var _fps: float = 8.0
var _loop: bool = true
var _time: float = 0.0
var _hurt_left: float = 0.0
var _glow: float = 0.5

func setup(enemy: VilaLanterneiro) -> void:
	_enemy = enemy
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.died.connect(_play.bind(DEATH, 6.0, false))
	enemy.stunned.connect(_play.bind(STUN, 8.0, true))
	enemy.stun_ended.connect(_on_back)
	enemy.mercy_hit.connect(_play.bind(MERCY_FALL, 8.0, false))
	enemy.getting_up.connect(_play.bind(MERCY_GETUP, 7.0, false))
	enemy.got_up.connect(_on_back)
	_on_ai_state_changed(enemy.ai_state)

func _play(frames: Array[int], fps: float, loop: bool) -> void:
	_frames = frames
	_fps = fps
	_loop = loop
	_time = 0.0

func _on_back() -> void:
	_on_ai_state_changed(_enemy.ai_state)

func _on_ai_state_changed(state: VilaLanterneiro.AiState) -> void:
	match state:
		VilaLanterneiro.AiState.IDLE:
			_play(IDLE, 1.0, true)
		VilaLanterneiro.AiState.WALK:
			_play(WALK, 7.0, true)
		VilaLanterneiro.AiState.THROW_WINDUP, VilaLanterneiro.AiState.SWING_WINDUP:
			_play(WINDUP, 8.0, false)
		VilaLanterneiro.AiState.SWING:
			_play(ATTACK, 20.0, false)
		VilaLanterneiro.AiState.THROW_RECOVER:
			_play(ATTACK, 14.0, false)
		VilaLanterneiro.AiState.RECOVER:
			_play(RECOVER, 4.0, false)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0:
		_hurt_left = 0.2

func _process(delta: float) -> void:
	if _enemy == null:
		return
	_time += delta
	var i := int(_time * _fps)
	i = i % _frames.size() if _loop else mini(i, _frames.size() - 1)
	var frame := _frames[i]
	if _hurt_left > 0.0 and not _enemy.is_dead and not _enemy.is_stunned:
		_hurt_left -= delta
		frame = HURT[0]
	sprite.frame = frame
	# a lanterna brilha mais no aviso do arremesso; apaga ao morrer
	var want := 0.5
	if _enemy.is_dead:
		want = 0.0
	elif _enemy.ai_state == VilaLanterneiro.AiState.THROW_WINDUP:
		want = 1.0
	_glow = move_toward(_glow, want, delta * 3.0)
	queue_redraw()

func _draw() -> void:
	if _glow <= 0.01:
		draw_circle(LANTERN, 4.0, Color(0.25, 0.2, 0.15))
		return
	var flicker := 1.0 + 0.08 * sin(_time * 23.0)
	draw_circle(LANTERN, 22.0 * _glow * flicker, Color(LANTERN_COLOR, 0.12 + 0.1 * _glow))
	draw_circle(LANTERN, 11.0 * flicker, Color(LANTERN_COLOR, 0.25 + 0.3 * _glow))
	draw_rect(Rect2(LANTERN + Vector2(-4, -6), Vector2(8, 11)), Color(1.0, 0.8, 0.45, 0.6 + 0.4 * _glow))
	draw_line(LANTERN + Vector2(0, -6), LANTERN + Vector2(-6, -16), Color(0.3, 0.25, 0.2), 1.5)
