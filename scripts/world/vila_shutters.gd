extends Node2D
class_name VilaShutters

## Fachada de casa da Vila Cerrada (provisória, desenhada em código até a arte P1/P2 dos prompts da Vila).
## As janelas começam acesas; quando o player chega a `trigger_distance` px, as venezianas fecham uma a uma,
## em onda (a vila fecha as portas quando um Vagante passa). Só visual: fica no DecorBack, atrás do player.
## `keep_lit_flag`: com esta marca da história (ex.: "carrasco_vencido"), a janela `keep_lit_window` não fecha
## (a casa da Dália, depois do Carrasco). A origem é o meio da fachada, no chão.

const WALL := Color(0.36, 0.35, 0.36)
const WALL_DARK := Color(0.24, 0.23, 0.25)
const ROOF := Color(0.2, 0.18, 0.19)
const LIGHT := Color(1.0, 0.72, 0.36)
const SHUTTER := Color(0.3, 0.22, 0.15)

## Tamanho da fachada (px) e quantas janelas (uma fileira).
@export var width: float = 192.0
@export var height: float = 160.0
@export var windows: int = 3
## Distância (px, na horizontal) do player que faz as janelas fecharem.
@export var trigger_distance: float = 220.0
## Tempo entre uma janela e a próxima fechar (a onda), e quanto cada veneziana leva para fechar.
@export var wave_delay: float = 0.18
@export var close_time: float = 0.12
@export var keep_lit_flag: String = ""
@export var keep_lit_window: int = -1
## Arte pintada (P1 dos prompts da Vila): a fachada aberta e a mesma fechada. Com as duas, a fachada é
## desenhada com elas (largura = `width`, altura pela proporção) e cada janela da onda é uma faixa vertical
## que passa da aberta para a fechada. Sem arte, o desenho provisório em código.
@export var art_open: Texture2D
@export var art_shut: Texture2D

const DUST_SCENE: PackedScene = preload("res://scenes/vfx/vfx_dust.tscn")

## 0 = aberta (acesa), 1 = fechada, por janela.
var closed: Array[float] = []
var _triggered: bool = false
var _wave: Timer
var _next: int = 0
var _flicker: float = 0.0
var _silhouette_win: int = 0
var _silhouette_alpha: float = 0.0
var _peek_win: int = 0
var _peek_alpha: float = 0.0

func _ready() -> void:
	closed.resize(windows)
	closed.fill(0.0)
	_flicker = fmod(absf(global_position.x) * 0.031, TAU)
	_silhouette_win = posmod(int(round(global_position.x / 32.0)), maxi(windows, 1))
	_peek_win = posmod(_silhouette_win + 1, maxi(windows, 1))
	_wave = Timer.new()
	_wave.wait_time = wave_delay
	_wave.timeout.connect(_close_next)
	add_child(_wave)

func _process(delta: float) -> void:
	_flicker += delta * 3.2
	var player := GameManager.current_player()
	var dist := 9999.0
	if player != null:
		dist = absf(player.global_position.x - global_position.x)
	if not _triggered:
		# Silhueta humana espia por trás da janela quando o jogador se aproxima da zona de alerta
		var want_sil := 1.0 if dist <= trigger_distance + width * 0.5 + 140.0 else 0.0
		_silhouette_alpha = move_toward(_silhouette_alpha, want_sil, delta * 3.5)
		if dist <= trigger_distance + width / 2.0:
			trigger()
	else:
		_silhouette_alpha = move_toward(_silhouette_alpha, 0.0, delta * 6.0)
		# Quando o jogador se afasta (ou após o Carrasco), uma janela fechada entreabre uma fresta tímida
		var carrasco_done := GameManager.has_flag("carrasco_vencido")
		var far_enough := dist >= trigger_distance + width * 0.5 + 210.0 or (carrasco_done and dist >= 165.0)
		var peek_closed := _peek_win < closed.size() and closed[_peek_win] >= 0.95
		var want_peek := 1.0 if (far_enough and peek_closed) else 0.0
		_peek_alpha = move_toward(_peek_alpha, want_peek, delta * (1.2 if want_peek > 0.0 else 4.5))
	queue_redraw()

func _has_kept_lit_window() -> bool:
	return keep_lit_window >= 0 and not keep_lit_flag.is_empty() and GameManager.has_flag(keep_lit_flag)

## Começa a onda (também usado pelos testes).
func trigger() -> void:
	if _triggered:
		return
	_triggered = true
	_next = 0
	_close_next()
	_wave.start()

func _close_next() -> void:
	if _next >= windows:
		_wave.stop()
		return
	var i := _next
	_next += 1
	if i == keep_lit_window and not keep_lit_flag.is_empty() and GameManager.has_flag(keep_lit_flag):
		return # esta fica acesa
	var tween := create_tween()
	tween.tween_method(_set_closed.bind(i), 0.0, 1.0, close_time)
	AudioManager.play(&"slab_creak", global_position, -6.0)
	_spawn_shutter_dust(i)

func _spawn_shutter_dust(i: int) -> void:
	var parent := get_parent()
	if parent == null:
		return
	var dust := DUST_SCENE.instantiate() as Node2D
	var step := width / float(windows + 1)
	dust.position = position + Vector2(-width / 2.0 + step * (i + 1), -height * 0.45)
	dust.set("strength", 0.45)
	parent.add_child(dust)

