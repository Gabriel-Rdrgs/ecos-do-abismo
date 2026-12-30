extends CavernasVisuals
class_name CavernasCristalVivoVisuals

## Cristal Vivo com a arte do dev + animações fluidas procedurais:
## - Corpo (inteiro, rachado na fase 2, quebrado na morte) com respiração ancorada no chão, despertar
##   luminoso, pulso de invocação, compressão nos espinhos, recuo no feixe e transição dramática de fase.
## - Núcleo: transição fluida entre fechado/aberto/atordoado (crossfade + rotação de abertura + pop
##   elástico + anéis de choque + aviso visual nos últimos 0,55 s antes de fechar + reação ao levar dano).
## - Fluxo de energia: fagulhas teal voam em arco do Reflexo estilhaçado até o núcleo ao abrir, e saem do
##   núcleo ao invocar um novo Reflexo.
## Encaixe da arte em CavernasCristalVivoArt (gerado por tools/levels/cavernas/processar_cristal_vivo.py).

const S := CavernasCristalVivo.AiState
const A := preload("res://scripts/enemy/cavernas_cristal_vivo_art.gd")
const TEX_GLINT: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

var _body: Dictionary = {}
var _core: Dictionary = {}

# Progresso fluido de estados (0..1)
var _wake_t: float = 0.0
var _core_open_t: float = 0.0
var _core_rot: float = 0.0
var _core_spin_vel: float = 0.0
var _core_scale_x: float = 1.0
var _core_scale_y: float = 1.0
var _core_hit_flash: float = 0.0
var _core_hit_shake: float = 0.0
var _open_flash: float = 0.0
var _body_squash: float = 0.0
var _body_recoil: Vector2 = Vector2.ZERO
var _phase_flash: float = 0.0
var _death_t: float = 0.0

var _rings: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _orbs: Array[Dictionary] = []
var _motes: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()

func setup(owner_enemy: EnemyBase) -> void:
	super.setup(owner_enemy)
	_rng.randomize()
	for n: String in ["corpo", "corpo_rachado", "corpo_quebrado"]:
		_body[n] = load(A.DIR + n + ".png")
	for n: String in ["fechado", "aberto", "atordoado"]:
		_core[n] = load(A.DIR + "nucleo_" + n + ".png")
	var boss := owner_enemy as CavernasCristalVivo
	if boss != null:
		boss.awakened.connect(_on_awakened)
		boss.core_opened.connect(_on_core_opened)
		boss.core_closed.connect(_on_core_closed)
		boss.phase_changed.connect(_on_phase_changed)
		boss.beam_fired.connect(_on_beam_fired)
		boss.core_damaged.connect(_on_core_damaged)
		boss.reflection_energy_sent.connect(_on_reflection_energy)
		boss.reflection_summoned.connect(_on_reflection_summoned)
		_wake_t = 0.0 if boss.ai_state == S.DORMANT else 1.0
		_core_open_t = 1.0 if boss.core_open else 0.0
	# Partículas sutis de poeira cristalina subindo no fundo
	_motes.clear()
	for i in 14:
		_motes.append({
			"x": _rng.randf_range(-210.0, 210.0),
			"y": _rng.randf_range(-260.0, -10.0),
			"vy": _rng.randf_range(-18.0, -7.0),
			"phase": _rng.randf_range(0.0, TAU),
			"size": _rng.randf_range(1.5, 3.2),
		})

func _on_state_changed(new_state: int) -> void:
	super._on_state_changed(new_state)
	match new_state:
		S.SPIKES:
			_body_squash = -0.055
			_spawn_ring(Vector2(0.0, -8.0), 16.0, 175.0, 0.42, ORANGE, 3.0)
		S.REFLECTION:
			_body_squash = 0.035
			_spawn_ring(_core_local(), 24.0, 130.0, 0.36, TEAL, 2.5)
		S.BEAM_CHARGE:
			_body_squash = -0.025

func _on_awakened() -> void:
	_open_flash = 0.9
	_body_squash = 0.05
	_spawn_ring(_core_local(), 20.0, 240.0, 0.65, TEAL, 3.5)
	_spawn_shards(_core_local(), 10, TEAL, 70.0, 180.0)

