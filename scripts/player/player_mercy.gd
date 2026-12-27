extends Node
class_name PlayerMercy

## Golpe de misericórdia encaixado (nó "Mercy"). Golpe pesado com um inimigo atordoado ao alcance, na
## frente: em vez do golpe comum, toca uma pequena cena com o player e o inimigo juntos (como os
## golpes críticos dos Souls). Cada tipo de inimigo tem a sua (EnemyBase.mercy_kind):
## o player toca "mercy_<tipo>" e o inimigo, a reação (leva o golpe, cai, levanta se sobreviver).
## Durante a cena: sem input e invulnerável (PlayerTransition.hold) e a câmera aproxima (sinais).
## Tempos (impacto e duração) vêm do inimigo. Timers criados em código.

signal started(enemy: EnemyBase)
signal impact(enemy: EnemyBase)
signal finished

## Até onde, à frente, o inimigo atordoado pode estar (px, do centro do player ao do inimigo).
@export var reach: float = 64.0

var is_active: bool = false
var target: EnemyBase

var player: Player
var _impact_timer: Timer
var _end_timer: Timer

func _ready() -> void:
	player = get_parent() as Player
	_impact_timer = _make_timer("ImpactTimer")
	_impact_timer.timeout.connect(_on_impact)
	_end_timer = _make_timer("EndTimer")
	_end_timer.timeout.connect(_on_end)

func _make_timer(node_name: String) -> Timer:
	var t := Timer.new()
	t.name = node_name
	t.one_shot = true
	add_child(t)
	return t

## Inimigo atordoado mais perto, na frente e ao alcance (ou null).
func find_target() -> EnemyBase:
	var best: EnemyBase = null
	var best_dist := INF
	for node in get_tree().get_nodes_in_group(EnemyBase.STUNNED_GROUP):
		var enemy := node as EnemyBase
		if enemy == null or enemy.is_dead or not enemy.is_stunned or not enemy.allows_mercy():
			continue
		var d := enemy.global_position - player.global_position
		var ahead := d.x * player.facing_direction
		if ahead < -8.0 or ahead > reach + enemy.mercy_distance or absf(d.y) > enemy.mercy_reach_y:
			continue
		if absf(d.x) < best_dist:
			best = enemy
			best_dist = absf(d.x)
	return best

## Chamado no lugar do golpe pesado: true se a cena começou.
func try_start() -> bool:
	if is_active or not player.can_attack or player.is_dashing or not player.is_on_floor():
		return false
	var enemy := find_target()
	if enemy == null:
		return false
	is_active = true
	target = enemy
	player.can_attack = false
	player.velocity = Vector2.ZERO
	player.transition.hold() # sem input e sem dano até o fim da cena
	player.face(1 if enemy.global_position.x >= player.global_position.x else -1)
	enemy.begin_mercy(player.global_position, player.facing_direction)
	_impact_timer.start(enemy.mercy_impact_time)
	_end_timer.start(enemy.mercy_length)
	started.emit(enemy)
	return true

func _on_impact() -> void:
	if target == null or not is_instance_valid(target):
		return
	var damage := player.memories.melee_damage(
		CombatCalculator.calculate_mercy_damage(player.stats, player.weapons.current))
	target.receive_mercy(damage)
	player.residual.on_hit_dealt(damage)
	player.amber.add_charge(damage) # o golpe de misericórdia conta inteiro
	player.gain_melee_mana(player.weapons.current.mana_mercy) # Sede da Lâmina
	impact.emit(target)

func _on_end() -> void:
	if target != null and is_instance_valid(target):
		target.end_mercy()
	target = null
	is_active = false
	player.transition.release()
	player.can_attack = true
	finished.emit()
