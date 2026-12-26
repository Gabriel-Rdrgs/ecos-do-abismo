extends Node2D
class_name ValeGrass

## Capim pálido do Vale (só visual; arte do dev, P5): moitas que ondulam no vento e deitam para o lado da corrida quando a Passada
## começa (avisa antes de o gigante aparecer). A origem fica no topo do chão, na ponta esquerda do trecho.

@export var length: float = 128.0
@export var height: float = 16.0
@export var seed_value: int = 1

const TALL: Texture2D = preload("res://assets/sprites/world/vale/deco_capim_alto.png")
const LOW: Texture2D = preload("res://assets/sprites/world/vale/deco_capim_baixo.png")
const FLAT := 1.0 # rad: quanto deita na esteira

var _tufts: Array[Dictionary] = []
var _time: float = 0.0
var _push: float = 0.0 # -1..1, para onde a Passada empurra
var _goal: float = 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := 0.0
	while x < length:
		var tall := rng.randf() < 0.45
		var size := height * (rng.randf_range(1.5, 2.3) if tall else rng.randf_range(0.7, 1.0))
		_tufts.append({"x": x, "tex": TALL if tall else LOW, "h": size, "o": rng.randf() * TAU, "flip": rng.randf() < 0.25})
		x += rng.randf_range(12.0, 30.0)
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
	for tuft: Dictionary in _tufts:
		var sway: float = 0.05 + 0.09 * sin(_time * 1.7 + float(tuft["x"]) * 0.03 + float(tuft["o"]) * 0.3)
		var a: float = lerpf(sway, FLAT * signf(_push), absf(_push)) + 0.1 * absf(_push) * sin(_time * 26.0 + float(tuft["o"]))
		var tex: Texture2D = tuft["tex"]
		var h: float = tuft["h"]
		var w: float = h * tex.get_width() / tex.get_height()
		# a base fica presa no chão; só o alto se inclina (e baixa, quando deita)
		var side := -1.0 if tuft["flip"] else 1.0
		draw_set_transform_matrix(Transform2D(Vector2(side, 0), Vector2(-sin(a), cos(a)), Vector2(float(tuft["x"]), 3.0)))
		draw_texture_rect(tex, Rect2(-w / 2.0, -h, w, h), false)
