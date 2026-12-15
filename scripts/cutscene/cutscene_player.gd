extends CanvasLayer
class_name CutscenePlayer

## Toca uma cutscene de imagens (CutsceneData): cada quadro tem camadas que a "câmera" aproxima e
## desliza devagar (Ken Burns), partículas, névoa, clarões, tremor, troca de cor e texto letra a letra.
## Montada em código (como a AbilityGetScreen); roda mesmo com o jogo pausado.
##
## Controles: J / Espaço / E / Enter completam o texto ou passam ao próximo quadro;
## segurar Esc / Start por SKIP_HOLD s pula a cutscene inteira.
##
## Uso:
##     var cs := CutscenePlayer.open(self, data)            # intro: fica preta no fim
##     cs.finished.connect(...)                             # tela preta: troque a cena aqui
##     CutscenePlayer.open(self, data, true)                # visão: no fim clareia de volta ao jogo
##                                                         # (sinal `closed` quando o jogo aparece)

## O último quadro terminou (ou o jogador pulou) e a tela está preta.
signal finished
## Só com return_to_game: a tela clareou de volta e a cutscene saiu da árvore.
signal closed

const THEME: Theme = preload("res://assets/ui/tema_padrao.tres")
const BOLD_FONT: Font = preload("res://assets/fonts/AlegreyaSC-Bold.ttf")
const SCREEN := Vector2(1152, 648)
const TEXT_COLOR := Color(0.9, 0.87, 0.78)
const TEAL := Color(0.45, 0.95, 0.9)
## Letras por segundo ao escrever; e quanto tempo a frase fica depois de escrita (letras/s, mínimo).
const TYPE_SPEED := 40.0
const READ_SPEED := 17.0
const MIN_READ := 2.5
## A arte cobre a tela com esta folga (o deslize não mostra a borda).
const COVER_MARGIN := 1.06
const SKIP_HOLD := 1.0
const TEXT_FADE := 0.35
## Depois de passar de quadro, ignora outro "passar" por este tempo (dois toques sem querer).
const ADVANCE_GUARD := 0.4
const RETURN_FADE := 0.9
const ADVANCE_ACTIONS: Array[StringName] = [&"attack", &"jump", &"interact", &"ui_accept"]

var data: CutsceneData
## No fim, clareia de volta para o jogo (visão) em vez de ficar na tela preta (intro).
var return_to_game: bool = false

var _index: int = -1
## Quadro atual e os que ainda estão saindo: {"shot", "node", "t", "layers", "flashed", "leave_t", "mode", "tt"}.
var _current: Dictionary = {}
var _leaving: Array[Dictionary] = []
var _ending: bool = false
var _end_t: float = 0.0
var _done: bool = false
var _skip_hold: float = 0.0
var _hint_time: float = 0.0
var _shake: float = 0.0
var _flash_alpha: float = 0.0
## Segundos de texto "adiantados" (o jogador mandou completar a frase).
var _text_boost: float = 0.0
var _text_tween: Tween
var _since_advance: float = 0.0
## Tempo do escurecimento final (o de data; menor quando o jogador pula).
var _fade_out: float = 1.0

var _root: Control
var _bg: ColorRect
var _stage: Node2D
var _vignette: TextureRect
var _bottom_shade: TextureRect
var _grain: ColorRect
var _flash: ColorRect
var _black: ColorRect
var _caption: Label
var _title: Label
var _skip_label: Label
var _skip_bar: ColorRect
var _missing_label: Label
var _dot: Texture2D

## Cria a cutscene como filha de `parent` e começa a tocar.
static func open(parent: Node, cutscene: CutsceneData, back_to_game := false) -> CutscenePlayer:
	var player := CutscenePlayer.new()
	player.data = cutscene
	player.return_to_game = back_to_game
	parent.add_child(player)
	return player

func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	if data == null or data.shots.is_empty():
		push_warning("[CutscenePlayer] cutscene vazia")
		_finish.call_deferred()
		return
	_fade_out = data.fade_out
	if data.music != &"":
		AudioManager.play_music(data.music, 2.0)
	_next_shot()

