extends Node
class_name PlayerVisuals

## Visual do player: escuta os sinais do Player e toca as animações.
## Não decide nada de jogabilidade — só mostra o estado que o player.gd calculou.

const CORPSE_SCENE: PackedScene = preload("res://scenes/player/player_corpse.tscn")
const SLASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_slash.tscn")
const DASH_VFX: PackedScene = preload("res://scenes/vfx/vfx_dash.tscn")
const POGO_VFX: PackedScene = preload("res://scenes/vfx/vfx_pogo_ressonancia.tscn")
const HEAL_VFX: PackedScene = preload("res://scenes/vfx/vfx_cura_ambar.tscn")
const DUST_VFX: PackedScene = preload("res://scenes/vfx/vfx_dust.tscn")
const PARRY_SPARK: Script = preload("res://scripts/vfx/parry_spark.gd")
## Pouso: abaixo disto não faz nada (descer um degrau); acima de HARD é "pouso pesado" (treme).
const LAND_MIN_SPEED := 200.0
const LAND_HARD_SPEED := 640.0
## Onde a luz da cura aparece: na runa do peito (relativo ao centro do corpo).
const HEAL_VFX_OFFSET := Vector2(4, -12)
## Ponto da animação "heal" em que o âmbar encosta no peito (quadro 44): é quando a cura entra.
const HEAL_PRESS_TIME := 0.45

## Onde o corte aparece, relativo ao player olhando para a direita (mesma altura da hitbox).
const SLASH_OFFSET := Vector2(30, -8)
## Cortes para cima e para baixo (centro das hitboxes em player_combat.gd).
const SLASH_OFFSET_UP := Vector2(0, -46)
const SLASH_OFFSET_DOWN := Vector2(0, 42)
## Os nomes das animações de golpe vêm da arma (WeaponData.anim_*: "attack", "attack_up", "attack_down",
## "attack_heavy"). Cima/baixo: enquanto a arte não existir, o corpo usa "attack" (só o corte gira).
const POGO_ANIMATION := &"pogo"
## Golpe pesado: linha "attack_heavy" da folha (quadros 84–89). A animação é montada em código
## (ver _build_heavy_animation) para seguir os tempos de preparo/golpe/recuperação da arma.
const HEAVY_FIRST_FRAME := 84
## O corte do golpe pesado: maior e mais à frente que o do leve.
const HEAVY_SLASH_SCALE := 1.55
const HEAVY_SLASH_OFFSET := Vector2(44, -10)
## Golpe de misericórdia: quadros de cada cena ("mercy_" + tipo do inimigo) e qual deles é o impacto
## (a lâmina entra). Linhas mercy_oco (15), mercy_mariposa (16), mercy_guardiao (17) e, só na folha da espada,
## mercy_carrasco (21; tools/levels/vila/processar_misericordia_carrasco.py).
const MERCY_FRAMES: Dictionary = {
	&"oco": [[90, 91, 92, 93, 94, 95], 3], # agarra, puxa, estoca, crava, chuta, guarda
	&"mariposa": [[96, 97, 98, 99, 100, 101], 3], # agacha, salta e agarra, ergue, corta, pousa, guarda
	&"guardiao": [[102, 103, 104, 105, 106, 107], 3], # corre, salta, no alto, crava, mortal, pousa
	&"carrasco": [[126, 127, 128, 129, 130, 131], 3], # chega, sobe no joelho, agarra o capuz, crava, salta, guarda
}
## Cena de quem a folha da arma não tem (o machado e as Lâminas só têm as três primeiras).
const MERCY_FALLBACK: Dictionary = { &"carrasco": &"guardiao" }
## Salto extra (px no jogo, por quadro: x = para a frente, y = para cima) somado ao desenho: o Guardião
## é alto e, só com o salto da tira, a lâmina entrava na coxa dele, longe do corpo; assim ela entra no
## peito, e o mortal para trás devolve o player ao lugar. Quem não está aqui fica parado.
const MERCY_LIFT: Dictionary = {
	&"guardiao": [Vector2(0, 0), Vector2(14, 18), Vector2(26, 32), Vector2(30, 34), Vector2(12, 20), Vector2(0, 0)],
	# na tira do Carrasco o Vagante sobe menos (pisa no joelho dele): o salto extra repõe a diferença para a
	# lâmina entrar na mesma altura que a cena do Guardião levava
	&"carrasco": [Vector2(0, 0), Vector2(14, 19), Vector2(26, 39), Vector2(30, 39), Vector2(12, 27), Vector2(0, 0)],
}

## Parry: linha 18 da folha (quadros 108–112, tira do dev). Guarda = 108; aparou = a lâmina varre
## para cima (109) e volta à guarda (110); errou = espada baixa, aberto (111) e se recompondo (112).
const PARRY_GUARD_FRAMES: Array[int] = [108]
const PARRY_DEFLECT_FRAMES: Array[int] = [109, 110]
const PARRY_WHIFF_FRAMES: Array[int] = [111, 112]
## Onde sai a faísca do parry (relativo ao player olhando para a direita): na lâmina, à frente.
const PARRY_SPARK_OFFSET := Vector2(20, -16)

## Garra: o quadro "agarrou" fica este tempo (s); depois os dois do escorregar se alternam, cada um este tempo.
const CLING_GRAB_TIME := 0.12
const CLING_SLIDE_TIME := 0.3

## Investida: linha 22 da folha (quadros 132–136), por ora só na da espada: 1–2 carrega (laço), 3–4 corre (laço), 5 freia.
## A folha que não tem a linha (machado, Lâminas) fica com a pose do dash.
const CHARGE_HOLD_FRAMES: Array[int] = [132, 133]
const CHARGE_RUN_FRAMES: Array[int] = [134, 135]
const CHARGE_STOP_FRAMES: Array[int] = [136]
const CHARGE_STOP_TIME := 0.16

## Estado do player -> nome da animação no AnimationPlayer.
const ANIMATION_BY_STATE: Dictionary = {
	Player.State.IDLE: &"idle",
	Player.State.RUN: &"run",
	Player.State.JUMP: &"jump",
	Player.State.FALL: &"fall",
	Player.State.ATTACK: &"attack",
	Player.State.DASH: &"dash",
	Player.State.CAST: &"cast",
	Player.State.HURT: &"hurt",
	Player.State.HEAL: &"heal",
	Player.State.REST: &"rest",
}

@onready var player: Player = get_parent() as Player
@onready var sprite: Sprite2D = player.get_node("Sprite2D")
## Posição de descanso do sprite (o salto extra da cena de misericórdia sai dela e volta para ela).
@onready var _sprite_rest: Vector2 = sprite.position
@onready var animation_player: AnimationPlayer = player.get_node("AnimationPlayer")
@onready var blink_timer: Timer = $BlinkTimer

