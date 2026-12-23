extends Node2D
class_name ValeGrass

## Capim pálido do Vale (só visual): lâminas que ondulam no vento e deitam para o lado da corrida quando a Passada
## começa (avisa antes de o gigante aparecer). A origem fica no topo do chão, na ponta esquerda do trecho.
## PROVISÓRIO: desenhado em código até chegar a decoração (P5).

@export var length: float = 128.0
@export var height: float = 16.0
@export var seed_value: int = 1

const COLORS := [Color(0.71, 0.72, 0.57), Color(0.62, 0.66, 0.53), Color(0.8, 0.79, 0.66)]
const FLAT := 1.25 # rad: quanto deita na esteira

var _blades: Array[Dictionary] = []
var _time: float = 0.0
var _push: float = 0.0 # -1..1, para onde a Passada empurra
var _goal: float = 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := 0.0
	while x < length:
		_blades.append({"x": x, "h": height * rng.randf_range(0.55, 1.25), "c": COLORS[rng.randi() % 3], "o": rng.randf() * TAU})
		x += rng.randf_range(2.5, 6.0)
	var notifier := VisibleOnScreenEnabler2D.new()
	notifier.rect = Rect2(-20, -height * 2.0, length + 40.0, height * 2.0 + 8.0)
	add_child(notifier)
	_connect_footprints.call_deferred()

func _connect_footprints() -> void:
	for node in get_tree().get_nodes_in_group(&"vale_pegada"):
		var mark := node as ValeFootprint
		mark.called.connect(_bend.bind(0.35 * mark.run_direction))
		mark.wake_started.connect(_bend.bind(1.0 * mark.run_direction))
		mark.wake_ended.connect(_bend.bind(0.0))

func _bend(amount: float) -> void:
	_goal = amount

func _process(delta: float) -> void:
	_time += delta
	_push = move_toward(_push, _goal, delta * (4.0 if _goal != 0.0 else 0.8))
	queue_redraw()

func _draw() -> void:
	for b: Dictionary in _blades:
		var sway: float = 0.22 + 0.16 * sin(_time * 1.7 + b["x"] * 0.03 + b["o"] * 0.3)
		var a: float = lerpf(sway, FLAT * signf(_push), absf(_push)) + 0.12 * absf(_push) * sin(_time * 26.0 + b["o"])
		var base: Vector2 = Vector2(b["x"], 2.0)
		var mid: Vector2 = base + Vector2(sin(a * 0.5), -cos(a * 0.5)) * float(b["h"]) * 0.55
		var tip: Vector2 = mid + Vector2(sin(a), -cos(a)) * float(b["h"]) * 0.55
		draw_line(base, mid, b["c"], 1.8)
		draw_line(mid, tip, b["c"], 1.1)
