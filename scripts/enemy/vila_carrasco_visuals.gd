extends Node2D
class_name VilaCarrascoVisuals

## Visual do Carrasco: a folha vila_carrasco_sheet.png (arte K2–K20, docs/05_ai_handoffs/prompts_arte_vila.md;
## gerada por tools/levels/vila/process_enemy_art.py). Só escuta o VilaCarrasco; não decide nada de jogo.
## Cada estado toca uma sequência de quadros (quadro, duração); a última fica parada ou volta ao começo (laço).
## Desenhado virado para a direita (o nó Visual espelha com scale.x). Por baixo do sprite, em código: o brilho
## laranja dos avisos não aparáveis, a marca de atordoado e a corrente da fase 2 (com o machado na ponta).

const SHEET := preload("res://assets/sprites/enemy/vila_carrasco_sheet.png")
const AXE := preload("res://assets/sprites/enemy/vila_carrasco_machado.png")
const DUST_SCENE := preload("res://scenes/vfx/vfx_dust.tscn")
const COLUMNS := 6
const ROWS := 21
const SCALE := 0.333
## Célula 430x325, pé na linha 320 da célula: offset = 325/2 - 320.
const OFFSET_Y := -157.5

## Linhas da folha (a ordem do CARRASCO no process_enemy_art.py).
enum Row {
	IDLE, WALK, TURN, CHOP_RAISE, CHOP_HOLD, CHOP, PULL, SWEEP_WINDUP, SWEEP, HURT,
	GRAB, GRAB_THROW, CHAIN_WINDUP, CHAIN_THROW, PHASE, STUN, MERCY_FALL, MERCY_GETUP, DEATH, ASH,
	CHAIN_PULL,
}

enum Smear { NONE, CHOP, SWEEP, GRAB }

const ORANGE := Color(1.0, 0.52, 0.14)
const EMBER_HOT := Color(1.0, 0.84, 0.56)
const STEEL := Color(0.84, 0.88, 0.92)
const STEEL_SHADOW := Color(0.18, 0.16, 0.18)
const STUN_GOLD := Color(1.0, 0.9, 0.6)
const CHAIN_OUTLINE := Color(0.11, 0.10, 0.11)
const CHAIN_BODY := Color(0.32, 0.31, 0.32)
const CHAIN_HIGHLIGHT := Color(0.58, 0.57, 0.56)
## Até aqui a própria arte já mostra a corrente esticada, saindo da mão na altura do peito (quadros de
## arremesso e de puxar; px do jogo, virado para a direita). O resto, até o machado, é desenhado.
const ART_CHAIN_END := 66.0
const ART_CHAIN_Y := -62.0
## Ponta da corrente além disto: o machado está fora da mão (voando ou sendo puxado).
const AXE_OUT := 104.0

var _boss: VilaCarrasco
var _sprite: Sprite2D
var _blend_sprite: Sprite2D
var _blend_alpha: float = 0.0
var _last_frame: int = -1
var _sx: float = 1.0
var _sy: float = 1.0
var _rings: Array[Dictionary] = []
var _axe: Sprite2D
var _embers: CPUParticles2D
var _fx_layer: Node2D
var _time: float = 0.0
var _state_time: float = 0.0
## Sequência tocando: [[quadro, duração], ...].
var _seq: Array = []
var _seq_i: int = 0
var _seq_left: float = 0.0
var _loop: bool = false
## Depois de uma sequência sem laço, a que vem (ex.: erguer o machado -> segurar tremendo).
var _next: Array = []
var _next_loop: bool = false
## Rastro do golpe ativo (desenhado estritamente dentro da hitbox do golpe).
var _smear: Smear = Smear.NONE
var _smear_t: float = 0.0
var _smear_dur: float = 0.22
## A sala tem a cena da morte (CarrascoFarewell): ele fica de joelhos até `crumble()`.
var waits_farewell: bool = false


