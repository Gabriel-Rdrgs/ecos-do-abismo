extends CharacterBody2D
class_name Player

signal hp_changed(current: int, maximum: int)
signal stamina_changed(current: float, maximum: float)
## A Sede da Lâmina devolveu mana (a barra da HUD pulsa).
signal mana_gained(amount: int)
signal mana_changed(current: int, maximum: int)
## Eco carregado (o "dinheiro/experiência" do jogo). Cai na sombra ao morrer.
signal eco_changed(amount: int)
signal died
signal respawned
signal rested
## Emitido quando o estado muda. Quem cuida do visual (player_visuals.gd) escuta este sinal.
signal state_changed(previous: State, current: State)
signal facing_changed(direction: int)
## Tocou o chão depois de estar no ar. fall_speed = velocidade de queda no impacto (px/s).
## Quem escuta: player_visuals.gd (poeira, "amassar"), lajes suspensas (balançam).
signal landed(fall_speed: float)
## Saiu do chão pulando (para a poeira e o "esticar" do pulo).
signal jumped
## A Sombra do Eco existe (ou deixou de existir): a mana máxima fica em 2/3 (diretrizes HK, seção 6).
signal mana_cap_changed(capped: bool)
signal last_echo_added(echo_id: String)

## Estados do player. Calculados a cada frame em _compute_state(), em ordem de prioridade.
enum State { IDLE, RUN, JUMP, FALL, ATTACK, DASH, CAST, HURT, DEAD, HEAL, REST }

@export var move_speed: float = 180.0
@export var jump_velocity: float = -380.0
@export var gravity: float = 980.0
## Curva de movimento estilo Ori: aceleração/frenagem rápida mas sedosa (sem 0→100 seco) e arco de pulo gracioso.
@export var ground_accel: float = 2600.0
@export var ground_decel: float = 2800.0
@export var ground_turn: float = 4200.0
@export var air_accel: float = 2100.0
@export var air_decel: float = 1350.0
@export var air_turn: float = 3100.0
@export var apex_threshold: float = 75.0
@export var apex_gravity_mult: float = 0.68
@export var fall_gravity_mult: float = 1.22
@export var max_fall_speed: float = 680.0

@export var jump_stamina_cost: float = 10.0
@export var stamina_recover_rate: float = 20.0

## Golpe (stamina, tempos, alcance, dano): vem da arma equipada (weapons.current, um WeaponData).

@export var dash_speed: float = 420.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.50
@export var dash_stamina_cost: float = 18.0

@export var spell_cooldown: float = 0.5

@export var stats: PlayerStats

## Armas conhecidas e a equipada. Criado no _init (antes dos filhos ficarem prontos: o PlayerVisuals e o
## PlayerParry leem a arma no _ready deles).
var weapons: PlayerWeapons
## Garra: agarrar paredes lisas e pular delas (habilidade "garra"). Criada no _init, como as armas.
var claw: PlayerClaw
## Investida do Colosso: baixo + segurar o dash (habilidade "investida").
var charge: PlayerCharge
## Pulo Duplo: segundo salto no ar (habilidade "pulo_duplo", Pântano).
var double_jump: PlayerDoubleJump

@onready var attack_area: Area2D = $AttackArea
@onready var spell_spawn_point: Marker2D = $SpellSpawnPoint
@onready var combat: Node = $Combat
@onready var magic: Node = $Magic
@onready var dash: Node = $Dash
@onready var defense: Node = $Defense
@onready var amber: PlayerAmber = $Amber
@onready var residual: PlayerResidual = $Residual
@onready var rester: PlayerRest = $Rest
## Magias e relíquias (a magia conjurada é memories.active_spell()).
@onready var memories: PlayerMemories = $Memories
## Efeitos temporários: cura aos poucos e lâmina encantada (ritos, sebos).
@onready var buffs: PlayerBuffs = $Buffs
## Cinto: Lasca de Âmbar + consumíveis (Q usa o escolhido, F troca).
@onready var belt: PlayerBelt = $Belt
## Andar sozinho ao sair/entrar por uma porta entre salas.
@onready var transition: PlayerTransition = $Transition
@onready var mercy: PlayerMercy = $Mercy
## Parry (U / LB): aparar golpes.
@onready var parry: PlayerParry = $Parry
@onready var abilities: PlayerAbilities = $Abilities
@onready var jump: PlayerJump = $Jump
## Espinhos: último chão seguro e a volta para ele.
@onready var hazard: PlayerHazard = $Hazard
@onready var hurt_box: HurtBox = $HurtBox
@onready var attack_duration_timer: Timer = $AttackDurationTimer
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
@onready var spell_cooldown_timer: Timer = $SpellCooldownTimer
@onready var dash_duration_timer: Timer = $DashDurationTimer
@onready var dash_cooldown_timer: Timer = $DashCooldownTimer
@onready var hurt_timer: Timer = $HurtTimer
@onready var invulnerability_timer: Timer = $InvulnerabilityTimer
@onready var knockback_timer: Timer = $KnockbackTimer

