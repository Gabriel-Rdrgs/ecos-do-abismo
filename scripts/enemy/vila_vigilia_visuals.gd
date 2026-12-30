extends Node2D
class_name VilaVigiliaVisuals

## Visual da Última Vigília: quadros da folha vila_vigilia_sheet.png (tools/levels/vila/process_enemy_art.py).
## Só escuta sinais do VilaVigilia; não decide nada de jogo.
## Fluidez 60 FPS: frame-blending sutil, respiração/inclinação orgânica, rastros nos cortes,
## ondas de brasa na lanterna/ignição e faíscas contínuas quando a lâmina está acesa.

enum Row { COSTAS, VIRA, WALK, WINDUP, HOLD, ATTACK, RECOVER, LANTERNA_AVISO, LANTERNA, ACENDE,
	FOGO_WALK, FOGO_WINDUP, FOGO_ATTACK, HURT, STUN, MERCY_FALL, DEATH }

## Segundos de cada quadro da morte: ajoelha, pousa a lanterna, vira cinza, desaba... e a luz apaga por último.
const DEATH_TIMES: Array[float] = [0.45, 0.55, 0.6, 1.4, 1.2]
const RAISE_TIME := 0.3
const UNPARRYABLE_TINT := Color(1.9, 1.15, 0.55)
const LIGHT_ENERGY := 0.35

@onready var sprite: Sprite2D = $Sprite2D
@onready var lantern: PointLight2D = $Lantern

var _enemy: VilaVigilia
var _frames: Array[int] = [0]
var _times: Array[float] = [1.0]
var _loop: bool = true
var _index: int = 0
var _left: float = 1.0
var _hurt_left: float = 0.0
var _tint_tween: Tween

var _fluid_time: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0
var _blend_sprite: Sprite2D
var _blend_alpha: float = 0.0
var _last_frame: int = -1
var _fx_layer: Node2D
var _rings: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _spark_cd: float = 0.0
var _rng := RandomNumberGenerator.new()

func setup(enemy: VilaVigilia) -> void:
	_enemy = enemy
	_rng.randomize()
	_base_scale = sprite.scale
	_blend_sprite = Sprite2D.new()
	_blend_sprite.name = "FrameBlend"
	_blend_sprite.texture = sprite.texture
	_blend_sprite.hframes = sprite.hframes
	_blend_sprite.vframes = sprite.vframes
	_blend_sprite.centered = sprite.centered
	_blend_sprite.offset = sprite.offset
	_blend_sprite.position = sprite.position
	_blend_sprite.scale = sprite.scale
	_blend_sprite.z_index = sprite.z_index - 1
	_blend_sprite.visible = false
	add_child(_blend_sprite)
	_fx_layer = Node2D.new()
	_fx_layer.name = "FluidFX"
	_fx_layer.z_index = 3
	_fx_layer.draw.connect(_draw_fx)
	add_child(_fx_layer)
	enemy.ai_state_changed.connect(_on_ai_state_changed)
	enemy.health_changed.connect(_on_health_changed)
	enemy.stunned.connect(_on_stunned)
	enemy.stun_ended.connect(_on_back)
	enemy.mercy_hit.connect(_on_mercy_hit)
	enemy.getting_up.connect(_on_getting_up)
	enemy.got_up.connect(_on_back)
	enemy.died.connect(_on_died)
	_on_ai_state_changed(enemy.ai_state)
	_last_frame = sprite.frame

## Toca as colunas `cols` da linha `row`, `seconds` no total. Sem laço, para no último quadro.
func _play(row: Row, cols: Array, seconds: float, loop: bool = false) -> void:
	_frames.clear()
	_times.clear()
	for c: int in cols:
		_frames.append(row * 6 + c)
		_times.append(maxf(seconds, 0.05) / cols.size())
	_restart(loop)

func _then(row: Row, col: int, seconds: float) -> void:
	_frames.append(row * 6 + col)
	_times.append(seconds)

func _restart(loop: bool) -> void:
	_loop = loop
	_index = 0
	_left = _times[0]
	sprite.frame = _frames[0]