## Tocando uma animação de cena (despertar, visão): as trocas de estado não a interrompem.
var _scripted: bool = false
## Escala original do sprite (o "amassar/esticar" volta para ela).
var _base_scale: Vector2
var _squash_tween: Tween
## A folha da cena (a da espada): volta a ela quando a arma não tem folha própria.
var _base_texture: Texture2D
var _base_vframes: int
## A pose agarrada (Garra) está tocando como cena: soltar a parede a encerra.
var _clinging: bool = false
## Freando depois da Investida: parado, a pose fica um instante; qualquer outra ação a troca.
var _charge_stopping: bool = false
## Fluidez procedural: tempo acumulado, rastros, suavização entre quadros, poeira de passos e micro-avanço.
var _fluid_time: float = 0.0
var _ghost_cd: float = 0.0
var _run_dust_cd: float = 0.0
var _wall_dust_cd: float = 0.0
var _lunge_offset: Vector2 = Vector2.ZERO
var _blend_sprite: Sprite2D
var _blend_alpha: float = 0.0
var _last_frame: int = -1
var _last_flip_h: bool = false
## Camada 60 FPS estilo Ori: fita luminosa contínua, fagulhas com física e anéis expansivos.
var _ori_fx: Node2D
var _ribbon: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _ori_spark_cd: float = 0.0
var _attack_rot: float = 0.0
var _aura_light: PointLight2D
var _aura_boost: float = 0.0
var _run12_sprite: Sprite2D
var _run12_t: float = 0.0
var _last_tex: Texture2D
var _rng := RandomNumberGenerator.new()
## Compensação fina de altura por quadro da linha `run` (f6..f11) para armas secundárias (6 quadros).
const RUN_FRAME_Y_COMP: Dictionary = {
	6: 0.0,
	7: -2.6,  # f7 era 11 px mais baixo na folha
	8: 0.4,
	9: 2.2,   # f9 era 7 px mais alto na folha
	10: 0.0,
	11: -1.0,
}

func _ready() -> void:
	_rng.randomize()
	player.state_changed.connect(_on_state_changed)
	player.facing_changed.connect(_on_facing_changed)
	player.get_node("Defense").invulnerability_changed.connect(_on_invulnerability_changed)
	blink_timer.timeout.connect(_on_blink_timer_timeout)
	# get_node e não player.amber: este _ready roda antes do _ready (e dos @onready) do player
	var amber := player.get_node("Amber") as PlayerAmber
	amber.heal_applied.connect(_on_heal_applied)
	(player.get_node("Residual") as PlayerResidual).recovered.connect(_on_residual_recovered)
	var rester := player.get_node("Rest") as PlayerRest
	rester.stand_started.connect(_on_rest_stand_started)
	rester.rest_ended.connect(_on_rest_ended)
	var combat := player.get_node("Combat")
	combat.attack_started.connect(_on_attack_started)
	combat.heavy_windup_started.connect(_on_heavy_windup_started)
	combat.heavy_interrupted.connect(_on_heavy_interrupted)
	combat.light_windup_started.connect(_on_light_windup_started)
	combat.armor_held.connect(_on_armor_held)
	(player.get_node("Weapons") as PlayerWeapons).weapon_changed.connect(_on_weapon_changed)
	combat.pogo_bounced.connect(_on_pogo_bounced)
	var mercy := player.get_node("Mercy") as PlayerMercy
	mercy.started.connect(_on_mercy_started)
	mercy.finished.connect(_on_mercy_finished)
	var parry := player.get_node("Parry") as PlayerParry
	parry.started.connect(_on_parry_started)
	parry.succeeded.connect(_on_parry_succeeded)
	parry.whiffed.connect(_on_parry_whiffed)
	parry.finished.connect(_on_parry_finished)
	_add_frames_animation(&"parry_deflect", PARRY_DEFLECT_FRAMES, parry.deflect_time)
	_add_frames_animation(&"parry_whiff", PARRY_WHIFF_FRAMES, parry.whiff_recovery)
	var hazard := player.get_node("Hazard") as PlayerHazard
	hazard.return_started.connect(_on_hazard_return_started)
	hazard.return_finished.connect(_on_hazard_return_finished)
	var claw := player.claw
	claw.clung.connect(_on_clung)
	claw.released.connect(_on_claw_released)
	var charge := player.charge
	charge.charge_started.connect(_on_charge_started)
	charge.launched.connect(_on_charge_launched)
	charge.ended.connect(_on_charge_ended)
	var dj := player.get_node_or_null("DoubleJump")
	if dj != null and dj.has_signal("double_jumped"):
		dj.connect("double_jumped", _on_double_jumped)
	_add_frames_animation(&"charge_hold", CHARGE_HOLD_FRAMES, 0.24)
	_add_frames_animation(&"charge_run", CHARGE_RUN_FRAMES, 0.18)
	_add_frames_animation(&"charge_stop", CHARGE_STOP_FRAMES, CHARGE_STOP_TIME)
	animation_player.get_animation(&"charge_hold").loop_mode = Animation.LOOP_LINEAR
	animation_player.get_animation(&"charge_run").loop_mode = Animation.LOOP_LINEAR
	animation_player.animation_finished.connect(_on_animation_finished)
	player.landed.connect(_on_landed)
	player.jumped.connect(_on_jumped)
	_on_facing_changed(player.facing_direction)
	_base_scale = sprite.scale
	_base_texture = sprite.texture
	_base_vframes = sprite.vframes
	_on_weapon_changed((player.get_node("Weapons") as PlayerWeapons).current)
	_setup_blend_sprite()
	_setup_run12_sprite()
	_setup_ori_fx()
	_setup_aura_light()
	_last_frame = sprite.frame
	_last_flip_h = sprite.flip_h
	_last_tex = sprite.texture

const TEX_RING: Texture2D = preload("res://assets/vfx/vfx_onda_pintada.png")
const TEX_SPARK: Texture2D = preload("res://assets/vfx/vfx_faisca_pintada.png")
const TEX_MIST: Texture2D = preload("res://assets/vfx/vfx_nevoa_rastro.png")
const TEX_RUN_12: Texture2D = preload("res://assets/sprites/player/ecovagante_run_12.png")

func _setup_blend_sprite() -> void:
	_blend_sprite = Sprite2D.new()
	_blend_sprite.name = "FrameBlend"
	_blend_sprite.centered = sprite.centered
	_blend_sprite.offset = sprite.offset
	_blend_sprite.position = sprite.position
	_blend_sprite.scale = sprite.scale
	_blend_sprite.z_index = sprite.z_index + 1
	_blend_sprite.visible = false
	player.add_child.call_deferred(_blend_sprite)

func _setup_run12_sprite() -> void:
	_run12_sprite = Sprite2D.new()
	_run12_sprite.name = "Run12Sprite"
	_run12_sprite.texture = TEX_RUN_12
	_run12_sprite.hframes = 6
	_run12_sprite.vframes = 2
	_run12_sprite.centered = sprite.centered
	_run12_sprite.offset = sprite.offset
	_run12_sprite.position = sprite.position
	_run12_sprite.scale = sprite.scale
	_run12_sprite.z_index = sprite.z_index
	_run12_sprite.visible = false
	player.add_child.call_deferred(_run12_sprite)

