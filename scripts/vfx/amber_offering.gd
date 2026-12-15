extends Node2D
class_name AmberOffering

## Âmbar de Colosso queimado na Âncora de Eco (menu da Âncora, "Queimar âmbar").
## Roda com o jogo pausado (process_mode = Always): o pedaço de âmbar sai do player num arco até a
## chama, a chama engole o âmbar e explode em labaredas laranja (brasas sobem, clarão, anel),
## e assenta. `burned` no instante em que pega fogo (é quando vira a lasca); `finished` no fim.
## Uso: AmberOffering.new() → add_child → play(de, chama). Só Tweens.

signal burned
signal finished

const AMBER_TEX: Texture2D = preload("res://assets/sprites/world/ambar_veio.png")
const EMBER := Color(1.0, 0.55, 0.15)
const FLY_TIME: float = 0.6
const BURN_TIME: float = 1.1

var _amber: Sprite2D
var _flare: float = 0.0   # 0..1: clarão e labareda
var _ring: float = 0.0    # 0..1: anel de calor se abrindo
var _embers: CPUParticles2D

func play(from: Vector2, flame: Vector2) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 30
	global_position = flame
	_amber = Sprite2D.new()
	_amber.texture = AMBER_TEX
	_amber.scale = Vector2.ONE * 0.333
	_amber.global_position = from
	add_child(_amber)
	_amber.global_position = from
	_embers = _make_embers()
	add_child(_embers)
	AudioManager.play(&"amber_burn") # o sopro acompanha o arco; o baque cai na ignição
	var tween := create_tween()
	# arco do player até a chama, girando
	tween.tween_method(_arc.bind(from - flame), 0.0, 1.0, FLY_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(_amber, "rotation", TAU * 1.5, FLY_TIME)
	tween.parallel().tween_property(_amber, "modulate", Color(2.0, 1.4, 0.8), FLY_TIME)
	# pega fogo
	tween.tween_callback(_ignite)
	tween.tween_method(_set_flare, 1.0, 0.0, BURN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_method(_set_ring, 0.0, 1.0, BURN_TIME * 0.8)
	tween.tween_interval(0.3)
	tween.tween_callback(_end)

## Arco: sai de `offset` (relativo à chama), sobe e cai dentro da chama.
func _arc(t: float, offset: Vector2) -> void:
	var p := offset.lerp(Vector2.ZERO, t)
	p.y -= sin(t * PI) * 50.0
	_amber.position = p
	_amber.scale = Vector2.ONE * 0.333 * (1.0 - 0.5 * t)

func _ignite() -> void:
	_amber.visible = false
	_embers.restart()
	GameFeel.shake(4.0, 0.25)
	burned.emit()

func _set_flare(value: float) -> void:
	_flare = value
	queue_redraw()

func _set_ring(value: float) -> void:
	_ring = value
	queue_redraw()

func _draw() -> void:
	if _flare > 0.0:
		# labareda: gotas de luz alongadas para cima, mais claras no meio
		for i in 5:
			var r := 12.0 + i * 14.0
			draw_set_transform(Vector2(0, -r * 0.6 * _flare), 0.0, Vector2(1.0, 1.6))
			draw_circle(Vector2.ZERO, r * (0.6 + 0.4 * _flare), Color(EMBER, 0.38 * _flare / (1.0 + i * 0.4)))
		draw_set_transform(Vector2.ZERO)
		draw_circle(Vector2(0, -8), 16.0 * _flare, Color(1.0, 0.95, 0.75, 0.9 * _flare))
	if _ring > 0.0 and _ring < 1.0:
		draw_arc(Vector2.ZERO, 20.0 + 60.0 * _ring, 0.0, TAU, 48, Color(EMBER, 1.0 - _ring), 3.0 * (1.0 - _ring) + 1.0)

func _make_embers() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.8
	p.amount = 60
	p.lifetime = 1.2
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 8.0
	p.direction = Vector2(0, -1)
	p.spread = 35.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 170.0
	p.gravity = Vector2(0, -40)
	p.damping_min = 30.0
	p.damping_max = 60.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.5
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.95, 0.7, 1.0))
	ramp.add_point(0.4, Color(EMBER, 0.9))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.6, 0.15, 0.05, 0.0))
	p.color_ramp = ramp
	return p

func _end() -> void:
	finished.emit()
	queue_free()
