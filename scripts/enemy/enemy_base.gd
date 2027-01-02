extends CharacterBody2D
class_name EnemyBase

## Base de todo inimigo: HP, gravidade, dano recebido pela HurtBox, knockback,
## flash, faísca de acerto e morte. A IA fica nas classes filhas (_ai_process).
##
## Nós esperados na cena: Visual (Node2D), HurtBox, HitFlashTimer, KnockbackTimer, DeathTimer.
## Opcional: Posture (PostureComponent). Com ele o inimigo pode ser atordoado (postura zerada):
## para de agir e leva +50% de dano. Golpe pesado do player com ele atordoado e perto: cena do golpe
## de misericórdia (PlayerMercy chama begin_mercy → receive_mercy → end_mercy); sobrevivendo, ele fica
## caído `knockdown_time` s e levanta (`getup_time` s). Golpe pesado de longe num atordoado: ×2,5 sem cena.

signal died
signal health_changed(current: int, maximum: int)
signal stunned
signal stun_ended
signal mercy_struck
## Cena do golpe de misericórdia: começou (está preso na pose), levou o golpe, levantando, de pé.
signal mercy_started
signal mercy_hit
signal getting_up
signal got_up
## Um golpe deste inimigo foi aparado pelo player (o visual mostra o tranco).
signal parried

const HIT_VFX: PackedScene = preload("res://scenes/vfx/vfx_hit.tscn")
## Cor do corpo atordoado (branco-dourado apagado: "aberto para o golpe de misericórdia").
const STUN_TINT := Color(1.22, 1.14, 0.94)
## Inimigos atordoados ficam neste grupo (o PlayerMercy procura aqui, sem varrer a sala toda).
const STUNNED_GROUP := &"stunned_enemies"
## Todo inimigo está neste grupo (o Dardo Errante procura alvo nele).
const GROUP := &"enemies"
## Faísca do golpe que não entrou (imune): cinza e pequena.
const IMMUNE_SPARK := Color(0.55, 0.55, 0.58, 0.85)

@export var max_hp: int = 90
@export var gravity: float = 980.0
@export var knockback_speed: float = 140.0
## Eco que o player ganha ao matar este inimigo.
@export var eco_reward: int = 0
## Sem animação de morte: fica semitransparente até sumir. Com animação, desligue.
@export var fade_on_death: bool = true
## Som da morte (id do AudioManager): cada inimigo pode ter o seu.
@export var death_sound: StringName = &"enemy_death"
## Som ao entrar em cada estado da IA (estado -> id do AudioManager). Cada inimigo preenche o seu
## (bíblia de som: ids próprios, nunca os de outro inimigo). Quem chama: _set_state de cada filho.
var state_sounds: Dictionary = {}
## Abismo e espinhos matam na hora (decisão de 15/12). O chefe liga isto: a arena é dele.
@export var immune_to_hazards: bool = false
## Faixa da área e papel deste inimigo (diretrizes HK, seção 4). O dano dele sai da tabela:
## CombatCalculator.enemy_damage(tier, threat, peso). tests/difficulty_check.gd confere.
@export var tier: DifficultyTiers.Tier = DifficultyTiers.Tier.F1
@export var threat: DifficultyTiers.Threat = DifficultyTiers.Threat.COMMON

@export_group("Parry")
## Fração da postura máxima que um parry tira (1 = quebra na hora; o chefe usa ~1/3).
@export_range(0.0, 1.0) var parry_posture_ratio: float = 1.0
@export_group("Golpe de misericórdia")
## Quem ele foi (id em FallenMemories; vazio = não entra na aba "Vestígios").
@export var memory_id: String = ""
## Qual cena o player toca ("mercy_" + tipo) e qual reação este inimigo toca.
@export var mercy_kind: StringName = &"oco"
## Distância do player até o inimigo durante a cena (o inimigo é posto lá).
@export var mercy_distance: float = 30.0
## Altura do inimigo em relação ao player na cena (voadores: negativa). 0 = fica onde está.
@export var mercy_height: float = 0.0
## Diferença de altura máxima para a cena começar.
@export var mercy_reach_y: float = 40.0
## Segundos até a lâmina entrar (o dano) e duração da cena inteira.
@export var mercy_impact_time: float = 0.35
@export var mercy_length: float = 1.1
## Sobrevivendo: tempo caído e tempo levantando.
@export var knockdown_time: float = 0.9
@export var getup_time: float = 0.6
@export_group("Afinidade")
## Como este inimigo recebe cada tipo de dano (Damage.Affinity): normal × 1, fraco × 1,5,
## resistente × 0,5, imune × 0. Todo inimigo NOVO deve decidir os três (regras na seção 10 de
## docs/01_game_design/lojas_santuario.md: nunca imune a físico no caminho obrigatório).
## O golpe de misericórdia ignora a afinidade (é a resposta do parry para qualquer build).
@export var affinity_physical: Damage.Affinity = Damage.Affinity.NORMAL
@export var affinity_magic: Damage.Affinity = Damage.Affinity.NORMAL
@export var affinity_sacred: Damage.Affinity = Damage.Affinity.NORMAL
@export_group("")