var max_hp: int
var max_stamina: float
var max_mana: int
## Com a Sombra do Eco viva, a mana máxima é 2/3 da cheia (arredondada para baixo; a parte travada é a HUD rachada).
var mana_capped: bool = false

var current_hp: int
var current_stamina: float
var current_mana: int
## Eco carregado: ganho ao matar inimigos, perdido na morte (vira sombra), sem limite.
var eco: int = 0

var _prev_stamina: float = -1.0
var _last_recoil_vx: float = 0.0

var is_attacking: bool = false
var can_attack: bool = true

var is_dashing: bool = false
var can_dash: bool = true

var can_cast_spell: bool = true

var facing_direction: int = 1
var state: State = State.IDLE

var is_dead: bool = false
## Enquanto true, o input não controla a velocidade horizontal (ver player_defense.gd).
var is_knocked_back: bool = false
## Última posição em que o player estava no chão. Usada para posicionar a sombra de eco
## quando a morte acontece no ar ou num buraco (onde ela ficaria inalcançável).
var last_grounded_position: Vector2

## Layer/mask originais da cena, restaurados ao renascer.
var _alive_collision_layer: int
var _alive_collision_mask: int

func _init() -> void:
	weapons = PlayerWeapons.new()
	weapons.name = "Weapons"
	add_child(weapons)
	claw = PlayerClaw.new()
	claw.name = "Claw"
	add_child(claw)
	charge = PlayerCharge.new()
	charge.name = "Charge"
	add_child(charge)
	double_jump = PlayerDoubleJump.new()
	double_jump.name = "DoubleJump"
	add_child(double_jump)

func _ready() -> void:
	if stats == null:
		stats = PlayerStats.new()
	# Cópia própria: o recurso da cena é compartilhado entre instâncias (e entre "Novo jogo"s);
	# sem isso, subir de nível mudaria os atributos de todo player criado depois.
	stats = stats.duplicate()

	max_hp = stats.get_max_hp()
	max_stamina = float(stats.get_max_stamina())
	max_mana = _capped_max_mana()

	current_hp = max_hp
	current_stamina = max_stamina
	current_mana = max_mana
	last_grounded_position = global_position
	_alive_collision_layer = collision_layer
	_alive_collision_mask = collision_mask
	_apply_timer_settings()

	combat.setup(
		self ,
		attack_area,
		attack_duration_timer,
		attack_cooldown_timer
	)

	magic.setup(
		self ,
		spell_spawn_point,
		spell_cooldown_timer
	)

	dash.setup(
		self ,
		dash_duration_timer,
		dash_cooldown_timer
	)

	amber.setup(self)
	residual.setup(self)
	rester.setup(self)
	memories.setup(self)
	buffs.setup(self)
	belt.setup(self)
	transition.setup(self)
	jump.setup(self)
	claw.setup(self)
	charge.setup(self)
	double_jump.setup(self)
	hazard.setup(self)

	defense.setup(
		self,
		hurt_box,
		invulnerability_timer,
		knockback_timer
	)

	hp_changed.emit(current_hp, max_hp)
	stamina_changed.emit(current_stamina, max_stamina)
	mana_changed.emit(current_mana, max_mana)
	eco_changed.emit(eco)

