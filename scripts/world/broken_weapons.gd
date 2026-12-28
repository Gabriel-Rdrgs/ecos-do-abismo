extends Node2D
class_name BrokenWeapons

## Armas quebradas no chão da antessala do chefe (só desenho, sem colisão): lâminas partidas cravadas,
## um cabo caído e um escudo rachado. A origem fica no topo do chão; tudo é fixo (sem sorteio).
## Cores da art_bible: aço cinza frio, cabos em marrom mineral, um toque de dourado gasto.

const STEEL := Color(0.52, 0.54, 0.58, 1.0)
const STEEL_DARK := Color(0.3, 0.31, 0.34, 1.0)
const GRIP := Color(0.33, 0.25, 0.18, 1.0)
const GOLD := Color(0.55, 0.47, 0.3, 1.0)

const ART_PATH := "res://assets/sprites/world/ruinas/ruinas_armas_quebradas.png"

var _sprite: Sprite2D

func _ready() -> void:
	if ResourceLoader.exists(ART_PATH):
		var tex := load(ART_PATH) as Texture2D
		if tex != null:
			_sprite = Sprite2D.new()
			_sprite.name = "Sprite"
			_sprite.texture = tex
			_sprite.scale = Vector2(0.70, 0.70)
			_sprite.offset = Vector2(0.0, -tex.get_height() / 2.0 + 6.0)
			add_child(_sprite)
			return

func _draw() -> void:
	if _sprite != null:
		return
	# Fallback caso o sprite pintado não exista
	_blade(Vector2(-46, 0), -0.32, 30.0)
	_blade(Vector2(38, 0), 0.18, 18.0)
	draw_line(Vector2(-14, -2), Vector2(14, -3), STEEL, 3.0)
	draw_line(Vector2(19, -2), Vector2(29, -2), STEEL, 3.0)
	draw_line(Vector2(-14, -6), Vector2(-14, 2), GOLD, 2.0) # guarda
	draw_line(Vector2(-22, -2), Vector2(-15, -2), GRIP, 3.0)
	var shield := PackedVector2Array([Vector2(52, 0), Vector2(58, -14), Vector2(70, -16), Vector2(74, -4), Vector2(70, 0)])
	draw_colored_polygon(shield, STEEL_DARK)
	draw_polyline(shield, STEEL, 1.5)
	draw_line(Vector2(63, -15), Vector2(61, -6), Color(0.1, 0.1, 0.12, 1.0), 1.5)
	draw_line(Vector2(61, -6), Vector2(65, -1), Color(0.1, 0.1, 0.12, 1.0), 1.5)

## Lâmina cravada no chão em `base`, inclinada `angle` (rad) e com `length` px para fora; guarda e cabo no topo.
func _blade(base: Vector2, angle: float, length: float) -> void:
	var dir := Vector2(sin(angle), -cos(angle))
	var tip := base + dir * length
	draw_line(base, tip, STEEL, 3.0)
	draw_line(base + dir * 2.0, tip, STEEL_DARK, 1.0) # fio
	var side := Vector2(-dir.y, dir.x)
	draw_line(tip - side * 6.0, tip + side * 6.0, GOLD, 2.5)
	draw_line(tip, tip + dir * 9.0, GRIP, 3.0)