## Tamanho da faísca do próximo acerto (fraco maior, resistente menor); volta a 1 depois.
var _hit_vfx_size: float = 1.0

@onready var visual: Node2D = $Visual
@onready var hurt_box: HurtBox = $HurtBox
@onready var hit_flash_timer: Timer = $HitFlashTimer
@onready var knockback_timer: Timer = $KnockbackTimer
@onready var death_timer: Timer = $DeathTimer
@onready var posture: PostureComponent = get_node_or_null("Posture") as PostureComponent

var current_hp: int
var facing_direction: int = 1
var is_dead: bool = false
var is_knocked_back: bool = false
var is_stunned: bool:
	get:
		return posture != null and posture.is_stunned
## Preso na cena do golpe de misericórdia / caído ou levantando depois dela.
var in_mercy: bool = false
var is_knocked_down: bool = false
var _mercy_timer: Timer
## MercyTimer: primeiro conta o tempo caído, depois o tempo levantando.
var _getting_up: bool = false
## Fluidez global (squash & stretch de impacto, parry, pouso e virada) preservando o espelho de `facing_direction`.
var _fluid_base_scale: Vector2 = Vector2.ONE
var _fluid_sx: float = 1.0
var _fluid_sy: float = 1.0
var _fluid_was_on_floor: bool = true
var _fluid_fall_vy: float = 0.0

func _ready() -> void:
	add_to_group(GROUP)
	current_hp = max_hp
	if visual != null:
		_fluid_base_scale = Vector2(maxf(absf(visual.scale.x), 0.01), maxf(absf(visual.scale.y), 0.01))
	hurt_box.hit.connect(_on_hit)
	if posture != null:
		posture.broken.connect(_on_posture_broken)
		posture.recovered.connect(_on_posture_recovered)
	hit_flash_timer.timeout.connect(_on_hit_flash_timeout)
	knockback_timer.timeout.connect(_on_knockback_timeout)
	death_timer.timeout.connect(queue_free)
	_mercy_timer = Timer.new()
	_mercy_timer.name = "MercyTimer"
	_mercy_timer.one_shot = true
	add_child(_mercy_timer)
	_mercy_timer.timeout.connect(_on_mercy_timer_timeout)
	var is_boss := get_node_or_null("HealthBar") != null
	GroundShadow.attach(self, 86.0 if is_boss else 52.0, 14.0 if is_boss else 11.0, 0.0, 0.52)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		_fluid_fall_vy = maxf(_fluid_fall_vy, velocity.y)

	if is_dead:
		velocity.x = 0.0
	elif is_knocked_back:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	elif is_stunned or in_mercy or is_knocked_down:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	else:
		_ai_process(delta)

	move_and_slide()

	# Squash suave ao pousar de queda/salto
	var on_floor_now := is_on_floor()
	if on_floor_now and not _fluid_was_on_floor and gravity > 0.0 and _fluid_fall_vy > 180.0 and not is_dead:
		var k := clampf((_fluid_fall_vy - 180.0) / 420.0, 0.25, 1.0)
		_fluid_pulse(1.0 + 0.14 * k, 1.0 - 0.12 * k)
	if on_floor_now:
		_fluid_fall_vy = 0.0
	_fluid_was_on_floor = on_floor_now

	# Relaxamento elástico da escala do visual
	if visual != null and (absf(_fluid_sx - 1.0) > 0.002 or absf(_fluid_sy - 1.0) > 0.002):
		_fluid_sx = lerpf(_fluid_sx, 1.0, minf(delta * 12.0, 1.0))
		_fluid_sy = lerpf(_fluid_sy, 1.0, minf(delta * 12.0, 1.0))
		if absf(_fluid_sx - 1.0) <= 0.002:
			_fluid_sx = 1.0
		if absf(_fluid_sy - 1.0) <= 0.002:
			_fluid_sy = 1.0
		_apply_fluid_scale()

func _fluid_pulse(sx: float, sy: float) -> void:
	_fluid_sx = sx
	_fluid_sy = sy
	_apply_fluid_scale()