func _setup_ori_fx() -> void:
	_ori_fx = Node2D.new()
	_ori_fx.name = "OriTrailFX"
	_ori_fx.top_level = true
	_ori_fx.global_position = Vector2.ZERO
	_ori_fx.z_index = player.z_index - 1
	_ori_fx.draw.connect(_draw_ori_fx)
	player.add_child.call_deferred(_ori_fx)

func _setup_aura_light() -> void:
	_aura_light = PointLight2D.new()
	_aura_light.name = "EcoAuraLight"
	_aura_light.position = Vector2(0.0, -4.0)
	_aura_light.color = Color(0.62, 0.94, 0.96, 1.0)
	_aura_light.energy = 0.24
	_aura_light.texture_scale = 2.6
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	grad.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(0.75, 0.92, 0.95, 0.35), Color(0.0, 0.0, 0.0, 0.0)])
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	tex.gradient = grad
	_aura_light.texture = tex
	player.add_child.call_deferred(_aura_light)

func _process(delta: float) -> void:
	if player == null or player.is_dead:
		if _blend_sprite != null:
			_blend_sprite.visible = false
		if _run12_sprite != null:
			_run12_sprite.visible = false
			sprite.visible = true
		return
	_fluid_time += delta

	# Inclinação dinâmica suave (corrida, arco aéreo, dash, dano e arco de ataque)
	_attack_rot = lerpf(_attack_rot, 0.0, minf(delta * 14.0, 1.0))
	var target_rot := _attack_rot
	if not _scripted and not _clinging:
		match player.state:
			Player.State.RUN:
				target_rot += clampf(player.velocity.x * 0.00046, -0.105, 0.105)
			Player.State.JUMP, Player.State.FALL:
				target_rot += clampf(player.velocity.x * 0.00034, -0.105, 0.105)
			Player.State.DASH:
				target_rot = 0.11 * player.facing_direction
			Player.State.HURT:
				target_rot = -0.15 * player.facing_direction
	sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 16.0, 1.0))

	# Corrida 12 quadros (espada padrão) ou 6 quadros compensada (Machado / Lâminas Gêmeas)
	var use_run12 := _run12_sprite != null and _run12_sprite.is_inside_tree() \
		and not _scripted and player.state == Player.State.RUN and player.is_on_floor() \
		and sprite.texture == _base_texture and sprite.self_modulate.a > 0.5
	var run_bob_y := 0.0
	if not _scripted and player.state == Player.State.RUN and player.is_on_floor():
		if use_run12:
			_run12_t = fposmod(_run12_t + delta * 15.5 * clampf(absf(player.velocity.x) / 180.0, 0.55, 1.25), 12.0)
			_run12_sprite.frame = int(_run12_t) % 12
			var phase12 := _run12_t / 12.0
			run_bob_y = -absf(sin(phase12 * TAU)) * 2.2
		else:
			var spd_ratio := clampf(absf(player.velocity.x) / 148.0, 0.85, 1.32)
			if animation_player.current_animation == &"run":
				animation_player.speed_scale = spd_ratio
				var len_run := maxf(animation_player.current_animation_length, 0.1)
				var phase := fposmod(animation_player.current_animation_position / len_run, 1.0)
				run_bob_y = -absf(sin(phase * TAU)) * 2.4 + float(RUN_FRAME_Y_COMP.get(sprite.frame, 0.0))
		_run_dust_cd -= delta
		if _run_dust_cd <= 0.0 and absf(player.velocity.x) > 110.0:
			_run_dust_cd = 0.24
			_spawn_dust(0.22)
	else:
		_run_dust_cd = 0.08
		if animation_player.current_animation == &"run":
			animation_player.speed_scale = 1.0

	# Micro-avanço (lunge) e balanço de passo — só fora de cenas coreografadas (mercy)
	_lunge_offset = _lunge_offset.lerp(Vector2.ZERO, minf(delta * 16.0, 1.0))
	if not _scripted:
		sprite.position = _sprite_rest + _lunge_offset + Vector2(0.0, run_bob_y)

	# Escala dinâmica contínua: respiração no IDLE + arco aéreo (stretch subida/queda, flutuação no ápice)
	var squash_active := _squash_tween != null and _squash_tween.is_valid() and _squash_tween.is_running()
	if not squash_active and not _scripted:
		var target_scale := _base_scale
		if player.state == Player.State.IDLE:
			var b := sin(_fluid_time * 2.6) * 0.017
			target_scale = Vector2(_base_scale.x * (1.0 - b * 0.6), _base_scale.y * (1.0 + b))
		elif player.state == Player.State.JUMP or player.state == Player.State.FALL:
			var vy := player.velocity.y
			if absf(vy) < 95.0:
				# Ápice do pulo: leve flutuação horizontal
				target_scale = Vector2(_base_scale.x * 1.055, _base_scale.y * 0.95)
			elif vy < 0.0:
				var k := clampf(-vy / 500.0, 0.0, 1.0)
				target_scale = Vector2(_base_scale.x * (1.0 - 0.09 * k), _base_scale.y * (1.0 + 0.11 * k))
			else:
				var k := clampf((vy - 120.0) / 600.0, 0.0, 1.0)
				target_scale = Vector2(_base_scale.x * (1.0 - 0.10 * k), _base_scale.y * (1.0 + 0.12 * k))
		sprite.scale = sprite.scale.lerp(target_scale, minf(delta * 14.0, 1.0))

	# Sincroniza o sprite de 12 quadros com o sprite principal
	if _run12_sprite != null and _run12_sprite.is_inside_tree():
		_run12_sprite.visible = use_run12
		sprite.visible = not use_run12
		if use_run12:
			_run12_sprite.position = sprite.position
			_run12_sprite.rotation = sprite.rotation
			_run12_sprite.scale = sprite.scale
			_run12_sprite.flip_h = sprite.flip_h
			_run12_sprite.modulate = sprite.modulate
			_run12_sprite.self_modulate = sprite.self_modulate

	# Suavização sutil entre quadros (frame-blending) acompanhando o sprite ativo (sprite ou Run12Sprite)
	var active_sp: Sprite2D = _run12_sprite if use_run12 else sprite
	if _blend_sprite != null and _blend_sprite.is_inside_tree():
		if _last_frame >= 0 and (active_sp.frame != _last_frame or active_sp.flip_h != _last_flip_h or active_sp.texture != _last_tex) and active_sp.self_modulate.a > 0.5:
			_blend_sprite.texture = _last_tex if _last_tex != null else active_sp.texture
			_blend_sprite.hframes = 6
			_blend_sprite.vframes = 2 if _blend_sprite.texture == TEX_RUN_12 else sprite.vframes
			_blend_sprite.frame = _last_frame
			_blend_sprite.flip_h = _last_flip_h
			_blend_sprite.position = active_sp.position
			_blend_sprite.rotation = active_sp.rotation
			_blend_sprite.scale = active_sp.scale
			_blend_alpha = 0.28 if use_run12 else 0.34
			_blend_sprite.visible = true
		_last_frame = active_sp.frame
		_last_flip_h = active_sp.flip_h
		_last_tex = active_sp.texture
		if _blend_alpha > 0.0:
			_blend_alpha = maxf(_blend_alpha - delta * 6.0, 0.0)
			_blend_sprite.modulate = Color(0.92, 0.98, 1.0, _blend_alpha * sprite.modulate.a)
			_blend_sprite.position = active_sp.position
			if _blend_alpha <= 0.01:
				_blend_sprite.visible = false

	# Poeira contínua ao escorregar na parede com a Garra
	if _clinging and player.velocity.y > 25.0:
		_wall_dust_cd -= delta
		if _wall_dust_cd <= 0.0:
			_wall_dust_cd = 0.17
			_spawn_dust(0.24)
	else:
		_wall_dust_cd = 0.05

	# Rastros translúcidos contínuos no Dash e na Investida
	var trail_active := player.state == Player.State.DASH or (_scripted and animation_player.current_animation == &"charge_run")
	if trail_active:
		_ghost_cd -= delta
		if _ghost_cd <= 0.0:
			_ghost_cd = 0.032 if player.state == Player.State.DASH else 0.042
			var col := Color(0.55, 0.96, 1.0, 0.40) if player.state == Player.State.DASH else Color(0.95, 0.86, 0.62, 0.40)
			_spawn_afterimage(col, 0.18)
	else:
		_ghost_cd = 0.0

	_update_ori_fx(delta)