func _on_core_opened() -> void:
	if enemy == null or not enemy.is_inside_tree():
		_core_open_t = 1.0
		return
	_open_flash = 1.0
	_core_spin_vel = 5.2
	_core_scale_x = 1.28
	_core_scale_y = 0.78
	_body_squash = 0.04
	var c := _core_local()
	var col := Color(1.0, 0.94, 0.75) if (enemy != null and enemy.is_stunned) else TEAL
	_spawn_ring(c, 18.0, 155.0, 0.45, col, 4.0)
	_spawn_ring(c, 10.0, 96.0, 0.32, Color(1.0, 1.0, 1.0, 0.9), 2.5)
	_spawn_shards(c, 12, col, 85.0, 220.0)

func _on_core_closed() -> void:
	if enemy == null or not enemy.is_inside_tree():
		_core_open_t = 0.0
		return
	_core_spin_vel = -3.4
	_core_scale_x = 0.86
	_core_scale_y = 1.14
	_spawn_ring(_core_local(), 90.0, 20.0, 0.32, CRYSTAL, 2.2)

func _on_phase_changed() -> void:
	_phase_flash = 1.0
	_body_squash = 0.075
	var c := _core_local()
	_spawn_ring(c, 24.0, 320.0, 0.7, ORANGE, 5.0)
	_spawn_ring(c, 16.0, 200.0, 0.48, Color(1.0, 0.92, 0.72), 3.0)
	_spawn_shards(c, 20, ORANGE, 110.0, 300.0)

func _on_beam_fired(origin: Vector2, dir: Vector2) -> void:
	var local_o := origin - enemy.global_position if enemy != null else _core_local()
	_body_recoil = -dir.normalized() * 9.0
	_body_squash = -0.04
	_spawn_ring(local_o, 12.0, 105.0, 0.28, ORANGE, 3.5)
	_spawn_shards(local_o, 8, ORANGE, 90.0, 230.0)

func _on_core_damaged(heavy: bool) -> void:
	_core_hit_flash = 1.0
	_core_hit_shake = 7.0 if heavy else 4.0
	_core_scale_x = 1.18 if heavy else 1.1
	_core_scale_y = 0.84 if heavy else 0.92
	var col := TEAL if (enemy != null and bool(enemy.get("core_open"))) else CRYSTAL
	_spawn_shards(_core_local(), 7 if heavy else 4, col, 70.0, 180.0)

func _on_reflection_energy(from_pos: Vector2, by_parry: bool) -> void:
	if enemy == null:
		return
	var start_local := from_pos - enemy.global_position
	var count := 10 if by_parry else 6
	var col := Color(0.75, 1.0, 0.96) if by_parry else TEAL
	for i in count:
		var spread := Vector2(_rng.randf_range(-28.0, 28.0), _rng.randf_range(-34.0, 16.0))
		var mid := (start_local + _core_local()) * 0.5 + Vector2(_rng.randf_range(-65.0, 65.0), _rng.randf_range(-110.0, -35.0))
		_orbs.append({
			"from": start_local + spread,
			"mid": mid,
			"to_core": true,
			"to": Vector2.ZERO,
			"t": -float(i) * 0.022,
			"dur": _rng.randf_range(0.28, 0.42),
			"size": _rng.randf_range(3.5, 6.5) if by_parry else _rng.randf_range(2.8, 5.0),
			"color": col,
		})

func _on_reflection_summoned(at_pos: Vector2) -> void:
	if enemy == null:
		return
	var target_local := at_pos - enemy.global_position
	var origin := _core_local()
	for i in 6:
		var mid := (origin + target_local) * 0.5 + Vector2(_rng.randf_range(-40.0, 40.0), _rng.randf_range(-85.0, -25.0))
		_orbs.append({
			"from": origin,
			"mid": mid,
			"to_core": false,
			"to": target_local + Vector2(_rng.randf_range(-18.0, 18.0), _rng.randf_range(-18.0, 18.0)),
			"t": -float(i) * 0.025,
			"dur": _rng.randf_range(0.26, 0.38),
			"size": _rng.randf_range(3.0, 5.2),
			"color": TEAL,
		})

func _core_local() -> Vector2:
	var boss := enemy as CavernasCristalVivo
	if boss == null:
		return Vector2(0.0, -120.0)
	return Vector2(0.0, boss.hurt_box.position.y)

func _spawn_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, width: float) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "color": col, "width": width})

