extends CavernasVisuals
class_name PantanoLibelulaVisuals

## Libélula do Brejo. Folha `pantano_libelula.png`: linha 0 voo (4), linha 1 aviso (4),
## linha 2 mergulho (4), linha 3 morte (4). Célula 192×112, desenhada a 0,5.
## As asas batem em todas as ações. O corpo fica opaco, sobe e desce com a batida e inclina com o voo.
## Um rastro curto só aparece quando ela está rápida. Sem a folha, a silhueta em código.
## Aviso do mergulho (não aparável): o corpo esquenta, os olhos acendem e um brilho laranja cresce na cabeça.
## Sempre virada para a direita: o EnemyBase espelha o nó.

const BODY := Color(0.28, 0.38, 0.30)
const BODY_LIGHT := Color(0.42, 0.52, 0.36)
const WING := Color(0.72, 0.78, 0.62, 0.55)
const SHEET := "res://assets/sprites/enemy/pantano_libelula.png"
const CELL := Vector2(192, 112)
const DRAW := 0.5
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")
## Olho de cada quadro do aviso, no desenho já reduzido (a batida soma o bob).
const EYE: Array[Vector2] = [
	Vector2(20.5, -8.8),
	Vector2(20.5, -17.3),
	Vector2(18.0, -19.3),
	Vector2(23.5, -10.3),
]

var _sheet: Texture2D
var _dead_t: float = -1.0
var _shown_row: int = -1
var _shown_cycle: float = 0.0
var _prev_row: int = 0
var _prev_cycle: float = 0.0
var _row_fade: float = 0.0
const ROW_FADE := 0.12

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	if ResourceLoader.exists(SHEET):
		_sheet = load(SHEET) as Texture2D

func _process(delta: float) -> void:
	super._process(delta)
	if enemy != null and enemy.is_dead:
		_dead_t = 0.0 if _dead_t < 0.0 else _dead_t + delta
	_row_fade = maxf(_row_fade - delta, 0.0)
	_bank(delta)

## Inclina o desenho na direção do voo. A hitbox não gira junto.
func _bank(delta: float) -> void:
	var want := 0.0
	if enemy != null and _dead_t < 0.0 and enemy.velocity.length() > 10.0:
		var dir := enemy.velocity
		want = clampf(atan2(dir.y, absf(dir.x)), -0.72, 0.78) * float(enemy.facing_direction)
	elif _dead_t >= 0.0:
		want = 0.85 * float(enemy.facing_direction if enemy != null else 1)
	rotation = lerp_angle(rotation, want, 1.0 - exp(-4.2 * delta))

func _draw() -> void:
	if _sheet != null:
		var row := 0
		var frames := 4
		var fps := 18.0
		var loop := true
		if _dead_t >= 0.0:
			row = 3
			fps = 7.0
			loop = false
		elif state == PantanoLibelula.AiState.WINDUP:
			row = 1
			fps = 16.0
		elif state == PantanoLibelula.AiState.DIVE:
			row = 2
			fps = 20.0
		var cycle := (_dead_t if _dead_t >= 0.0 else time) * fps
		var frame := int(cycle) % frames
		if not loop:
			frame = mini(int(cycle), frames - 1)
		if _shown_row >= 0 and row != _shown_row:
			_prev_row = _shown_row
			_prev_cycle = _shown_cycle
			_row_fade = ROW_FADE
		_shown_row = row
		_shown_cycle = cycle
		var size := CELL * DRAW
		# Uma batida por volta dos 4 quadros: o corpo sobe na descida da asa.
		var beat := 0.0 if _dead_t >= 0.0 else sin(cycle / float(frames) * TAU)
		var bob := beat * 2.1
		var stretch := 1.0
		if state == PantanoLibelula.AiState.DIVE and enemy != null:
			stretch = 1.0 + clampf(enemy.velocity.length() / dive_stretch_speed(), 0.0, 1.0) * 0.08
		var drawn := Vector2(size.x * stretch, size.y * (1.0 - (stretch - 1.0) * 0.6))
		var dest := Rect2(Vector2(-drawn.x * 0.5, -drawn.y * 0.72 + bob), drawn)
		var heat := 0.0
		var windup := _dead_t < 0.0 and state == PantanoLibelula.AiState.WINDUP
		if windup:
			heat = _windup_heat()
			var eye: Vector2 = EYE[frame] + Vector2(0.0, bob)
			_glow(eye, 9.0 + 7.0 * heat, ORANGE, 0.55 + 0.75 * heat)
		_draw_smear(row, frame, dest, cycle, frames, loop)
		_draw_row(row, frame, cycle, frames, loop, dest, _body_tint(heat))
		if windup:
			_draw_eye_glint(EYE[frame] + Vector2(0.0, bob), heat)
		return
	_draw_fallback()

func dive_stretch_speed() -> float:
	return 340.0

## Rastro curto atrás do corpo, só quando o voo está rápido. O quadro da frente continua opaco.
func _draw_smear(row: int, frame: int, dest: Rect2, cycle: float, frames: int, loop: bool) -> void:
	if enemy == null or _dead_t >= 0.0:
		return
	var speed := enemy.velocity.length()
	if speed < 90.0:
		return
	var local_vel := global_transform.basis_xform_inv(enemy.velocity)
	if local_vel.length() < 1.0:
		return
	var back := -local_vel.normalized()
	var strength := clampf((speed - 90.0) / 220.0, 0.0, 1.0)
	for i in range(1, 4):
		var fade := (0.16 - float(i) * 0.04) * strength
		var shifted := Rect2(dest.position + back * float(i) * 4.5, dest.size)
		_blit_blend(row, frame, cycle, frames, loop, shifted, Color.WHITE, fade)