func _update_ori_fx(delta: float) -> void:
	if _ori_fx == null or not _ori_fx.is_inside_tree():
		return
	var speed := player.velocity.length()
	var dashing := player.state == Player.State.DASH or (_scripted and animation_player.current_animation == &"charge_run")
	# Fita luminosa contínua seguindo o manto sempre que o player está rápido ou no ar
	if (speed > 135.0 or dashing or not player.is_on_floor()) and not _scripted:
		var anchor := player.global_position + Vector2(-4.0 * player.facing_direction, -4.0)
		var col := Color(0.48, 0.96, 0.95) if not dashing else Color(0.72, 1.0, 0.98)
		if _ribbon.is_empty() or (anchor.distance_to(_ribbon[_ribbon.size() - 1]["pos"] as Vector2) > 4.0):
			_ribbon.append({"pos": anchor, "t": 0.0, "dur": 0.22 if dashing else 0.16, "w": 9.5 if dashing else 5.5, "col": col})
			if _ribbon.size() > 16:
				_ribbon.remove_at(0)
	for i in range(_ribbon.size() - 1, -1, -1):
		_ribbon[i]["t"] = float(_ribbon[i]["t"]) + delta
		if float(_ribbon[i]["t"]) >= float(_ribbon[i]["dur"]):
			_ribbon.remove_at(i)

	# Fagulhas sutis de luz soltando durante corrida rápida, dash e pulo
	if (speed > 210.0 or dashing) and not _scripted:
		_ori_spark_cd -= delta
		if _ori_spark_cd <= 0.0:
			_ori_spark_cd = 0.028 if dashing else 0.075
			_emit_ori_sparks(player.global_position + Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-16.0, 14.0)),
				1, Color(0.55, 0.98, 0.95), 25.0, 75.0, -player.velocity.normalized() * 0.6)

	for i in range(_sparks.size() - 1, -1, -1):
		var s := _sparks[i]
		s["t"] = float(s["t"]) + delta
		if float(s["t"]) >= float(s["dur"]):
			_sparks.remove_at(i)
			continue
		var v: Vector2 = s["vel"]
		v *= maxf(1.0 - delta * 4.2, 0.0)
		v.y += 65.0 * delta
		s["vel"] = v
		s["pos"] = (s["pos"] as Vector2) + v * delta

	for i in range(_rings.size() - 1, -1, -1):
		_rings[i]["t"] = float(_rings[i]["t"]) + delta
		if float(_rings[i]["t"]) >= float(_rings[i]["dur"]):
			_rings.remove_at(i)

	_aura_boost = lerpf(_aura_boost, 1.0 if dashing else 0.0, minf(delta * 8.0, 1.0))
	if _aura_light != null and _aura_light.is_inside_tree():
		var breath_l := 0.5 + 0.5 * sin(_fluid_time * 2.8)
		var speed_k := clampf(speed / 320.0, 0.0, 1.0)
		_aura_light.energy = 0.22 + 0.05 * breath_l + 0.12 * speed_k + 0.22 * _aura_boost
		_aura_light.texture_scale = 2.45 + 0.2 * breath_l + 0.55 * _aura_boost

	if not _ribbon.is_empty() or not _sparks.is_empty() or not _rings.is_empty():
		_ori_fx.queue_redraw()
	else:
		_ori_fx.queue_redraw()

func _draw_ori_fx() -> void:
	# Rastro etéreo pintado (névoa luminosa seguindo o manto em 60 FPS — zero linhas geométricas)
	if _ribbon.size() >= 2:
		for i in range(_ribbon.size() - 1):
			var a := _ribbon[i]
			var b := _ribbon[i + 1]
			var pa: Vector2 = a["pos"]
			var pb: Vector2 = b["pos"]
			var frac := float(i + 1) / float(_ribbon.size())
			var life := 1.0 - clampf(float(b["t"]) / maxf(float(b["dur"]), 0.01), 0.0, 1.0)
			var col: Color = b["col"]
			var seg_len := maxf(pa.distance_to(pb), 10.0)
			var ang := (pb - pa).angle()
			var mid := (pa + pb) * 0.5
			var sz := Vector2(seg_len * 2.2, float(b["w"]) * 3.4 * frac * life)
			if sz.y > 1.5:
				_ori_fx.draw_set_transform(mid, ang, Vector2.ONE)
				_ori_fx.draw_texture_rect(TEX_MIST, Rect2(-sz * 0.5, sz), false, Color(col, 0.42 * frac * life))
				_ori_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Ondas de energia pintadas à mão
	for r in _rings:
		var u := clampf(float(r["t"]) / maxf(float(r["dur"]), 0.01), 0.0, 1.0)
		var ue := 1.0 - pow(1.0 - u, 3.0)
		var rad := lerpf(float(r["r0"]), float(r["r1"]), ue)
		var col: Color = r["col"]
		var sy := float(r["sy"])
		var d := rad * 2.35
		_ori_fx.draw_set_transform(r["pos"] as Vector2, u * 0.55, Vector2(1.0, sy))
		_ori_fx.draw_texture_rect(TEX_RING, Rect2(Vector2(-d, -d) * 0.5, Vector2(d, d)), false, Color(col, (1.0 - u) * 0.82))
		_ori_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Fagulhas pintadas com cauda orgânica alinhada à velocidade
	for s in _sparks:
		var u := clampf(float(s["t"]) / maxf(float(s["dur"]), 0.01), 0.0, 1.0)
		var pos: Vector2 = s["pos"]
		var vel: Vector2 = s["vel"]
		var col: Color = s["col"]
		var sz := float(s["sz"]) * 5.2 * (1.0 - 0.45 * u)
		var ang := vel.angle() + PI * 0.5
		_ori_fx.draw_set_transform(pos, ang, Vector2(0.85, 1.25))
		_ori_fx.draw_texture_rect(TEX_SPARK, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(col, (1.0 - u) * 0.92))
		_ori_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _emit_ori_sparks(pos: Vector2, count: int, col: Color, spd_min: float, spd_max: float, bias: Vector2 = Vector2.ZERO) -> void:
	for i in count:
		var ang := _rng.randf_range(0.0, TAU)
		var dir := (Vector2(cos(ang), sin(ang)) + bias).normalized()
		var spd := _rng.randf_range(spd_min, spd_max)
		_sparks.append({
			"pos": pos + Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-5.0, 5.0)),
			"vel": dir * spd,
			"sz": _rng.randf_range(2.0, 4.2),
			"t": 0.0,
			"dur": _rng.randf_range(0.22, 0.42),
			"col": col,
		})