func _spawn_shards(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_shards.append({
			"pos": pos + Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-10.0, 10.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"rot": ang,
			"size": _rng.randf_range(4.0, 9.0),
			"t": 0.0,
			"dur": _rng.randf_range(0.28, 0.52),
			"color": col,
		})

func _process(delta: float) -> void:
	var boss := enemy as CavernasCristalVivo
	if boss != null:
		var target_wake := 0.0 if boss.ai_state == S.DORMANT else 1.0
		_wake_t = move_toward(_wake_t, target_wake, delta * 1.45)
		var target_open := 1.0 if (boss.core_open or boss.is_stunned) else 0.0
		var open_speed := 3.4 if target_open > _core_open_t else 2.9
		_core_open_t = move_toward(_core_open_t, target_open, delta * open_speed)
		if boss.is_dead:
			_death_t = minf(_death_t + delta, 2.0)
		if state == S.BEAM_CHARGE and _rng.randf() < delta * 26.0:
			var o := boss.beam_origin() - boss.global_position
			var ang := _rng.randf_range(0.0, TAU)
			var dist := _rng.randf_range(38.0, 76.0)
			_orbs.append({
				"from": o + Vector2(cos(ang), sin(ang)) * dist,
				"mid": o + Vector2(cos(ang + 0.5), sin(ang + 0.5)) * (dist * 0.45),
				"to_core": false,
				"to": o,
				"t": 0.0,
				"dur": 0.24,
				"size": _rng.randf_range(2.2, 4.2),
				"color": ORANGE,
			})
	# Relaxamento elástico dos parâmetros
	_core_rot += _core_spin_vel * delta
	_core_spin_vel = lerpf(_core_spin_vel, 0.0, minf(delta * 7.5, 1.0))
	_core_scale_x = lerpf(_core_scale_x, 1.0, minf(delta * 10.0, 1.0))
	_core_scale_y = lerpf(_core_scale_y, 1.0, minf(delta * 10.0, 1.0))
	_core_hit_flash = maxf(_core_hit_flash - delta * 6.5, 0.0)
	_core_hit_shake = maxf(_core_hit_shake - delta * 34.0, 0.0)
	_open_flash = maxf(_open_flash - delta * 3.0, 0.0)
	_phase_flash = maxf(_phase_flash - delta * 1.6, 0.0)
	_body_squash = lerpf(_body_squash, 0.0, minf(delta * 7.0, 1.0))
	_body_recoil = _body_recoil.lerp(Vector2.ZERO, minf(delta * 9.0, 1.0))

	# Atualiza anéis, estilhaços, orbes e poeira
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i]["t"] = float(_rings[i]["t"]) + delta
		if float(_rings[i]["t"]) >= float(_rings[i]["dur"]):
			_rings.remove_at(i)
	for i in range(_shards.size() - 1, -1, -1):
		var sh := _shards[i]
		sh["t"] = float(sh["t"]) + delta
		if float(sh["t"]) >= float(sh["dur"]):
			_shards.remove_at(i)
			continue
		var vel: Vector2 = sh["vel"]
		vel *= maxf(1.0 - delta * 3.6, 0.0)
		vel.y += 140.0 * delta
		sh["vel"] = vel
		sh["pos"] = (sh["pos"] as Vector2) + vel * delta
		sh["rot"] = float(sh["rot"]) + delta * 6.0
	for i in range(_orbs.size() - 1, -1, -1):
		_orbs[i]["t"] = float(_orbs[i]["t"]) + delta
		if float(_orbs[i]["t"]) >= float(_orbs[i]["dur"]):
			_orbs.remove_at(i)
	for m in _motes:
		m["y"] = float(m["y"]) + float(m["vy"]) * delta * (0.4 + 0.6 * _wake_t)
		if float(m["y"]) < -280.0:
			m["y"] = _rng.randf_range(-20.0, -4.0)
			m["x"] = _rng.randf_range(-210.0, 210.0)
	super._process(delta)

