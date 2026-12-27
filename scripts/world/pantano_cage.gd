extends BellChallenge
class_name PantanoCage

## Gaiola de desafio do Pântano: o jogador pisa no círculo, as raízes fecham e vêm três ondas.
## No fim, Eco. Morreu ou saiu: a gaiola volta. Vencida, não fecha de novo.
## O mesmo tipo de prova do Cerco do Vale, com os bichos da escola.

const SAPO := "res://scenes/enemy/pantano_sapo.tscn"
const FUNGO := "res://scenes/enemy/pantano_fungo.tscn"
const ALUNO := "res://scenes/enemy/pantano_aluno.tscn"
const LIBELULA := "res://scenes/enemy/pantano_libelula.tscn"
const WAVES_PANTANO := [
	[[SAPO, "g", 0], [FUNGO, "g", 1]],
	[[ALUNO, "g", 0], [LIBELULA, "a", 0]],
	[[SAPO, "g", 1], [FUNGO, "g", 0], [LIBELULA, "a", 1]],
	[[ALUNO, "g", 0], [ALUNO, "g", 1], [LIBELULA, "a", 0]],
]

@export var left_x: float = 0.0
@export var right_x: float = 320.0
@export var floor_y: float = 0.0

var _bars: Array[StaticBody2D] = []

func _init() -> void:
	flag = "pantano_gaiola_vencida"
	reward = 400
	first_delay = 1.2
	wave_gap = 1.3

func _ready() -> void:
	super._ready()
	if is_done():
		queue_redraw()
		return
	var touch := Area2D.new()
	touch.name = "Toque"
	touch.collision_layer = 0
	touch.collision_mask = 1
	touch.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72, 48)
	shape.shape = rect
	shape.position = Vector2(0, -24)
	touch.add_child(shape)
	add_child(touch)
	touch.body_entered.connect(func(b: Node2D) -> void: if b is Player: _on_bell_rang())
	queue_redraw()

func _waves() -> Array:
	return WAVES_PANTANO

func _wave_sound(_volume: float) -> void:
	AudioManager.play(&"pantano_fungo_aviso", global_position, -4.0)

func _announce() -> void:
	GameFeel.shake(5.0, 0.4)
	AreaTitle.show_title(self, "A sala fecha", "os alunos voltam para a prova")
	_set_bars(true)

func _finish() -> void:
	_set_bars(false)
	super._finish()

func _exit_tree() -> void:
	if running:
		_set_bars(false)

func _draw() -> void:
	if is_done():
		# A aula vencida deixa a raiz seca no chão.
		draw_arc(Vector2.ZERO, 18.0, 0.2, TAU - 0.4, 16, Color(0.32, 0.26, 0.16, 0.9), 3.0)
		draw_line(Vector2(-16, 2), Vector2(14, -4), Color(0.28, 0.22, 0.14, 0.85), 2.0)
		return
	draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 20, Color(0.55, 0.9, 0.82, 0.8), 2.0)

func _set_bars(on: bool) -> void:
	if on and _bars.is_empty():
		_bars.append(_bar(left_x))
		_bars.append(_bar(right_x))
	for bar in _bars:
		bar.visible = on
		bar.set_collision_layer_value(5, on)

func _bar(x: float) -> StaticBody2D:
	var bar := StaticBody2D.new()
	bar.collision_layer = 0
	bar.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 160)
	shape.shape = rect
	shape.position = Vector2(0, -80)
	bar.add_child(shape)
	var vis := ColorRect.new()
	vis.color = Color(0.18, 0.24, 0.14, 0.96)
	vis.size = Vector2(18, 220)
	vis.position = Vector2(-9, -220)
	bar.add_child(vis)
	var root := ColorRect.new()
	root.color = Color(0.34, 0.42, 0.24, 0.9)
	root.size = Vector2(6, 220)
	root.position = Vector2(-3, -220)
	bar.add_child(root)
	get_parent().add_child(bar)
	bar.global_position = Vector2(x, floor_y)
	return bar
