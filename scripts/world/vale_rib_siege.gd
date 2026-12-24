extends BellChallenge
class_name ValeRibSiege

## O Cerco do Vale (C3, aprovado pelo dev em 24/12; diretrizes 8.3): tocar no Veio de Âmbar fere o Colosso, e ele se defende.
## O coração dispara, a música some, as costelas descem dos dois lados e vêm três ondas. No fim elas se abrem, o Veio
## pode ser pego e vêm 500 de Eco. Morreu: tudo volta ao começo. Vencido (`flag`): não acontece de novo.
## Regras justas: poeira 0,6 s antes de cada inimigo, a 4 tiles ou mais do jogador; no máximo 2 atacam ao mesmo tempo, e as
## Gralhas nunca mergulham juntas.
## PROVISÓRIO: a Mariposa faz a Gralha e o Oco faz o Carniceiro.

const SEGUIDOR := "res://scenes/enemy/vale_seguidor.tscn"
const GRALHA_VALUES := {"tier": DifficultyTiers.Tier.F3, "max_hp": 30, "attack_damage": 86}
const CARNICEIRO_VALUES := {"tier": DifficultyTiers.Tier.F3, "max_hp": 200, "attack_damage": 120}
const RIB_WAVES := [
	[[OCO, "g", CARNICEIRO_VALUES], [MOTH, "a", GRALHA_VALUES], [MOTH, "a", GRALHA_VALUES]],
	[[SEGUIDOR, "g", {}], [MOTH, "a", GRALHA_VALUES], [MOTH, "a", GRALHA_VALUES]],
	[[SEGUIDOR, "g", {}], [OCO, "g", CARNICEIRO_VALUES]],
]
const MIN_DISTANCE := 128.0
const WARNING := 0.6
const MAX_ATTACKERS := 2
const CROW_GAP_MSEC := 600
const RIB_TIME := 0.4

@export var vein_path: NodePath
@export var heart_path: NodePath
@export var ceiling_y: float = 0.0
@export var floor_y: float = 256.0
@export var left_x: float = 0.0
@export var right_x: float = 900.0

var _ribs: Array[Node2D] = []
var _gate: StaticBody2D
var _last_crow_msec: int = -10000

func _init() -> void:
	flag = "cerco_vale_vencido"
	reward = 500
	first_delay = 1.6
	wave_gap = 1.5

func _ready() -> void:
	super._ready()
	if is_done():
		return
	_lock_vein.call_deferred()

## O Veio está à vista, mas o primeiro toque começa o Cerco em vez de pegá-lo.
func _lock_vein() -> void:
	var vein := get_node_or_null(vein_path) as Area2D
	if vein == null:
		return
	vein.monitoring = false
	var touch := Area2D.new()
	touch.name = "Toque"
	touch.collision_layer = 0
	touch.collision_mask = 1
	touch.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 56)
	shape.shape = rect
	touch.add_child(shape)
	touch.position = to_local(vein.global_position)
	add_child(touch)
	touch.body_entered.connect(_on_touched)

func _on_touched(body: Node2D) -> void:
	if body is Player:
		_on_bell_rang()

func _exit_tree() -> void:
	if running: # morreu ou saiu no meio
		AudioManager.hush_music(false, 1.0)

func _waves() -> Array:
	return RIB_WAVES

func _announce() -> void:
	AudioManager.hush_music(true, 0.5)
	(get_node(heart_path) as ValeHeart).race()
	GameFeel.shake(6.0, 0.5)
	_close.call_deferred()

func _wave_sound(volume: float) -> void:
	AudioManager.play(&"vale_costela", global_position + reward_point, volume - 2.0)