func setup(boss: VilaCarrasco) -> void:
	_boss = boss
	_blend_sprite = Sprite2D.new()
	_blend_sprite.name = "FrameBlend"
	_blend_sprite.texture = SHEET
	_blend_sprite.hframes = COLUMNS
	_blend_sprite.vframes = ROWS
	_blend_sprite.scale = Vector2(SCALE, SCALE)
	_blend_sprite.offset = Vector2(0, OFFSET_Y)
	_blend_sprite.visible = false
	add_child(_blend_sprite)
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.texture = SHEET
	_sprite.hframes = COLUMNS
	_sprite.vframes = ROWS
	_sprite.scale = Vector2(SCALE, SCALE)
	_sprite.offset = Vector2(0, OFFSET_Y)
	add_child(_sprite)
	_axe = Sprite2D.new()
	_axe.name = "MachadoNaCorrente"
	_axe.texture = AXE
	_axe.scale = Vector2(SCALE, SCALE)
	# centrado na ponta (a hitbox): a corrente prende no fim do cabo, a lâmina vai à frente
	_axe.visible = false
	add_child(_axe)
	_fx_layer = Node2D.new()
	_fx_layer.name = "FxLayer"
	_fx_layer.z_index = 1
	_fx_layer.draw.connect(_draw_fx)
	add_child(_fx_layer)
	_embers = _make_ember_particles()
	add_child(_embers)
	boss.state_changed.connect(_on_state_changed)
	boss.health_changed.connect(_on_health_changed)
	boss.mercy_hit.connect(_on_mercy_hit)
	boss.getting_up.connect(_on_getting_up)
	boss.got_up.connect(_on_got_up)
	boss.died.connect(_on_died)
	_on_state_changed(boss.state)
	_last_frame = _sprite.frame


func _make_ember_particles() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "BrasasForja"
	p.z_index = 2
	p.emitting = false
	p.amount = 14
	p.lifetime = 0.42
	p.randomness = 0.35
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 10.0
	p.direction = Vector2(-0.4, -1.0)
	p.spread = 70.0
	p.gravity = Vector2(0.0, 65.0)
	p.initial_velocity_min = 24.0
	p.initial_velocity_max = 68.0
	p.damping_min = 20.0
	p.damping_max = 45.0
	p.scale_amount_min = 1.6
	p.scale_amount_max = 3.2
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.58, 0.95),
		Color(1.0, 0.48, 0.12, 0.8),
		Color(0.35, 0.12, 0.05, 0.0),
	])
	p.color_ramp = grad
	return p


## Quadros `frames` da linha `row`, cada um por `each` s.
func _frames(row: Row, frames: Array, each: float) -> Array:
	var seq: Array = []
	for f: int in frames:
		seq.append([row * COLUMNS + f, each])
	return seq


func _play(seq: Array, loop: bool = false, next: Array = [], next_loop: bool = true) -> void:
	_seq = seq
	_seq_i = 0
	_seq_left = seq[0][1]
	_loop = loop
	_next = next
	_next_loop = next_loop
	_sprite.frame = seq[0][0]


func _idle() -> Array:
	return _frames(Row.IDLE, [0, 1, 2, 3, 4, 3, 2, 1], 0.16)


func _start_smear(kind: Smear, dur: float) -> void:
	_smear = kind
	_smear_t = 0.0
	_smear_dur = maxf(dur, 0.08)


func _spawn_dust(local_x: float) -> void:
	if _boss == null or _boss.get_parent() == null:
		return
	var d := DUST_SCENE.instantiate() as Node2D
	if d == null:
		return
	d.global_position = _boss.global_position + Vector2(local_x * _boss.facing_direction, -2.0)
	_boss.get_parent().add_child(d)


func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, w: float = 3.6, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "w": w, "sy": sy})


