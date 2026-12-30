extends Node2D
class_name BossGuardiaoVisuals

## Visual do Guardião das Sombras: monta as animações a partir da folha guardiao_sheet.png
## (gerada por tools/art/process_art.py) e toca a de cada estado da IA.
## Só escuta sinais do BossGuardiao; não decide nada de jogo.
## Nós filhos: Sprite (AnimatedSprite2D, pés na origem), Smoke (CPUParticles2D da fase 2),
## SlashArc (Sprite2D com o arco do corte, assets/vfx/guardiao_corte.png: mostra o alcance de cada golpe),
## EnergyGather (CPUParticles2D: o eco convergindo na glaive no aviso do golpe carregado).
##
## Golpe largo comum × carregado: a pose de aviso é a mesma, mas no carregado ele fica parado, o corpo
## pulsa em teal, partículas teal são puxadas para a glaive e toca um coro que sobe. O arco sai teal.
##
## Cada animação "com tempo" (aviso, golpe, recuperação) é tocada para durar exatamente o tempo
## do estado na IA: os avisos passam pelos quadros em 70% do tempo e SEGURAM o último quadro
## (a pose de aviso fica parada na tela até o golpe sair).

const SHEET: Texture2D = preload("res://assets/sprites/enemy/guardiao_sheet.png")
## Medidas da folha (iguais ao guardiao_sheet.json; o teste boss_guardiao_check confere).
const CELL := Vector2i(252, 240)
const BASELINE_Y: int = 212
const ROWS: Dictionary = {
	&"idle": [0, 5], &"walk": [1, 4], &"turn": [2, 3], &"sweep_windup": [3, 5], &"sweep": [4, 4],
	&"sweep_recover": [5, 4], &"recover": [6, 3], &"charge_windup": [7, 4], &"charge": [8, 4],
	&"charge_stop": [9, 4], &"rise_windup": [10, 4], &"rise": [11, 4], &"backhand": [12, 4],
	&"phase_down": [13, 5], &"phase_up": [14, 5], &"sink": [15, 5], &"emerge": [16, 5],
	&"hurt": [17, 3], &"death_a": [18, 5], &"death_b": [19, 5], &"stagger": [20, 4],
	&"mercy_fall": [21, 5], &"mercy_getup": [22, 4], &"walk_b": [23, 4],
}
## Animações do jogo: [linha da folha, quadros usados, peso de cada quadro, em laço, (opcional) mais quadros de
## outra linha: [linha, quadros]]. O andar tem 8 quadros em duas linhas (a folha só tem 5 colunas).
## O peso diz quanto cada quadro fica na tela em relação aos outros.
const ANIMS: Dictionary = {
	&"idle": [&"idle", [0, 1, 2, 3, 4], [], true],
	&"walk": [&"walk", [0, 1, 2, 3], [], true, [&"walk_b", [0, 1, 2, 3]]], # 1ª metade (G3a) + 2ª (G3b)
	&"turn": [&"turn", [0, 1, 2], [], false],
	&"sweep_windup": [&"sweep_windup", [0, 1, 2, 3, 4], [], false],
	&"sweep": [&"sweep", [0, 1, 2, 3], [1, 1.4, 1, 1], false],
	&"sweep_recover": [&"sweep_recover", [0, 1, 2, 3], [3, 1, 1, 1], false], # lâmina cravada segura mais
	&"backhand": [&"backhand", [0, 1, 2, 3], [1.4, 1, 1, 1], false],
	&"charge_windup": [&"charge_windup", [0, 1, 2, 3], [], false],
	&"charge": [&"charge", [0, 1, 2, 3], [], true],
	&"charge_stop": [&"charge_stop", [0, 1, 2, 3], [1, 1, 1.5, 1.5], false],
	&"rise_windup": [&"rise_windup", [0, 1, 2, 3], [], false],
	&"rise": [&"rise", [0, 1, 2, 3], [], false],
	&"rise_recover": [&"recover", [0, 1, 2], [2, 1, 1], false],
	&"sink": [&"sink", [0, 1, 2, 3, 4], [], false],
	&"pool": [&"emerge", [0], [], false], # só a poça: aparece no destino antes de ele sair
	&"emerge": [&"emerge", [1, 2, 3, 4], [], false],
	&"phase_down": [&"phase_down", [0, 1, 2, 3, 4], [1, 1, 1, 1.5, 2], false],
	&"phase_up": [&"phase_up", [0, 1, 2, 3, 4], [2, 1, 1, 1, 1.5], false],
	&"hurt": [&"hurt", [0, 1, 2], [], false],
	&"death_a": [&"death_a", [0, 1, 2, 3, 4], [], false],
	&"death_b": [&"death_b", [0, 1, 2, 3, 4], [1, 1, 1, 1.5, 2], false],
	&"last_light": [&"death_a", [0], [], false],
	&"last_kneel": [&"phase_down", [0, 1, 2, 3], [1.2, 1, 1, 0.6], false],
	&"stagger": [&"stagger", [0, 1], [1, 1.5], false], # postura quebrada: o tranco
	&"stagger_loop": [&"stagger", [2, 3], [], true], # apoiado na glaive, cambaleando
	&"mercy_fall": [&"mercy_fall", [0, 1, 2, 3, 4], [1, 1, 1, 1, 2], false], # golpe de misericórdia: cai de joelhos
	&"mercy_getup": [&"mercy_getup", [0, 1, 2, 3], [1, 1, 1, 1.5], false], # levanta e retoma a glaive
}
## Quadros por segundo das animações em laço (fase 2: × phase2_speed).
const LOOP_FPS: Dictionary = { &"idle": 6.0, &"walk": 6.0, &"charge": 12.0, &"stagger_loop": 3.0 }
## Fração do aviso usada para passar pelos quadros; o resto segura a pose final.
const WINDUP_PLAY: float = 0.7
const DEATH_A_TIME: float = 1.4
const DEATH_B_TIME: float = 1.8
const DEATH_FADE_TIME: float = 1.0