func _on_ai_state_changed(state: VilaVigilia.AiState) -> void:
	var lit := _enemy.is_lit
	match state:
		VilaVigilia.AiState.WATCH:
			_play(Row.COSTAS, [0, 1], 1.8, true)
		VilaVigilia.AiState.TURN:
			_play(Row.VIRA, [0, 1, 2], _enemy.turn_time)
			_sound(&"vigilia_voz")
		VilaVigilia.AiState.WALK:
			_play(Row.FOGO_WALK if lit else Row.WALK, [0, 1, 2, 3, 4, 5], 0.7 if lit else 0.9, true)
		VilaVigilia.AiState.CUT_WINDUP:
			_sx = 0.92
			_sy = 1.08
			_play(Row.FOGO_WINDUP if lit else Row.WINDUP, [0, 1, 2], RAISE_TIME)
			_sound(&"vigilia_windup")
		VilaVigilia.AiState.CUT:
			_sx = 1.18
			_sy = 0.86
			_spawn_ghost(Color(1.0, 0.74, 0.42, 0.36) if lit else Color(0.84, 0.94, 1.0, 0.34))
			_emit_sparks(Vector2(36.0, -34.0), 10 if lit else 6, Color(1.0, 0.62, 0.22) if lit else Color(0.8, 0.94, 1.0), 75.0, 185.0)
			_play(Row.FOGO_ATTACK if lit else Row.ATTACK, [0, 1, 2], _enemy.cut_active)
			_sound(&"vigilia_fogo_corte" if lit else &"vigilia_attack")
		VilaVigilia.AiState.LANTERN_WINDUP:
			_sx = 0.9
			_sy = 1.12
			_emit_ring(Vector2(22.0, -52.0), 46.0, 10.0, _enemy.lantern_windup * 0.8, Color(1.0, 0.62, 0.22), 2.6)
			_play(Row.LANTERNA_AVISO, [0, 1, 2], _enemy.lantern_windup * 0.6)
			_sound(&"vigilia_lanterna_warn")
			_warn()
		VilaVigilia.AiState.LANTERN:
			_sx = 1.2
			_sy = 0.82
			_emit_ring(Vector2(30.0, -4.0), 12.0, 105.0, 0.38, Color(1.0, 0.56, 0.18), 4.0, 0.28)
			_emit_sparks(Vector2(30.0, -8.0), 14, Color(1.0, 0.68, 0.26), 85.0, 220.0)
			_play(Row.LANTERNA, [0], 0.05)
			_then(Row.LANTERNA, 1, 0.3)
			_then(Row.LANTERNA, 2, 0.4)
			_sound(&"vigilia_lanterna_slam")
		VilaVigilia.AiState.IGNITE:
			_sx = 0.88
			_sy = 1.14
			_emit_ring(Vector2(14.0, -44.0), 14.0, 120.0, 0.52, Color(1.0, 0.58, 0.18), 4.2)
			_emit_sparks(Vector2(14.0, -44.0), 18, Color(1.0, 0.72, 0.3), 90.0, 230.0)
			_play(Row.ACENDE, [0, 1, 2, 3], _enemy.ignite_time)
			_sound(&"vigilia_acende")
		VilaVigilia.AiState.RECOVER:
			if lit: # não há tira de recuperar com fogo: fica no fim do golpe e volta à postura
				_play(Row.FOGO_ATTACK, [2], _enemy.recover_time * 0.6)
				_then(Row.FOGO_WALK, 2, 1.0)
			else:
				_play(Row.RECOVER, [0, 1], _enemy.recover_time)

## Golpe que não se apara: pisca laranja, como nos chefes.
func _warn() -> void:
	AudioManager.play(&"unparryable", _enemy.global_position)
	if _tint_tween != null:
		_tint_tween.kill()
	_tint_tween = create_tween()
	for i in 2:
		_tint_tween.tween_property(sprite, "modulate", UNPARRYABLE_TINT, 0.1)
		_tint_tween.tween_property(sprite, "modulate", Color.WHITE, 0.14)

func _on_health_changed(current: int, _maximum: int) -> void:
	if current > 0:
		_hurt_left = 0.22

func _on_stunned() -> void:
	_play(Row.STUN, [0, 1], 0.3)
	_then(Row.STUN, 2, 0.35)
	_then(Row.STUN, 3, 0.35)

func _on_mercy_hit() -> void:
	if not _enemy.is_dead: # morrendo, a queda dele é outra
		_play(Row.MERCY_FALL, [0, 1, 2, 3, 4], 0.6)

func _on_getting_up() -> void: # a mesma queda, de trás para a frente
	_play(Row.MERCY_FALL, [4, 3, 2, 0], _enemy.getup_time)

func _on_back() -> void:
	_on_ai_state_changed(_enemy.ai_state)

func _on_died() -> void:
	if _tint_tween != null:
		_tint_tween.kill()
	sprite.modulate = Color.WHITE
	_play(Row.DEATH, [0, 1, 2, 3, 4], 1.0)
	_times.assign(DEATH_TIMES)
	_left = _times[0]
	var total := 0.0
	for t in DEATH_TIMES:
		total += t
	var tween := create_tween()
	tween.tween_interval(total)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.8)

func _sound(id: StringName) -> void:
	AudioManager.play(id, _enemy.global_position)

func _spawn_ghost(tint_col: Color) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null or sprite.texture == null:
		return
	var g := Sprite2D.new()
	g.texture = sprite.texture
	g.hframes = sprite.hframes
	g.vframes = sprite.vframes
	g.frame = sprite.frame
	g.centered = sprite.centered
	g.offset = sprite.offset
	g.global_position = sprite.global_position
	g.global_rotation = sprite.global_rotation
	g.scale = sprite.global_scale
	g.z_index = z_index - 1
	g.modulate = tint_col
	scene.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(g.queue_free)