func _draw() -> void:
	var boss := enemy as CavernasCristalVivo
	if boss == null or _body.is_empty():
		return

	# Poeira cristalina ao fundo
	if not boss.is_dead:
		var mote_col := ORANGE if boss.in_phase2 else TEAL
		for m in _motes:
			var mx := float(m["x"]) + sin(time * 1.4 + float(m["phase"])) * 8.0
			var my := float(m["y"])
			var ma := (0.14 + 0.16 * (0.5 + 0.5 * sin(time * 2.2 + float(m["phase"])))) * (0.3 + 0.7 * _wake_t)
			draw_circle(Vector2(mx, my), float(m["size"]), Color(mote_col, ma))

	# Tremor e respiração do corpo (ancorado na base y = 0)
	var shake := Vector2.ZERO
	if state == S.PHASE_CHANGE:
		var amp := 2.0 + 4.5 * clampf(state_time / maxf(boss.phase_change_time, 0.1), 0.0, 1.0)
		shake = Vector2(sin(time * 68.0) * amp, cos(time * 52.0) * amp * 0.45)
	elif state == S.BEAM_CHARGE:
		var charge_ratio := clampf(state_time / maxf(boss.beam_charge, 0.1), 0.0, 1.0)
		shake = Vector2(sin(time * 58.0) * (1.8 * charge_ratio), 0.0)

	var breath_rate := 2.6 if boss.in_phase2 else 1.7
	var breath := sin(time * breath_rate) * 0.014 * _wake_t if not boss.is_dead else 0.0
	var sy := 1.0 + breath + _body_squash
	var sx := 1.0 - breath * 0.65 - _body_squash * 0.6

	var body_name := "corpo"
	if boss.is_dead:
		body_name = "corpo_quebrado"
	elif boss.in_phase2:
		body_name = "corpo_rachado"

	var body_tint := Color.WHITE
	if boss.ai_state == S.DORMANT and not boss.is_dead:
		body_tint = Color(0.76, 0.82, 0.9, 1.0).lerp(Color.WHITE, _wake_t)
	elif _phase_flash > 0.01:
		body_tint = Color.WHITE.lerp(Color(1.35, 0.95, 0.72, 1.0), _phase_flash)
	elif _open_flash > 0.01:
		body_tint = Color.WHITE.lerp(Color(0.92, 1.18, 1.16, 1.0), _open_flash * 0.45)

	var size := A.BODY_SIZE * 0.5
	draw_set_transform(shake + _body_recoil, 0.0, Vector2(sx, sy))
	draw_texture_rect(_body[body_name], Rect2(Vector2(-A.BODY_HOLE_X * 0.5, -size.y), size), false, body_tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if boss.is_dead:
		_draw_fx(Vector2(0.0, -46.0))
		return

	# Núcleo: flutuação suave, aviso de fechamento, crossfade e rotação fluida
	var core := Vector2(0.0, boss.hurt_box.position.y) + shake + _body_recoil * 0.4
	var float_y := sin(time * (4.2 if boss.core_open else 2.1)) * (3.2 if boss.core_open else 2.2) * _wake_t
	core.y += float_y

	# Aviso de fechamento nos últimos 0,55 s antes do núcleo subir de volta
	var time_left := boss.core_time_left()
	var closing_warn := 0.0
	if boss.core_open and not boss.is_stunned and time_left > 0.0 and time_left < 0.55:
		closing_warn = 1.0 - (time_left / 0.55)
		core.x += sin(time * 72.0) * (2.6 * closing_warn)

	if _core_hit_shake > 0.1:
		core += Vector2(sin(time * 95.0) * _core_hit_shake, cos(time * 82.0) * _core_hit_shake * 0.5)

	var pulse_speed := 16.0 if closing_warn > 0.0 else (6.5 if boss.core_open else 2.5)
	var pulse := 0.5 + 0.5 * sin(time * pulse_speed)
	var open_eased := _ease_in_out(_core_open_t)
	var glow := Color(1.0, 0.94, 0.75) if boss.is_stunned else TEAL

	# Halo de energia do núcleo (escala suavemente conforme abre)
	var halo_alpha := lerpf(0.12 * _wake_t, 0.52 + 0.16 * pulse, open_eased) + _open_flash * 0.35
	if closing_warn > 0.0:
		halo_alpha *= 0.65 + 0.35 * sin(time * 28.0)
	if halo_alpha > 0.02:
		var g := A.CORE_PX * (lerpf(0.95, 1.32, open_eased) + 0.18 * pulse + _open_flash * 0.35)
		draw_texture_rect(TEX_GLINT, Rect2(core - Vector2(g, g) * 0.5, Vector2(g, g)), false, Color(glow, clampf(halo_alpha, 0.0, 0.95)))

	# Crossfade fluido entre núcleo fechado (rotacionando para fora) e núcleo aberto/atordoado
	var open_tex: Texture2D = _core["atordoado"] if boss.is_stunned else _core["aberto"]
	var closed_tex: Texture2D = _core["fechado"]
	var base_scale := 1.0 + 0.045 * pulse * open_eased
	var core_tint := Color.WHITE.lerp(Color(1.45, 1.5, 1.5, 1.0), _core_hit_flash)
	var d := A.CORE_PX * base_scale

	# Camada aberta por baixo (surge suavemente com rotação de desabrochar)
	if open_eased > 0.01:
		var rot_open := _core_rot + (1.0 - open_eased) * -0.45
		var s_open := Vector2(_core_scale_x, _core_scale_y) * lerpf(0.76, 1.0, open_eased)
		draw_set_transform(core, rot_open, s_open)
		draw_texture_rect(open_tex, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(core_tint.r, core_tint.g, core_tint.b, open_eased))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Camada fechada por cima (gira e expande levemente enquanto desaparece ao abrir)
	var closed_alpha := 1.0 - open_eased
	if closed_alpha > 0.01:
		var rot_closed := _core_rot * 0.6 + open_eased * 0.55
		var s_closed := Vector2(_core_scale_x, _core_scale_y) * lerpf(1.0, 1.18, open_eased)
		var c_tint := core_tint if boss.ai_state != S.DORMANT else core_tint.lerp(Color(0.72, 0.78, 0.86, 1.0), 1.0 - _wake_t)
		draw_set_transform(core, rot_closed, s_closed)
		draw_texture_rect(closed_tex, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(c_tint.r, c_tint.g, c_tint.b, closed_alpha))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Clarão breve na carga do feixe
	const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
	const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
	if state == S.BEAM_CHARGE:
		var o := boss.beam_origin() - boss.global_position
		var charge_t := clampf(state_time / maxf(boss.beam_charge_phase2 if boss.in_phase2 else boss.beam_charge, 0.1), 0.0, 1.0)
		var bs := 28.0 + charge_t * 36.0 + pulse * 14.0
		draw_texture_rect(TEX_GLINT, Rect2(o - Vector2(bs, bs) * 0.5, Vector2(bs, bs)), false, Color(1.0, 0.62, 0.22, 0.75 + 0.25 * charge_t))
		var rd := lerpf(42.0, 10.0, charge_t) * 2.35
		draw_set_transform(o, charge_t * 1.1, Vector2.ONE)
		draw_texture_rect(TEX_RING, Rect2(Vector2(-rd, -rd) * 0.5, Vector2(rd, rd)), false, Color(1.0, 0.72, 0.34, 0.72 * charge_t))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_fx(core)

func _draw_fx(core_pos: Vector2) -> void:
	const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
	const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
	# Orbes de energia pintados em curva Bézier (Reflexo <-> Núcleo e carga do Feixe)
	for o in _orbs:
		var ot := float(o["t"])
		if ot < 0.0:
			continue
		var u := clampf(ot / maxf(float(o["dur"]), 0.01), 0.0, 1.0)
		var ue := _ease_in_out(u)
		var p0: Vector2 = o["from"]
		var p1: Vector2 = o["mid"]
		var p2: Vector2 = core_pos if bool(o["to_core"]) else (o["to"] as Vector2)
		var pos := _quad_bezier(p0, p1, p2, ue)
		var prev := _quad_bezier(p0, p1, p2, maxf(ue - 0.12, 0.0))
		var col: Color = o["color"]
		var a := sin(u * PI)
		var sz := float(o["size"]) * 5.2 * (0.65 + 0.45 * a)
		var ang := (pos - prev).angle() + PI * 0.5
		draw_set_transform(pos, ang, Vector2(0.85, 1.3))
		draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, 0.92 * a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Ondas pintadas expansivas/contrativas
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["color"]
		var d := rad * 2.35
		draw_set_transform(r["pos"] as Vector2, u * 0.5, Vector2.ONE)
		draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.86))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Estilhaços cristalinos
	for sh in _shards:
		var u := clampf(float(sh["t"]) / maxf(float(sh["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = sh["pos"]
		var rot := float(sh["rot"])
		var sz := float(sh["size"]) * (1.0 - 0.55 * u)
		var col: Color = sh["color"]
		var fwd := Vector2(cos(rot), sin(rot)) * sz
		var side := Vector2(-sin(rot), cos(rot)) * (sz * 0.42)
		var pts := PackedVector2Array([pos + fwd, pos + side, pos - fwd * 0.8, pos - side])
		draw_colored_polygon(pts, Color(col, (1.0 - u) * 0.92))

static func _ease_in_out(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

static func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var inv := 1.0 - t
	return p0 * (inv * inv) + p1 * (2.0 * inv * t) + p2 * (t * t)