func _emit_ori_ring(pos: Vector2, r0: float, r1: float, dur: float, col: Color, w: float = 2.8, sy: float = 1.0) -> void:
	_rings.append({"pos": pos, "r0": r0, "r1": r1, "t": 0.0, "dur": dur, "col": col, "w": w, "sy": sy})

## Arma nova (só na Âncora): a folha dela (caminho B: as mesmas linhas) e as animações que dependem dos
## tempos dela (golpe pesado, guarda do parry).
func _on_weapon_changed(weapon: WeaponData) -> void:
	var frame := sprite.frame
	sprite.texture = weapon.sheet if weapon.sheet != null else _base_texture
	sprite.vframes = weapon.sheet_rows if weapon.sheet != null else _base_vframes
	sprite.frame = frame
	_build_heavy_animation(weapon.anim_attack_heavy, weapon.heavy_windup, weapon.heavy_active,
		weapon.heavy_recovery)
	_add_frames_animation(&"parry_guard", PARRY_GUARD_FRAMES, weapon.parry_window)
	_build_cling_animations(weapon.cling_frames)
	# golpes com quadros próprios (o Machado): montados nos tempos de preparo/golpe/recuperação da arma
	var hit_1_recovery := weapon.recovery if weapon.combo_length > 1 else weapon.combo_end_recovery
	_build_timed_animation(weapon.anim_attack, weapon.light_frames, weapon.light_hit_index, hit_1_recovery)
	_build_timed_animation(weapon.anim_attack_2, weapon.light_frames_2, weapon.light_hit_index_2,
		weapon.combo_end_recovery)
	_build_timed_animation(weapon.anim_attack_up, weapon.up_frames, weapon.up_hit_index, weapon.recovery)
	_build_timed_animation(weapon.anim_attack_down, weapon.down_frames, weapon.down_hit_index, weapon.recovery,
			weapon.windup_for(Vector2i.DOWN))

func _on_state_changed(previous: Player.State, current: Player.State) -> void:
	if current == Player.State.DEAD:
		_scripted = false
		_clinging = false
		_charge_stopping = false
		_spawn_corpse()
		return
	if _charge_stopping and current != Player.State.IDLE:
		_charge_stopping = false
		_scripted = false
	if _scripted:
		return
	if current == Player.State.HEAL:
		# a animação aperta o âmbar no peito em HEAL_PRESS_TIME; a cura leva use_time (0,9 s):
		# até o aperto ela anda mais devagar, depois volta ao normal (_on_heal_applied)
		var amber := player.get_node("Amber") as PlayerAmber
		animation_player.play(&"heal", -1, HEAL_PRESS_TIME / maxf(amber.use_time, 0.05))
	else:
		animation_player.play(_animation_for(current))
	if current == Player.State.REST:
		# ajoelha uma vez e fica respirando; respira até com o menu da Âncora aberto (jogo pausado)
		animation_player.queue(&"rest_loop")
		animation_player.process_mode = Node.PROCESS_MODE_ALWAYS

	if current == Player.State.DASH:
		_spawn_dash_trail()
		_squash(Vector2(1.2, 0.84), 0.14)
		_emit_ori_sparks(player.global_position, 8, Color(0.55, 0.98, 0.96), 70.0, 175.0, Vector2(-player.facing_direction * 1.1, 0.0))
		_emit_ori_ring(player.global_position, 8.0, 34.0, 0.22, Color(0.6, 0.98, 0.96), 2.5)
	elif current == Player.State.HURT:
		_squash(Vector2(1.18, 0.84), 0.18)
	elif current == Player.State.CAST:
		_lunge_offset = Vector2(-5.5 * player.facing_direction, 0.0)
		_squash(Vector2(0.92, 1.1), 0.14)
		_emit_ori_sparks(player.global_position + Vector2(12.0 * player.facing_direction, -8.0), 6, Color(0.5, 0.95, 1.0), 55.0, 130.0)
	elif previous == Player.State.IDLE and current == Player.State.RUN and player.is_on_floor():
		_squash(Vector2(1.08, 0.93), 0.11)
		_spawn_dust(0.28)
	elif previous == Player.State.RUN and current == Player.State.IDLE and player.is_on_floor():
		_squash(Vector2(1.07, 0.94), 0.11)
		_spawn_dust(0.24)

func _weapon() -> WeaponData:
	return (player.get_node("Weapons") as PlayerWeapons).current

## Toca uma animação de cena (ex.: "wake", "rest") até end_scripted(); o estado do player não a troca.
## `then` (opcional) entra na fila depois dela (ex.: "rest_loop" respirando).
func play_scripted(animation: StringName, then: StringName = &"") -> void:
	_scripted = true
	animation_player.play(animation)
	if then != &"":
		animation_player.queue(then)

## Volta às animações do estado atual. `animation` (opcional) toca antes (ex.: "rest_stand").
func end_scripted(animation: StringName = &"") -> void:
	_scripted = false
	if animation != &"":
		animation_player.play(animation)
		animation_player.queue(_animation_for(player.state))
	else:
		animation_player.play(_animation_for(player.state))

func is_scripted() -> bool:
	return _scripted

## Pula para o fim de uma animação de cena (o jogador apressou).
func finish_scripted_animation() -> void:
	if animation_player.current_animation != "":
		animation_player.seek(animation_player.current_animation_length, true)

## No golpe usa as animações da arma (WeaponData.anim_*); cima/baixo só se a animação já existir.
func _animation_for(current: Player.State) -> StringName:
	if current == Player.State.ATTACK:
		var weapon := (player.get_node("Weapons") as PlayerWeapons).current
		if bool(player.get_node("Combat").is_heavy) and animation_player.has_animation(weapon.anim_attack_heavy):
			return weapon.anim_attack_heavy
		var direction: Vector2i = player.get_node("Combat").attack_direction
		if direction == Vector2i.UP and animation_player.has_animation(weapon.anim_attack_up):
			return weapon.anim_attack_up
		if direction == Vector2i.DOWN and animation_player.has_animation(weapon.anim_attack_down):
			return weapon.anim_attack_down
		# combo: o 2º golpe (combo_index 1) tem animação própria, se a arma tiver
		if int(player.get_node("Combat").combo_index) % 2 == 1 and weapon.anim_attack_2 != &"" \
				and animation_player.has_animation(weapon.anim_attack_2):
			return weapon.anim_attack_2
		if animation_player.has_animation(weapon.anim_attack):
			return weapon.anim_attack
	return ANIMATION_BY_STATE[current]