@export var phase2_speed: float = 1.15
## Andar a esta velocidade toca o andar em velocidade normal.
@export var walk_reference_speed: float = 45.0
## Fase 2: tom do corpo (a armadura rachada puxa para o teal).
@export var phase2_tint: Color = Color(0.86, 1.0, 1.04)

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var smoke: CPUParticles2D = $Smoke
@onready var slash_arc: Sprite2D = $SlashArc
@onready var energy_gather: CPUParticles2D = $EnergyGather

## Brilho do corpo no aviso do golpe carregado (pulsa entre o normal e isto).
const ENERGY_GLOW := Color(0.7, 1.45, 1.4)
## Golpe que não dá para aparar: o corpo pulsa em laranja e um brilho laranja acende no elmo.
const PARRY_SPARK: Script = preload("res://scripts/vfx/parry_spark.gd")
const UNPARRYABLE_TINT := Color(1.7, 0.85, 0.4)
const UNPARRYABLE_GLINT_OFFSET := Vector2(6, -86)
const ARC_TEAL := Color(0.6, 1.3, 1.25)
var _glow_tween: Tween

## Arco do corte de cada golpe: [posição, rotação (graus), espelhado, escala]. A arte varre da
## esquerda (atrás) para a direita (frente) rente ao chão; o Visual já espelha pelo facing.
const ARCS: Dictionary = {
	&"sweep": [Vector2(80, -46), 0.0, false, Vector2(0.48, 0.42)],
	&"backhand": [Vector2(-66, -50), 0.0, true, Vector2(0.38, 0.42)],
	&"rise": [Vector2(30, -118), -75.0, false, Vector2(0.42, 0.45)],
}
const ARC_TIME: float = 0.3
var _arc_tween: Tween

## Na arena das Ruínas ele não se desfaz: cambaleia, se ajoelha e vira estátua (GuardiaoArena liga isto e assume no knelt).
signal knelt
const LAST_LIGHT_TIME: float = 1.0
const KNEEL_TIME: float = 0.7
var becomes_statue: bool = false
var _boss: BossGuardiao
## Dormindo (sala 8): ajoelhado no último quadro do phase_down, cor de pedra, poeira caindo.
const STONE_TINT := Color(0.6, 0.63, 0.68)
const WAKE_FLASH := Color(0.75, 1.4, 1.35)
var _dormant: bool = false
var _dormant_dust: CPUParticles2D
var _hurt_playing: bool = false
var _fluid_time: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _sx: float = 1.0
var _sy: float = 1.0
var _ghost_cd: float = 0.0
var _blend_sprite: Sprite2D
var _blend_alpha: float = 0.0
var _last_tex: Texture2D
var _fx_layer: Node2D
var _rings: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()

