extends Node2D
class_name CassiaVisuals

## Visual 60 FPS pintado da Cássia (4 poses em cassia_sheet.png):
## Frame 0 = guarda, Frame 1 = estocada, Frame 2 = mergulho aéreo, Frame 3 = embainhar.
## Inclui FrameBlend frontal, respiração orgânica, rastros translúcidos e ondas/faíscas pintadas.

const CassiaScript := preload("res://scripts/enemy/cassia_boss.gd")
const SHEET: Texture2D = preload("res://assets/sprites/enemy/cassia_sheet.png")
const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
const BASE_SCALE := Vector2(0.42, 0.42)
const TEAL := Color(0.45, 0.96, 0.95)
const DANGER := Color(1.0, 0.54, 0.18)

var _boss: EnemyBase
var _sprite: Sprite2D
var _blend: Sprite2D
var _fx: Node2D
var _time: float = 0.0
var _ghost_t: float = 0.0
var _prev_frame: int = 0
var _blend_a: float = 0.0
var _fx_rings: Array[Dictionary] = []
var _fx_sparks: Array[Dictionary] = []

func setup(boss: EnemyBase) -> void:
	_boss = boss
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = SHEET
	_sprite.hframes = 4
	_sprite.vframes = 1
	_sprite.frame = 0
	_sprite.scale = BASE_SCALE
	_sprite.offset = Vector2(0, -118)
	add_child(_sprite)

	_blend = Sprite2D.new()
	_blend.name = "FrameBlend"
	_blend.texture = SHEET
	_blend.hframes = 4
	_blend.vframes = 1
	_blend.scale = BASE_SCALE
	_blend.offset = _sprite.offset
	_blend.z_index = 1
	_blend.visible = false
	add_child(_blend)

	_fx = Node2D.new()
	_fx.name = "CassiaFX"
	_fx.top_level = true
	_fx.z_index = 4
	_fx.draw.connect(_draw_fx)
	add_child(_fx)

	boss.connect(&"ai_state_changed", _on_state_changed)
	boss.connect(&"dive_landed", _on_dive_landed)
	_on_state_changed(int(boss.get("ai_state")))

func _set_frame(f: int) -> void:
	if _sprite == null or f == _sprite.frame:
		return
	_prev_frame = _sprite.frame
	_sprite.frame = f
	if _blend != null:
		_blend.frame = _prev_frame
		_blend_a = 0.55
		_blend.visible = true

func _on_state_changed(state: int) -> void:
	if _boss == null:
		return
	var p := _boss.global_position + Vector2(0, -28.0)
	match state:
		CassiaScript.AiState.DORMANT, CassiaScript.AiState.CHASE, CassiaScript.AiState.RECOVER:
			_set_frame(0)
			_sprite.modulate = Color.WHITE
		CassiaScript.AiState.THRUST_WINDUP:
			_set_frame(1)
			_sprite.modulate = Color(0.85, 1.15, 1.18)
			_spawn_ring(p, 58.0, 12.0, 0.36, Color(TEAL, 0.85))
			_spawn_sparks(p, 6, TEAL, 55.0, 130.0)
		CassiaScript.AiState.THRUST:
			_set_frame(1)
			_sprite.modulate = Color.WHITE
			_spawn_sparks(p, 10, TEAL, 110.0, 240.0)
		CassiaScript.AiState.SLASH_WINDUP:
			_set_frame(1)
			_sprite.modulate = Color(0.90, 1.12, 1.15)
			_spawn_ring(p, 44.0, 10.0, 0.28, Color(TEAL, 0.78))
		CassiaScript.AiState.SLASH:
			_set_frame(1)
			_sprite.modulate = Color.WHITE
			_spawn_sparks(p + Vector2(_boss.facing_direction * 26.0, 0), 8, TEAL, 90.0, 195.0)
		CassiaScript.AiState.DIVE_JUMP:
			_set_frame(2)
			_sprite.modulate = Color.WHITE
			_spawn_sparks(p + Vector2(0, 24), 6, TEAL, 60.0, 140.0)
		CassiaScript.AiState.DIVE_HOLD:
			_set_frame(2)
			_sprite.modulate = Color(1.35, 0.86, 0.52)
			_spawn_ring(p, 66.0, 14.0, 0.34, Color(DANGER, 0.90))
			_spawn_sparks(p, 8, DANGER, 65.0, 145.0)
		CassiaScript.AiState.DIVE:
			_set_frame(2)
			_sprite.modulate = Color(1.15, 0.92, 0.78)
		CassiaScript.AiState.BACKSTEP:
			_set_frame(2)
			_sprite.modulate = Color.WHITE
		CassiaScript.AiState.PARRIED:
			_set_frame(0)
			_sprite.modulate = Color(1.5, 1.5, 1.5)
			_spawn_ring(p, 14.0, 74.0, 0.30, Color(TEAL, 0.90))
		CassiaScript.AiState.YIELD:
			_set_frame(3)
			_sprite.modulate = Color.WHITE
			_spawn_ring(p, 16.0, 110.0, 0.52, Color(TEAL, 0.88))
			_spawn_sparks(p, 16, TEAL, 75.0, 210.0)

