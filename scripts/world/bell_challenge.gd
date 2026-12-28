extends Node2D
class_name BellChallenge

## Desafio do Sino (Santuário, Torre; ideia do dev, 20/12): o sino grande do topo da torre, tocado pela
## PRIMEIRA vez, acorda os ecos da câmara: ondas de inimigos surgem em volta dele. Venceu as ondas: um
## punhado de Eco (`reward`) e a marca `flag` no save. Depois disso o sino só toca (não é farm).
## - Morreu ou saiu da sala no meio: a marca não foi gravada, o desafio volta ao normal (pode tentar de novo).
## - Os inimigos do desafio não dão Eco (eco_reward = 0): só a recompensa final conta, então morrer e tentar
##   de novo não rende nada a mais.
## Os pontos de surgimento (`ground_points` para quem anda, `air_points` para mariposas) estão no espaço da sala.

signal started
signal wave_started(index: int)
signal completed

const OCO := "res://scenes/enemy/enemy_basic.tscn"
const MOTH := "res://scenes/enemy/enemy_moth.tscn"
const PARTIDO := "res://scenes/enemy/vila_partido.tscn"
## Ondas: [cena, "g" (chão) ou "a" (ar), índice do ponto].
const WAVES := [
	[[OCO, "g", 0], [OCO, "g", 2]],
	[[MOTH, "a", 0], [MOTH, "a", 1], [OCO, "g", 1]],
	[[PARTIDO, "g", 1], [MOTH, "a", 2], [OCO, "g", 0], [OCO, "g", 2]],
]

@export var bell_path: NodePath
@export var flag: String = "desafio_sino_concluido"
@export var reward: int = 300
@export var ground_points: Array[Vector2] = []
@export var air_points: Array[Vector2] = []
## Onde o Eco da recompensa brota (espaço da sala).
@export var reward_point: Vector2 = Vector2.ZERO
@export var first_delay: float = 1.6
@export var wave_gap: float = 1.4

var running: bool = false
var wave: int = -1
var _alive: Array[Node] = []
var _run_id: int = 0

func _ready() -> void:
	var bell := get_node_or_null(bell_path)
	if bell != null and bell.has_signal(&"rang"):
		bell.connect(&"rang", _on_bell_rang)
	if not GameManager.player_respawned.is_connected(_on_player_respawned):
		GameManager.player_respawned.connect(_on_player_respawned)

func _exit_tree() -> void:
	if GameManager.player_respawned.is_connected(_on_player_respawned):
		GameManager.player_respawned.disconnect(_on_player_respawned)

func _on_player_respawned(_player: Player) -> void:
	reset_challenge()

## Cancela o desafio em andamento (ex.: jogador morreu e renasceu na mesma sala), limpa inimigos e libera para tentar de novo.
func reset_challenge() -> void:
	if not running:
		return
	running = false
	wave = -1
	_run_id += 1
	var to_clear := _alive.duplicate()
	_alive.clear()
	for enemy in to_clear:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_on_reset()

## Hook para subclasses (ex.: PantanoCage recolher raízes e voltar a música ambiente).
func _on_reset() -> void:
	pass

func is_done() -> bool:
	return GameManager.has_flag(flag)

func _on_bell_rang() -> void:
	if running or is_done():
		return
	running = true
	wave = -1
	_run_id += 1
	started.emit()
	_announce()
	_next_wave_after(first_delay)

## Sobrescreva (Cerco do Vale, ValeRibSiege): as ondas, o anúncio e o som de cada onda.
func _waves() -> Array:
	return WAVES

func _announce() -> void:
	GameFeel.shake(6.0, 0.6)
	AreaTitle.show_title(self, "O Sino Desperta", "os ecos da torre respondem")

func _wave_sound(volume: float) -> void:
	AudioManager.play(&"sino_grande", global_position + reward_point, volume)

func _next_wave_after(delay: float) -> void:
	var expected_run := _run_id
	get_tree().create_timer(delay, false).timeout.connect(func() -> void:
		if _run_id == expected_run:
			_start_next_wave())

func _start_next_wave() -> void:
	if not running or not is_inside_tree():
		return
	wave += 1
	if wave >= _waves().size():
		_finish()
		return
	wave_started.emit(wave)
	_wave_sound(-6.0)
	_spawn_wave(_waves()[wave])

func _spawn_wave(entries: Array) -> void:
	for entry: Array in entries:
		var points := ground_points if entry[1] == "g" else air_points
		if points.is_empty():
			continue
		var pos: Vector2 = points[int(entry[2]) % points.size()]
		_spawn(entry[0], pos)

## `values`: campos do inimigo postos antes de ele entrar na sala (vida, dano, faixa).
func _spawn(scene_path: String, pos: Vector2, values: Dictionary = {}) -> Node:
	var enemy := (load(scene_path) as PackedScene).instantiate()
	enemy.name = "EcoDoSino%d" % (_alive.size() + wave * 10)
	if &"eco_reward" in enemy:
		enemy.set(&"eco_reward", 0)
	for key: String in values:
		enemy.set(key, values[key])
	enemy.position = pos
	var host := get_parent().get_node_or_null("Enemies")
	if host == null:
		host = get_parent()
	host.add_child(enemy)
	_alive.append(enemy)
	if enemy.has_signal(&"died"):
		enemy.connect(&"died", _on_enemy_died.bind(enemy))
	enemy.tree_exiting.connect(_on_enemy_died.bind(enemy)) # caiu no abismo / apagou sem `died`
	_puff(pos)
	if enemy is CanvasItem:
		var ci := enemy as CanvasItem
		ci.modulate = Color(0.4, 0.5, 0.7, 0.0)
		ci.create_tween().tween_property(ci, "modulate", Color.WHITE, 0.45)
	return enemy

func _on_enemy_died(enemy: Node) -> void:
	if not _alive.has(enemy):
		return
	_alive.erase(enemy)
	if running and _alive.is_empty() and is_inside_tree() and not is_queued_for_deletion():
		_next_wave_after(wave_gap)

func _finish() -> void:
	running = false
	GameManager.set_flag(flag)
	var player := GameManager.current_player()
	if player != null and not player.is_dead:
		player.add_eco(reward)
		GameManager.save_progress()
	AudioManager.play(&"item_get")
	_wave_sound(0.0)
	GameFeel.shake(4.0, 0.4)
	_reward_burst(reward_point)
	completed.emit()

## Fumaça escura com faíscas azuladas onde um eco surge.
func _puff(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 26
	p.lifetime = 0.9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 18.0
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2(0, -30)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.5
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.55, 0.7, 1.0, 0.9))
	ramp.set_color(1, Color(0.08, 0.08, 0.14, 0.0))
	p.color_ramp = ramp
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.4, false).timeout.connect(p.queue_free)

## Brilho dourado da recompensa.
func _reward_burst(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 48
	p.lifetime = 1.4
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 140.0
	p.gravity = Vector2(0, 60)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.5
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.92, 0.6, 1.0))
	ramp.set_color(1, Color(0.9, 0.6, 0.25, 0.0))
	p.color_ramp = ramp
	add_child(p)
	p.emitting = true
	get_tree().create_timer(2.0, false).timeout.connect(p.queue_free)
