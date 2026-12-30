extends Node2D
class_name ValeEcoColossoVisuals

## Visual do Eco de Colosso (vale_eco_colosso_sheet.png, 5 colunas). Só escuta os sinais dele.
## Fluidez 60 FPS com texturas pintadas: FrameBlend suave, respiração monumental, onda pintada convergente
## no aviso, onda achatada + fagulhas pintadas no impacto e partículas etéreas subindo continuamente.

const DANGER := Color(1.0, 0.5, 0.18)
const ECO_COL := Color(0.58, 0.94, 0.95)
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")
const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _enemy: ValeEcoColosso
var _glint: Sprite2D
var _time: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0
var _blend_sprite: Sprite2D
var _blend_alpha: float = 0.0
var _last_frame: int = -1
var _fx_layer: Node2D
var _rings: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _mote_cd: float = 0.0
var _rng := RandomNumberGenerator.new()

func setup(enemy: ValeEcoColosso) -> void:
	_enemy = enemy
	_rng.randomize()
	_base_scale = sprite.scale
	StunAnimation.replace_all(animation_player, {
		&"walk": [[0, 1, 2, 3], 4.0, true], # o gesto (o nome é o da cena do Oco)
		&"warn": [[5, 6], 0.45],
		&"fall": [[7, 8], 0.2],
		&"rest": [[8], 0.5],
		&"stun": [[10, 11], 0.35],
		&"stun_loop": [[12, 13], 1.0, true],
		&"mercy_fall": [[10, 11, 12], 0.6],
		&"mercy_getup": [[13, 2, 1], 0.6],
		&"death": [[15, 15, 16, 17, 18, 19], 2.4],
	})
	_blend_sprite = Sprite2D.new()
	_blend_sprite.name = "FrameBlend"
	_blend_sprite.texture = sprite.texture
	_blend_sprite.hframes = sprite.hframes
	_blend_sprite.vframes = sprite.vframes
	_blend_sprite.centered = sprite.centered
	_blend_sprite.offset = sprite.offset
	_blend_sprite.position = sprite.position
	_blend_sprite.scale = sprite.scale
	_blend_sprite.z_index = sprite.z_index + 1
	_blend_sprite.visible = false
	add_child(_blend_sprite)
	_fx_layer = Node2D.new()
	_fx_layer.name = "FluidFX"
	_fx_layer.z_index = 3
	_fx_layer.draw.connect(_draw_fx)
	add_child(_fx_layer)
	_glint = Sprite2D.new()
	_glint.texture = GLINT_TEX
	_glint.visible = false
	_glint.position = Vector2(-10.0, -84.0) # o punho erguido
	add_child(_glint)
	enemy.state_changed.connect(_on_state_changed)
	enemy.stunned.connect(func() -> void:
		animation_player.play(StunAnimation.STUN)
		animation_player.queue(StunAnimation.STUN_LOOP))
	enemy.stun_ended.connect(_refresh)
	enemy.mercy_started.connect(func() -> void: animation_player.play(StunAnimation.STUN_LOOP))
	enemy.mercy_hit.connect(func() -> void:
		if not _enemy.is_dead:
			animation_player.play(&"mercy_fall"))
	enemy.getting_up.connect(func() -> void: animation_player.play(&"mercy_getup"))
	enemy.got_up.connect(_refresh)
	enemy.died.connect(func() -> void: animation_player.play(&"death"))
	_refresh()
	_last_frame = sprite.frame

func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "sy": sy})

func _emit_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_sparks.append({"pos": pos, "vel": Vector2(cos(ang), sin(ang)) * spd, "sz": _rng.randf_range(2.6, 5.2), "t": 0.0, "dur": _rng.randf_range(0.28, 0.54), "col": col})

