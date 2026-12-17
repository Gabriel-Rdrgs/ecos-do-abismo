@tool
extends Node2D
class_name CavernasCrystalCluster

## Cristais de decoração (desenhados em código, provisórios): um tufo de prismas teal com brilho.
## Origem no chão (ou no teto, com `hanging`). Não colide. `seed_value` muda o formato.

@export var width: float = 48.0
@export var height: float = 56.0
@export var hanging: bool = false
@export var seed_value: int = 1
@export var color: Color = Color(0.3, 0.8, 0.8)

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var dir := 1.0 if hanging else -1.0
	draw_circle(Vector2(0, dir * height * 0.4), width * 0.7, Color(color, 0.08))
	var n := 3 + rng.randi() % 3
	for i in n:
		var x := rng.randf_range(-width / 2.0, width / 2.0)
		var hh := rng.randf_range(height * 0.4, height)
		var lean := rng.randf_range(-0.35, 0.35)
		var bw := rng.randf_range(6.0, 11.0)
		var tip := Vector2(x + lean * hh, dir * hh)
		var poly := PackedVector2Array([Vector2(x - bw, 0), Vector2(x - bw * 0.7, dir * hh * 0.8) + Vector2(lean * hh * 0.8, 0), tip,
			Vector2(x + bw * 0.7, dir * hh * 0.8) + Vector2(lean * hh * 0.8, 0), Vector2(x + bw, 0)])
		draw_colored_polygon(poly, Color(color.darkened(0.35), 0.95))
		draw_line(Vector2(x, 0), tip, Color(color.lightened(0.5), 0.7), 1.5)