func _on_dive_landed(at: Vector2) -> void:
	_spawn_ring(at + Vector2(0, -4.0), 18.0, 92.0, 0.34, Color(DANGER, 0.88))
	_spawn_sparks(at + Vector2(0, -6.0), 12, DANGER, 95.0, 230.0)

func _process(delta: float) -> void:
	_time += delta
	if _boss == null or _sprite == null:
		return
	var b := sin(_time * 2.6) * 0.018
	_sprite.scale = Vector2(BASE_SCALE.x * (1.0 - b * 0.5), BASE_SCALE.y * (1.0 + b))
	_sprite.rotation = lerpf(_sprite.rotation, clampf(_boss.velocity.x * 0.00025 * _boss.facing_direction, -0.14, 0.14), minf(delta * 12.0, 1.0))

	if _blend != null and _blend.visible:
		_blend_a = maxf(_blend_a - delta * 6.5, 0.0)
		_blend.modulate.a = _blend_a
		_blend.scale = _sprite.scale
		_blend.rotation = _sprite.rotation
		if _blend_a <= 0.01:
			_blend.visible = false

	# Rastros translúcidos nos golpes rápidos
	var st: int = int(_boss.get("ai_state"))
	if st in [CassiaScript.AiState.THRUST, CassiaScript.AiState.DIVE, CassiaScript.AiState.BACKSTEP, CassiaScript.AiState.SLASH]:
		_ghost_t += delta
		if _ghost_t >= 0.042:
			_ghost_t = 0.0
			_spawn_ghost()
	_tick_fx(delta)

func _spawn_ghost() -> void:
	var parent: Node = _boss.get_parent()
	if parent == null:
		return
	var g := Sprite2D.new()
	g.texture = SHEET
	g.hframes = 4
	g.vframes = 1
	g.frame = _sprite.frame
	g.offset = _sprite.offset
	g.scale = Vector2(_sprite.scale.x * _boss.facing_direction, _sprite.scale.y)
	g.global_position = _boss.global_position
	g.modulate = Color(DANGER if bool(_boss.call("is_unparryable")) else TEAL, 0.42)
	g.z_index = _boss.z_index - 1
	parent.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.22)
	tw.tween_callback(g.queue_free)

func _spawn_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color) -> void:
	_fx_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "rot": randf() * TAU})

func _spawn_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for _i in count:
		var ang := randf_range(-PI, PI)
		var spd := randf_range(spd_min, spd_max)
		_fx_sparks.append({
			"pos": pos + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"t": 0.0, "dur": randf_range(0.22, 0.44),
			"size": randf_range(6.0, 12.0), "col": col,
		})

func _tick_fx(delta: float) -> void:
	if _fx == null:
		return
	var alive := false
	for i in range(_fx_rings.size() - 1, -1, -1):
		_fx_rings[i]["t"] += delta
		if _fx_rings[i]["t"] >= _fx_rings[i]["dur"]:
			_fx_rings.remove_at(i)
		else:
			alive = true
	for i in range(_fx_sparks.size() - 1, -1, -1):
		var s: Dictionary = _fx_sparks[i]
		s["t"] += delta
		if s["t"] >= s["dur"]:
			_fx_sparks.remove_at(i)
		else:
			s["vel"] += Vector2(0.0, 150.0) * delta
			s["pos"] += s["vel"] * delta
			alive = true
	if alive or not _fx_rings.is_empty() or not _fx_sparks.is_empty():
		_fx.queue_redraw()

func _draw_fx() -> void:
	for r: Dictionary in _fx_rings:
		var k: float = clampf(float(r["t"]) / float(r["dur"]), 0.0, 1.0)
		var ease_k := 1.0 - pow(1.0 - k, 2.2)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ease_k)
		var col: Color = r["col"]
		col.a *= (1.0 - k)
		_fx.draw_set_transform(r["pos"], float(r["rot"]) + k * 0.6, Vector2.ONE)
		_fx.draw_texture_rect(TEX_RING, Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, col)
	_fx.draw_set_transform(Vector2.ZERO)
	for s: Dictionary in _fx_sparks:
		var k: float = clampf(float(s["t"]) / float(s["dur"]), 0.0, 1.0)
		var col: Color = s["col"]
		col.a *= (1.0 - k)
		var sz: float = float(s["size"]) * (1.0 - 0.35 * k)
		_fx.draw_set_transform(s["pos"], (s["vel"] as Vector2).angle(), Vector2.ONE)
		_fx.draw_texture_rect(TEX_SPARK, Rect2(-sz * 1.3, -sz * 0.65, sz * 2.6, sz * 1.3), false, col)
	_fx.draw_set_transform(Vector2.ZERO)