func _physics_process(delta: float) -> void:
	if is_dashing:
		velocity.y = 0.0 # dash reto sem cair (estilo Hollow Knight)
	elif combat.is_impact_diving:
		pass # Queda de Impacto controla a velocidade vertical diretamente
	elif not is_on_floor():
		var g_mult := 1.0
		if absf(velocity.y) < apex_threshold:
			g_mult = apex_gravity_mult # ápice suave no topo do pulo (estilo Ori)
		elif velocity.y > 0.0:
			g_mult = fall_gravity_mult # queda ágil e responsiva
		velocity.y = minf(velocity.y + gravity * g_mult * delta, max_fall_speed)
	else:
		if velocity.y > 0:
			velocity.y = 0
		current_stamina = minf(current_stamina + stamina_recover_rate * memories.modifier(&"stamina_regen") * delta, max_stamina)

	var stamina_rounded := snappedf(current_stamina, 0.5)
	if stamina_rounded != _prev_stamina:
		_prev_stamina = stamina_rounded
		stamina_changed.emit(current_stamina, max_stamina)

	var direction := Input.get_axis("move_left", "move_right")
	if rester.is_resting:
		direction = 0.0 # ajoelhado na Âncora: nenhum input
	elif transition.is_active:
		direction = float(transition.walk_direction) # passando por uma porta: anda sozinho

	if direction != 0 and not is_dashing and not combat.is_heavy and not parry.is_active and not charge.is_active \
			and not claw.is_clinging and not claw.is_kicking():
		var new_facing := int(sign(direction))
		if new_facing != facing_direction:
			facing_direction = new_facing
			facing_changed.emit(facing_direction)

	if not is_dashing and not is_knocked_back and not combat.is_impact_diving:
		if _last_recoil_vx != 0.0 and not is_on_wall():
			velocity.x -= _last_recoil_vx
		_last_recoil_vx = 0.0
		var target_vx := direction * move_speed
		if amber.is_healing:
			target_vx *= amber.heal_move_factor # curando: anda bem devagar
		target_vx *= combat.move_factor() # golpe pesado no chão: quase parado
		if parry.is_active:
			target_vx = 0.0 # aparando: firme no lugar

		if combat.is_lunging:
			velocity.x = combat.lunge_velocity() # pesado das Lâminas Gêmeas: avança
		elif claw.is_kicking():
			velocity.x = claw.kick_velocity() # pulo da parede: o empurrão manda um instante
		elif parry.is_active:
			velocity.x = move_toward(velocity.x, 0.0, ground_decel * 1.6 * delta)
		else:
			var on_floor := is_on_floor()
			var rate: float
			if direction == 0.0:
				rate = ground_decel if on_floor else air_decel
			elif velocity.x != 0.0 and signf(direction) != signf(velocity.x):
				rate = ground_turn if on_floor else air_turn
			else:
				rate = ground_accel if on_floor else air_accel
			velocity.x = move_toward(velocity.x, target_vx, rate * delta)
		_last_recoil_vx = combat.take_recoil(delta) # acertou no ar: empurrãozinho para trás sem acumular
		velocity.x += _last_recoil_vx
	else:
		_last_recoil_vx = 0.0

	# Curando com o âmbar: nenhuma outra ação até terminar (é o risco de se curar).
	var busy: bool = amber.is_healing or rester.is_resting or transition.is_active or hazard.is_returning \
		or parry.is_active or charge.is_active or combat.is_impact_diving
	var wall_jumped := claw.update(direction, not busy) # Garra: agarra, escorrega, pula da parede
	var ground_jumped := jump.update(not busy and not wall_jumped)
	double_jump.update(not busy and not wall_jumped and not ground_jumped)
	if busy:
		pass
	elif Input.is_action_just_pressed("heal"):
		belt.use_selected() # âmbar (cura) ou o consumível escolhido no cinto
	else:
		_handle_action_input(direction)
	dash.update_buffer(delta, direction, not busy)

	charge.update(delta) # Investida: parado carregando, ou correndo em linha reta
	combat.update_impact(delta) # Técnica Impacto: segurando o golpe pesado no chão ou S+K no ar
	combat.update_attack_area_direction()
	if hazard.is_returning:
		velocity = Vector2.ZERO # congelado até reaparecer no chão seguro
	var was_on_floor := is_on_floor()
	var fall_speed := velocity.y
	move_and_slide()
	if combat.is_impact_diving and is_on_floor():
		combat.on_impact_dive_landed()
	hazard.update()
	if is_on_floor() and not was_on_floor and not hazard.is_returning:
		landed.emit(fall_speed)
	elif was_on_floor and not is_on_floor() and velocity.y < 0.0:
		jumped.emit()

	if is_on_floor():
		last_grounded_position = global_position

	_update_state()

func _handle_action_input(direction: float) -> void:
	if Input.is_action_just_pressed("parry") and parry.try_start():
		return # aparando: nada mais neste quadro
	if Input.is_action_just_pressed("attack"):
		combat.try_attack()
	elif Input.is_action_just_pressed("heavy_attack"):
		if not mercy.try_start(): # inimigo atordoado na frente: golpe de misericórdia
			combat.try_heavy_attack()

	if Input.is_action_just_pressed("dash"):
		if not charge.try_start(): # baixo + dash: começa a Investida
			dash.try_dash(direction)

	if Input.is_action_just_pressed("cast_spell"):
		magic.try_cast_spell()

	if Input.is_action_just_pressed("switch_item"):
		belt.cycle()
	elif Input.is_action_just_pressed("switch_item_prev"):
		belt.cycle(-1)

	if Input.is_action_just_pressed("switch_spell"):
		memories.cycle_spell()
	elif Input.is_action_just_pressed("switch_spell_prev"):
		memories.cycle_spell(-1)