func _on_state_changed(state: VilaCarrasco.State) -> void:
	var b := _boss
	_state_time = 0.0
	_sprite.self_modulate = Color.WHITE
	_embers.emitting = false
	match state:
		VilaCarrasco.State.DORMANT:
			_play(_idle(), true)
		VilaCarrasco.State.WALK:
			_play(_frames(Row.WALK, [0, 1, 2, 3, 4], 0.14), true)
		VilaCarrasco.State.TURN:
			_play(_frames(Row.TURN, [0, 1, 2], b.turn_time / 3.0))
		VilaCarrasco.State.CHOP_WINDUP:
			_sx = 0.9
			_sy = 1.12
			_play(_frames(Row.CHOP_RAISE, [0, 1, 2, 3], 0.08), false, _frames(Row.CHOP_HOLD, [0, 1], 0.12))
		VilaCarrasco.State.CHOP:
			_sx = 1.18
			_sy = 0.85
			_play(_frames(Row.CHOP, [0, 1], b.chop_active / 2.0))
			_start_smear(Smear.CHOP, b.chop_active + 0.08)
		VilaCarrasco.State.CHOP_STUCK:
			# cravado (a janela de bater) e, no fim, arranca o machado do chão e volta ao ombro
			_sx = 1.22
			_sy = 0.82
			_emit_ring(Vector2(44.0, -4.0), 14.0, 125.0, 0.36, ORANGE, 4.2, 0.28)
			var stuck := b.chop_stuck
			_play(_frames(Row.CHOP, [2, 3], stuck * 0.3) + _frames(Row.PULL, [0, 1, 2], stuck * 0.4 / 3.0))
			_spawn_dust(44.0)
		VilaCarrasco.State.SWEEP_WINDUP:
			_sx = 0.92
			_sy = 1.08
			_play(_frames(Row.SWEEP_WINDUP, [0, 1], b.sweep_windup / 2.0))
		VilaCarrasco.State.SWEEP:
			_sx = 1.16
			_sy = 0.88
			_emit_ring(Vector2(34.0, -34.0), 16.0, 95.0, 0.3, STEEL, 3.2, 0.45)
			_play(_frames(Row.SWEEP, [0, 1, 2], b.sweep_active / 3.0))
			_start_smear(Smear.SWEEP, b.sweep_active + 0.07)
			_spawn_dust(34.0)
		VilaCarrasco.State.SWEEP_RECOVER:
			_play(_frames(Row.SWEEP, [3], b.sweep_recover * 0.6), false, _idle())
		VilaCarrasco.State.GRAB_WINDUP:
			# preparo: mão fechada/recuada antes de avançar
			_sx = 0.9
			_sy = 1.1
			_play(_frames(Row.GRAB, [0], b.grab_windup))
			_embers.position = Vector2(18.0, -52.0)
			_embers.emitting = true
		VilaCarrasco.State.GRAB:
			# mão e corrente estendidas para a frente durante toda a janela ativa da GrabHitbox
			_sx = 1.2
			_sy = 0.86
			_emit_ring(Vector2(28.0, -52.0), 12.0, 78.0, 0.28, ORANGE, 3.5)
			_play(_frames(Row.GRAB, [1, 2], b.grab_active * 0.35))
			_start_smear(Smear.GRAB, b.grab_active + 0.06)
		VilaCarrasco.State.GRAB_RECOVER:
			_play(_frames(Row.GRAB_THROW, [0, 1, 2, 3], b.grab_recover / 4.0), false, _idle())
		VilaCarrasco.State.CHAIN_WINDUP:
			_sx = 0.92
			_sy = 1.08
			_play(_frames(Row.CHAIN_WINDUP, [0, 1, 2, 3], b.chain_windup / 4.0))
			_embers.position = Vector2(-10.0, -64.0)
			_embers.emitting = true
		VilaCarrasco.State.CHAIN_OUT, VilaCarrasco.State.CHAIN_BACK:
			_seq = [] # o quadro segue a ponta da corrente (_chain_frame)
			_embers.emitting = true
		VilaCarrasco.State.CHAIN_RECOVER:
			_play(_frames(Row.CHAIN_PULL, [3], b.chain_recover * 0.5), false, _idle())
		VilaCarrasco.State.PARRIED:
			# o tranco do parry: a mesma tira do dano, mais lenta
			_smear = Smear.NONE
			_play(_frames(Row.HURT, [0, 1, 2], b.parry_recoil_time / 3.0), false, _idle())
		VilaCarrasco.State.STAGGER:
			_smear = Smear.NONE
			_play(_frames(Row.STUN, [0, 1, 2, 3, 2, 1], 0.18), true)
		VilaCarrasco.State.PHASE:
			_sx = 1.15
			_sy = 0.88
			_emit_ring(Vector2(0.0, -56.0), 20.0, 200.0, 0.58, ORANGE, 4.8)
			_emit_ring(Vector2(0.0, -56.0), 12.0, 130.0, 0.42, EMBER_HOT, 3.0)
			_play(_frames(Row.PHASE, [0, 1, 2, 3, 4], b.phase_time / 5.0))
		VilaCarrasco.State.DEAD:
			_smear = Smear.NONE
			pass # _on_died