func _on_attack_started(direction: Vector2i) -> void:
	var combat := player.get_node("Combat")
	var heavy := bool(combat.is_heavy)
	var second_hit := int(combat.combo_index) % 2 == 1
	_spawn_slash(direction, heavy)
	var f := float(player.facing_direction)
	if heavy:
		_lunge_offset = Vector2(10.0 * f, 0.0)
		_attack_rot = 0.19 * f
		_squash(Vector2(1.2, 0.85), 0.18)
		_spawn_afterimage(Color(0.82, 0.96, 1.0, 0.38), 0.18)
		var tip := player.global_position + Vector2(HEAVY_SLASH_OFFSET.x * f, HEAVY_SLASH_OFFSET.y)
		_emit_ori_sparks(tip, 10, Color(0.68, 0.98, 0.98), 85.0, 210.0, Vector2(f * 0.9, -0.2))
		_emit_ori_ring(tip, 10.0, 56.0, 0.26, Color(0.62, 0.96, 0.98), 3.0)
	elif direction == Vector2i.UP:
		_lunge_offset = Vector2(0.0, -5.5)
		_attack_rot = -0.14 * f
		_squash(Vector2(0.9, 1.13), 0.13)
		var tip := player.global_position + SLASH_OFFSET_UP
		_emit_ori_sparks(tip, 5, Color(0.72, 0.98, 0.98), 65.0, 150.0, Vector2(0.0, -0.9))
	elif direction == Vector2i.DOWN:
		_lunge_offset = Vector2(0.0, 4.5)
		_attack_rot = 0.15 * f
		_squash(Vector2(0.93, 1.1), 0.13)
		var tip := player.global_position + SLASH_OFFSET_DOWN
		_emit_ori_sparks(tip, 5, Color(0.72, 0.98, 0.98), 65.0, 150.0, Vector2(0.0, 0.9))
	else:
		_lunge_offset = Vector2((7.0 if second_hit else 6.0) * f, -1.5 if second_hit else 1.0)
		_attack_rot = (0.11 if not second_hit else -0.09) * f
		_squash(Vector2(1.12, 0.91) if not second_hit else Vector2(1.08, 0.95), 0.13)
		var tip := player.global_position + Vector2(SLASH_OFFSET.x * f, SLASH_OFFSET.y)
		_emit_ori_sparks(tip, 5, Color(0.72, 0.98, 0.98), 60.0, 150.0, Vector2(f * 0.85, -0.35 if second_hit else 0.35))

## Preparo do golpe pesado: o corpo recua um pouco (espada erguida) e a lâmina acende em teal.
func _on_heavy_windup_started() -> void:
	_squash(Vector2(1.06, 0.95), 0.3)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1.15, 1.6, 1.55), 0.24).set_ease(Tween.EASE_IN)
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.12)

func _on_heavy_interrupted() -> void:
	sprite.self_modulate = Color(1, 1, 1)

## Preparo do golpe leve (arma com preparo, o Machado): o corpo recolhe um pouco.
func _on_light_windup_started() -> void:
	_squash(Vector2(1.04, 0.97), 0.2)

## A armadura do preparo aguentou: o corpo pisca em brasa e não sai do golpe.
func _on_armor_held() -> void:
	sprite.self_modulate = Color(1.6, 1.25, 0.9)
	create_tween().tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.2)

## "attack_heavy" = quadros do golpe leve com o primeiro (espada erguida) parado durante o preparo.
## Montada nos tempos da arma (refeita ao trocar de arma).
func _build_heavy_animation(anim_name: StringName, windup: float, active: float, recovery: float) -> void:
	var heavy := Animation.new()
	heavy.length = windup + active + recovery
	var t := heavy.add_track(Animation.TYPE_VALUE)
	heavy.track_set_path(t, NodePath("Sprite2D:frame"))
	heavy.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	# 1–2 preparo (guarda alta, espada atrás da cabeça), 3 descida no fim do preparo,
	# 4 extensão quando o golpe fica ativo, 5–6 recuperação (espada no chão, volta à guarda)
	var times: Array[float] = [0.0, windup * 0.4, windup * 0.8, windup,
			windup + active, windup + active + recovery * 0.5]
	for i in times.size():
		heavy.track_insert_key(t, times[i], HEAVY_FIRST_FRAME + i)
	var library := animation_player.get_animation_library(&"")
	if library.has_animation(anim_name):
		library.remove_animation(anim_name)
	library.add_animation(anim_name, heavy)

## Golpe com quadros próprios da arma: os quadros antes de `hit` se espalham no preparo (windup), `hit`
## entra quando a lâmina sai e os seguintes se espalham no golpe + 70% da recuperação (o último fica).
## Sem quadros (a espada) não faz nada: a animação da cena continua valendo.
func _build_timed_animation(anim_name: StringName, frames: Array[int], hit: int, recovery: float,
		down_windup: float = -1.0) -> void:
	if frames.is_empty() or anim_name == &"":
		return
	var weapon := (player.get_node("Weapons") as PlayerWeapons).current
	var windup := down_windup if down_windup >= 0.0 else weapon.windup
	var anim := Animation.new()
	anim.length = windup + weapon.active_time + recovery
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath("Sprite2D:frame"))
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	hit = clampi(hit, 0, frames.size() - 1)
	var after := weapon.active_time + recovery * 0.7
	for i in frames.size():
		var time := windup * i / maxf(hit, 1) if i <= hit \
			else windup + after * (i - hit) / maxf(frames.size() - hit, 1)
		anim.track_insert_key(t, time, frames[i])
	var library := animation_player.get_animation_library(&"")
	if library.has_animation(anim_name):
		library.remove_animation(anim_name)
	library.add_animation(anim_name, anim)

## Animação curta passando pelos quadros `frames` em `length` s (o último fica até o fim).
func _add_frames_animation(anim_name: StringName, frames: Array[int], length: float) -> void:
	var anim := Animation.new()
	anim.length = length
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath("Sprite2D:frame"))
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	for i in frames.size():
		anim.track_insert_key(t, length * i / frames.size(), frames[i])
	var library := animation_player.get_animation_library(&"")
	if library.has_animation(anim_name):
		library.remove_animation(anim_name)
	library.add_animation(anim_name, anim)

## Garra: "cling" = o quadro de agarrar uma vez; "cling_loop" = os dois do escorregar em laço.
func _build_cling_animations(frames: Array[int]) -> void:
	if frames.size() < 3:
		return
	var grab: Array[int] = [frames[0]]
	var slide: Array[int] = [frames[1], frames[2]]
	_add_frames_animation(&"cling", grab, CLING_GRAB_TIME)
	_add_frames_animation(&"cling_loop", slide, CLING_SLIDE_TIME * 2.0)
	animation_player.get_animation(&"cling_loop").loop_mode = Animation.LOOP_LINEAR

func _on_clung(_wall_dir: int) -> void:
	if _scripted:
		return
	_clinging = true
	_squash(Vector2(0.86, 1.14), 0.13)
	_spawn_dust(0.38)
	play_scripted(&"cling", &"cling_loop")

