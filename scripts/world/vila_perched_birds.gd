extends Node2D
class_name VilaPerchedBirds

## Pequeno bando de pássaros da serra empoleirados em telhados, carroças ou parapeitos.
## Quando o jogador chega perto, levantam voo em arco para o céu cinzento. Só visual, sem colisão.

@export var bird_count: int = 3
@export var spread_x: float = 26.0
@export var scare_distance: float = 128.0

const BODY_COLOR := Color(0.16, 0.15, 0.17)
const WING_COLOR := Color(0.24, 0.23, 0.26)
const BEAK_COLOR := Color(0.68, 0.56, 0.34)

var _birds: Array[Dictionary] = []
var _scared: bool = false
var _time: float = 0.0

func _ready() -> void:
	_birds.clear()
	var n := clampi(bird_count, 1, 5)
	for i in n:
		var ox := 0.0 if n == 1 else lerpf(-spread_x * 0.5, spread_x * 0.5, float(i) / float(n - 1))
		_birds.append({
			"pos": Vector2(ox, 0.0),
			"vel": Vector2.ZERO,
			"facing": 1.0 if posmod(i, 2) == 0 else -1.0,
			"flying": false,
			"delay": float(i) * 0.09,
			"alpha": 1.0,
			"phase": float(i) * 2.1 + fmod(absf(global_position.x) * 0.03, TAU),
			"hop_t": 0.0,
		})

func _process(delta: float) -> void:
	_time += delta
	if not _scared:
		var player := GameManager.current_player()
		if player != null and global_position.distance_to(player.global_position) <= scare_distance:
			_scared = true
			var away_x := 1.0 if global_position.x >= player.global_position.x else -1.0
			for b in _birds:
				b["away_x"] = away_x
	var any_visible := false
	for b in _birds:
		if float(b["alpha"]) <= 0.01:
			continue
		any_visible = true
		if _scared:
			if not bool(b["flying"]):
				b["delay"] = float(b["delay"]) - delta
				if float(b["delay"]) <= 0.0:
					b["flying"] = true
					var dir_x: float = float(b.get("away_x", -1.0))
					b["facing"] = dir_x
					b["vel"] = Vector2(dir_x * randf_range(75.0, 125.0), -randf_range(90.0, 135.0))
			else:
				var vel: Vector2 = b["vel"]
				vel.y = lerpf(vel.y, -110.0, delta * 1.4)
				b["vel"] = vel
				b["pos"] = Vector2(b["pos"]) + vel * delta
				if Vector2(b["pos"]).y < -150.0:
					b["alpha"] = maxf(0.0, float(b["alpha"]) - delta * 1.3)
		else:
			# Pequenos movimentos de cabeça/pulinho parado
			var cycle := fmod(_time + float(b["phase"]), 3.4)
			b["hop_t"] = sin(cycle * PI / 0.22) * 3.0 if cycle < 0.22 else 0.0
	if any_visible:
		queue_redraw()
	elif _scared:
		set_process(false)

func _draw() -> void:
	for b in _birds:
		var a: float = b["alpha"]
		if a <= 0.01:
			continue
		var p: Vector2 = b["pos"] + Vector2(0.0, -float(b["hop_t"]))
		var f: float = b["facing"]
		var body_col := Color(BODY_COLOR, a)
		var wing_col := Color(WING_COLOR, a)
		var beak_col := Color(BEAK_COLOR, a)
		if bool(b["flying"]):
			var flap := sin(_time * 24.0 + float(b["phase"])) * 9.0
			draw_circle(p, 4.4, body_col)
			draw_line(p + Vector2(-1.0 * f, -1.0), p + Vector2(-9.0 * f, -3.5 + flap), wing_col, 2.6, true)
			draw_line(p + Vector2(1.0 * f, -1.0), p + Vector2(8.0 * f, -4.5 - flap * 0.7), wing_col, 2.4, true)
		else:
			# Pássaro empoleirado (corpo + cabeça + cauda + bico)
			draw_colored_polygon(PackedVector2Array([
				p + Vector2(-6.5 * f, -2.0),
				p + Vector2(-2.5 * f, -7.8),
				p + Vector2(5.0 * f, -6.5),
				p + Vector2(3.2 * f, -1.2),
			]), body_col)
			draw_circle(p + Vector2(4.2 * f, -8.6), 3.3, body_col)
			draw_line(p + Vector2(-5.5 * f, -3.2), p + Vector2(-11.0 * f, -0.5), wing_col, 2.2, true)
			draw_line(p + Vector2(6.8 * f, -8.4), p + Vector2(9.8 * f, -7.6), beak_col, 1.6, true)
			draw_line(p + Vector2(-0.8, -1.2), p + Vector2(-0.8, 0.6), body_col, 1.2)
			draw_line(p + Vector2(2.0, -1.2), p + Vector2(2.0, 0.6), body_col, 1.2)