## Levou dano andando: o tranco da tira de dano (golpes e avisos não são interrompidos: ele é um chefe).
func _on_health_changed(_current: int, _maximum: int) -> void:
	if _boss.is_dead or not _boss.state in [VilaCarrasco.State.WALK, VilaCarrasco.State.DORMANT]:
		return
	_play(_frames(Row.HURT, [0, 1, 2], 0.09), false, _frames(Row.WALK, [0, 1, 2, 3, 4], 0.14))


func _on_mercy_hit() -> void:
	if _boss.is_dead:
		return
	_play(_frames(Row.MERCY_FALL, [0, 1, 2, 3, 4], _boss.mercy_impact_time / 5.0))


func _on_getting_up() -> void:
	_play(_frames(Row.MERCY_GETUP, [0, 1, 2, 3], _boss.getup_time / 4.0))


func _on_got_up() -> void:
	_on_state_changed(_boss.state)


## Morre: cai de joelhos, tomba e vira cinzas (o machado fica no chão).
func _on_died() -> void:
	_embers.emitting = false
	_sprite.self_modulate = Color.WHITE
	if waits_farewell:
		_play(_frames(Row.DEATH, [0, 1, 2, 3, 4], 0.34))
	else:
		_play(_frames(Row.DEATH, [0, 1, 2, 3, 4], 0.22) + _frames(Row.ASH, [0, 1, 2, 3, 4], 0.3))

## Vira cinzas (fim da cena); o capuz e o machado ficam no chão.
func crumble() -> void:
	_play(_frames(Row.ASH, [0, 1, 2, 3, 4], 0.36))

## O que sobra dele, para quem volta à sala: um sprite parado, com o pé na origem.
static func remains() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = SHEET
	s.hframes = COLUMNS
	s.vframes = ROWS
	s.frame = Row.ASH * COLUMNS + 4
	s.scale = Vector2(SCALE, SCALE)
	s.offset = Vector2(0, OFFSET_Y)
	return s


func _process(delta: float) -> void:
	if _boss == null:
		return
	_time += delta
	_state_time += delta
	if _smear != Smear.NONE:
		_smear_t += delta
		if _smear_t >= _smear_dur:
			_smear = Smear.NONE
	var on_chain := _boss.state in [VilaCarrasco.State.CHAIN_OUT, VilaCarrasco.State.CHAIN_BACK]
	if on_chain:
		_sprite.frame = _chain_frame()
	elif not _seq.is_empty():
		_advance(delta)
	_axe.visible = on_chain and _boss.chain_length > AXE_OUT
	if _axe.visible:
		_axe.position = Vector2(_boss.chain_length, -_boss.chain_height)
		_embers.position = Vector2(_boss.chain_length - 16.0, -_boss.chain_height)
	elif on_chain:
		_embers.position = Vector2(ART_CHAIN_END, ART_CHAIN_Y)
	# Calor de brasa integrado no próprio sprite durante avisos não aparáveis (sem círculo chapado).
	if not _boss.is_dead and _boss.state in VilaCarrasco.UNPARRYABLE_WINDUPS:
		var pulse := 0.5 + 0.5 * sin(_time * 16.0)
		_sprite.self_modulate = Color(1.0 + 0.28 * pulse, 1.0 - 0.04 * pulse, 1.0 - 0.22 * pulse, 1.0)
	else:
		_sprite.self_modulate = Color.WHITE

	# Frame-blending sutil, respiração pesada e inclinação dinâmica
	if _blend_sprite != null:
		if _last_frame >= 0 and _sprite.frame != _last_frame and not _boss.is_dead:
			_blend_sprite.frame = _last_frame
			_blend_sprite.rotation = _sprite.rotation
			_blend_sprite.scale = _sprite.scale
			_blend_alpha = 0.30
			_blend_sprite.visible = true
		_last_frame = _sprite.frame
		if _blend_alpha > 0.0:
			_blend_alpha = maxf(_blend_alpha - delta * 5.0, 0.0)
			_blend_sprite.modulate = Color(1.0, 0.9, 0.82, _blend_alpha)
			if _blend_alpha <= 0.01:
				_blend_sprite.visible = false
	if not _boss.is_dead:
		var target_rot := 0.0
		match _boss.state:
			VilaCarrasco.State.WALK:
				target_rot = clampf(_boss.velocity.x * float(_boss.facing_direction) * 0.00042, -0.07, 0.08)
			VilaCarrasco.State.CHOP_WINDUP, VilaCarrasco.State.SWEEP_WINDUP, VilaCarrasco.State.GRAB_WINDUP:
				target_rot = -0.075
			VilaCarrasco.State.CHOP, VilaCarrasco.State.SWEEP, VilaCarrasco.State.GRAB:
				target_rot = 0.095
		_sprite.rotation = lerpf(_sprite.rotation, target_rot, minf(delta * 11.0, 1.0))
		_sx = lerpf(_sx, 1.0, minf(delta * 9.0, 1.0))
		_sy = lerpf(_sy, 1.0, minf(delta * 9.0, 1.0))
		var b := sin(_time * 1.9) * 0.015
		_sprite.scale = Vector2(SCALE * _sx * (1.0 - b * 0.55), SCALE * _sy * (1.0 + b))
	else:
		_sprite.rotation = lerpf(_sprite.rotation, 0.0, minf(delta * 8.0, 1.0))
		_sprite.scale = _sprite.scale.lerp(Vector2(SCALE, SCALE), minf(delta * 8.0, 1.0))

	for i in range(_rings.size() - 1, -1, -1):
		_rings[i]["t"] = float(_rings[i]["t"]) + delta
		if float(_rings[i]["t"]) >= float(_rings[i]["dur"]):
			_rings.remove_at(i)

	queue_redraw()
	_fx_layer.queue_redraw()