func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, w: float = 3.0, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "w": w, "sy": sy})

func _emit_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_sparks.append({"pos": pos, "vel": Vector2(cos(ang), sin(ang)) * spd, "sz": _rng.randf_range(2.0, 4.4), "t": 0.0, "dur": _rng.randf_range(0.24, 0.44), "col": col})

func _process(delta: float) -> void:
	if _enemy == null:
		return
	_fluid_time += delta
	_left -= delta
	while _left <= 0.0:
		if _index + 1 < _frames.size():
			_index += 1
		elif _loop:
			_index = 0
		else:
			_left = INF
			break
		_left += _times[_index]
	var frame := _frames[_index]
	_hurt_left = maxf(_hurt_left - delta, 0.0)
	if _hurt_left > 0.0 and _flinches():
		frame = Row.HURT * 6 + (0 if _hurt_left > 0.1 else 1)
	if _blend_sprite != null and _last_frame >= 0 and frame != _last_frame and not _enemy.is_dead:
		_blend_sprite.frame = _last_frame
		_blend_sprite.position = sprite.position
		_blend_sprite.rotation = sprite.rotation
		_blend_sprite.scale = sprite.scale
		_blend_alpha = 0.32
		_blend_sprite.visible = true
	_last_frame = frame
	sprite.frame = frame
	if _blend_sprite != null and _blend_alpha > 0.0:
		_blend_alpha = maxf(_blend_alpha - delta * 5.2, 0.0)
		_blend_sprite.modulate = Color(1.0, 0.92, 0.82, _blend_alpha * sprite.modulate.a)
		if _blend_alpha <= 0.01:
			_blend_sprite.visible = false

	var out := _enemy.is_dead and frame == Row.DEATH * 6 + 4
	lantern.energy = move_toward(lantern.energy, 0.0 if out else LIGHT_ENERGY, delta * 2.0)

	if not _enemy.is_dead:
		var target_rot := 0.0
		if not _enemy.is_stunned and not _enemy.in_mercy:
			match _enemy.ai_state:
				VilaVigilia.AiState.WALK:
					target_rot = clampf(_enemy.velocity.x * float(_enemy.facing_direction) * 0.0005, -0.08, 0.10)
				VilaVigilia.AiState.CUT_WINDUP, VilaVigilia.AiState.LANTERN_WINDUP:
					target_rot = -0.09
				VilaVigilia.AiState.CUT, VilaVigilia.AiState.LANTERN:
					target_rot = 0.11
		sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 12.0, 1.0))
		_sx = lerpf(_sx, 1.0, minf(delta * 10.0, 1.0))
		_sy = lerpf(_sy, 1.0, minf(delta * 10.0, 1.0))
		var b := sin(_fluid_time * (2.8 if _enemy.is_lit else 2.0)) * 0.015
		sprite.scale = Vector2(_base_scale.x * _sx * (1.0 - b * 0.55), _base_scale.y * _sy * (1.0 + b))
		if _enemy.is_lit:
			_spark_cd -= delta
			if _spark_cd <= 0.0:
				_spark_cd = 0.11
				_emit_sparks(Vector2(_rng.randf_range(-10.0, 26.0), _rng.randf_range(-62.0, -18.0)), 1, Color(1.0, 0.65, 0.24), 18.0, 52.0)
	else:
		sprite.rotation = lerpf(sprite.rotation, 0.0, minf(delta * 8.0, 1.0))
		sprite.scale = sprite.scale.lerp(_base_scale, minf(delta * 8.0, 1.0))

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
		v *= maxf(1.0 - delta * 3.5, 0.0)
		v.y -= 35.0 * delta # brasas sobem devagar
		s["vel"] = v
		s["pos"] = (s["pos"] as Vector2) + v * delta
	if _fx_layer != null:
		_fx_layer.queue_redraw()

const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")

func _draw_fx() -> void:
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		_fx_layer.draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2(1.0, float(r["sy"])))
		_fx_layer.draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.84))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in _sparks:
		var u := clampf(float(s["t"]) / maxf(float(s["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var sz := float(s["sz"]) * 5.0 * (1.0 - 0.45 * u)
		var ang := vel.angle() + PI * 0.5
		_fx_layer.draw_set_transform(pos, ang, Vector2(0.85, 1.25))
		_fx_layer.draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, (1.0 - u) * 0.9))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Só mostra o tranco andando ou de vigia sem fogo na lâmina: o aviso de um golpe nunca some da tela.
func _flinches() -> bool:
	return not (_enemy.is_dead or _enemy.is_stunned or _enemy.in_mercy or _enemy.is_knocked_down or _enemy.is_lit) \
		and _enemy.ai_state in [VilaVigilia.AiState.WALK, VilaVigilia.AiState.RECOVER]