func _on_claw_released() -> void:
	if not _clinging:
		return
	_clinging = false
	if not player.is_dead:
		if player.velocity.y < -80.0:
			_squash(Vector2(0.85, 1.18), 0.15)
			_spawn_afterimage(Color(0.65, 0.95, 1.0, 0.35), 0.16)
		end_scripted()

## Investida: agachado carregando (agarrado na parede, fica a pose da Garra), correndo, freando.
func _has_charge_frames() -> bool:
	return CHARGE_STOP_FRAMES[0] < sprite.hframes * sprite.vframes

func _on_charge_started() -> void:
	if _has_charge_frames() and not _clinging:
		play_scripted(&"charge_hold")

func _on_charge_launched(_direction: int) -> void:
	_clinging = false
	_squash(Vector2(1.22, 0.82), 0.16)
	_spawn_dust(0.65)
	if _has_charge_frames():
		play_scripted(&"charge_run")
	else:
		end_scripted()
		animation_player.play(&"dash")

func _on_charge_ended() -> void:
	if _clinging or not _scripted or player.is_dead:
		return
	if animation_player.current_animation == &"charge_run" and player.test_move(player.global_transform, Vector2(0, 4)):
		_charge_stopping = true
		play_scripted(&"charge_stop")
	else:
		end_scripted()

func _on_animation_finished(anim_name: StringName) -> void:
	if _charge_stopping and anim_name == &"charge_stop":
		_charge_stopping = false
		end_scripted()

## Parry: guarda durante a janela; aparou = faísca, clarão e a espada varrendo; errou = desequilibrado.
func _on_parry_started() -> void:
	play_scripted(&"parry_guard")

func _on_parry_succeeded(_attacker: Node2D) -> void:
	animation_player.play(&"parry_deflect")
	var spark_pos := player.global_position + Vector2(PARRY_SPARK_OFFSET.x * player.facing_direction, PARRY_SPARK_OFFSET.y)
	var spark := PARRY_SPARK.new() as Node2D
	spark.global_position = spark_pos
	player.get_parent().add_child(spark)
	_squash(Vector2(1.16, 0.88), 0.16)
	_spawn_afterimage(Color(1.0, 0.94, 0.68, 0.42), 0.18)
	_emit_ori_ring(spark_pos, 8.0, 52.0, 0.28, Color(1.0, 0.92, 0.62), 3.4)
	_emit_ori_sparks(spark_pos, 12, Color(1.0, 0.94, 0.68), 80.0, 210.0)
	sprite.self_modulate = Color(1.7, 1.6, 1.3)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.2)

func _on_parry_whiffed() -> void:
	animation_player.play(&"parry_whiff")

func _on_parry_finished() -> void:
	if _scripted and not player.is_dead:
		end_scripted()

## Golpe de misericórdia: monta a animação no tempo deste inimigo (quadros até o impacto espalhados
## até mercy_impact_time; os outros até 80% da cena; o último fica até o fim) e toca como cena.
func _on_mercy_started(enemy: EnemyBase) -> void:
	var kind: StringName = enemy.mercy_kind if MERCY_FRAMES.has(enemy.mercy_kind) else &"oco"
	if int((MERCY_FRAMES[kind][0] as Array).max()) >= sprite.hframes * sprite.vframes:
		kind = MERCY_FALLBACK.get(kind, &"oco")
	var spec: Array = MERCY_FRAMES[kind]
	var frames: Array = spec[0]
	var hit: int = spec[1]
	var anim := Animation.new()
	anim.length = enemy.mercy_length
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath("Sprite2D:frame"))
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	var after := enemy.mercy_length * 0.8 - enemy.mercy_impact_time
	for i in frames.size():
		var time := enemy.mercy_impact_time * i / maxf(hit, 1) if i <= hit \
			else enemy.mercy_impact_time + after * (i - hit) / maxf(frames.size() - 1 - hit, 1)
		anim.track_insert_key(t, time, frames[i])
		if MERCY_LIFT.has(kind) and _weapon().mercy_lift:
			if i == 0:
				_add_lift_track(anim)
			var lift: Vector2 = MERCY_LIFT[kind][i]
			anim.track_insert_key(anim.get_track_count() - 1, time,
				_sprite_rest + Vector2(lift.x * player.facing_direction, -lift.y))
	var anim_name := StringName("mercy_" + String(kind))
	var library := animation_player.get_animation_library(&"")
	if library.has_animation(anim_name):
		library.remove_animation(anim_name)
	library.add_animation(anim_name, anim)
	play_scripted(anim_name)

func _on_mercy_finished() -> void:
	sprite.position = _sprite_rest
	end_scripted()

## Trilha da posição do sprite (o salto extra), suave entre os quadros.
func _add_lift_track(anim: Animation) -> void:
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath("Sprite2D:position"))
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)

## Pogo: o corpo sobe encolhido (animação "pogo"), um anel de ressonância fica no ponto
## do acerto (no mundo, porque o player sobe e o anel não) e um flash rápido no corpo.
## O estado continua ATTACK até o fim do golpe; depois a troca de estado toca o "jump".
## Espinhos: o Vagante se desfaz (some) e reaparece no último chão seguro.
func _on_hazard_return_started() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate:a", 0.0, 0.2)

func _on_hazard_return_finished() -> void:
	sprite.self_modulate.a = 1.0

## Pogo preciso: anel inteiro. Fora do tempo: anel menor e apagado (sem stamina de volta).
func _on_pogo_bounced(point: Vector2, precise: bool) -> void:
	animation_player.play(POGO_ANIMATION)
	var ring := POGO_VFX.instantiate() as Node2D
	ring.global_position = point
	if not precise:
		ring.scale *= 0.7
		ring.modulate.a = 0.45
	player.get_tree().current_scene.add_child(ring)
	_squash(Vector2(0.84, 1.2), 0.16)
	_spawn_afterimage(Color(0.55, 0.96, 1.0, 0.36), 0.16)
	sprite.self_modulate = Color(1.5, 1.5, 1.5)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.15)

## Levantando da Âncora (o estado continua REST até o fim, então a troca é aqui).
func _on_rest_stand_started() -> void:
	animation_player.play(&"rest_stand")

func _on_rest_ended() -> void:
	animation_player.process_mode = Node.PROCESS_MODE_INHERIT

## Eco Residual: recuperou vida com um golpe; brilho teal rápido no corpo.
func _on_residual_recovered(_amount: int) -> void:
	sprite.self_modulate = Color(1.0, 1.7, 1.6)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(1, 1, 1), 0.2)

## A lasca se esfarelou: veias de luz âmbar se abrem na runa do peito.
func _on_heal_applied(_healed: int) -> void:
	if animation_player.current_animation == &"heal" and not _scripted:
		var at := animation_player.current_animation_position
		animation_player.play(&"heal", -1, 1.0)
		animation_player.seek(at, true)
	var vfx := HEAL_VFX.instantiate() as Node2D
	vfx.position = Vector2(HEAL_VFX_OFFSET.x * player.facing_direction, HEAL_VFX_OFFSET.y)
	player.add_child(vfx) # acompanha o player