func _advance(delta: float) -> void:
	_seq_left -= delta
	while _seq_left <= 0.0:
		if _seq_i + 1 < _seq.size():
			_seq_i += 1
		elif _loop:
			_seq_i = 0
		elif not _next.is_empty():
			_play(_next, _next_loop)
			return
		else:
			_seq_left = INF # fica no último quadro
			return
		_seq_left += _seq[_seq_i][1]
		_sprite.frame = _seq[_seq_i][0]


## Indo: braço à frente e o machado sai da mão. Voltando: puxa a corrente e pega o machado no fim.
func _chain_frame() -> int:
	var far := _boss.chain_length > AXE_OUT
	if _boss.state == VilaCarrasco.State.CHAIN_OUT:
		return Row.CHAIN_THROW * COLUMNS + (2 if far else (1 if _boss.chain_length > 20.0 else 0))
	if far:
		return Row.CHAIN_PULL * COLUMNS + (int(_time * 8.0) % 2) # mão sobre mão
	return Row.CHAIN_PULL * COLUMNS + (2 if _boss.chain_length > 20.0 else 3)


func _draw() -> void:
	if _boss == null or _boss.is_dead:
		return
	if _axe.visible:
		var butt := Vector2(_boss.chain_length - AXE.get_width() * SCALE * 0.5 + 2.0, -_boss.chain_height)
		_draw_chain(Vector2(ART_CHAIN_END - 4.0, ART_CHAIN_Y), butt)


const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")


## Camada frontal (z_index = 1): rastros de golpe e brilhos de aviso sempre acima do sprite.
func _draw_fx() -> void:
	if _boss == null or _boss.is_dead:
		return
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		_fx_layer.draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2(1.0, float(r["sy"])))
		_fx_layer.draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.85))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_telegraph_glints()
	if _smear != Smear.NONE:
		_draw_smear()
	if _boss.is_stunned:
		_draw_glint(Vector2(0.0, -114.0), 11.0 + 2.5 * sin(_time * 8.0), STUN_GOLD, Color.WHITE, 0.85)