const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")

func _ready() -> void:
	_rng.randomize()
	sprite.sprite_frames = build_frames()
	sprite.centered = true
	sprite.offset = Vector2(0.0, CELL.y / 2.0 - BASELINE_Y)
	_base_scale = sprite.scale
	smoke.emitting = false
	energy_gather.emitting = false
	_blend_sprite = Sprite2D.new()
	_blend_sprite.name = "FrameBlend"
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
	_fx_layer.draw.connect(_draw_fluid_fx)
	add_child(_fx_layer)

## SpriteFrames com todas as animações de ANIMS (AtlasTexture de cada quadro da folha).
static func build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name: StringName in ANIMS:
		var spec: Array = ANIMS[anim_name]
		var weights: Array = spec[2]
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, spec[3])
		frames.set_animation_speed(anim_name, LOOP_FPS.get(anim_name, 1.0))
		var cells: Array = [] # [linha, coluna] de cada quadro, na ordem
		for col: int in spec[1]:
			cells.append([ROWS[spec[0]][0], col])
		if spec.size() > 4:
			for col: int in spec[4][1]:
				cells.append([ROWS[spec[4][0]][0], col])
		for i: int in cells.size():
			var atlas := AtlasTexture.new()
			atlas.atlas = SHEET
			atlas.region = Rect2(cells[i][1] * CELL.x, cells[i][0] * CELL.y, CELL.x, CELL.y)
			frames.add_frame(anim_name, atlas, float(weights[i]) if i < weights.size() else 1.0)
	return frames

func setup(boss: BossGuardiao) -> void:
	_boss = boss
	boss.state_changed.connect(_on_state_changed)
	boss.health_changed.connect(_on_health_changed)
	boss.phase_changed.connect(_on_phase_changed)
	boss.died.connect(_on_died)
	boss.mercy_started.connect(_on_mercy_started)
	boss.mercy_hit.connect(_on_mercy_hit)
	boss.getting_up.connect(_on_getting_up)
	sprite.animation_finished.connect(_on_animation_finished)
	_on_state_changed(boss.state)

func _process(delta: float) -> void:
	_fluid_time += delta
	_update_fluid_fx(delta)
	if _boss == null:
		return
	# Frame-blending sutil entre quadros do AnimatedSprite2D
	if _blend_sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation):
		var cur_tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if _last_tex != null and cur_tex != _last_tex and not _dormant and not _boss.is_dead:
			_blend_sprite.texture = _last_tex
			_blend_sprite.position = sprite.position
			_blend_sprite.rotation = sprite.rotation
			_blend_sprite.scale = sprite.scale
			_blend_alpha = 0.32
			_blend_sprite.visible = true
		_last_tex = cur_tex
		if _blend_alpha > 0.0:
			_blend_alpha = maxf(_blend_alpha - delta * 5.0, 0.0)
			_blend_sprite.modulate = Color(0.86, 0.98, 1.0, _blend_alpha * sprite.modulate.a)
			if _blend_alpha <= 0.01:
				_blend_sprite.visible = false

	if _boss.is_dead or _dormant:
		sprite.rotation = lerpf(sprite.rotation, 0.0, minf(delta * 8.0, 1.0))
		sprite.scale = sprite.scale.lerp(_base_scale, minf(delta * 8.0, 1.0))
		return

	if not _hurt_playing and _boss.state == BossGuardiao.State.WALK:
		var moving := absf(_boss.velocity.x) > 1.0
		_play_loop(&"walk" if moving else &"idle")
		if moving:
			sprite.speed_scale = _loop_scale() * clampf(absf(_boss.velocity.x) / walk_reference_speed, 0.5, 2.0)

	# Inclinação dinâmica + respiração pesada de armadura
	var target_rot := 0.0
	match _boss.state:
		BossGuardiao.State.WALK:
			target_rot = clampf(_boss.velocity.x * float(_boss.facing_direction) * 0.00045, -0.07, 0.09)
		BossGuardiao.State.CHARGE:
			target_rot = 0.12
			_ghost_cd -= delta
			if _ghost_cd <= 0.0:
				_ghost_cd = 0.042
				_spawn_ghost(Color(0.55, 0.94, 0.96, 0.36), 0.2)
		BossGuardiao.State.SWEEP_WINDUP, BossGuardiao.State.ENERGY_WINDUP, BossGuardiao.State.CHARGE_WINDUP:
			target_rot = -0.08
		BossGuardiao.State.SWEEP, BossGuardiao.State.ENERGY, BossGuardiao.State.RISE:
			target_rot = 0.10
		_:
			_ghost_cd = 0.0
	sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 11.0, 1.0))
	_sx = lerpf(_sx, 1.0, minf(delta * 9.0, 1.0))
	_sy = lerpf(_sy, 1.0, minf(delta * 9.0, 1.0))
	var b := sin(_fluid_time * (2.6 if _boss.phase == 2 else 1.8)) * 0.015
	sprite.scale = Vector2(_base_scale.x * _sx * (1.0 - b * 0.55), _base_scale.y * _sy * (1.0 + b))

