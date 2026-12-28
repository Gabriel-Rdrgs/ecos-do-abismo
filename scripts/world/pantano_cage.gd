extends BellChallenge
class_name PantanoCage

## Gaiola de desafio do Pântano (estilo salas fechadas de Hollow Knight):
## - O jogador aperta E no selo no chão (integrado à grama, sem caixa de fundo).
## - As raízes brotam do chão firme (nunca flutuando sobre o poço), a música de batalha começa na hora
##   e surgem 5 ondas em ritmo contínuo — começando com 1 inimigo e combinando duplas/trios da escola.
## - Morreu ou saiu: a gaiola volta e a música ambiente retorna. Vencida: 400 de Eco e não fecha de novo.

const SAPO := "res://scenes/enemy/pantano_sapo.tscn"
const FUNGO := "res://scenes/enemy/pantano_fungo.tscn"
const ALUNO := "res://scenes/enemy/pantano_aluno.tscn"
const LIBELULA := "res://scenes/enemy/pantano_libelula.tscn"
const FOLHAS := "res://scenes/enemy/pantano_folhas.tscn"
const WAVES_PANTANO := [
	[[SAPO, "g", 1], [LIBELULA, "a", 1]], # Onda 1: chão + ar logo de cara
	[[FUNGO, "g", 3], [FOLHAS, "g", 0], [SAPO, "g", 2]], # Onda 2: cuspe + enxame + língua
	[[ALUNO, "g", 2], [LIBELULA, "a", 0]], # Onda 3: duelo de parry + mergulho aéreo
	[[ALUNO, "g", 0], [FUNGO, "g", 3], [SAPO, "g", 2]], # Onda 4: pressão tripla coordenada
	[[ALUNO, "g", 0], [ALUNO, "g", 3], [LIBELULA, "a", 1]], # Onda 5: clímax da escola (2 Alunos + Libélula)
]
const SEAL := "res://assets/sprites/world/pantano/pantano_gaiola_selo.png"
const ROOT := "res://assets/sprites/world/pantano/pantano_gaiola_raiz.png"

@export var left_x: float = 0.0
@export var right_x: float = 320.0
@export var floor_y: float = 0.0
@export var bar_height: float = 600.0

var _bars: Array[StaticBody2D] = []
var _near: bool = false
var _prompt: WorldPrompt
var _wisp: CPUParticles2D

func _init() -> void:
	flag = "pantano_gaiola_vencida"
	reward = 400
	first_delay = 0.35
	wave_gap = 0.45

func _ready() -> void:
	super._ready()
	if ground_points.is_empty():
		var w := right_x - left_x
		ground_points = [
			Vector2(left_x + w * 0.14, floor_y),
			Vector2(left_x + w * 0.36, floor_y),
			Vector2(left_x + w * 0.64, floor_y),
			Vector2(left_x + w * 0.86, floor_y),
		]
	if air_points.is_empty():
		var w := right_x - left_x
		air_points = [
			Vector2(left_x + w * 0.22, floor_y - 80.0),
			Vector2(left_x + w * 0.50, floor_y - 96.0),
			Vector2(left_x + w * 0.78, floor_y - 72.0),
		]
	var seal := Sprite2D.new()
	seal.name = "Selo"
	seal.texture = load(SEAL)
	seal.centered = true
	# Encaixa rente na grama (+4 px abaixo da linha do chão), na frente do fundo da estufa
	seal.offset = Vector2(0, -seal.texture.get_height() / 2.0 + 4.0)
	seal.scale = Vector2(0.62, 0.62)
	seal.z_index = 1
	if is_done():
		seal.modulate = Color(0.55, 0.5, 0.42)
	add_child(seal)
	if is_done():
		return
	_wisp = _make_seal_wisp()
	add_child(_wisp)
	var touch := Area2D.new()
	touch.name = "Toque"
	touch.collision_layer = 0
	touch.collision_mask = 1
	touch.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(88, 56)
	shape.shape = rect
	shape.position = Vector2(0, -28)
	touch.add_child(shape)
	add_child(touch)
	touch.body_entered.connect(func(b: Node2D) -> void:
		if b is Player:
			_near = true
			_show_prompt(true))
	touch.body_exited.connect(func(b: Node2D) -> void:
		if b is Player:
			_near = false
			_show_prompt(false))
	_prompt = (load("res://scenes/world/world_prompt.tscn") as PackedScene).instantiate()
	_prompt.position = Vector2(0, -70)
	add_child(_prompt)

func _unhandled_input(event: InputEvent) -> void:
	if not _near or running or is_done():
		return
	var player := GameManager.current_player()
	if player == null or not player.can_rest():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_show_prompt(false)
		_on_bell_rang()

func _waves() -> Array:
	return WAVES_PANTANO

