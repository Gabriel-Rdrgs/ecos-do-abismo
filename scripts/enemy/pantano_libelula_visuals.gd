extends CavernasVisuals
class_name PantanoLibelulaVisuals

## Libélula do Brejo. Se a folha `pantano_libelula.png` existir, desenha o quadro; senão, a silhueta
## em código (corpo longo, quatro asas). Aviso do mergulho: asas paradas e borda laranja.
## Sempre virada para a direita: o EnemyBase espelha o nó.

const BODY := Color(0.28, 0.38, 0.30)
const BODY_LIGHT := Color(0.42, 0.52, 0.36)
const WING := Color(0.72, 0.78, 0.62, 0.55)
const SHEET := "res://assets/sprites/enemy/pantano_libelula.png"

var _sheet: Texture2D

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	if ResourceLoader.exists(SHEET):
		_sheet = load(SHEET) as Texture2D

func _draw() -> void:
	if _sheet != null:
		var cell := Vector2(160, 96)
		var frame := int(time * 10.0) % 4
		if state == PantanoLibelula.AiState.WINDUP:
			frame = 0
		draw_texture_rect_region(_sheet, Rect2(Vector2(-80, -88), cell), Rect2(Vector2(frame * cell.x, 0), cell))
		if state == PantanoLibelula.AiState.WINDUP:
			draw_arc(Vector2(8, -36), 34.0, 0.0, TAU, 20, ORANGE, 2.0)
		return
	_draw_fallback()

func _draw_fallback() -> void:
	var flap := 0.0 if state == PantanoLibelula.AiState.WINDUP else sin(time * 28.0) * 10.0
	var dive := state == PantanoLibelula.AiState.DIVE
	var tilt := 0.45 if dive else 0.0
	draw_set_transform(Vector2(0, -28), tilt, Vector2.ONE)
	# asas
	_wing(Vector2(-6, -8), Vector2(-34, -18 + flap), Vector2(8, -6))
	_wing(Vector2(10, -8), Vector2(40, -16 - flap), Vector2(18, -4))
	_wing(Vector2(-4, 2), Vector2(-28, 14 - flap), Vector2(6, 4))
	_wing(Vector2(12, 2), Vector2(36, 16 + flap), Vector2(16, 4))
	# corpo
	shape(PackedVector2Array([
		Vector2(-28, 2), Vector2(-8, -8), Vector2(22, -6), Vector2(36, 0),
		Vector2(22, 6), Vector2(-8, 8), Vector2(-28, 4),
	]), BODY)
	draw_circle(Vector2(30, -2), 7.0, BODY_LIGHT)
	draw_circle(Vector2(33, -4), 2.2, Color(0.12, 0.14, 0.1))
	if state == PantanoLibelula.AiState.WINDUP:
		draw_arc(Vector2(4, 0), 32.0, 0.0, TAU, 18, ORANGE, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _wing(a: Vector2, tip: Vector2, b: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([a, tip, b]), WING)
