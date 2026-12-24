extends Node2D
class_name ValeVelozVisuals

## Visual do Eco do Colosso Veloz. PROVISÓRIO: pé, mão e corpo recortados de artes que já existem
## (processar_arte.py, veloz_provisorio), até chegarem as VL de prompts_arte_vale.md. Só escuta o ValeVeloz.

const FOOT: Texture2D = preload("res://assets/sprites/world/vale/veloz_pe.png")
const HAND: Texture2D = preload("res://assets/sprites/world/vale/veloz_mao.png")
const PALM: Texture2D = preload("res://assets/sprites/world/vale/veloz_palma.png")
const RUN: Texture2D = preload("res://assets/sprites/world/vale/veloz_corrida.png")
const STANDING: Texture2D = preload("res://assets/sprites/world/vale/veloz_em_pe.png")
const PRINT: Texture2D = preload("res://assets/sprites/world/vale/vale_pegada.png")
const GLINT_TEX: Texture2D = preload("res://assets/sprites/enemy/lapidario_brilho_aviso.png")

const DANGER := Color(1.0, 0.5, 0.18)
const PARRY := Color(0.4, 1.0, 0.92)
const HAND_TINT := Color(0.8, 1.1, 1.08) # a mão recortada é de pedra: puxa para a luz dele
const RUN_SOLE := 688.0
const RUN_SCALE := 0.155 # ~100 px de altura
const STAND_SCALE := 0.36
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
		_sprite.frame = int(_time / 0.07) % 3
	for i in _ghosts.size():
		_ghosts[i].visible = running
		if running:
			_ghosts[i].frame = _sprite.frame
			_ghosts[i].position = _sprite.position + Vector2(-26.0 * (2 - i), 0)
	_update_glint()

# ---------------------------------------------------------------- poses
## Textura com o pé dela no chão. `anchor` = ponto da textura (0..1) que fica na origem.
func _pose(texture: Texture2D, size: float, anchor: Vector2, columns: int = 1) -> void:
	for s: Sprite2D in _ghosts + ([_sprite] as Array[Sprite2D]):
		s.texture = texture
		s.hframes = columns
		s.frame = 0
		s.scale = Vector2(size, size)
		s.rotation = 0.0
		s.offset = Vector2((0.5 - anchor.x) * texture.get_width() / columns, (0.5 - anchor.y) * texture.get_height())
		s.position = Vector2.ZERO
	_sprite.visible = true
	_sprite.modulate = Color.WHITE

func _pose_small(running: bool) -> void:
	if running:
		_pose(RUN, RUN_SCALE, Vector2(0.52, RUN_SOLE / 700.0), 3)
	else:
		_pose(STANDING, STAND_SCALE, Vector2(0.42, 0.985))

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
			_pose(FOOT, size * 1.05, Vector2(0.62, 0.985))
			_sprite.position.y = -150.0
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position:y", 0.0, 0.05)
		ValeVeloz.State.SWEEP_WARN: # pousa e recua
			_pose(HAND, size * 0.95, Vector2(0.6, 0.97))
			_sprite.modulate = Color(HAND_TINT, 0.0)
			_sprite.position = Vector2(24, -70)
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position", Vector2(24, 0), 0.2)
			_limb_tween.parallel().tween_property(_sprite, "modulate:a", 1.0, 0.15)
			_limb_tween.tween_interval(0.1)
			_limb_tween.tween_property(_sprite, "position:x", -30.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		ValeVeloz.State.SWEEP:
			_sprite.position = Vector2.ZERO
		ValeVeloz.State.PALM_WARN:
			_pose(PALM, size * 1.05, Vector2(0.55, 0.98))
			_sprite.modulate = Color(HAND_TINT, 0.0)
			_sprite.position.y = -PALM_HEIGHT + 50.0
			_limb_tween = create_tween().set_parallel()
			_limb_tween.tween_property(_sprite, "modulate:a", 1.0, 0.2)
			_limb_tween.tween_property(_sprite, "position:y", -PALM_HEIGHT, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		ValeVeloz.State.PALM:
			_limb_tween = create_tween()
			_limb_tween.tween_property(_sprite, "position:y", 0.0, 0.1)
		ValeVeloz.State.PALM_STUCK, ValeVeloz.State.STAGGER:
			_sprite.position.y = 0.0
			if _boss.limb == ValeVeloz.Limb.BODY:
				_pose_small(false)
				_sprite.rotation = -0.16
			else:
				_tremble()
		ValeVeloz.State.SHRINK:
			_shrink()
		ValeVeloz.State.STAND, ValeVeloz.State.RUN_REST, ValeVeloz.State.PUNCH_REST, ValeVeloz.State.SKID_REST:
			_pose_small(false)
			if state != ValeVeloz.State.STAND:
				_breathe()
		ValeVeloz.State.RUN_WARN: # agacha
			_pose_small(true)
			_sprite.frame = 1
			_sprite.scale.y *= 0.84
		ValeVeloz.State.RUN, ValeVeloz.State.SKID_RUN:
			_pose_small(true)
		ValeVeloz.State.RUN_TURN, ValeVeloz.State.SKID_WARN, ValeVeloz.State.SKID:
			_pose_small(true)
			_sprite.frame = 1
			_sprite.rotation = -0.3 # derrapa, com o corpo para trás
			if state == ValeVeloz.State.SKID_WARN:
				ValeRollingStone.dust(_boss.get_parent(), Vector2(_boss.global_position.x, _boss.floor_y - 6.0), 24, 0.3)
			elif state == ValeVeloz.State.SKID:
				ValeRollingStone.dust(_boss.get_parent(), Vector2(_boss.global_position.x, _boss.floor_y - 10.0), 40, 0.0)
		ValeVeloz.State.CRASH:
			_pose_small(false)
			_sprite.rotation = -0.22
			_breathe()
		ValeVeloz.State.PUNCH_WARN:
			_pose_small(true)
			_sprite.frame = 1
			_sprite.position.x = -10.0
		ValeVeloz.State.PUNCH:
			_pose_small(true)
			_sprite.position.x = 8.0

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
	_pose_small(false)
	_sprite.modulate.a = 0.0
	_sprite.scale = Vector2(STAND_SCALE, STAND_SCALE) * 3.4
	_limb_tween = create_tween()
	_limb_tween.tween_property(_sprite, "modulate:a", 0.75, 0.6)
	_limb_tween.tween_interval(0.5)
	_limb_tween.tween_property(_sprite, "scale", Vector2(STAND_SCALE, STAND_SCALE), 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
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
			at = Vector2(4, -56)
		ValeVeloz.State.PUNCH_WARN:
			color = PARRY
			at = Vector2(18, -60)
		ValeVeloz.State.SKID_WARN:
			color = PARRY
			at = Vector2(10, -40)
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