# ------------------------------------------------------------------ montagem da tela
func _build() -> void:
	_root = Control.new()
	_root.theme = THEME
	_root.size = SCREEN
	_root.mouse_filter = Control.MOUSE_FILTER_STOP # nada atrás recebe clique
	add_child(_root)
	_bg = _rect(Color.BLACK)
	_stage = Node2D.new()
	_stage.name = "Stage"
	_stage.position = SCREEN / 2.0
	_root.add_child(_stage)

	_vignette = TextureRect.new()
	_vignette.texture = _radial_texture()
	_vignette.size = SCREEN
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_vignette)
	_bottom_shade = TextureRect.new()
	_bottom_shade.texture = _bottom_texture()
	_bottom_shade.size = SCREEN
	_bottom_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bottom_shade)
	_grain = _rect(Color.WHITE)
	var grain_material := ShaderMaterial.new()
	grain_material.shader = _grain_shader()
	_grain.material = grain_material

	_flash = _rect(Color(1, 1, 1, 0))
	_caption = _label(23, HORIZONTAL_ALIGNMENT_CENTER)
	_caption.position = Vector2(156, 518)
	_caption.size = Vector2(840, 110)
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_title = _label(38, HORIZONTAL_ALIGNMENT_CENTER)
	_title.add_theme_font_override("font", BOLD_FONT)
	_title.position = Vector2(96, 214)
	_title.size = Vector2(960, 220)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_black = _rect(Color(0, 0, 0, 0))

	_skip_label = _label(15, HORIZONTAL_ALIGNMENT_RIGHT)
	_skip_label.position = Vector2(752, 610)
	_skip_label.size = Vector2(370, 24)
	_skip_label.modulate.a = 0.0
	_skip_bar = ColorRect.new()
	_skip_bar.color = TEAL
	_skip_bar.position = Vector2(952, 634)
	_skip_bar.size = Vector2(0, 2)
	_skip_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_skip_bar)
	_missing_label = _label(12, HORIZONTAL_ALIGNMENT_LEFT)
	_missing_label.position = Vector2(12, 8)
	_missing_label.size = Vector2(700, 20)
	_missing_label.modulate = Color(1, 0.75, 0.5, 0.7)
	_dot = _dot_texture()

func _rect(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.size = SCREEN
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(r)
	return r

func _label(font_size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING # a quebra de linha não pula
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", TEXT_COLOR)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("line_spacing", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(l)
	return l

func _radial_texture() -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.15), Color(0, 0, 0, 0.85)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.08, 1.08)
	t.width = 256
	t.height = 144
	return t

func _bottom_texture() -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.72, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.7)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 8
	t.height = 128
	return t

func _dot_texture() -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 24
	t.height = 24
	return t

## Granulado de filme bem leve (e uma oscilação lenta de brilho, como projeção antiga).
func _grain_shader() -> Shader:
	var s := Shader.new()
	s.code = """
shader_type canvas_item;
void fragment() {
	vec2 p = floor(FRAGCOORD.xy / 2.0) + vec2(floor(TIME * 24.0) * 17.0, floor(TIME * 24.0) * 31.0);
	float n = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
	float flicker = 0.012 * sin(TIME * 7.0) + 0.008 * sin(TIME * 13.0);
	COLOR = vec4(vec3(n), 0.045 + flicker);
}
"""
	return s

# ------------------------------------------------------------------ quadros
func _next_shot() -> void:
	_index += 1
	_since_advance = 0.0
	if _index >= data.shots.size():
		_start_end()
		return
	var shot: CutsceneShot = data.shots[_index]
	if not _current.is_empty():
		_current["leave_t"] = 0.0
		_current["mode"] = shot.transition
		_current["tt"] = maxf(shot.transition_time, 0.01)
		_leaving.append(_current)
	_current = _spawn(shot)
	_show_text(shot)
	_update_missing()
	if shot.sound != &"":
		AudioManager.play(shot.sound)

func _spawn(shot: CutsceneShot) -> Dictionary:
	var node := Node2D.new()
	node.modulate.a = 0.0
	_stage.add_child(node)
	var layers: Array[Dictionary] = []
	for layer_data: CutsceneLayer in shot.layers:
		var tex := layer_data.final_texture()
		var is_final := tex != null
		if not is_final:
			tex = layer_data.placeholder
		if tex == null:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = tex
		if layer_data.additive:
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			sprite.material = mat
		var size := tex.get_size()
		var base := maxf(SCREEN.x / size.x, SCREEN.y / size.y) * COVER_MARGIN
		var offset := Vector2.ZERO
		var tint := layer_data.color
		if not is_final:
			tint *= layer_data.placeholder_tint
			offset = layer_data.placeholder_offset * SCREEN
			if layer_data.placeholder_height > 0.0:
				base = SCREEN.y * layer_data.placeholder_height / size.y
		node.add_child(sprite)
		layers.append({"data": layer_data, "sprite": sprite, "base": base, "offset": offset, "tint": tint, "phase": 0.0})
	if shot.particles != &"":
		var p := _particles(shot.particles)
		if p != null:
			node.add_child(p)
	return {"shot": shot, "node": node, "t": 0.0, "layers": layers, "flashed": false,
		"total": _shot_length(shot)}

