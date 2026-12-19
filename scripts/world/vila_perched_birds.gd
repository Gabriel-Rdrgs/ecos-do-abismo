extends Node2D
class_name VilaPerchedBirds

## Pequeno bando de pássaros da serra empoleirados em telhados, carroças ou parapeitos.
## Quando o jogador chega perto, levantam voo em arco para o céu cinzento. Só visual, sem colisão.

@export var bird_count: int = 3
@export var spread_x: float = 26.0
@export var scare_distance: float = 128.0

const TEX_PERCHED := "res://assets/sprites/world/vila/passaro_vila.png"
const TEX_FLYING := "res://assets/sprites/world/vila/passaro_vila_voo.png"

var _tex_perched: Texture2D = null
var _tex_flying: Texture2D = null
var _birds: Array[Dictionary] = []
var _scared: bool = false
var _time: float = 0.0

func _ready() -> void:
	if ResourceLoader.exists(TEX_PERCHED):
		_tex_perched = load(TEX_PERCHED)
	if ResourceLoader.exists(TEX_FLYING):
		_tex_flying = load(TEX_FLYING)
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
			AudioManager.play(&"swing", global_position, -10.0, &"SFXSeco")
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
			# Pequenos movimentos de pulinho parado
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
		var tex := _tex_flying if bool(b["flying"]) else _tex_perched
		if tex == null:
			continue
		var sz := tex.get_size() * 0.48
		if bool(b["flying"]):
			var flap := 1.0 + 0.16 * sin(_time * 22.0 + float(b["phase"]))
			var dw := sz.x * f
			var dh := sz.y * flap
			draw_texture_rect(tex, Rect2(p + Vector2(-dw * 0.5, -dh * 0.65), Vector2(dw, dh)), false, Color(1, 1, 1, a))
		else:
			var dw := sz.x * f
			var dh := sz.y
			draw_texture_rect(tex, Rect2(p + Vector2(-dw * 0.5, -dh + 2.0), Vector2(dw, dh)), false, Color(1, 1, 1, a))
