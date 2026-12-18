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

func _ready() -> void:
	closed.resize(windows)
	closed.fill(0.0)
	_wave = Timer.new()
	_wave.wait_time = wave_delay
	_wave.timeout.connect(_close_next)
	add_child(_wave)

func _process(delta: float) -> void:
	if _has_kept_lit_window():
		_flicker += delta * 3.2
		queue_redraw()
	if _triggered:
		return
	var player := GameManager.current_player()
	if player != null and absf(player.global_position.x - global_position.x) <= trigger_distance + width / 2.0:
		trigger()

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
	var step := width / float(windows + 1)
	for i in windows:
		var cx := left + step * (i + 1)
		var r := Rect2(cx - 13.0, -height + 30.0, 26.0, 32.0)
		draw_rect(r.grow(10.0), Color(LIGHT, 0.12 * (1.0 - closed[i])))
		draw_rect(r, LIGHT.lerp(Color(0.1, 0.09, 0.08), closed[i]))
		# as duas folhas da veneziana fechando do lado para o meio
		var leaf := r.size.x / 2.0 * closed[i]
		draw_rect(Rect2(r.position.x, r.position.y, leaf, r.size.y), SHUTTER)
		draw_rect(Rect2(r.end.x - leaf, r.position.y, leaf, r.size.y), SHUTTER)

func _draw_art() -> void:
	var h := width * art_open.get_height() / float(art_open.get_width())
	var slice := width / float(windows)
	var src := art_open.get_width() / float(windows)
	for i in windows:
		var dst := Rect2(-width / 2.0 + slice * i, -h, slice, h)
		var region := Rect2(src * i, 0, src, art_open.get_height())
		draw_texture_rect_region(art_open, dst, region)
		if closed[i] > 0.0:
			draw_texture_rect_region(art_shut, dst, region, Color(1, 1, 1, closed[i]))
		elif i == keep_lit_window and _has_kept_lit_window():
			var pulse := 0.11 + 0.04 * sin(_flicker)
			var glow_center := Vector2(dst.position.x + dst.size.x * 0.5, -h * 0.42)
			draw_circle(glow_center, slice * 0.45, Color(LIGHT, pulse))