## Quanto o quadro dura: o tempo pedido ou o necessário para escrever e ler o texto.
func _shot_length(shot: CutsceneShot) -> float:
	var letters := shot.text.replace("\n", "").length()
	if letters == 0:
		return shot.duration
	var read := maxf(MIN_READ, letters / READ_SPEED)
	return maxf(shot.duration, shot.text_at + letters / TYPE_SPEED + read)

func _show_text(shot: CutsceneShot) -> void:
	_text_boost = 0.0
	if _text_tween != null:
		_text_tween.kill()
	_text_tween = create_tween()
	_text_tween.tween_property(_caption, "modulate:a", 0.0, TEXT_FADE)
	_text_tween.parallel().tween_property(_title, "modulate:a", 0.0, TEXT_FADE)
	_text_tween.tween_callback(_set_text.bind(shot))

func _set_text(shot: CutsceneShot) -> void:
	_caption.text = "" if shot.text_centered else shot.text
	_title.text = shot.text if shot.text_centered else ""
	_caption.visible_characters = 0
	_title.visible_characters = 0
	_caption.modulate.a = 1.0
	_title.modulate.a = 1.0

## Arte que ainda falta (só nas versões de teste): o dev sabe qual arquivo gerar.
func _update_missing() -> void:
	var missing := PackedStringArray()
	for layer_data: CutsceneLayer in (_current["shot"] as CutsceneShot).layers:
		var file := layer_data.missing_file()
		if not file.is_empty():
			missing.append(file)
	_missing_label.visible = OS.is_debug_build() and not missing.is_empty()
	_missing_label.text = "arte substituta — falta: " + ", ".join(missing)

# ------------------------------------------------------------------ partículas
func _particles(kind: StringName) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = _dot
	p.local_coords = false
	p.emitting = true
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(SCREEN.x * 0.6, 20)
	p.direction = Vector2(0, 1)
	p.spread = 15.0
	p.gravity = Vector2.ZERO
	var color := TEAL
	match kind:
		&"motes_fall":
			_setup(p, 90, 9.0, Vector2(0, -SCREEN.y * 0.6), 14.0, 34.0, 0.15, 0.5)
		&"motes_rise":
			p.direction = Vector2(0, -1)
			_setup(p, 70, 9.0, Vector2(0, SCREEN.y * 0.6), 18.0, 40.0, 0.15, 0.45)
		&"embers":
			p.direction = Vector2(0, -1)
			p.spread = 25.0
			color = Color(1.0, 0.55, 0.25)
			_setup(p, 60, 6.0, Vector2(0, SCREEN.y * 0.6), 30.0, 70.0, 0.1, 0.35)
		&"sparks":
			p.direction = Vector2(0, -1)
			p.spread = 30.0
			color = Color(1.0, 0.95, 0.8)
			_setup(p, 50, 4.0, Vector2(0, SCREEN.y * 0.55), 40.0, 90.0, 0.08, 0.3)
		&"ash":
			p.gravity = Vector2(12, 0)
			color = Color(0.7, 0.7, 0.72)
			_setup(p, 110, 10.0, Vector2(0, -SCREEN.y * 0.6), 16.0, 36.0, 0.1, 0.4)
		&"dust":
			color = Color(0.55, 0.5, 0.45)
			_setup(p, 60, 8.0, Vector2(0, -SCREEN.y * 0.6), 10.0, 24.0, 0.5, 1.3)
			color.a = 0.35
		&"converge":
			# ecos de toda a volta correm para o centro (nascimento, despertar)
			p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE # contorno de um círculo
			p.emission_sphere_radius = 520.0
			p.radial_accel_min = -70.0
			p.radial_accel_max = -55.0
			p.orbit_velocity_min = 0.02
			p.orbit_velocity_max = 0.06
			_setup(p, 120, 4.2, Vector2.ZERO, 0.0, 0.0, 0.15, 0.45)
		_:
			push_warning("[CutscenePlayer] partículas desconhecidas: %s" % kind)
			return null
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	ramp.colors = PackedColorArray([Color(color, 0.0), color, color, Color(color, 0.0)])
	p.color_ramp = ramp
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = mat
	return p

func _setup(p: CPUParticles2D, amount: int, lifetime: float, origin: Vector2, v_min: float, v_max: float,
		s_min: float, s_max: float) -> void:
	p.amount = amount
	p.lifetime = lifetime
	p.position = origin
	p.initial_velocity_min = v_min
	p.initial_velocity_max = v_max
	p.scale_amount_min = s_min
	p.scale_amount_max = s_max