func _apply_fluid_scale() -> void:
	if visual != null:
		visual.scale = Vector2(_fluid_base_scale.x * facing_direction * _fluid_sx, _fluid_base_scale.y * _fluid_sy)

## Sobrescreva nas classes filhas: decide velocity.x e ataques.
func _ai_process(_delta: float) -> void:
	velocity.x = 0.0

## Chamado quando leva dano e continua vivo. Filhas podem reagir (ex.: virar para o player).
func _on_damaged(_source_position: Vector2) -> void:
	pass

func set_facing(direction: int) -> void:
	if direction == 0 or direction == facing_direction:
		return
	facing_direction = direction
	if not is_dead and not in_mercy:
		_fluid_sx = 0.94
		_fluid_sy = 1.05
	_apply_fluid_scale()
	_on_facing_changed()

## Sobrescreva para espelhar hitboxes/raycasts.
func _on_facing_changed() -> void:
	pass

## As três afinidades num Dictionary { Damage.Type: Damage.Affinity } (para o CombatCalculator).
func affinities() -> Dictionary:
	return {
		Damage.Type.PHYSICAL: affinity_physical,
		Damage.Type.MAGIC: affinity_magic,
		Damage.Type.SACRED: affinity_sacred,
	}

func affinity(type: Damage.Type) -> Damage.Affinity:
	return affinities()[type]

## Todo golpe chega aqui (sinal "hit" da HurtBox): aplica a afinidade, ajusta o dano pela postura e
## passa para _on_hurt. Imune: só o "tinido" (sem dano, sem postura, sem recuo).
func _on_hit(parts: Dictionary, source_position: Vector2, posture_damage: float, heavy: bool) -> void:
	if is_dead or _ignores_hits():
		return
	var kind := CombatCalculator.classify_hit(parts, affinities())
	var amount := CombatCalculator.calculate_affinity_damage(parts, affinities())
	_affinity_feedback(kind)
	if kind == Damage.Affinity.IMMUNE:
		_spawn_hit_vfx(0.6, IMMUNE_SPARK)
		return
	_hit_vfx_size = 1.5 if kind == Damage.Affinity.WEAK else (0.6 if kind == Damage.Affinity.RESISTANT else 1.0)
	var was_stunned := is_stunned
	var mercy := was_stunned and heavy
	_on_hurt(CombatCalculator.calculate_stagger_damage(amount, was_stunned, heavy), source_position)
	if mercy:
		_mercy_feedback()
	if is_dead or posture == null or _ignores_hits() or is_knocked_down:
		return
	if mercy:
		posture.end_stun()
	else:
		posture.take(posture_damage)

## Sobrescreva: true quando o inimigo não pode levar golpe agora (ex.: chefe trocando de fase).
## (Na cena do golpe de misericórdia só o golpe da cena conta.)
func _ignores_hits() -> bool:
	return in_mercy

## O golpe de misericórdia vale. O Rei só deixa depois que um ritual foi cortado.
func allows_mercy() -> bool:
	return true

func _on_hurt(amount: int, source_position: Vector2) -> void:
	if is_dead:
		return

	current_hp = maxi(current_hp - amount, 0)
	health_changed.emit(current_hp, max_hp)
	_flash()
	if not in_mercy:
		_fluid_pulse(1.16, 0.86)
	_spawn_hit_vfx(_hit_vfx_size)
	_hit_vfx_size = 1.0

	if current_hp <= 0:
		_die()
		return

	_apply_knockback(source_position)
	_on_damaged(source_position)

func _apply_knockback(source_position: Vector2) -> void:
	if source_position == Vector2.INF:
		return
	var direction := 1 if global_position.x >= source_position.x else -1
	velocity.x = knockback_speed * direction
	is_knocked_back = true
	knockback_timer.start()

func _on_knockback_timeout() -> void:
	is_knocked_back = false

func _flash() -> void:
	visual.modulate = Color(2.0, 2.0, 2.0, 1.0)
	hit_flash_timer.start()

func _on_hit_flash_timeout() -> void:
	_restore_tint()

## Cor normal do corpo (dourada enquanto atordoado).
func _restore_tint() -> void:
	var tint := STUN_TINT if is_stunned and not is_dead else Color(1, 1, 1)
	visual.modulate = Color(tint, visual.modulate.a)

## Som extra do acerto conforme a afinidade (o normal não tem: fica o som de sempre).
func _affinity_feedback(kind: Damage.Affinity) -> void:
	match kind:
		Damage.Affinity.WEAK: AudioManager.play(&"afinidade_fraco", global_position)
		Damage.Affinity.RESISTANT: AudioManager.play(&"afinidade_resistido", global_position)
		Damage.Affinity.IMMUNE: AudioManager.play(&"afinidade_imune", global_position)