## Brilhos discretos no gume/mão integrados à pose (aço frio nos aparáveis, brasa nos não aparáveis).
func _draw_telegraph_glints() -> void:
	match _boss.state:
		VilaCarrasco.State.CHOP_WINDUP:
			if _state_time >= 0.25:
				var pulse := 0.55 + 0.45 * sin(_time * 18.0)
				_draw_glint(Vector2(-8.0, -116.0), 10.0 + 4.0 * pulse, STEEL, Color.WHITE, 0.65 * pulse)
		VilaCarrasco.State.SWEEP_WINDUP:
			var t := clampf(_state_time / maxf(_boss.sweep_windup, 0.01), 0.0, 1.0)
			_draw_glint(Vector2(-24.0, -18.0), 9.0 + 6.0 * t, STEEL, Color.WHITE, 0.8 * sin(t * PI))
		VilaCarrasco.State.GRAB_WINDUP:
			var t := clampf(_state_time / maxf(_boss.grab_windup, 0.01), 0.0, 1.0)
			var size := 11.0 + 9.0 * t + 2.0 * sin(_time * 24.0)
			_draw_glint(Vector2(20.0, -52.0), size, ORANGE, EMBER_HOT, 0.75 + 0.25 * t)
		VilaCarrasco.State.CHAIN_WINDUP:
			var t := clampf(_state_time / maxf(_boss.chain_windup, 0.01), 0.0, 1.0)
			var pos := Vector2(-12.0, -66.0).lerp(Vector2(14.0, -60.0), t * 0.5)
			var size := 12.0 + 11.0 * t + 2.5 * sin(_time * 22.0)
			_draw_glint(pos, size, ORANGE, EMBER_HOT, 0.78 + 0.22 * t)


## Estrela de quatro pontas com halo suave (brilho de lâmina ou ferro em brasa).
func _draw_glint(pos: Vector2, radius: float, outer: Color, core: Color, alpha: float) -> void:
	if alpha <= 0.02:
		return
	_fx_layer.draw_circle(pos, radius * 0.55, Color(outer, alpha * 0.22))
	var thin := radius * 0.16
	var h_pts := PackedVector2Array([
		pos + Vector2(-radius, 0.0),
		pos + Vector2(0.0, -thin),
		pos + Vector2(radius, 0.0),
		pos + Vector2(0.0, thin),
	])
	var v_pts := PackedVector2Array([
		pos + Vector2(0.0, -radius * 0.82),
		pos + Vector2(thin, 0.0),
		pos + Vector2(0.0, radius * 0.82),
		pos + Vector2(-thin, 0.0),
	])
	_fx_layer.draw_colored_polygon(h_pts, Color(outer, alpha * 0.85))
	_fx_layer.draw_colored_polygon(v_pts, Color(outer, alpha * 0.85))
	_fx_layer.draw_circle(pos, radius * 0.2, Color(core, alpha))


## Rastros pintados estritamente dentro da hitbox de cada golpe (aço frio + fio de brasa).
func _draw_smear() -> void:
	var progress := clampf(_smear_t / _smear_dur, 0.0, 1.0)
	var fade := pow(1.0 - progress, 1.35)
	match _smear:
		Smear.CHOP:
			# Dentro de ChopHitbox: x [8..60], y [-90..-2]
			var outer := PackedVector2Array([
				Vector2(12.0, -88.0),
				Vector2(34.0, -82.0),
				Vector2(52.0, -64.0),
				Vector2(59.0, -36.0),
				Vector2(54.0, -6.0),
			])
			var inner := PackedVector2Array([
				Vector2(10.0, -76.0),
				Vector2(24.0, -68.0),
				Vector2(36.0, -50.0),
				Vector2(40.0, -28.0),
				Vector2(36.0, -5.0),
			])
			_draw_ribbon(outer, inner, fade, true)
		Smear.SWEEP:
			# Dentro de SweepHitbox: x [0..68], y [-27..-1]
			var outer := PackedVector2Array([
				Vector2(4.0, -6.0),
				Vector2(22.0, -4.0),
				Vector2(44.0, -5.0),
				Vector2(62.0, -9.0),
				Vector2(67.0, -16.0),
			])
			var inner := PackedVector2Array([
				Vector2(4.0, -16.0),
				Vector2(20.0, -19.0),
				Vector2(40.0, -22.0),
				Vector2(56.0, -21.0),
				Vector2(65.0, -17.0),
			])
			_draw_ribbon(outer, inner, fade, true)
		Smear.GRAB:
			# Dentro de GrabHitbox: x [8..52], y [-77..-13]
			var outer := PackedVector2Array([
				Vector2(10.0, -64.0),
				Vector2(24.0, -62.0),
				Vector2(38.0, -57.0),
				Vector2(50.0, -48.0),
			])
			var inner := PackedVector2Array([
				Vector2(10.0, -36.0),
				Vector2(24.0, -38.0),
				Vector2(38.0, -41.0),
				Vector2(50.0, -45.0),
			])
			_draw_ribbon(outer, inner, fade * 0.85, false)