# ------------------------------------------------------------------ tempo
func _process(delta: float) -> void:
	_since_advance += delta
	_update_skip(delta)
	if not _current.is_empty():
		_current["t"] = float(_current["t"]) + delta
		_animate(_current, delta)
		if not _ending and float(_current["t"]) >= float(_current["total"]):
			_next_shot()
	for leaving: Dictionary in _leaving.duplicate():
		leaving["t"] = float(leaving["t"]) + delta
		leaving["leave_t"] = float(leaving["leave_t"]) + delta
		_animate(leaving, delta)
		if float(leaving["leave_t"]) >= float(leaving["tt"]):
			(leaving["node"] as Node).queue_free()
			_leaving.erase(leaving)
	_update_text()
	_update_flash(delta)
	_update_shake(delta)
	if _ending:
		_update_end(delta)

func _animate(entry: Dictionary, delta: float) -> void:
	var shot: CutsceneShot = entry["shot"]
	var t: float = entry["t"]
	var k := clampf(t / maxf(float(entry["total"]), 0.01), 0.0, 1.0)
	var ease_k := k * k * (3.0 - 2.0 * k) # começa e termina macio
	var zoom := lerpf(shot.zoom_from, shot.zoom_to, ease_k)
	var pan := shot.pan_from.lerp(shot.pan_to, ease_k)
	for layer: Dictionary in entry["layers"]:
		var d: CutsceneLayer = layer["data"]
		var sprite: Sprite2D = layer["sprite"]
		var own_scale := lerpf(d.scale_from, d.scale_to, ease_k)
		var layer_zoom := 1.0 + (zoom - 1.0) * d.depth
		sprite.scale = Vector2.ONE * float(layer["base"]) * own_scale * layer_zoom
		sprite.position = (Vector2(layer["offset"]) + pan * d.depth) * layer_zoom
		var alpha := 1.0
		if t < d.appear_at:
			alpha = 0.0
		elif d.fade_in > 0.0:
			alpha = clampf((t - d.appear_at) / d.fade_in, 0.0, 1.0)
		var bright := 1.0
		if d.pulse > 0.0:
			layer["phase"] = float(layer["phase"]) + delta * lerpf(d.pulse_speed_from, d.pulse_speed_to, k) * TAU
			bright = 1.0 + d.pulse * sin(float(layer["phase"]))
		var tint: Color = layer["tint"]
		sprite.modulate = Color(tint.r * bright, tint.g * bright, tint.b * bright, tint.a * alpha)
	var node: Node2D = entry["node"]
	var shade := shot.tint_from.lerp(shot.tint_to, ease_k)
	node.modulate = Color(shade.r, shade.g, shade.b, _alpha_of(entry))
	if not bool(entry["flashed"]) and shot.flash_at >= 0.0 and t >= shot.flash_at and not entry.has("leave_t"):
		entry["flashed"] = true
		_flash.color = Color(shot.flash_color, 0.0)
		_flash_alpha = 0.95
		_shake = maxf(_shake, shot.shake)
		if shot.flash_sound != &"":
			AudioManager.play(shot.flash_sound)

## Visibilidade do quadro: entrando (pelo tipo de transição dele) ou saindo (pelo do próximo).
func _alpha_of(entry: Dictionary) -> float:
	if entry.has("leave_t"):
		var lt: float = entry["leave_t"]
		var tt: float = entry["tt"]
		match int(entry["mode"]):
			CutsceneShot.Transition.CROSS:
				return 1.0 - clampf(lt / tt, 0.0, 1.0)
			CutsceneShot.Transition.BLACK:
				return 1.0 - clampf(lt / (tt * 0.5), 0.0, 1.0)
			_:
				return 1.0 if lt < tt * 0.5 else 0.0
	var shot: CutsceneShot = entry["shot"]
	var t: float = entry["t"]
	var tt_in := maxf(shot.transition_time, 0.01)
	match shot.transition:
		CutsceneShot.Transition.CROSS:
			return clampf(t / tt_in, 0.0, 1.0)
		CutsceneShot.Transition.BLACK:
			return clampf((t - tt_in * 0.5) / (tt_in * 0.5), 0.0, 1.0)
		_:
			return 1.0 if t >= tt_in * 0.5 else 0.0

func _update_text() -> void:
	if _current.is_empty() or (_text_tween != null and _text_tween.is_running()):
		return
	var shot: CutsceneShot = _current["shot"]
	var label := _title if shot.text_centered else _caption
	var typed := (float(_current["t"]) - shot.text_at + _text_boost) * TYPE_SPEED
	label.visible_characters = clampi(int(typed), 0, label.text.length())