func _spawn_hit_vfx(size: float = 1.0, tint: Color = Color(1, 1, 1)) -> void:
	var vfx := HIT_VFX.instantiate() as Node2D
	vfx.scale *= size
	vfx.modulate = tint
	vfx.global_position = hurt_box.global_position + Vector2(randf_range(-8, 8), randf_range(-10, 6))
	get_parent().add_child.call_deferred(vfx)

# ---------------------------------------------------------------- parry
## Aplica um golpe deste inimigo na área atingida. Se `parryable` e o player aparou, não há dano:
## o inimigo recebe o parry (perde postura e recua). Use isto em todos os ataques corpo a corpo.
func strike(area: Area2D, damage: int, parryable: bool = true) -> void:
	var box := area as HurtBox
	if box == null or is_dead:
		return
	if parryable and box.try_parry(self):
		receive_parry()
		return
	box.take_damage(CombatCalculator.calculate_enemy_damage(damage), global_position)

## Golpe aparado: tira postura (CombatCalculator.calculate_parry_posture). Quebrou: atordoado (o
## golpe de misericórdia fica liberado). Não quebrou: _on_parried() (a filha cancela o golpe e recua).
func receive_parry() -> void:
	if is_dead or _ignores_hits():
		return
	_fluid_pulse(0.84, 1.18)
	parried.emit()
	FallenMemories.on_parried(memory_id)
	if posture == null:
		_on_parried()
		return
	posture.take(CombatCalculator.calculate_parry_posture(posture.max_posture, parry_posture_ratio))
	if not is_stunned:
		_on_parried()

## Sobrescreva: o golpe foi aparado mas a postura aguentou (cancela o golpe, recua um instante).
func _on_parried() -> void:
	pass

## Postura zerada: para o que estava fazendo (cada filha cancela o ataque em _on_stunned).
func _on_posture_broken() -> void:
	add_to_group(STUNNED_GROUP)
	is_knocked_back = false
	_fluid_pulse(1.22, 0.8)
	_on_stunned()
	_restore_tint()
	stunned.emit()
	AudioManager.play(&"posture_break", global_position)
	GameFeel.hitstop(0.1)
	GameFeel.shake(5.0, 0.2)

func _on_posture_recovered() -> void:
	remove_from_group(STUNNED_GROUP)
	if is_dead or in_mercy or is_knocked_down:
		_restore_tint()
		return # quem volta a agir é a cena do golpe de misericórdia (got_up)
	_restore_tint()
	_on_stun_ended()
	stun_ended.emit()

## Sobrescreva: cancela o ataque em andamento (hitbox, timers) e põe uma pose de atordoado.
func _on_stunned() -> void:
	pass

## Sobrescreva: volta a agir depois do atordoamento.
func _on_stun_ended() -> void:
	pass

# ---------------------------------------------------------------- golpe de misericórdia (cena)
## O player começou a cena: este inimigo vai para a frente dele, vira para ele e fica preso.
## O atordoamento acaba aqui (postura cheia), mas ele só volta a agir depois de levantar.
func begin_mercy(player_position: Vector2, player_facing: int) -> void:
	in_mercy = true
	is_knocked_back = false
	velocity = Vector2.ZERO
	if posture != null:
		posture.end_stun()
	global_position.x = player_position.x + player_facing * mercy_distance
	if mercy_height != 0.0:
		global_position.y = player_position.y + mercy_height
	set_facing(-player_facing)
	_on_mercy_started()
	mercy_started.emit()

## A lâmina entrou: dano da cena (sem knockback), feedback grande. Pode matar.
func receive_mercy(amount: int) -> void:
	if is_dead:
		return
	_on_hurt(amount, Vector2.INF)
	_mercy_feedback()
	mercy_hit.emit()
	_on_mercy_hit()

## Fim da cena: morto fica onde caiu; vivo fica caído e depois levanta.
func end_mercy() -> void:
	if not in_mercy:
		return
	in_mercy = false
	if is_dead:
		return
	if not _on_mercy_survived():
		return
	is_knocked_down = true
	_mercy_timer.start(knockdown_time)

func _on_mercy_timer_timeout() -> void:
	if is_dead:
		return
	if not _getting_up:
		_getting_up = true
		getting_up.emit()
		_on_getting_up()
		_mercy_timer.start(getup_time)
		return
	_getting_up = false
	is_knocked_down = false
	_on_stun_ended()
	got_up.emit()