func _set_closed(amount: float, i: int) -> void:
	closed[i] = amount
	queue_redraw()

func lit_windows() -> int:
	var n := 0
	for c in closed:
		if c < 0.5:
			n += 1
	return n

func _draw() -> void:
	if art_open != null and art_shut != null:
		_draw_art()
		return
	var left := -width / 2.0
	draw_rect(Rect2(left, -height, width, height), WALL)
	draw_rect(Rect2(left, -height, width, 8.0), WALL_DARK)
	draw_colored_polygon(PackedVector2Array([Vector2(left - 12, -height), Vector2(0, -height - 52),
		Vector2(-left + 12, -height)]), ROOF)
	var door_w := 34.0
	draw_rect(Rect2(-door_w / 2.0, -58.0, door_w, 58.0), SHUTTER.darkened(0.3))
	_draw_under_door_light(0.0, door_w * 0.85)
	var step := width / float(windows + 1)
	for i in windows:
		var cx := left + step * (i + 1)
		var r := Rect2(cx - 13.0, -height + 30.0, 26.0, 32.0)
		draw_rect(r.grow(10.0), Color(LIGHT, 0.12 * (1.0 - closed[i])))
		draw_rect(r, LIGHT.lerp(Color(0.1, 0.09, 0.08), closed[i]))
		if i == _silhouette_win and _silhouette_alpha > 0.01 and closed[i] < 0.7:
			_draw_silhouette(Vector2(cx, r.end.y - 2.0), _silhouette_alpha * (1.0 - closed[i]))
		# as duas folhas da veneziana fechando do lado para o meio
		var leaf := r.size.x / 2.0 * closed[i]
		draw_rect(Rect2(r.position.x, r.position.y, leaf, r.size.y), SHUTTER)
		draw_rect(Rect2(r.end.x - leaf, r.position.y, leaf, r.size.y), SHUTTER)
		if i == _peek_win and _peek_alpha > 0.01 and closed[i] >= 0.95:
			_draw_peek_slit(Vector2(cx, r.get_center().y), r.size.y * 0.82, _peek_alpha)

func _draw_art() -> void:
	var h := width * art_open.get_height() / float(art_open.get_width())
	var slice := width / float(windows)
	var src := art_open.get_width() / float(windows)
	for i in windows:
		var dst := Rect2(-width / 2.0 + slice * i, -h, slice, h)
		var region := Rect2(src * i, 0, src, art_open.get_height())
		draw_texture_rect_region(art_open, dst, region)
		var win_cx := dst.position.x + dst.size.x * 0.5
		var win_cy := -h * 0.42
		if i == _silhouette_win and _silhouette_alpha > 0.01 and closed[i] < 0.7:
			_draw_silhouette(Vector2(win_cx, win_cy + 14.0), _silhouette_alpha * (1.0 - closed[i]) * 0.75)
		if closed[i] > 0.0:
			draw_texture_rect_region(art_shut, dst, region, Color(1, 1, 1, closed[i]))
			if i == _peek_win and _peek_alpha > 0.01 and closed[i] >= 0.95:
				_draw_peek_slit(Vector2(win_cx, win_cy), 22.0, _peek_alpha)
		elif i == keep_lit_window and _has_kept_lit_window():
			var pulse := 0.11 + 0.04 * sin(_flicker)
			draw_circle(Vector2(win_cx, win_cy), slice * 0.45, Color(LIGHT, pulse))
	# Fresta fina de luz quente sob a porta fechada (sinal de vela/lareira acesa lá dentro)
	if windows >= 3:
		_draw_under_door_light(width * 0.28, width * 0.14)
	else:
		_draw_under_door_light(-width * 0.17, width * 0.17)

func _draw_under_door_light(door_cx: float, slit_w: float) -> void:
	var pulse := 0.78 + 0.22 * sin(_flicker * 1.15)
	draw_rect(Rect2(door_cx - slit_w * 0.5, -3.5, slit_w, 2.5), Color(LIGHT, 0.58 * pulse))
	draw_rect(Rect2(door_cx - slit_w * 0.72, -1.5, slit_w * 1.44, 3.0), Color(LIGHT, 0.16 * pulse))

func _draw_silhouette(base_pos: Vector2, alpha: float) -> void:
	var col := Color(0.14, 0.09, 0.06, 0.72 * alpha)
	# Cabeça e ombros suaves atrás da janela iluminada
	draw_circle(base_pos + Vector2(0.0, -14.0), 4.6, col)
	draw_colored_polygon(PackedVector2Array([
		base_pos + Vector2(-8.5, 0.0),
		base_pos + Vector2(-6.5, -8.5),
		base_pos + Vector2(6.5, -8.5),
		base_pos + Vector2(8.5, 0.0),
	]), col)

func _draw_peek_slit(center: Vector2, slit_h: float, alpha: float) -> void:
	var pulse := 0.82 + 0.18 * sin(_flicker * 1.4)
	var slit_w := 3.2 * alpha
	draw_rect(Rect2(center.x - slit_w * 0.5, center.y - slit_h * 0.5, slit_w, slit_h),
		Color(LIGHT, 0.72 * alpha * pulse))
	draw_circle(center, 11.0 * alpha, Color(LIGHT, 0.12 * alpha * pulse))
