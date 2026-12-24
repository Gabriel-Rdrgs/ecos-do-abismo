extends Node2D
class_name ValeVelozVisuals

## Visual do Eco do Colosso Veloz (artes VL1 a VL7 do dev; processar_arte.py, passo "veloz"). Só escuta o ValeVeloz.
## O gigante: uma folha por membro (2x). Do tamanho do Vagante: vale_veloz_peq_sheet.png (3x), uma linha por tira.

const FOOT: Texture2D = preload("res://assets/sprites/world/vale/veloz_pe.png")
const HAND: Texture2D = preload("res://assets/sprites/world/vale/veloz_mao.png")
const PALM: Texture2D = preload("res://assets/sprites/world/vale/veloz_palma.png")
const SMALL: Texture2D = preload("res://assets/sprites/enemy/vale_veloz_peq_sheet.png")
const PRINT: Texture2D = preload("res://assets/sprites/world/vale/vale_pegada.png")
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

const DANGER := Color(1.0, 0.5, 0.18)
const PARRY := Color(0.4, 1.0, 0.92)
const SMALL_COLUMNS := 5
const SMALL_ROWS := 6
const SMALL_SCALE := 1.0 / 3.0
const SMALL_ANCHOR := Vector2(0.5, 114.0 / 122.0)
## Quadros da folha dele pequeno.
const STAND_FRAME := 0
const TIRED_FRAME := 5
const RUN_FRAMES: Array[int] = [10, 11, 12]
const CROUCH_FRAME := 15
const PUNCH_WARN_FRAME := 16
const PUNCH_FRAME := 17
const SKID_WARN_FRAME := 18
const SKID_FRAME := 19
const CRASH_FRAME := 20
const DIZZY_FRAMES: Array[int] = [21, 22]
const CRASH_HOLD := 0.22 # quanto fica esmagado na parede antes de cambalear
const PALM_HEIGHT := 128.0

var _boss: ValeVeloz
var _sprite: Sprite2D
var _glint: Sprite2D
var _under: Node2D # sombras e pegadas acesas, no espaço da sala
var _time: float = 0.0
var _ghosts: Array[Sprite2D] = []
var _limb_tween: Tween

func setup(boss: ValeVeloz) -> void:
	_boss = boss
	_under = Node2D.new()
	_under.top_level = true
	_under.draw.connect(_draw_under)
	add_child(_under)
	for alpha: float in [0.14, 0.28]:
		var ghost := _make_sprite()
		ghost.self_modulate.a = alpha
		_ghosts.append(ghost)
	_sprite = _make_sprite()
	_glint = Sprite2D.new()
	_glint.texture = GLINT_TEX
	_glint.visible = false
	add_child(_glint)
	boss.state_changed.connect(_on_state_changed)
	_on_state_changed(boss.state)

func _make_sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.visible = false
	add_child(s)
	return s

func _process(delta: float) -> void:
	_time += delta
	_under.queue_redraw()
	if _boss == null:
		return
	var running := _boss.state in [ValeVeloz.State.RUN, ValeVeloz.State.SKID_RUN]
	if running:
		_sprite.frame = RUN_FRAMES[int(_time / 0.07) % 3]
	elif _boss.state == ValeVeloz.State.CRASH and _time > CRASH_HOLD \
			or _boss.state == ValeVeloz.State.STAGGER and _boss.limb == ValeVeloz.Limb.BODY:
		_sprite.frame = DIZZY_FRAMES[int(_time / 0.36) % 2]
	for i in _ghosts.size():
		_ghosts[i].visible = running
		if running:
			_ghosts[i].frame = _sprite.frame
			_ghosts[i].position = _sprite.position + Vector2(-26.0 * (2 - i), 0)
	_update_glint()

# ---------------------------------------------------------------- poses
## Textura com o pé dela no chão. `anchor` = ponto da textura (0..1) que fica na origem.
func _pose(texture: Texture2D, size: float, anchor: Vector2, columns: int, rows: int = 1) -> void:
	for s: Sprite2D in _ghosts + ([_sprite] as Array[Sprite2D]):
		s.texture = texture
		s.frame = 0
		s.hframes = columns
		s.vframes = rows
		s.scale = Vector2(size, size)
		s.rotation = 0.0
		s.offset = Vector2((0.5 - anchor.x) * texture.get_width() / columns, (0.5 - anchor.y) * texture.get_height() / rows)
		s.position = Vector2.ZERO
	_sprite.visible = true
	_sprite.modulate = Color.WHITE

