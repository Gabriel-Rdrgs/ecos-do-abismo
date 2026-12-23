extends EnemyBase
class_name EcoShade

## Sombra do Eco (diretrizes HK, seção 6): nasce onde o jogador morreu, guarda o Eco dele e luta.
## - DORMANT: parada e quieta até o player chegar a `wake_radius` px; aí desperta (WAKE).
## - FLOAT: flutua devagar na direção do player, atravessando o terreno (sem colisão), sem passar de
##   `leash` px do lugar onde nasceu.
## - Corte de Cinza (SLASH_WINDUP 0,7 s → SLASH): corte à frente. Avanço (LUNGE_WINDUP 0,5 s → LUNGE): recua e
##   avança em linha reta, atravessando o player.
## - Vida: `hits_to_kill` golpes leves da arma equipada, calculada ao despertar. Sem postura; o parry desfaz o
##   golpe e a atordoa `parry_stun` s.
## - Dano: `damage_weight` (0,5) do golpe "comum" da faixa da área (DifficultyTiers.tier_of_scene).
## - Vencida: desfaz-se (animação dissolve) e GameManager.on_shade_defeated devolve o Eco e a mana máxima.
## Nós: Visual (EcoShadeVisuals), HurtBox, SlashHitbox, LungeHitbox, StateTimer, Timers da base.
## Corpo: Layer 0 / Mask 0 (atravessa o terreno; gravidade 0).

signal state_changed(state: State)
signal awakened

enum State { DORMANT, WAKE, FLOAT, SLASH_WINDUP, SLASH, LUNGE_WINDUP, LUNGE, RECOVER, PARRIED, DEAD }

@export var wake_radius: float = 250.0
@export var wake_time: float = 0.9
@export var leash: float = 300.0
@export var float_speed: float = 60.0
@export_group("Ataques")
@export var hits_to_kill: int = 4
@export_range(0.5, 1.0) var damage_weight: float = 0.5
@export var slash_windup: float = 0.7
@export var slash_time: float = 0.3
@export var slash_range: float = 64.0
@export var lunge_windup: float = 0.5
@export var lunge_speed: float = 420.0
@export var lunge_time: float = 0.4
@export var lunge_range: float = 210.0
@export var recover_time: float = 0.55
@export var parry_stun: float = 0.8
## Altura (px) em que ela tenta ficar em relação ao player: a linha de flutuação perto dos pés dele.
@export var float_offset_y: float = 22.0

@onready var state_timer: Timer = $StateTimer
@onready var slash_hitbox: Area2D = $SlashHitbox
@onready var lunge_hitbox: Area2D = $LungeHitbox

var state: State = State.DORMANT
## Onde nasceu (o centro da coleira).
var home: Vector2
var target: Player = null
var _damage: int = 1
var _hit_this_strike: bool = false

func _ready() -> void:
	super()
	gravity = 0.0
	home = global_position
	state_timer.one_shot = true
	state_timer.timeout.connect(_on_state_timeout)
	slash_hitbox.area_entered.connect(_on_hitbox_area_entered)
	lunge_hitbox.area_entered.connect(_on_hitbox_area_entered)
	_set_hitbox(slash_hitbox, false)
	_set_hitbox(lunge_hitbox, false)
	hurt_box.set_deferred("monitorable", false) # dormindo não leva golpe: desperta antes
	_damage = CombatCalculator.enemy_damage(DifficultyTiers.tier_of_scene(_room_path()),
		DifficultyTiers.Threat.COMMON, damage_weight)

func _room_path() -> String:
	var scene := get_tree().current_scene
	return scene.scene_file_path if scene != null else ""

## Dano de cada golpe dela (para a HUD de teste e o teste automático).
func strike_damage() -> int:
	return _damage

func _ai_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		target = GameManager.current_player()
	match state:
		State.DORMANT:
			velocity = Vector2.ZERO
			if target != null and not target.is_dead \
					and global_position.distance_to(target.global_position) <= wake_radius:
				_awaken()
		State.FLOAT:
			_float(delta)
		State.LUNGE:
			velocity = Vector2(lunge_speed * facing_direction, 0.0)
		_:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
	_keep_on_leash()