## Troca de voo, aviso, mergulho ou morte: a linha antiga some enquanto a nova entra.
func _draw_row(row: int, frame: int, cycle: float, frames: int, loop: bool, dest: Rect2, tint: Color) -> void:
	if _row_fade > 0.0:
		var k := 1.0 - _row_fade / ROW_FADE
		k = k * k * (3.0 - 2.0 * k)
		var prev_frames := 4
		var prev_loop := _prev_row != 3
		var prev_frame := int(_prev_cycle) % prev_frames
		if not prev_loop:
			prev_frame = mini(int(_prev_cycle), prev_frames - 1)
		_blit_blend(_prev_row, prev_frame, _prev_cycle, prev_frames, prev_loop, dest, Color.WHITE, 1.0 - k)
		_blit_blend(row, frame, cycle, frames, loop, dest, tint, k)
		return
	_blit_blend(row, frame, cycle, frames, loop, dest, tint)

## Mistura o quadro atual com o seguinte no fim de cada pose, para a asa não saltar.
func _blit_blend(row: int, frame: int, cycle: float, frames: int, loop: bool, dest: Rect2, tint: Color, alpha: float = 1.0) -> void:
	var frac := cycle - floorf(cycle)
	var next := frame + 1
	if next >= frames:
		next = 0 if loop else frame
	var blend := 0.0
	if next != frame and frac > 0.42:
		blend = (frac - 0.42) / 0.58
		blend = blend * blend * (3.0 - 2.0 * blend)
	_blit(row, frame, dest, alpha * (1.0 - blend), tint)
	if blend > 0.02:
		_blit(row, next, dest, alpha * blend, tint)

func _blit(row: int, frame: int, dest: Rect2, alpha: float, tint: Color = Color.WHITE) -> void:
	var src := Rect2(Vector2(frame * CELL.x, row * CELL.y), CELL)
	draw_texture_rect_region(_sheet, dest, src, Color(tint.r, tint.g, tint.b, alpha))

## 0 no começo do aviso, 1 na hora do mergulho.
func _windup_heat() -> float:
	var hold := 0.5
	if enemy != null:
		hold = float(enemy.get("windup_time"))
	return clampf(state_time / maxf(hold, 0.01), 0.0, 1.0)

func _body_tint(heat: float) -> Color:
	if heat <= 0.0:
		return Color.WHITE
	return Color.WHITE.lerp(Color(1.42, 1.02, 0.62), 0.28 + 0.42 * heat)

## Brilho redondo, o mesmo tipo de aviso dos outros inimigos do Pântano.
func _glow(center: Vector2, radius: float, color: Color, strength: float) -> void:
	for i in 5:
		var k := 1.0 - float(i) / 5.0
		draw_circle(center, radius * (0.35 + 0.65 * float(i + 1) / 5.0), Color(color, 0.16 * k * strength))

func _draw_eye_glint(pos: Vector2, heat: float) -> void:
	var pulse := 0.84 + 0.16 * sin(state_time * 20.0)
	var sz := 11.0 + 7.0 * heat
	var alpha := (0.5 + 0.45 * heat) * pulse
	draw_texture_rect(TEX_GLINT, Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), false, Color(1.0, 0.7, 0.28, alpha))

func _draw_fallback() -> void:
	var flap := sin(time * 28.0) * 10.0
	var dive := state == PantanoLibelula.AiState.DIVE
	var tilt := 0.45 if dive else 0.0
	draw_set_transform(Vector2(0, -28), tilt, Vector2.ONE)
	_wing(Vector2(-6, -8), Vector2(-34, -18 + flap), Vector2(8, -6))
	_wing(Vector2(10, -8), Vector2(40, -16 - flap), Vector2(18, -4))
	_wing(Vector2(-4, 2), Vector2(-28, 14 - flap), Vector2(6, 4))
	_wing(Vector2(12, 2), Vector2(36, 16 + flap), Vector2(16, 4))
	shape(PackedVector2Array([
		Vector2(-28, 2), Vector2(-8, -8), Vector2(22, -6), Vector2(36, 0),
		Vector2(22, 6), Vector2(-8, 8), Vector2(-28, 4),
	]), BODY)
	var heat := _windup_heat() if state == PantanoLibelula.AiState.WINDUP else 0.0
	if heat > 0.0:
		_glow(Vector2(32, -3), 8.0 + 6.0 * heat, ORANGE, 0.6 + 0.7 * heat)
	draw_circle(Vector2(30, -2), 7.0, BODY_LIGHT.lerp(Color(0.92, 0.55, 0.22), heat * 0.7))
	draw_circle(Vector2(33, -4), 2.2, Color(0.12, 0.14, 0.1).lerp(Color(1.0, 0.62, 0.2), heat))
	if heat > 0.0:
		_draw_eye_glint(Vector2(33, -4), heat)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _wing(a: Vector2, tip: Vector2, b: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([a, tip, b]), WING)