func _draw_ribbon(outer: PackedVector2Array, inner: PackedVector2Array, alpha: float, steel_core: bool) -> void:
	var n := outer.size()
	if n < 2 or alpha <= 0.02:
		return
	var poly := PackedVector2Array()
	var cols := PackedColorArray()
	var base_col := STEEL if steel_core else ORANGE
	var tail_col := STEEL_SHADOW if steel_core else Color(0.55, 0.22, 0.06)
	for i in n:
		var u := float(i) / float(n - 1)
		poly.append(outer[i])
		cols.append(Color(base_col, alpha * (0.14 + 0.78 * u)))
	for i in range(n - 1, -1, -1):
		var u := float(i) / float(n - 1)
		poly.append(inner[i])
		cols.append(Color(tail_col, alpha * 0.16 * u))
	_fx_layer.draw_polygon(poly, cols)
	# Fio de brasa na borda cortante (tom do Abismo).
	for i in range(n - 1):
		var u := float(i + 1) / float(n - 1)
		var rim := Color(ORANGE, alpha * (0.28 + 0.68 * u))
		_fx_layer.draw_line(outer[i], outer[i + 1], rim, 2.2 * u + 0.8, true)


## Corrente forjada em 3 tons com elos alternados e catenária física (peso + leve balanço ao puxar).
func _draw_chain(from: Vector2, to: Vector2) -> void:
	var dist := from.distance_to(to)
	if dist < 4.0:
		return
	var links := maxi(int(dist / 8.5), 2)
	var pulling := _boss.state == VilaCarrasco.State.CHAIN_BACK
	var sag_max := (11.0 if pulling else 4.5) * clampf(dist / 220.0, 0.25, 1.0)
	var pts: Array[Vector2] = []
	for i in range(links + 1):
		var u := float(i) / float(links)
		var p := from.lerp(to, u)
		var sag := sin(u * PI) * sag_max
		var whip := sin(_time * 24.0 - u * 7.0) * (2.2 if pulling else 0.7) * sin(u * PI)
		pts.append(p + Vector2(0.0, sag + whip))
	for i in links:
		var a := pts[i]
		var b := pts[i + 1]
		var mid := (a + b) * 0.5
		var dir := (b - a).normalized()
		var nrm := Vector2(-dir.y, dir.x)
		if i % 2 == 0:
			# Elo de lado (oval alongado com contorno, corpo de ferro e brilho superior)
			_draw_chain_link_flat(mid, dir, nrm, 4.6, 2.6)
		else:
			# Elo de perfil (estreito, conectando os elos planos)
			draw_line(a + dir * 0.8, b - dir * 0.8, CHAIN_OUTLINE, 4.0, true)
			draw_line(a + dir * 1.2, b - dir * 1.2, CHAIN_BODY, 2.2, true)
			draw_line(a + dir * 1.6 - nrm * 0.5, b - dir * 1.6 - nrm * 0.5, CHAIN_HIGHLIGHT, 0.9, true)


func _draw_chain_link_flat(center: Vector2, dir: Vector2, nrm: Vector2, rx: float, ry: float) -> void:
	var segs := 8
	var outer_ring := PackedVector2Array()
	var inner_ring := PackedVector2Array()
	for s in range(segs + 1):
		var ang := TAU * float(s) / float(segs)
		var c := cos(ang)
		var sn := sin(ang)
		outer_ring.append(center + dir * (c * rx) + nrm * (sn * ry))
		inner_ring.append(center + dir * (c * (rx - 1.1)) + nrm * (sn * (ry - 0.8)))
	draw_polyline(outer_ring, CHAIN_OUTLINE, 2.6, true)
	draw_polyline(inner_ring, CHAIN_BODY, 1.5, true)
	# Brilho metálico na metade de cima do elo
	draw_line(center - dir * (rx * 0.55) - nrm * (ry * 0.55), center + dir * (rx * 0.55) - nrm * (ry * 0.55), CHAIN_HIGHLIGHT, 0.9, true)