func _process(delta: float) -> void:
	_time += delta
	var warning := _enemy != null and _enemy.state == ValeEcoColosso.State.WARN and not _enemy.is_dead
	_glint.visible = warning
	if warning:
		var k := absf(sin(_time * 9.0))
		_glint.scale = Vector2.ONE * (0.2 + 0.14 * k)
		_glint.modulate = Color(DANGER, 0.45 + 0.5 * k)
	if _blend_sprite != null and _enemy != null:
		if _last_frame >= 0 and sprite.frame != _last_frame and not _enemy.is_dead:
			_blend_sprite.frame = _last_frame
			_blend_sprite.position = sprite.position
			_blend_sprite.scale = sprite.scale
			_blend_alpha = 0.34
			_blend_sprite.visible = true
		_last_frame = sprite.frame
		if _blend_alpha > 0.0:
			_blend_alpha = maxf(_blend_alpha - delta * 4.8, 0.0)
			_blend_sprite.modulate = Color(0.85, 0.98, 1.0, _blend_alpha * sprite.self_modulate.a)
			if _blend_alpha <= 0.01:
				_blend_sprite.visible = false
	if _enemy != null and not _enemy.is_dead: # luz gasta: oscila de leve + respiração monumental
		sprite.self_modulate.a = 0.86 + 0.06 * sin(_time * 1.7)
		_sx = lerpf(_sx, 1.0, minf(delta * 8.0, 1.0))
		_sy = lerpf(_sy, 1.0, minf(delta * 8.0, 1.0))
		var b := sin(_time * 1.6) * 0.018
		sprite.scale = Vector2(_base_scale.x * _sx * (1.0 - b * 0.55), _base_scale.y * _sy * (1.0 + b))
		_mote_cd -= delta
		if _mote_cd <= 0.0:
			_mote_cd = 0.18
			_emit_sparks(Vector2(_rng.randf_range(-28.0, 28.0), _rng.randf_range(-90.0, -14.0)), 1, ECO_COL, 14.0, 36.0)
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i]["t"] = float(_rings[i]["t"]) + delta
		if float(_rings[i]["t"]) >= float(_rings[i]["dur"]):
			_rings.remove_at(i)
	for i in range(_sparks.size() - 1, -1, -1):
		var s := _sparks[i]
		s["t"] = float(s["t"]) + delta
		if float(s["t"]) >= float(s["dur"]):
			_sparks.remove_at(i)
			continue
		var v: Vector2 = s["vel"]
		v *= maxf(1.0 - delta * 3.4, 0.0)
		v.y -= 28.0 * delta
		s["vel"] = v
		s["pos"] = (s["pos"] as Vector2) + v * delta
	if _fx_layer != null:
		_fx_layer.queue_redraw()

func _draw_fx() -> void:
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		_fx_layer.draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2(1.0, float(r["sy"])))
		_fx_layer.draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.86))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in _sparks:
		var u := clampf(float(s["t"]) / maxf(float(s["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var sz := float(s["sz"]) * 5.0 * (1.0 - 0.45 * u)
		_fx_layer.draw_set_transform(pos, vel.angle() + PI * 0.5, Vector2(0.85, 1.25))
		_fx_layer.draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, (1.0 - u) * 0.9))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _refresh() -> void:
	_on_state_changed(_enemy.state)

func _on_state_changed(state: ValeEcoColosso.State) -> void:
	match state:
		ValeEcoColosso.State.GESTURE, ValeEcoColosso.State.PAUSE:
			if animation_player.current_animation != "walk":
				animation_player.play(&"walk", 0.0)
		ValeEcoColosso.State.WARN:
			_time = 0.0
			_sx = 0.92
			_sy = 1.1
			_emit_ring(Vector2(-10.0, -84.0), 62.0, 14.0, 0.42, DANGER)
			animation_player.play(&"warn")
			AudioManager.play(&"eco_colosso_warn", _enemy.global_position)
		ValeEcoColosso.State.FALL:
			_sx = 1.2
			_sy = 0.82
			_emit_ring(Vector2(34.0, -6.0), 18.0, 145.0, 0.42, DANGER, 0.28)
			_emit_sparks(Vector2(34.0, -10.0), 14, DANGER, 90.0, 230.0)
			animation_player.play(&"fall")
		ValeEcoColosso.State.REST:
			animation_player.play(&"rest")