func _pose_small(frame: int) -> void:
	_pose(SMALL, SMALL_SCALE, SMALL_ANCHOR, SMALL_COLUMNS, SMALL_ROWS)
	_sprite.frame = frame

func _on_state_changed(state: ValeVeloz.State) -> void:
	_time = 0.0
	if _limb_tween != null:
		_limb_tween.kill()
	var size := 0.5 * _boss.giant_scale()
	match state:
		ValeVeloz.State.DORMANT, ValeVeloz.State.STEP_WARN, ValeVeloz.State.STONES, ValeVeloz.State.DEAD:
			_sprite.visible = false
		ValeVeloz.State.AWAY: # o membro sobe e se apaga
			if _sprite.visible:
				_limb_tween = create_tween().set_parallel()
				_limb_tween.tween_property(_sprite, "position:y", -110.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
				_limb_tween.tween_property(_sprite, "modulate:a", 0.0, 0.3)
				_limb_tween.chain().tween_callback(_sprite.hide)
		ValeVeloz.State.STEP:
			_pose(FOOT, size, Vector2(0.5, 280.0 / 290.0), 2)
			_sprite.position.y = -150.0
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position:y", 0.0, 0.05)
			_limb_tween.tween_property(_sprite, "frame", 1, 0.0) # o calcanhar toca, o pé assenta
		ValeVeloz.State.SWEEP_WARN: # pousa e recua
			_pose(HAND, size, Vector2(0.5, 122.0 / 130.0), 2)
			_sprite.modulate.a = 0.0
			_sprite.position = Vector2(24, -70)
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position", Vector2(24, 0), 0.2)
			_limb_tween.parallel().tween_property(_sprite, "modulate:a", 1.0, 0.15)
			_limb_tween.tween_interval(0.1)
			_limb_tween.tween_property(_sprite, "position:x", -30.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		ValeVeloz.State.SWEEP:
			_sprite.position = Vector2.ZERO
			_sprite.frame = 1 # a mão abre
		ValeVeloz.State.PALM_WARN:
			_pose(PALM, size, Vector2(0.5, 260.0 / 270.0), 3)
			_sprite.modulate.a = 0.0
			_sprite.position.y = -PALM_HEIGHT + 50.0
			_limb_tween = create_tween().set_parallel()
			_limb_tween.tween_property(_sprite, "modulate:a", 1.0, 0.2)
			_limb_tween.tween_property(_sprite, "position:y", -PALM_HEIGHT, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		ValeVeloz.State.PALM:
			_sprite.frame = 1
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position:y", 0.0, 0.1)
		ValeVeloz.State.PALM_STUCK, ValeVeloz.State.STAGGER:
			_sprite.position.y = 0.0
			if _boss.limb == ValeVeloz.Limb.BODY:
				_pose_small(DIZZY_FRAMES[0])
			else:
				if _boss.limb == ValeVeloz.Limb.PALM:
					_sprite.frame = 2 # os dedos afundados no chão
				_tremble()
		ValeVeloz.State.SHRINK:
			_shrink()
		ValeVeloz.State.STAND, ValeVeloz.State.PUNCH_REST:
			_pose_small(STAND_FRAME)
		ValeVeloz.State.RUN_REST, ValeVeloz.State.SKID_REST: # parar dói: sem fôlego
			_pose_small(TIRED_FRAME)
			_breathe()
		ValeVeloz.State.RUN_WARN: # agacha
			_pose_small(CROUCH_FRAME)
		ValeVeloz.State.RUN, ValeVeloz.State.SKID_RUN:
			_pose_small(RUN_FRAMES[0])
		ValeVeloz.State.RUN_TURN, ValeVeloz.State.SKID_WARN, ValeVeloz.State.SKID:
			_pose_small(SKID_FRAME if state == ValeVeloz.State.SKID else SKID_WARN_FRAME)
			if state == ValeVeloz.State.SKID_WARN:
				ValeRollingStone.dust(_boss.get_parent(), Vector2(_boss.global_position.x, _boss.floor_y - 6.0), 24, 0.3)
			elif state == ValeVeloz.State.SKID:
				ValeRollingStone.dust(_boss.get_parent(), Vector2(_boss.global_position.x, _boss.floor_y - 10.0), 40, 0.0)
		ValeVeloz.State.CRASH:
			_pose_small(CRASH_FRAME)
		ValeVeloz.State.PUNCH_WARN:
			_pose_small(PUNCH_WARN_FRAME)
			_sprite.position.x = -8.0
		ValeVeloz.State.PUNCH:
			_pose_small(PUNCH_FRAME)
			_sprite.position.x = 4.0

func _tremble() -> void:
	_limb_tween = create_tween().set_loops()
	_limb_tween.tween_property(_sprite, "position:x", 2.0, 0.05)
	_limb_tween.tween_property(_sprite, "position:x", -2.0, 0.05)

func _breathe() -> void:
	var y := _sprite.scale.y
	_limb_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_limb_tween.tween_property(_sprite, "scale:y", y * 0.96, 0.22)
	_limb_tween.tween_property(_sprite, "scale:y", y, 0.22)

## O gigante para, e a luz dele se junta até ter o seu tamanho.
func _shrink() -> void:
	_pose_small(STAND_FRAME)
	_sprite.modulate.a = 0.0
	_sprite.scale = Vector2(SMALL_SCALE, SMALL_SCALE) * 3.4
	_limb_tween = create_tween()
	_limb_tween.tween_property(_sprite, "modulate:a", 0.75, 0.6)
	_limb_tween.tween_interval(0.5)
	_limb_tween.tween_property(_sprite, "scale", Vector2(SMALL_SCALE, SMALL_SCALE), 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_limb_tween.parallel().tween_property(_sprite, "modulate:a", 1.0, 1.3)

# ---------------------------------------------------------------- avisos
## Laranja = desvie. Teal = dá para aparar. Na palma, o lampejo vem no fim, junto do golpe.
func _update_glint() -> void:
	var at := Vector2.ZERO
	var color := DANGER
	match _boss.state:
		ValeVeloz.State.SWEEP_WARN:
			at = Vector2(60, -40)
		ValeVeloz.State.PALM_WARN:
			color = PARRY
			at = _sprite.position + Vector2(0, -34)
			if _boss.state_timer.time_left > _boss.palm_glint:
				at = Vector2.ZERO
		ValeVeloz.State.RUN_WARN:
			at = Vector2(-38, -8) # no pé que vai empurrar
		ValeVeloz.State.PUNCH_WARN:
			color = PARRY
			at = Vector2(30, -64)
		ValeVeloz.State.SKID_WARN:
			color = PARRY
			at = Vector2(-20, -42)
	_glint.visible = at != Vector2.ZERO
	if _glint.visible:
		var k := absf(sin(_time * 11.0))
		_glint.position = at
		_glint.scale = Vector2.ONE * (0.24 + 0.16 * k)
		_glint.modulate = Color(color, 0.55 + 0.45 * k)

func _draw_under() -> void:
	if _boss == null:
		return
	match _boss.state:
		ValeVeloz.State.STEP_WARN, ValeVeloz.State.STEP:
			var passed := 0.0 if _boss.state == ValeVeloz.State.STEP_WARN else _boss.step_warn + _boss.step_every * _boss.step_index
			passed += _time
			for i in _boss.step_targets.size():
				if i <= _boss.step_index:
					continue
				var lands := _boss.step_warn + _boss.step_every * i
				var k := clampf(1.0 - (lands - passed) / (_boss.step_warn + 0.1), 0.0, 1.0) # escurece até ele cair
				_shadow(_boss.step_targets[i], (0.45 + 0.55 * k) * _boss.giant_scale(), 0.25 + 0.4 * k)
		ValeVeloz.State.PALM_WARN:
			_shadow(_boss.global_position.x, 0.9 * _boss.giant_scale(), 0.45)
		ValeVeloz.State.RUN_WARN:
			_prints(_boss.run_direction)
			if _boss.run_returns:
				_prints(-_boss.run_direction)

func _shadow(x: float, size: float, alpha: float) -> void:
	_under.draw_set_transform(Vector2(x, _boss.floor_y), 0.0, Vector2(size, size * 0.16))
	_under.draw_circle(Vector2.ZERO, 58.0, Color(0.05, 0.07, 0.08, alpha))
	_under.draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 40, Color(DANGER, alpha + 0.2), 5.0, true)
	_under.draw_set_transform(Vector2.ZERO)

## Pegadas acesas à frente dele, uma depois da outra: é por ali que ele vai.
func _prints(direction: int) -> void:
	for i in 5:
		var k := clampf(_time * 12.0 - i, 0.0, 1.0)
		if k <= 0.0:
			continue
		_under.draw_set_transform(Vector2(_boss.global_position.x + direction * (70.0 + 62.0 * i), _boss.floor_y - 4.0), 0.0,
			Vector2(direction * 0.4, 0.4))
		_under.draw_texture_rect_region(PRINT, Rect2(-140, -12, 280, 79), Rect2(280, 0, 280, 79), Color(DANGER * 1.5, k * 0.9))
	_under.draw_set_transform(Vector2.ZERO)