func _text_complete() -> bool:
	var shot: CutsceneShot = _current["shot"]
	var label := _title if shot.text_centered else _caption
	return label.visible_characters >= label.text.length()

func _update_flash(delta: float) -> void:
	var white := 0.0
	if not _current.is_empty():
		var shot: CutsceneShot = _current["shot"]
		if shot.transition == CutsceneShot.Transition.WHITE:
			var tt := maxf(shot.transition_time, 0.01)
			var t: float = _current["t"]
			if t < tt:
				white = 1.0 - absf(t - tt * 0.5) / (tt * 0.5)
				_flash.color = Color(1.0, 0.98, 0.92, 0.0)
	_flash_alpha = maxf(_flash_alpha - delta * 1.4, 0.0)
	_flash.color.a = maxf(white, _flash_alpha)

func _update_shake(delta: float) -> void:
	_shake = maxf(_shake - delta * maxf(_shake * 2.5, 6.0), 0.0)
	_stage.position = SCREEN / 2.0 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake

# ------------------------------------------------------------------ fim e pular
func _start_end() -> void:
	if _ending:
		return
	_ending = true
	_end_t = 0.0
	if _text_tween != null:
		_text_tween.kill()
	_text_tween = create_tween()
	_text_tween.tween_property(_caption, "modulate:a", 0.0, TEXT_FADE)
	_text_tween.parallel().tween_property(_title, "modulate:a", 0.0, TEXT_FADE)

func _update_end(delta: float) -> void:
	_end_t += delta
	_black.color.a = clampf(_end_t / maxf(_fade_out, 0.01), 0.0, 1.0)
	if _black.color.a >= 1.0 and not _done:
		_finish()

func _finish() -> void:
	if _done:
		return
	_done = true
	_ending = false
	_black.color.a = 1.0
	set_process(false)
	finished.emit()
	if not return_to_game:
		return
	# a tela some (o fundo preto também) e o jogo aparece por baixo
	for child: Node in _stage.get_children():
		child.queue_free()
	for item: CanvasItem in [_bg, _vignette, _bottom_shade, _grain, _flash, _caption, _title, _skip_label, _skip_bar, _missing_label]:
		item.visible = false
	var tween := create_tween()
	tween.tween_property(_black, "color:a", 0.0, RETURN_FADE)
	tween.tween_callback(_close)

func _close() -> void:
	closed.emit()
	queue_free()

## Pula a cutscene inteira (o mesmo que segurar Esc/Start).
func skip() -> void:
	if not _done:
		_start_end()

func _update_skip(delta: float) -> void:
	_hint_time = maxf(_hint_time - delta, 0.0)
	if Input.is_action_pressed(&"pause") and not _done:
		_skip_hold += delta
		_hint_time = 2.5
		if _skip_hold >= SKIP_HOLD:
			_skip_hold = 0.0
			_fade_out = minf(_fade_out, 0.8)
			skip()
	else:
		_skip_hold = 0.0
	_skip_label.modulate.a = move_toward(_skip_label.modulate.a, 0.75 if _hint_time > 0.0 else 0.0, delta * 3.0)
	_skip_bar.size.x = 170.0 * clampf(_skip_hold / SKIP_HOLD, 0.0, 1.0)
	_skip_bar.position.x = 1122.0 - 170.0

func _input(event: InputEvent) -> void:
	if _done or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey or event is InputEventJoypadButton:
		var pad := event is InputEventJoypadButton
		_skip_label.text = "Segure Start para pular" if pad else "Segure Esc para pular"
		_hint_time = 2.5
	for action: StringName in ADVANCE_ACTIONS:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			advance()
			return
	if InputMap.has_action(&"pause") and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled() # segurar pula; o menu de pausa não abre por baixo

## Completa a frase que está sendo escrita; se já está completa, passa ao próximo quadro.
func advance() -> void:
	if _ending or _current.is_empty() or _since_advance < ADVANCE_GUARD:
		return
	var shot: CutsceneShot = _current["shot"]
	var t: float = _current["t"]
	if not shot.text.is_empty() and not _text_complete():
		_text_boost = shot.text.length() / TYPE_SPEED + maxf(shot.text_at - t, 0.0)
		return
	_since_advance = 0.0
	_next_shot()

## Para testes: índice do quadro atual (-1 antes de começar; data.shots.size() no fim).
func shot_index() -> int:
	return _index

func is_finished() -> bool:
	return _done