## Os tempos editáveis no Inspector (exports) são a fonte única: copiados para os Timers.
func _apply_timer_settings() -> void:
	attack_duration_timer.wait_time = weapons.current.active_time
	attack_cooldown_timer.wait_time = weapons.current.recovery
	dash_duration_timer.wait_time = dash_duration
	dash_cooldown_timer.wait_time = dash_cooldown
	spell_cooldown_timer.wait_time = spell_cooldown

func _update_state() -> void:
	var new_state := _compute_state()
	if new_state == state:
		return
	var previous := state
	state = new_state
	state_changed.emit(previous, state)

## Prioridade: morte > descanso > dano > cura > dash > ataque > magia > ar > corrida > parado.
## ATTACK e CAST duram o golpe/conjuração + recuperação (enquanto o cooldown corre).
func _compute_state() -> State:
	if is_dead:
		return State.DEAD
	if rester.is_resting:
		return State.REST
	if not hurt_timer.is_stopped():
		return State.HURT
	if amber.is_healing:
		return State.HEAL
	if is_dashing:
		return State.DASH
	if not can_attack:
		return State.ATTACK
	if not can_cast_spell:
		return State.CAST
	if not is_on_floor():
		return State.JUMP if velocity.y < 0.0 else State.FALL
	if absf(velocity.x) > 1.0:
		return State.RUN
	return State.IDLE

## armored: a armadura do preparo da arma aguentou (PlayerDefense): perde a vida, mas o golpe continua e
## ele não entra no estado de dano.
func take_damage(amount: int, armored: bool = false) -> void:
	if is_dead or rester.is_resting or transition.is_active:
		return
	amount = memories.damage_taken(amount) # Sobrecarga de Memórias: dói mais
	current_hp = maxi(current_hp - amount, 0)
	hp_changed.emit(current_hp, max_hp)
	amber.interrupt() # apanhou antes da cura: perde a lasca
	if not armored:
		combat.interrupt_heavy() # apanhou no preparo do golpe: ele não sai
	charge.interrupt()
	parry.interrupt() # apanhou aparando (golpe que não dá para aparar, ou errou a janela)
	if current_hp <= 0:
		residual.clear()
		_on_death()
	else:
		residual.on_damaged(amount)
		if not armored:
			hurt_timer.start()

## Vira para a direção dada (1 direita, -1 esquerda; 0 não muda).
func face(direction: int) -> void:
	if direction == 0 or direction == facing_direction:
		return
	facing_direction = direction
	facing_changed.emit(facing_direction)

## Pode começar a descansar: no chão e sem estar no meio de outra ação.
func can_rest() -> bool:
	return not is_dead and is_on_floor() and not is_dashing and not amber.is_healing \
		and hurt_timer.is_stopped() and not rester.is_resting and not transition.is_active

## Recalcula os máximos a partir dos atributos (subiu de nível ou carregou o save)
## e enche vida, stamina e mana.
func apply_stats() -> void:
	max_hp = stats.get_max_hp()
	max_stamina = float(stats.get_max_stamina())
	max_mana = _capped_max_mana()
	current_hp = max_hp
	hp_changed.emit(current_hp, max_hp)
	residual.clear()
	_set_stamina(max_stamina)
	_set_mana(max_mana)

## Absorveu um Último Eco (achado ou recebido): a vida máxima e a atual sobem. O mesmo eco não conta duas vezes.
func add_last_echo(echo_id: String) -> void:
	if stats.last_echoes.has(echo_id):
		return
	stats.last_echoes = stats.last_echoes + ([echo_id] as Array[String])
	max_hp = stats.get_max_hp()
	heal(PlayerStats.HP_PER_ECHO)
	last_echo_added.emit(echo_id)

## Põe vida, stamina e mana nos valores dados (ao chegar de outra sala, o player é
## uma instância nova: o GameManager devolve os valores que ele tinha na sala anterior).
func restore_vitals(hp: int, stamina: float, mana: int) -> void:
	current_hp = clampi(hp, 1, max_hp)
	hp_changed.emit(current_hp, max_hp)
	_set_stamina(stamina)
	_set_mana(mana)