## Três costelas de cada lado. As da esquerda fecham a passagem; as da direita só encostam na parede.
func _close() -> void:
	var height := floor_y - ceiling_y
	# janela que corta o desenho: a costela sai de dentro da pedra do teto, na frente do cenário
	var window := Control.new()
	window.name = "Janela"
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.position = Vector2(left_x - 80.0, ceiling_y)
	window.size = Vector2(right_x - left_x + 160.0, height)
	add_child(window)
	for side in 2:
		for i in 3:
			var rib := ValeRib.new()
			rib.flat_top = false
			rib.length = height + 20.0
			rib.thickness = 34.0
			rib.bend = 10.0 if side == 0 else -10.0
			rib.rotation = PI / 2.0
			rib.tint = Color(0.93, 0.93, 0.9).darkened(0.12 * (i % 2))
			var x := left_x + (i - 1) * 17.0 if side == 0 else right_x + i * 10.0
			rib.position = Vector2(x - window.position.x, -16.0 - height)
			window.add_child(rib)
			_ribs.append(rib)
			create_tween().tween_property(rib, "position:y", -16.0, RIB_TIME + 0.06 * i).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_gate = StaticBody2D.new()
	_gate.name = "Costelas"
	_gate.collision_layer = 16
	_gate.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, height)
	shape.shape = rect
	_gate.position = Vector2(left_x, ceiling_y + height / 2.0)
	_gate.add_child(shape)
	add_child(_gate)
	AudioManager.play(&"vale_costela", global_position + _gate.position)

func _open() -> void:
	if _gate != null:
		_gate.queue_free()
	for rib: Node2D in _ribs:
		var tween := create_tween()
		tween.tween_property(rib, "position:y", -40.0 - (floor_y - ceiling_y), 1.4).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(rib.queue_free)
	_ribs.clear()

## Poeira agora; o inimigo, `WARNING` s depois. Cada um no ponto livre mais longe do jogador.
func _spawn_wave(entries: Array) -> void:
	var used: Array[Vector2] = []
	for entry: Array in entries:
		var pos := _far_point(ground_points if entry[1] == "g" else air_points, used)
		used.append(pos)
		_puff(pos)
	var timer := Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(func() -> void:
		timer.queue_free()
		for i in entries.size():
			var enemy := _spawn(entries[i][0], used[i], entries[i][2])
			if enemy is EnemyMoth:
				(enemy as EnemyMoth).may_attack = _crow_may_attack)
	timer.start(WARNING)

func _far_point(points: Array[Vector2], used: Array[Vector2]) -> Vector2:
	var player := GameManager.current_player()
	var from := to_local(player.global_position) if player != null else reward_point
	var free: Array[Vector2] = points.filter(func(p: Vector2) -> bool: return not used.has(p))
	free.sort_custom(func(a: Vector2, b: Vector2) -> bool: return absf(a.x - from.x) > absf(b.x - from.x))
	var safe: Array[Vector2] = free.filter(func(p: Vector2) -> bool: return absf(p.x - from.x) >= MIN_DISTANCE)
	return free[0] if safe.is_empty() else safe[used.size() % safe.size()]

func _crow_may_attack() -> bool:
	if Time.get_ticks_msec() - _last_crow_msec < CROW_GAP_MSEC or attackers() >= MAX_ATTACKERS:
		return false
	_last_crow_msec = Time.get_ticks_msec()
	return true

## Quantos estão avisando ou golpeando agora.
func attackers() -> int:
	var count := 0
	for enemy: Node in _alive:
		if enemy is EnemyBasic:
			count += int((enemy as EnemyBasic).ai_state in [EnemyBasic.AiState.WINDUP, EnemyBasic.AiState.ATTACK])
		elif enemy is EnemyMoth:
			count += int((enemy as EnemyMoth).ai_state in [EnemyMoth.AiState.WINDUP, EnemyMoth.AiState.DIVE])
	return count

func _finish() -> void:
	super._finish()
	(get_node(heart_path) as ValeHeart).calm()
	AudioManager.hush_music(false, 4.0)
	_open()
	var vein := get_node_or_null(vein_path) as Area2D
	if vein != null:
		vein.set_deferred("monitoring", true)