## Sobrescreva (opcionais): começo da cena, golpe, levantando.
func _on_mercy_started() -> void:
	pass

func _on_mercy_hit() -> void:
	pass

func _on_getting_up() -> void:
	pass

## Sobrescreva: false se a filha cuida do que vem depois (ex.: chefe que entrou na troca de fase).
func _on_mercy_survived() -> bool:
	return true

## Golpe de misericórdia: o golpe mais pesado do jogo (congela mais, treme mais, faísca dupla).
func _mercy_feedback() -> void:
	mercy_struck.emit()
	FallenMemories.on_mercy(memory_id)
	AudioManager.play(&"mercy_strike", global_position)
	GameFeel.hitstop(0.18)
	GameFeel.shake(9.0, 0.35)
	GameFeel.punch_zoom(0.065, 0.34)
	_spawn_hit_vfx(1.8)

## Morre: para de receber dano e se apaga quando o DeathTimer acaba.
func _die() -> void:
	is_dead = true
	remove_from_group(STUNNED_GROUP)
	_mercy_timer.stop()
	if posture != null:
		posture.end_stun()
	hurt_box.set_deferred("monitorable", false)
	if fade_on_death:
		visual.modulate = Color(1, 1, 1, 0.4)
	_on_died()
	died.emit()
	FallenMemories.on_defeated(memory_id)
	AudioManager.play(death_sound, global_position)
	GameFeel.hitstop(0.08) # o golpe final pesa um pouco mais
	GameFeel.shake(4.0, 0.18)
	GameManager.on_enemy_killed(self)
	death_timer.start()

## Chamado pelo abismo (KillZone) e pelos espinhos quando a HurtBox encosta neles: morte na hora.
## O player ainda ganha o eco (empurrar o inimigo para o buraco também é uma vitória).
func die_by_hazard() -> void:
	if is_dead or immune_to_hazards:
		return
	current_hp = 0
	health_changed.emit(current_hp, max_hp)
	_flash()
	_die()

## Sobrescreva para desligar ataques etc.
func _on_died() -> void:
	pass

# ---------------------------------------------------------------- ritmos: golpe segurado (planejamento 2.4)
## O aviso do golpe com duração SORTEADA (o "segurado": o jogador não pode apertar o parry no tempo de
## sempre). Com windup_max = 0 (padrão) nada muda: cada inimigo usa o aviso fixo dele.
## Durante a espera, a pose treme de leve ("vai sair"): start_hold_tremor / stop_hold_tremor.
## Usado pelo Vagante Partido e pelo Carrasco (Vila Cerrada); teste em tests/enemy_rhythm_check.gd.
@export_group("Golpe segurado")
## Menor e maior duração do aviso (s). windup_max <= 0: sem sorteio.
@export var windup_min: float = 0.0
@export var windup_max: float = 0.0
## Quanto a pose treme durante a espera (px para cada lado). 0 = parada.
@export var hold_tremor: float = 1.2
@export_group("")

var _hold_tween: Tween
var _hold_origin_x: float = 0.0

## Duração do próximo aviso: sorteada entre windup_min e windup_max, ou `default_time` sem sorteio.
func roll_windup(default_time: float) -> float:
	if windup_max <= 0.0:
		return default_time
	return randf_range(minf(windup_min, windup_max), windup_max)

## Treme a pose (o nó Visual) por `duration` s, começando depois de `delay` s (o tempo de erguer a arma).
func start_hold_tremor(duration: float, delay: float = 0.15) -> void:
	stop_hold_tremor()
	if hold_tremor <= 0.0 or duration - delay <= 0.0:
		return
	_hold_origin_x = visual.position.x
	var shakes := maxi(int((duration - delay) / 0.08), 1)
	_hold_tween = create_tween()
	_hold_tween.tween_interval(delay)
	for i in shakes:
		_hold_tween.tween_property(visual, "position:x", _hold_origin_x + hold_tremor, 0.04)
		_hold_tween.tween_property(visual, "position:x", _hold_origin_x - hold_tremor, 0.04)
	_hold_tween.tween_property(visual, "position:x", _hold_origin_x, 0.02)

func stop_hold_tremor() -> void:
	if _hold_tween == null:
		return
	_hold_tween.kill()
	_hold_tween = null
	visual.position.x = _hold_origin_x

## Toca o som do estado (se houver um em `state_sounds`).
func play_state_sound(state: int) -> void:
	var id: StringName = state_sounds.get(state, &"")
	if id != &"":
		AudioManager.play(id, global_position)