## Recupera HP (sem passar do máximo). Devolve quanto curou de fato.
func heal(amount: int) -> int:
	if is_dead:
		return 0
	var before := current_hp
	current_hp = mini(current_hp + amount, max_hp)
	hp_changed.emit(current_hp, max_hp)
	residual.fit_to_missing_hp()
	return current_hp - before

## Morte instantânea (queda em buraco, armadilhas letais).
func kill() -> void:
	take_damage(current_hp)

## Leva o player (morto, invisível e sem colisão) até o ponto de renascimento.
## É chamado logo na morte, e não no renascimento, porque a nova posição só chega
## ao servidor de física no passo seguinte: se movêssemos e religássemos as layers
## no mesmo instante, a KillZone ainda "veria" o player onde ele morreu.
func move_to_spawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	last_grounded_position = spawn_position
	hazard.reset(spawn_position)
	velocity = Vector2.ZERO

## Religa o player com HP, stamina e mana cheios, na posição atual (ver move_to_spawn).
## O eco NÃO volta: ele ficou na sombra de eco e precisa ser recuperado.
func respawn() -> void:
	is_dead = false
	defense.reset()

	current_hp = max_hp
	hp_changed.emit(current_hp, max_hp)
	residual.clear()
	_set_stamina(max_stamina)
	_set_mana(max_mana)
	amber.refill()
	double_jump.restore()

	visible = true
	collision_layer = _alive_collision_layer
	collision_mask = _alive_collision_mask
	set_physics_process(true)
	_update_state()
	respawned.emit()

## Descanso no checkpoint: HP, stamina, mana e lascas de âmbar cheios. O eco carregado não muda.
func rest() -> void:
	if is_dead:
		return
	current_hp = max_hp
	hp_changed.emit(current_hp, max_hp)
	residual.clear()
	_set_stamina(max_stamina)
	_set_mana(max_mana)
	amber.refill()
	rested.emit()

func _on_death() -> void:
	is_dead = true
	rester.cancel()
	velocity = Vector2.ZERO

	# "Desliga" o player sem apagá-lo: some da tela, para de processar input/física
	# e sai de todas as layers (senão pegaria a própria sombra de eco na hora).
	visible = false
	set_physics_process(false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	attack_area.set_deferred("monitoring", false)

	# Atualiza o estado ANTES do GameManager mover o player para o spawn,
	# para o visual de morte nascer no lugar certo.
	_update_state()
	died.emit()
	GameManager.on_player_death(self)

func _set_stamina(value: float) -> void:
	current_stamina = clampf(value, 0.0, max_stamina)
	stamina_changed.emit(current_stamina, max_stamina)

## Mana máxima pelos atributos, sem a trava da Sombra (a HUD desenha a barra neste tamanho).
func full_max_mana() -> int:
	return stats.get_max_mana()

func _capped_max_mana() -> int:
	var full := stats.get_max_mana()
	return full * 2 / 3 if mana_capped else full

## Liga/desliga a trava. Travando, a mana atual que passar do novo máximo se perde; destravando, a mana
## atual não enche (só o máximo volta).
func set_mana_capped(capped: bool) -> void:
	if capped == mana_capped:
		return
	mana_capped = capped
	max_mana = _capped_max_mana()
	_set_mana(current_mana)
	mana_cap_changed.emit(capped)

## Mana por um golpe que acertou um inimigo (`base` é da arma): só com a Sede da Lâmina ou uma irmã dela
## equipada. Respeita a mana máxima de agora (2/3 com a Sombra do Eco viva).
func gain_melee_mana(base: int) -> void:
	gain_mana(roundi(base * memories.strongest(&"melee_mana")))

## Devolve mana (Sede da Lâmina, Âmbar Arcano) até a máxima de agora, com o brilho na HUD.
func gain_mana(value: int) -> void:
	var amount := mini(value, max_mana - current_mana)
	if amount <= 0 or is_dead:
		return
	_set_mana(current_mana + amount)
	mana_gained.emit(amount)

func _set_mana(value: int) -> void:
	current_mana = clampi(value, 0, max_mana)
	mana_changed.emit(current_mana, max_mana)

## Gasta Eco (loja). false se não tem o bastante (e nada muda).
func spend_eco(amount: int) -> bool:
	if amount > eco:
		return false
	_set_eco(eco - amount)
	return true

func add_eco(amount: int) -> void:
	_set_eco(eco + amount)

func _set_eco(value: int) -> void:
	eco = maxi(value, 0)
	eco_changed.emit(eco)
