extends Node2D
class_name GuardiaoGlaive

## A glaive do Guardião cravada no chão da arena (sala 8), depois da vitória. Só desenho: a LoreStone pai cuida
## do "Ler". A origem é o ponto onde a lâmina entra no chão. Um fio de eco teal sobe devagar da lâmina.
## Cores da art_bible: aço cinza frio, haste em marrom mineral, dourado gasto nas guarnições, teal do eco.

const STEEL := Color(0.55, 0.57, 0.62, 1.0)
const STEEL_DARK := Color(0.28, 0.29, 0.33, 1.0)
const HAFT := Color(0.3, 0.23, 0.17, 1.0)
const HAFT_DARK := Color(0.2, 0.15, 0.11, 1.0)
const GOLD := Color(0.6, 0.5, 0.31, 1.0)
const ECHO := Color(0.45, 1.0, 0.95, 1.0)
## Inclinação (rad): cravada torta, como caiu.
const LEAN := 0.16

func _ready() -> void:
	# a LoreStone pai traz a lápide e a runa: aqui só a glaive aparece
	for n: String in ["Sprite2D", "Rune"]:
		var c := get_parent().get_node_or_null(n) as CanvasItem
		if c != null:
			c.visible = false
	var wisp := CPUParticles2D.new()
	wisp.name = "Eco"
	wisp.position = Vector2(sin(LEAN), -cos(LEAN)) * 20.0
	wisp.amount = 6
	wisp.lifetime = 2.6
	wisp.preprocess = 2.0
	wisp.direction = Vector2(0, -1)
	wisp.spread = 12.0
	wisp.gravity = Vector2(0, -8)
	wisp.initial_velocity_min = 6.0
	wisp.initial_velocity_max = 14.0
	wisp.scale_amount_min = 1.0
	wisp.scale_amount_max = 2.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	grad.colors = PackedColorArray([Color(ECHO, 0.0), Color(ECHO, 0.5), Color(ECHO, 0.0)])
	wisp.color_ramp = grad
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	wisp.material = mat
	add_child(wisp)

func _draw() -> void:
	var up := Vector2(sin(LEAN), -cos(LEAN))
	var side := Vector2(-up.y, up.x)
	# o que sobrou da lâmina para fora do chão: a base larga do ferro, curva para um lado
	var blade := PackedVector2Array([
		side * -7.0, side * 9.0,
		up * 22.0 + side * 11.0, up * 30.0 + side * 4.0,
		up * 30.0 - side * 4.0, up * 18.0 - side * 7.0,
	])
	draw_colored_polygon(blade, STEEL)
	draw_polyline(blade + PackedVector2Array([blade[0]]), STEEL_DARK, 1.5)
	draw_line(up * 4.0 + side * 6.0, up * 24.0 + side * 6.0, Color(ECHO, 0.35), 1.5) # fio com eco
	# guarnição dourada e a haste longa
	draw_line(up * 30.0 - side * 7.0, up * 30.0 + side * 7.0, GOLD, 4.0)
	draw_line(up * 32.0, up * 118.0, HAFT, 5.0)
	draw_line(up * 32.0 + side * 1.5, up * 118.0 + side * 1.5, HAFT_DARK, 1.5)
	for k: float in [56.0, 84.0]: # tiras de couro
		draw_line(up * k - side * 3.5, up * (k + 4.0) + side * 3.5, HAFT_DARK, 2.0)
	# pomo
	draw_circle(up * 121.0, 4.5, GOLD)
	draw_circle(up * 121.0, 2.0, STEEL_DARK)
	# rachadura no chão em volta do corte
	var crack := Color(0.1, 0.1, 0.12, 0.8)
	draw_line(Vector2(-4, 0), Vector2(-16, 3), crack, 1.5)
	draw_line(Vector2(-16, 3), Vector2(-24, 2), crack, 1.0)
	draw_line(Vector2(6, 0), Vector2(15, 4), crack, 1.5)