func _spawn_ghost(tint_col: Color, dur: float = 0.18) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return
	var g := Sprite2D.new()
	g.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	g.centered = sprite.centered
	g.offset = sprite.offset
	g.global_position = sprite.global_position
	g.global_rotation = sprite.global_rotation
	g.scale = sprite.global_scale
	g.z_index = z_index - 1
	g.modulate = tint_col
	scene.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(g.queue_free)

func _emit_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, w: float = 3.2, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "w": w, "sy": sy})

func _emit_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var spd := _rng.randf_range(spd_min, spd_max)
		_sparks.append({"pos": pos, "vel": Vector2(cos(ang), sin(ang)) * spd, "sz": _rng.randf_range(2.2, 4.8), "t": 0.0, "dur": _rng.randf_range(0.24, 0.46), "col": col})

func _update_fluid_fx(delta: float) -> void:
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
		v *= maxf(1.0 - delta * 3.8, 0.0)
		v.y += 120.0 * delta
		s["vel"] = v
		s["pos"] = (s["pos"] as Vector2) + v * delta
	if _fx_layer != null:
		_fx_layer.queue_redraw()

func _draw_fluid_fx() -> void:
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var d := rad * 2.35
		_fx_layer.draw_set_transform(r["pos"] as Vector2, u * 0.45, Vector2(1.0, float(r["sy"])))
		_fx_layer.draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.85))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in _sparks:
		var u := clampf(float(s["t"]) / maxf(float(s["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var sz := float(s["sz"]) * 5.2 * (1.0 - 0.45 * u)
		var ang := vel.angle() + PI * 0.5
		_fx_layer.draw_set_transform(pos, ang, Vector2(0.85, 1.25))
		_fx_layer.draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, (1.0 - u) * 0.92))
		_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Toca `anim` para durar `seconds` no total (avisos: só WINDUP_PLAY dele, depois segura).
func play_timed(anim: StringName, seconds: float) -> void:
	_hurt_playing = false
	var frames := sprite.sprite_frames
	var total := 0.0
	for i: int in frames.get_frame_count(anim):
		total += frames.get_frame_duration(anim, i)
	sprite.speed_scale = 1.0
	sprite.play(anim, total / maxf(seconds, 0.05))

func _play_loop(anim: StringName) -> void:
	if sprite.animation != anim or not sprite.is_playing():
		sprite.play(anim)
	sprite.speed_scale = _loop_scale()

func _loop_scale() -> float:
	return phase2_speed if _boss != null and _boss.phase == 2 else 1.0

func _on_state_changed(state: BossGuardiao.State) -> void:
	var b := _boss
	var p2 := b.phase == 2
	if state != BossGuardiao.State.ENERGY_WINDUP:
		_stop_glow()
	if state in BossGuardiao.UNPARRYABLE_WINDUPS:
		_warn_unparryable()
	match state:
		BossGuardiao.State.DORMANT:
			_show_dormant()
		BossGuardiao.State.WALK:
			_hurt_playing = false
			_play_loop(&"idle")
		BossGuardiao.State.TURN:
			play_timed(&"turn", b.turn_time)
		BossGuardiao.State.SWEEP_WINDUP:
			_sx = 0.92
			_sy = 1.08
			play_timed(&"sweep_windup", (b.sweep_windup_phase2 if p2 else b.sweep_windup) * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position)
		BossGuardiao.State.SWEEP:
			_sx = 1.16
			_sy = 0.88
			_spawn_ghost(Color(0.85, 0.95, 1.0, 0.34), 0.18)
			_emit_sparks(Vector2(65.0, -30.0), 8, Color(0.7, 0.96, 0.96), 80.0, 190.0)
			play_timed(&"sweep", b.sweep_active)
			show_arc(&"sweep")
		BossGuardiao.State.ENERGY_WINDUP:
			_sx = 0.9
			_sy = 1.1
			var t := b.energy_windup_phase2 if p2 else b.energy_windup
			play_timed(&"sweep_windup", t * WINDUP_PLAY)
			_start_glow(t)
			_emit_ring(Vector2(18.0, -56.0), 75.0, 14.0, t * 0.85, Color(0.45, 0.96, 0.94), 3.0)
			AudioManager.play(&"guardiao_energy", b.global_position)
		BossGuardiao.State.ENERGY:
			_sx = 1.2
			_sy = 0.84
			_spawn_ghost(Color(0.5, 0.98, 0.96, 0.42), 0.22)
			_emit_ring(Vector2(70.0, -36.0), 16.0, 110.0, 0.34, Color(0.48, 0.98, 0.95), 4.0)
			_emit_sparks(Vector2(70.0, -36.0), 14, Color(0.55, 0.98, 0.96), 100.0, 240.0)
			play_timed(&"sweep", b.energy_active)
			show_arc(&"sweep", ARC_TEAL)
		BossGuardiao.State.SWEEP_RECOVER:
			play_timed(&"sweep_recover", b.sweep_recover)
		BossGuardiao.State.BACKHAND:
			if not b.backhand_hitbox.monitoring: # começo do revés (antes do golpe ligar)
				play_timed(&"backhand", b.backhand_active + 0.18)
			else:
				_sx = 1.14
				_sy = 0.9
				_spawn_ghost(Color(0.85, 0.95, 1.0, 0.32), 0.16)
				show_arc(&"backhand")
		BossGuardiao.State.BACKHAND_RECOVER:
			play_timed(&"sweep_recover", b.backhand_recover)
		BossGuardiao.State.CHARGE_WINDUP:
			_sx = 1.12
			_sy = 0.88
			play_timed(&"charge_windup", b.charge_windup * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position, 0.0)
		BossGuardiao.State.CHARGE:
			_sx = 1.18
			_sy = 0.86
			_emit_ring(Vector2(-12.0, -40.0), 12.0, 65.0, 0.28, Color(1.0, 0.62, 0.24), 3.2)
			_play_loop(&"charge")
		BossGuardiao.State.CHARGE_STOP:
			_sx = 1.14
			_sy = 0.88
			_emit_ring(Vector2(24.0, -4.0), 12.0, 75.0, 0.3, Color(0.75, 0.92, 0.94), 3.0, 0.28)
			play_timed(&"charge_stop", b.charge_stop_time)
		BossGuardiao.State.RISE_WINDUP:
			_sx = 1.14
			_sy = 0.86
			play_timed(&"rise_windup", b.rise_windup * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position, 2.0)
		BossGuardiao.State.RISE:
			_sx = 0.86
			_sy = 1.2
			_spawn_ghost(Color(1.0, 0.72, 0.38, 0.36), 0.2)
			_emit_sparks(Vector2(30.0, -90.0), 10, Color(1.0, 0.68, 0.32), 90.0, 210.0)
			play_timed(&"rise", b.rise_active)
			show_arc(&"rise")
		BossGuardiao.State.RISE_RECOVER:
			play_timed(&"rise_recover", b.rise_recover)
		BossGuardiao.State.SINK:
			_emit_ring(Vector2(0.0, -4.0), 18.0, 82.0, 0.4, Color(0.45, 0.94, 0.94), 3.0, 0.28)
			play_timed(&"sink", b.sink_time)
		BossGuardiao.State.HIDDEN:
			play_timed(&"pool", b.hidden_time)
		BossGuardiao.State.EMERGE:
			_sx = 0.86
			_sy = 1.18
			_emit_ring(Vector2(0.0, -4.0), 14.0, 96.0, 0.38, Color(0.55, 0.98, 0.96), 3.5, 0.28)
			_emit_sparks(Vector2(0.0, -18.0), 10, Color(0.55, 0.98, 0.96), 75.0, 190.0)
			play_timed(&"emerge", b.emerge_time)
		BossGuardiao.State.PHASE_DOWN:
			_emit_ring(Vector2(0.0, -48.0), 20.0, 180.0, 0.55, Color(0.48, 0.98, 0.96), 4.5)
			_emit_sparks(Vector2(0.0, -48.0), 16, Color(0.55, 0.98, 0.96), 100.0, 260.0)
			play_timed(&"phase_down", b.phase_down_time)
		BossGuardiao.State.PHASE_UP:
			if _dormant:
				_emit_ring(Vector2(0.0, -48.0), 16.0, 150.0, 0.55, Color(0.55, 0.98, 0.96), 3.8)
				_wake_up(b.wake_time)
			else:
				_emit_ring(Vector2(0.0, -54.0), 24.0, 210.0, 0.6, Color(0.55, 0.98, 0.96), 4.5)
				play_timed(&"phase_up", b.phase_up_time)
		BossGuardiao.State.STAGGER:
			# postura quebrada: o tranco (0,35 s) e depois apoiado na glaive, em laço
			play_timed(&"stagger", 0.35)
		BossGuardiao.State.PARRIED:
			play_timed(&"stagger", b.parry_recoil_time) # golpe aparado: o tranco e segura
		BossGuardiao.State.DEAD:
			pass # _on_died cuida

## Mostra o arco do corte: abre rápido (estica de 60% ao tamanho cheio) e some em ARC_TIME.
func show_arc(kind: StringName, tint: Color = Color(1, 1, 1)) -> void:
	var spec: Array = ARCS[kind]
	var full: Vector2 = spec[3]
	slash_arc.position = spec[0]
	slash_arc.rotation_degrees = spec[1]
	slash_arc.flip_h = spec[2]
	slash_arc.scale = Vector2(full.x * 0.6, full.y)
	slash_arc.modulate = Color(tint, 1.0)
	slash_arc.visible = true
	if _arc_tween != null:
		_arc_tween.kill()
	_arc_tween = create_tween()
	_arc_tween.tween_property(slash_arc, "scale", full, 0.07)
	_arc_tween.tween_property(slash_arc, "modulate:a", 0.0, ARC_TIME)
	_arc_tween.tween_callback(slash_arc.hide)

## Aviso de golpe que não dá para aparar (investida, ascendente, onda): brilho laranja no elmo, o corpo
## pulsa em laranja duas vezes e um som de perigo. O jogador tem que desviar (dash), não aparar.
func _warn_unparryable() -> void:
	var glint := PARRY_SPARK.new() as ParrySpark
	glint.core_color = ParrySpark.ORANGE_CORE
	glint.ray_color = ParrySpark.ORANGE_RAY
	glint.length = 34.0
	glint.duration = 0.45
	glint.global_position = _boss.global_position + Vector2(UNPARRYABLE_GLINT_OFFSET.x * _boss.facing_direction, UNPARRYABLE_GLINT_OFFSET.y)
	_boss.get_parent().add_child(glint)
	var base := phase2_tint if _boss.phase == 2 else Color(1, 1, 1)
	var tween := create_tween().set_loops(2)
	tween.tween_property(sprite, "self_modulate", UNPARRYABLE_TINT, 0.1)
	tween.tween_property(sprite, "self_modulate", base, 0.14)
	AudioManager.play(&"unparryable", _boss.global_position)

## Aviso do golpe carregado: o corpo pulsa em teal cada vez mais rápido e o eco converge na glaive.
func _start_glow(seconds: float) -> void:
	_stop_glow()
	energy_gather.emitting = true
	_glow_tween = create_tween().set_loops(3)
	var pulse := seconds / 3.0
	_glow_tween.tween_property(sprite, "modulate", ENERGY_GLOW, pulse * 0.6)
	_glow_tween.tween_property(sprite, "modulate", Color(1.15, 1.25, 1.25), pulse * 0.4)

func _stop_glow() -> void:
	if _glow_tween != null:
		_glow_tween.kill()
		_glow_tween = null
		sprite.modulate = Color(1, 1, 1, sprite.modulate.a)
	energy_gather.emitting = false

## Apanhar só interrompe quando ele está andando ou parado: aviso e golpe nunca somem da tela.
func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0 or _boss.state != BossGuardiao.State.WALK:
		return
	_hurt_playing = true
	sprite.speed_scale = 1.0
	sprite.play(&"hurt", 3.0 / 0.25)

## Golpe de misericórdia: cambaleando, leva o golpe e cai de joelhos; depois levanta.
func _on_mercy_started() -> void:
	_play_loop(&"stagger_loop")

func _on_mercy_hit() -> void:
	if not _boss.is_dead and _boss.state == BossGuardiao.State.STAGGER:
		play_timed(&"mercy_fall", 0.8)

func _on_getting_up() -> void:
	play_timed(&"mercy_getup", _boss.getup_time)

func _on_phase_changed(_phase: int) -> void:
	sprite.self_modulate = phase2_tint
	smoke.emitting = true

func _on_animation_finished() -> void:
	if _boss == null:
		return
	if sprite.animation == &"hurt":
		_hurt_playing = false
	elif sprite.animation == &"stagger" and _boss.state == BossGuardiao.State.STAGGER:
		_play_loop(&"stagger_loop")
	elif sprite.animation == &"last_kneel":
		AudioManager.play(&"guardiao_impact", global_position, -10.0)
		GameFeel.shake(2.0, 0.2)
		knelt.emit()
	elif sprite.animation == &"death_a":
		play_timed(&"death_b", DEATH_B_TIME)
	elif sprite.animation == &"death_b":
		smoke.emitting = false
		var tween := create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, DEATH_FADE_TIME)

func _on_died() -> void:
	modulate = Color(1, 1, 1, 1)
	if not becomes_statue:
		play_timed(&"death_a", DEATH_A_TIME)
		return
	_hurt_playing = false
	sprite.play(&"last_light") # a cabeça para trás, o eco escapando pelas rachaduras
	smoke.emitting = false
	energy_gather.emitting = false
	var t := create_tween()
	t.tween_property(sprite, "offset:x", 1.5, 0.05)
	t.tween_property(sprite, "offset:x", -1.5, 0.05)
	t.set_loops(int(LAST_LIGHT_TIME / 0.1))
	t.finished.connect(func() -> void:
		sprite.offset.x = 0.0
		play_timed(&"last_kneel", KNEEL_TIME))

## Ajoelhado como uma estátua: o último quadro do phase_down, parado, na cor de pedra, com poeira caindo.
func _show_dormant() -> void:
	_dormant = true
	sprite.play(&"phase_down")
	sprite.frame = sprite.sprite_frames.get_frame_count(&"phase_down") - 1
	sprite.pause()
	sprite.self_modulate = STONE_TINT
	if _dormant_dust == null:
		_dormant_dust = CPUParticles2D.new()
		_dormant_dust.name = "PoeiraDormente"
		_dormant_dust.position = Vector2(0, -110)
		_dormant_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_dormant_dust.emission_rect_extents = Vector2(34, 10)
		_dormant_dust.amount = 6
		_dormant_dust.lifetime = 2.4
		_dormant_dust.preprocess = 2.0
		_dormant_dust.direction = Vector2(0, 1)
		_dormant_dust.spread = 15.0
		_dormant_dust.gravity = Vector2(0, 30)
		_dormant_dust.initial_velocity_min = 4.0
		_dormant_dust.initial_velocity_max = 10.0
		_dormant_dust.scale_amount_min = 1.5
		_dormant_dust.scale_amount_max = 2.5
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
		grad.colors = PackedColorArray([Color(0.7, 0.7, 0.68, 0.0), Color(0.7, 0.7, 0.68, 0.45), Color(0.6, 0.6, 0.58, 0.0)])
		_dormant_dust.color_ramp = grad
		add_child(_dormant_dust)
	_dormant_dust.emitting = true

## Acorda: levanta do joelho (phase_up), a pedra vira armadura com um clarão teal, a poeira cai de uma vez.
func _wake_up(seconds: float) -> void:
	_dormant = false
	play_timed(&"phase_up", seconds)
	if _dormant_dust != null:
		_dormant_dust.emitting = false
	smoke.restart()
	smoke.emitting = true
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", WAKE_FLASH, seconds * 0.35)
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), seconds * 0.5)
	tween.tween_callback(func() -> void: smoke.emitting = _boss != null and _boss.phase == 2)
