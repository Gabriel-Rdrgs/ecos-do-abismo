extends ValeSheetVisuals
class_name ValeSedentoVisuals

## Visual definitivo do Sedento (folha própria 6x6 `vale_sedento_sheet.png`, tiras ZS1–ZS6).

const SedentoScript := preload("res://scripts/enemy/vale_sedento.gd")
const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
const BASE_TINT := Color.WHITE
const UNPARRYABLE_TINT := Color(1.55, 0.78, 0.35)
const AMBER_COL := Color(1.0, 0.70, 0.25)

var _fx: Node2D
var _fx_rings: Array[Dictionary] = []
var _fx_sparks: Array[Dictionary] = []
var _fx_emit_t: float = 0.0

func _init() -> void:
	windup_sound = &"sedento_warn"
	attack_sound = &"sedento_mordida"

func setup(enemy: EnemyBasic) -> void:
	super.setup(enemy)
	sprite.modulate = BASE_TINT
	_fx = Node2D.new()
	_fx.name = "SedentoFX"
	_fx.top_level = true
	_fx.z_index = 4
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	if enemy != null and enemy.has_signal("healed"):
		enemy.connect("healed", _on_healed)

func _process(delta: float) -> void:
	super._process(delta)
	if _enemy != null and _fx != null:
		if _enemy.ai_state == EnemyBasic.AiState.RECOVER and bool(_enemy.get("is_licking")):
			_fx_emit_t += delta
			if _fx_emit_t >= 0.14:
				_fx_emit_t = 0.0
				_spawn_sparks(_enemy.global_position + Vector2(0, 14), 3, AMBER_COL, 35.0, 85.0)
		elif _enemy.ai_state == EnemyBasic.AiState.ATTACK:
			var move: int = int(_enemy.get("move"))
			if move == SedentoScript.Move.POUNCE or move == SedentoScript.Move.SNIFF:
				_fx_emit_t += delta
				if _fx_emit_t >= 0.045:
					_fx_emit_t = 0.0
					_spawn_sparks(_enemy.global_position + Vector2(0, -10), 2, Color(1.0, 0.56, 0.22), 50.0, 110.0)
	_tick_fx(delta)

func _animations() -> Dictionary:
	return {
		&"idle": [[0, 5], 1.6, true],
		&"walk": [[0, 1, 2, 3, 4, 5], 0.85, true],
		&"windup": [[6], 0.5],
		&"attack": [[7], 0.16],
		&"growl": [[8, 9], 0.25, true],
		&"windup2": [[10], 0.25],
		&"attack2": [[11], 0.16],
		&"pounce_warn": [[12, 13], 0.6],
		&"pounce": [[14], 0.45],
		&"recover": [[15, 5], 0.9],
		&"lick": [[18, 19, 20, 19], 0.7, true],
		&"hurt": [[24], 0.2],
		&"stun": [[25], 0.3],
		&"stun_loop": [[26, 27], 0.8, true],
		&"mercy_fall": [[25, 26, 27], 0.6],
		&"mercy_getup": [[26, 25, 5], 0.6],
		&"death": [[30, 31, 32, 33], 1.0],
	}

func _on_ai_state_changed(state: EnemyBasic.AiState) -> void:
	if _enemy == null:
		return
	sprite.modulate = BASE_TINT
	var move: int = int(_enemy.get("move"))
	match state:
		EnemyBasic.AiState.PATROL:
			animation_player.play(&"idle")
		EnemyBasic.AiState.CHASE:
			animation_player.play(&"walk")
		EnemyBasic.AiState.WINDUP:
			if bool(_enemy.call("is_unparryable_windup")):
				sprite.modulate = UNPARRYABLE_TINT
				animation_player.play(&"pounce_warn")
				var snd := &"sedento_farejar_warn" if move == SedentoScript.Move.SNIFF else &"sedento_bote_warn"
				AudioManager.play(snd, _enemy.global_position)
				AudioManager.play(&"unparryable", _enemy.global_position)
				_spawn_ring(_enemy.global_position + Vector2(0, -14), 56.0, 12.0, 0.36, Color(1.0, 0.52, 0.18, 0.85))
				_spawn_sparks(_enemy.global_position + Vector2(0, -14), 6, AMBER_COL, 60.0, 130.0)
			else:
				animation_player.play(&"windup2" if int(_enemy.get("bite_step")) == 1 else &"windup")
				AudioManager.play(windup_sound, _enemy.global_position)
		EnemyBasic.AiState.ATTACK:
			if move == SedentoScript.Move.POUNCE or move == SedentoScript.Move.SNIFF:
				animation_player.play(&"pounce")
				AudioManager.play(&"sedento_bote", _enemy.global_position)
				_spawn_ring(_enemy.global_position + Vector2(0, 6), 16.0, 74.0, 0.30, Color(1.0, 0.58, 0.22, 0.85))
				_spawn_sparks(_enemy.global_position + Vector2(0, 4), 10, Color(1.0, 0.65, 0.26), 95.0, 210.0)
			else:
				var is_second := int(_enemy.get("bite_step")) == 1
				animation_player.play(&"attack2" if is_second else &"attack")
				AudioManager.play(attack_sound, _enemy.global_position)
				if is_second:
					_spawn_sparks(_enemy.global_position + Vector2(_enemy.facing * 26.0, -8.0), 7, AMBER_COL, 80.0, 165.0)
		EnemyBasic.AiState.RECOVER:
			if bool(_enemy.get("is_holding")):
				animation_player.play(&"growl")
			elif bool(_enemy.get("is_licking")):
				animation_player.play(&"lick")
				AudioManager.play(&"sedento_lamber", _enemy.global_position)
			else:
				animation_player.play(&"recover")
		_:
			super._on_ai_state_changed(state)

func _on_healed(_amount: int) -> void:
	sprite.modulate = Color(1.8, 1.15, 0.45)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", BASE_TINT, 0.35)
	if _enemy != null:
		_spawn_ring(_enemy.global_position + Vector2(0, -10), 14.0, 68.0, 0.36, Color(1.0, 0.78, 0.30, 0.88))
		_spawn_sparks(_enemy.global_position + Vector2(0, -6), 10, Color(1.0, 0.84, 0.38), 65.0, 150.0)

func _spawn_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color) -> void:
	_fx_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "rot": randf() * TAU})

func _spawn_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for _i in count:
		var ang := randf_range(-PI, 0.15)
		var spd := randf_range(spd_min, spd_max)
		_fx_sparks.append({
			"pos": pos + Vector2(randf_range(-10.0, 10.0), randf_range(-6.0, 6.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"t": 0.0, "dur": randf_range(0.24, 0.48),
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
			s["vel"] += Vector2(0.0, 160.0) * delta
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
		_fx.draw_set_transform(r["pos"], float(r["rot"]) + k * 0.55, Vector2.ONE)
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