func _wave_sound(_volume: float) -> void:
	AudioManager.play(&"pantano_fungo_aviso", global_position, -4.0)

func _announce() -> void:
	GameFeel.shake(5.5, 0.45)
	AreaTitle.show_title(self, "A sala fecha", "os alunos voltam para a prova")
	if _wisp != null:
		_wisp.emitting = false
	_set_bars(true)
	AudioManager.play_music(&"rei_esporos_1")

func _spawn(scene_path: String, pos: Vector2, values: Dictionary = {}) -> Node:
	var spawn_vals := values.duplicate()
	if scene_path == ALUNO:
		spawn_vals["force_hostile"] = true
	var enemy := super._spawn(scene_path, pos, spawn_vals)
	var player := GameManager.current_player()
	if enemy is PantanoFolhas:
		for child in enemy.get_children():
			if child is PantanoFolha:
				child.set("eco_reward", 0)
				if player != null:
					child.set("target", player)
				child.died.connect(_on_leaf_died.bind(enemy))
	elif player != null and &"target" in enemy:
		enemy.set(&"target", player)
	return enemy

func _on_leaf_died(group: Node) -> void:
	if not is_instance_valid(group):
		return
	for child in group.get_children():
		if child is PantanoFolha and not (child as PantanoFolha).is_dead:
			return
	_on_enemy_died(group)

func _finish() -> void:
	_set_bars(false)
	AudioManager.play_music(&"pantano")
	super._finish()
	var seal := get_node_or_null("Selo") as Sprite2D
	if seal != null:
		seal.modulate = Color(0.55, 0.5, 0.42)

func _on_reset() -> void:
	_set_bars(false)
	AudioManager.play_music(&"pantano")
	if _wisp != null:
		_wisp.emitting = true
	if _near:
		_show_prompt(true)

func _exit_tree() -> void:
	super._exit_tree()
	if running:
		_set_bars(false)
		AudioManager.play_music(&"pantano")

func _show_prompt(on: bool) -> void:
	if _prompt == null:
		return
	if on and not running and not is_done():
		_prompt.show_text("Começar a prova", true)
	else:
		_prompt.hide()

func _set_bars(on: bool) -> void:
	if on and _bars.is_empty():
		_bars.append(_bar(left_x))
		_bars.append(_bar(right_x))
	for bar in _bars:
		bar.set_collision_layer_value(5, on)
		var vis := bar.get_node_or_null("Raiz") as Sprite2D
		if on:
			bar.visible = true
			_root_dust(bar.global_position)
			if vis != null:
				var target_y := float(vis.get_meta("target_sy"))
				vis.scale.y = 0.05
				vis.create_tween().tween_property(vis, "scale:y", target_y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			if vis != null and bar.is_inside_tree():
				var tw := vis.create_tween()
				tw.tween_property(vis, "scale:y", 0.02, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.tween_callback(func() -> void: if is_instance_valid(bar): bar.visible = false)
			else:
				bar.visible = false

func _bar(x: float) -> StaticBody2D:
	var bar := StaticBody2D.new()
	bar.collision_layer = 0
	bar.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, bar_height)
	shape.shape = rect
	shape.position = Vector2(0, -bar_height * 0.5)
	bar.add_child(shape)
	var vis := Sprite2D.new()
	vis.name = "Raiz"
	vis.texture = load(ROOT)
	vis.centered = true
	vis.offset = Vector2(0, -vis.texture.get_height() / 2.0)
	var target_sy := (bar_height + 24.0) / float(vis.texture.get_height())
	vis.scale = Vector2(0.36, target_sy)
	vis.set_meta("target_sy", target_sy)
	vis.modulate = Color(0.84, 0.88, 0.82, 1.0)
	vis.z_index = 1
	bar.add_child(vis)
	get_parent().add_child(bar)
	# Enterra a base 20 px no chão firme para nunca parecer cortada ou flutuando
	bar.global_position = Vector2(x, floor_y + 20.0)
	return bar

func _make_seal_wisp() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(0, -10)
	p.z_index = 1
	p.amount = 8
	p.lifetime = 1.6
	p.direction = Vector2.UP
	p.spread = 22.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 28.0
	p.gravity = Vector2(0, -6)
	p.scale_amount_min = 1.8
	p.scale_amount_max = 3.2
	p.color = Color(0.35, 0.92, 0.84, 0.55)
	return p

func _root_dust(at: Vector2) -> void:
	if not is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.top_level = true
	p.global_position = Vector2(at.x, floor_y - 4.0)
	p.z_index = 4
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 18
	p.lifetime = 0.65
	p.direction = Vector2.UP
	p.spread = 65.0
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = 125.0
	p.gravity = Vector2(0, 180)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.5
	p.color = Color(0.45, 0.52, 0.36, 0.85)
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.8, false).timeout.connect(func() -> void: if is_instance_valid(p): p.queue_free())