## Pouso: poeira e o corpo "amassa" um instante (mais forte quanto maior a queda).
## Pouso pesado: poeira grande e tremor leve da câmera.
func _on_landed(fall_speed: float) -> void:
	if fall_speed < LAND_MIN_SPEED:
		return
	var k := clampf((fall_speed - LAND_MIN_SPEED) / (LAND_HARD_SPEED - LAND_MIN_SPEED), 0.0, 1.0)
	_spawn_dust(0.6 + k * 0.9)
	_squash(Vector2(1.0 + 0.18 * (0.4 + k), 1.0 - 0.16 * (0.4 + k)), 0.16)
	var feet := player.global_position + Vector2(0.0, 26.0)
	_emit_ori_ring(feet, 8.0, 34.0 + 28.0 * k, 0.24, Color(0.75, 0.95, 0.96), 2.4, 0.28)
	if fall_speed >= LAND_HARD_SPEED:
		GameFeel.shake(3.0, 0.15)
		_emit_ori_sparks(feet, 8, Color(0.75, 0.95, 0.96), 55.0, 145.0, Vector2(0.0, -0.7))

## Pulo: o corpo estica um pouco e levanta poeira fina.
func _on_jumped() -> void:
	_spawn_dust(0.45)
	_squash(Vector2(0.88, 1.12), 0.14)
	_emit_ori_ring(player.global_position + Vector2(0.0, 26.0), 6.0, 26.0, 0.2, Color(0.65, 0.96, 0.96), 2.0, 0.3)

## Pulo duplo: impulso vertical elástico + rastro translúcido + onda e fagulhas pintadas no ar.
func _on_double_jumped() -> void:
	_aura_boost = 0.9
	_squash(Vector2(0.84, 1.18), 0.18)
	_spawn_afterimage(Color(0.55, 0.96, 1.0, 0.4), 0.2)
	var feet := player.global_position + Vector2(0.0, 22.0)
	_emit_ori_ring(feet, 10.0, 46.0, 0.28, Color(0.58, 0.98, 0.96), 3.0, 0.32)
	_emit_ori_sparks(feet, 10, Color(0.62, 0.98, 0.96), 65.0, 165.0, Vector2(0.0, 0.25))

func _squash(amount: Vector2, time: float) -> void:
	if _squash_tween != null:
		_squash_tween.kill()
	sprite.scale = _base_scale * amount
	_squash_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(sprite, "scale", _base_scale, time)

## Rastro translúcido no mundo (fica parado no ponto onde o corpo passou e desvanece).
func _spawn_afterimage(tint_col: Color, duration: float = 0.18) -> void:
	var scene := player.get_tree().current_scene
	if scene == null or sprite.texture == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.hframes = sprite.hframes
	ghost.vframes = sprite.vframes
	ghost.frame = sprite.frame
	ghost.flip_h = sprite.flip_h
	ghost.centered = sprite.centered
	ghost.offset = sprite.offset
	ghost.global_position = sprite.global_position
	ghost.global_rotation = sprite.global_rotation
	ghost.scale = sprite.global_scale
	ghost.z_index = player.z_index - 1
	ghost.modulate = tint_col
	scene.add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(ghost.queue_free)

## Poeira nos pés, no mundo (fica no lugar).
func _spawn_dust(strength: float) -> void:
	var dust := DUST_VFX.instantiate() as DustPuff
	dust.strength = strength
	dust.global_position = player.global_position + Vector2(0, 26)
	player.get_tree().current_scene.add_child(dust)

func _on_facing_changed(direction: int) -> void:
	sprite.flip_h = direction < 0
	if _base_scale != Vector2.ZERO and player.is_on_floor() and absf(player.velocity.x) > 80.0 and not _scripted:
		_squash(Vector2(0.93, 1.06), 0.1)
		_spawn_dust(0.32)

## Pisca enquanto o player está invulnerável depois de levar dano.
func _on_invulnerability_changed(active: bool) -> void:
	if active:
		blink_timer.start()
	else:
		blink_timer.stop()
		sprite.modulate.a = 1.0

func _on_blink_timer_timeout() -> void:
	sprite.modulate.a = 0.35 if sprite.modulate.a > 0.5 else 1.0

## O corte acompanha o player (é filho dele) e dura só ~0,17 s.
## A arte foi desenhada com a curva para a esquerda, por isso espelha ao olhar para a direita.
## Para cima/baixo, o mesmo corte é girado 90°.
func _spawn_slash(direction: Vector2i, heavy: bool = false) -> void:
	var slash := SLASH_VFX.instantiate() as Sprite2D
	var combat := player.get_node("Combat")
	slash.scale *= (player.get_node("Weapons") as PlayerWeapons).current.slash_scale
	if heavy:
		slash.position = Vector2(HEAVY_SLASH_OFFSET.x * player.facing_direction, HEAVY_SLASH_OFFSET.y)
		slash.flip_h = player.facing_direction > 0
		slash.scale *= HEAVY_SLASH_SCALE
		slash.modulate = Color(1.25, 1.2, 1.1) # um pouco mais quente e forte que o leve
	elif direction == Vector2i.UP:
		slash.position = SLASH_OFFSET_UP
		slash.rotation = PI / 2.0 # a "esquerda" da arte passa a apontar para cima
		slash.flip_v = player.facing_direction > 0
	elif direction == Vector2i.DOWN:
		slash.position = SLASH_OFFSET_DOWN
		slash.rotation = -PI / 2.0
		slash.flip_v = player.facing_direction < 0
	else:
		slash.position = Vector2(SLASH_OFFSET.x * player.facing_direction, SLASH_OFFSET.y)
		slash.flip_h = player.facing_direction > 0
		slash.flip_v = int(combat.combo_index) % 2 == 1 # o 2º golpe do combo volta pelo outro lado
	var target_scale := slash.scale
	slash.scale = target_scale * Vector2(0.76, 0.86)
	player.add_child(slash)
	var tw := slash.create_tween().set_parallel(true)
	tw.tween_property(slash, "scale", target_scale * Vector2(1.08, 1.04), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(slash, "modulate:a", 0.0, 0.11).set_delay(0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## O rastro fica no mundo, onde o dash começou (atrás do player).
func _spawn_dash_trail() -> void:
	var trail := DASH_VFX.instantiate() as Sprite2D
	trail.global_position = player.global_position
	trail.flip_h = player.facing_direction < 0
	player.get_tree().current_scene.add_child(trail)

## O player some e vai para o spawn na hora da morte (ver player.gd/move_to_spawn).
## A animação de morte roda num "corpo" separado que fica no lugar e some sozinho.
func _spawn_corpse() -> void:
	var corpse := CORPSE_SCENE.instantiate() as Node2D
	corpse.global_position = player.global_position
	var corpse_sprite := corpse.get_node("Sprite2D") as Sprite2D
	corpse_sprite.flip_h = sprite.flip_h
	# a morte da arma equipada (a folha do Machado tem a mesma linha de morte, com o machado)
	corpse_sprite.texture = sprite.texture
	corpse_sprite.vframes = sprite.vframes
	player.get_tree().current_scene.add_child(corpse)