## Desperta: vida = hits_to_kill golpes leves da arma equipada (calculado agora: a arma pode ter mudado).
func _awaken() -> void:
	if state != State.DORMANT:
		return
	if target != null:
		max_hp = maxi(hits_to_kill * CombatCalculator.calculate_physical_damage(target.stats, target.weapons.current)
			- 1, 1)
		current_hp = max_hp
		health_changed.emit(current_hp, max_hp)
		_face_target()
	hurt_box.set_deferred("monitorable", true)
	AudioManager.play(&"sombra_voice", global_position)
	_set_state(State.WAKE, wake_time)
	awakened.emit()

func _float(_delta: float) -> void:
	if target == null or target.is_dead:
		velocity = Vector2.ZERO
		return
	_face_target()
	var goal := target.global_position + Vector2(0.0, float_offset_y)
	var to_goal := goal - global_position
	var dx := absf(to_goal.x)
	velocity = to_goal.normalized() * float_speed if to_goal.length() > 4.0 else Vector2.ZERO
	if not state_timer.is_stopped():
		return # descansando entre ataques
	if dx <= slash_range and absf(to_goal.y) < 48.0:
		_set_state(State.SLASH_WINDUP, slash_windup)
	elif dx > slash_range * 1.4 and dx <= lunge_range and absf(to_goal.y) < 40.0:
		_set_state(State.LUNGE_WINDUP, lunge_windup)

func _keep_on_leash() -> void:
	var off := global_position + velocity * get_physics_process_delta_time() - home
	if off.length() > leash and off.dot(velocity) > 0.0:
		velocity = velocity.slide(off.normalized())
		if state == State.LUNGE:
			velocity = Vector2.ZERO

func _face_target() -> void:
	if target != null and absf(target.global_position.x - global_position.x) > 2.0:
		set_facing(1 if target.global_position.x > global_position.x else -1)

func _on_facing_changed() -> void:
	slash_hitbox.scale.x = facing_direction
	lunge_hitbox.scale.x = facing_direction

func _set_state(new_state: State, time: float = 0.0) -> void:
	state = new_state
	if time > 0.0:
		state_timer.start(time)
	else:
		state_timer.stop()
	match new_state:
		State.SLASH_WINDUP, State.LUNGE_WINDUP:
			velocity = Vector2.ZERO
			AudioManager.play(&"sombra_windup", global_position)
		State.SLASH:
			_hit_this_strike = false
			_set_hitbox(slash_hitbox, true)
			AudioManager.play(&"sombra_swing", global_position)
		State.LUNGE:
			_hit_this_strike = false
			_set_hitbox(lunge_hitbox, true)
			AudioManager.play(&"sombra_lunge", global_position)
	state_changed.emit(new_state)

func _on_state_timeout() -> void:
	match state:
		State.WAKE, State.PARRIED:
			_set_state(State.FLOAT)
			state_timer.start(0.35) # respira antes de atacar
		State.SLASH_WINDUP:
			_set_state(State.SLASH, slash_time)
		State.LUNGE_WINDUP:
			_set_state(State.LUNGE, lunge_time)
		State.SLASH, State.LUNGE:
			_end_attack()
			_set_state(State.RECOVER, recover_time)
		State.RECOVER:
			_set_state(State.FLOAT)
			state_timer.start(0.5)

func _end_attack() -> void:
	_set_hitbox(slash_hitbox, false)
	_set_hitbox(lunge_hitbox, false)
	velocity = Vector2.ZERO

func _set_hitbox(box: Area2D, on: bool) -> void:
	box.set_deferred("monitoring", on)

func _on_hitbox_area_entered(area: Area2D) -> void:
	if _hit_this_strike or state not in [State.SLASH, State.LUNGE]:
		return
	_hit_this_strike = true
	strike(area, _damage, true)

## Parry: desfaz o golpe e fica atordoada (sem postura: a base chama _on_parried).
func _on_parried() -> void:
	_end_attack()
	_set_state(State.PARRIED, parry_stun)

## Só leva empurrão flutuando (nos ataques o golpe dela segue).
func _apply_knockback(source_position: Vector2) -> void:
	if state == State.FLOAT:
		super(source_position)

func _on_died() -> void:
	_end_attack()
	_set_state(State.DEAD)
	GameManager.on_shade_defeated(self)
