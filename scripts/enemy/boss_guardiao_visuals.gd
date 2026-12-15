extends Node2D
class_name BossGuardiaoVisuals

## Visual do Guardião das Sombras: monta as animações a partir da folha guardiao_sheet.png
## (gerada por tools/art/process_art.py) e toca a de cada estado da IA.
## Só escuta sinais do BossGuardiao; não decide nada de jogo.
## Nós filhos: Sprite (AnimatedSprite2D, pés na origem), Smoke (CPUParticles2D da fase 2).
##
## Cada animação "com tempo" (aviso, golpe, recuperação) é tocada para durar exatamente o tempo
## do estado na IA: os avisos passam pelos quadros em 70% do tempo e SEGURAM o último quadro
## (a pose de aviso fica parada na tela até o golpe sair).

const SHEET: Texture2D = preload("res://assets/sprites/enemy/guardiao_sheet.png")
## Medidas da folha (iguais ao guardiao_sheet.json; o teste boss_guardiao_check confere).
const CELL := Vector2i(210, 216)
const BASELINE_Y: int = 212
const ROWS: Dictionary = {
	&"idle": [0, 5], &"walk": [1, 4], &"turn": [2, 3], &"sweep_windup": [3, 5], &"sweep": [4, 4],
	&"sweep_recover": [5, 4], &"recover": [6, 3], &"charge_windup": [7, 4], &"charge": [8, 4],
	&"charge_stop": [9, 4], &"rise_windup": [10, 4], &"rise": [11, 4], &"backhand": [12, 4],
	&"phase_down": [13, 5], &"phase_up": [14, 5], &"sink": [15, 5], &"emerge": [16, 5],
	&"hurt": [17, 3], &"death_a": [18, 5], &"death_b": [19, 5],
}
## Animações do jogo: [linha da folha, quadros usados, peso de cada quadro, em laço].
## O peso diz quanto cada quadro fica na tela em relação aos outros.
const ANIMS: Dictionary = {
	&"idle": [&"idle", [0, 1, 2, 3, 4], [], true],
	&"walk": [&"walk", [0, 1, 2, 3], [], true], # falta a 2ª metade do andar (G3b): 4 quadros em laço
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
}
## Quadros por segundo das animações em laço (fase 2: × phase2_speed).
const LOOP_FPS: Dictionary = { &"idle": 6.0, &"walk": 6.0, &"charge": 12.0 }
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

var _boss: BossGuardiao
var _hurt_playing: bool = false

func _ready() -> void:
	sprite.sprite_frames = build_frames()
	sprite.centered = true
	sprite.offset = Vector2(0.0, CELL.y / 2.0 - BASELINE_Y)
	smoke.emitting = false

## SpriteFrames com todas as animações de ANIMS (AtlasTexture de cada quadro da folha).
static func build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name: StringName in ANIMS:
		var spec: Array = ANIMS[anim_name]
		var row: int = ROWS[spec[0]][0]
		var weights: Array = spec[2]
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, spec[3])
		frames.set_animation_speed(anim_name, LOOP_FPS.get(anim_name, 1.0))
		var used: Array = spec[1]
		for i: int in used.size():
			var atlas := AtlasTexture.new()
			atlas.atlas = SHEET
			atlas.region = Rect2(used[i] * CELL.x, row * CELL.y, CELL.x, CELL.y)
			frames.add_frame(anim_name, atlas, float(weights[i]) if i < weights.size() else 1.0)
	return frames

func setup(boss: BossGuardiao) -> void:
	_boss = boss
	boss.state_changed.connect(_on_state_changed)
	boss.health_changed.connect(_on_health_changed)
	boss.phase_changed.connect(_on_phase_changed)
	boss.died.connect(_on_died)
	sprite.animation_finished.connect(_on_animation_finished)
	_on_state_changed(boss.state)

func _process(_delta: float) -> void:
	if _boss == null or _boss.is_dead or _hurt_playing:
		return
	if _boss.state == BossGuardiao.State.WALK:
		var moving := absf(_boss.velocity.x) > 1.0
		_play_loop(&"walk" if moving else &"idle")
		if moving:
			sprite.speed_scale = _loop_scale() * clampf(absf(_boss.velocity.x) / walk_reference_speed, 0.5, 2.0)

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
	match state:
		BossGuardiao.State.DORMANT:
			_play_loop(&"idle")
		BossGuardiao.State.WALK:
			_hurt_playing = false
			_play_loop(&"idle")
		BossGuardiao.State.TURN:
			play_timed(&"turn", b.turn_time)
		BossGuardiao.State.SWEEP_WINDUP:
			play_timed(&"sweep_windup", (b.sweep_windup_phase2 if p2 else b.sweep_windup) * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position)
		BossGuardiao.State.SWEEP:
			play_timed(&"sweep", b.sweep_active)
		BossGuardiao.State.SWEEP_RECOVER:
			play_timed(&"sweep_recover", b.sweep_recover)
		BossGuardiao.State.BACKHAND:
			if not b.backhand_hitbox.monitoring: # começo do revés (antes do golpe ligar)
				play_timed(&"backhand", b.backhand_active + 0.18)
		BossGuardiao.State.BACKHAND_RECOVER:
			play_timed(&"sweep_recover", b.backhand_recover)
		BossGuardiao.State.CHARGE_WINDUP:
			play_timed(&"charge_windup", b.charge_windup * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position, 0.0)
		BossGuardiao.State.CHARGE:
			_play_loop(&"charge")
		BossGuardiao.State.CHARGE_STOP:
			play_timed(&"charge_stop", b.charge_stop_time)
		BossGuardiao.State.RISE_WINDUP:
			play_timed(&"rise_windup", b.rise_windup * WINDUP_PLAY)
			AudioManager.play(&"guardiao_windup", b.global_position, 2.0)
		BossGuardiao.State.RISE:
			play_timed(&"rise", b.rise_active)
		BossGuardiao.State.RISE_RECOVER:
			play_timed(&"rise_recover", b.rise_recover)
		BossGuardiao.State.SINK:
			play_timed(&"sink", b.sink_time)
		BossGuardiao.State.HIDDEN:
			play_timed(&"pool", b.hidden_time)
		BossGuardiao.State.EMERGE:
			play_timed(&"emerge", b.emerge_time)
		BossGuardiao.State.PHASE_DOWN:
			play_timed(&"phase_down", b.phase_down_time)
		BossGuardiao.State.PHASE_UP:
			play_timed(&"phase_up", b.phase_up_time)
		BossGuardiao.State.DEAD:
			pass # _on_died cuida

## Apanhar só interrompe quando ele está andando ou parado: aviso e golpe nunca somem da tela.
func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0 or _boss.state != BossGuardiao.State.WALK:
		return
	_hurt_playing = true
	sprite.speed_scale = 1.0
	sprite.play(&"hurt", 3.0 / 0.25)

func _on_phase_changed(_phase: int) -> void:
	sprite.self_modulate = phase2_tint
	smoke.emitting = true

func _on_animation_finished() -> void:
	if _boss == null:
		return
	if sprite.animation == &"hurt":
		_hurt_playing = false
	elif sprite.animation == &"death_a":
		play_timed(&"death_b", DEATH_B_TIME)
	elif sprite.animation == &"death_b":
		smoke.emitting = false
		var tween := create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, DEATH_FADE_TIME)

func _on_died() -> void:
	modulate = Color(1, 1, 1, 1)
	play_timed(&"death_a", DEATH_A_TIME)
