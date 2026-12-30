extends Node
class_name PlayerParry

## Parry estilo Souls (nó "Parry", U / LB). Só no chão, de frente para o golpe.
## - Apertou: gasta stamina e abre a janela de aparar (`window`, 0,12 s), parado no lugar.
## - Um golpe que pode ser aparado chega na janela: nenhum dano, o inimigo perde postura
##   (EnemyBase.receive_parry) e metade da stamina volta. Segue um instante de "desvio" (`deflect_time`) em
##   que outro golpe aparável também é aparado (golpes com mais de uma hitbox).
## - Janela passou sem golpe: errou. Fica `whiff_recovery` s sem poder agir (vulnerável): é o que
##   impede apertar U sem parar.
## Golpes que não podem ser aparados (investida e ascendente do Guardião, onda) acertam normalmente.
## Quem decide se um golpe é aparável é o atacante (EnemyBase.strike); aqui só a janela.
## Timers criados em código. Durante o parry o player.gd não aceita outras ações (busy).

signal started
## Aparou o golpe de `attacker`.
signal succeeded(attacker: Node2D)
## Errou (a janela passou sem golpe).
signal whiffed
## Acabou (depois do acerto ou da recuperação do erro): o player volta a agir.
signal finished

@export var stamina_cost: float = 10.0
## Janela de aparar (s) a partir do aperto: da arma equipada (WeaponData.parry_window; espada 0,12 s,
## decisão do dev, 16/12; era 0,15).
var window: float:
	get:
		var p := get_parent() as Player
		var base := p.weapons.current.parry_window if p != null and p.weapons != null else 0.12
		# Lição Decorada (Pântano): a relíquia alarga a janela (MemoryData, efeito parry_window)
		return base * (p.memories.modifier(&"parry_window") if p != null and p.memories != null else 1.0)
## Depois de aparar: tempo (s) ainda aparando, antes de voltar a agir.
@export var deflect_time: float = 0.2
## Errou: tempo (s) parado e vulnerável depois da janela (0,5 s: tentar no chute é perigoso).
@export var whiff_recovery: float = 0.5
## Fração da stamina devolvida ao aparar (decisão do dev, 16/12: metade; cada tentativa custa algo).
@export_range(0.0, 1.0) var success_refund: float = 0.5
## O golpe tem que vir da frente: atacante até isto (px) atrás do centro do player ainda vale.
@export var behind_tolerance: float = 10.0

## Do aperto até o fim (janela + desvio ou recuperação).
var is_active: bool = false
## Golpes aparáveis são aparados agora (janela ou desvio).
var is_guarding: bool = false

var player: Player
var _window_timer: Timer
var _recovery_timer: Timer

func _ready() -> void:
	player = get_parent() as Player
	_window_timer = _make_timer("WindowTimer")
	_window_timer.timeout.connect(_on_window_timeout)
	_recovery_timer = _make_timer("RecoveryTimer")
	_recovery_timer.timeout.connect(_finish)
	# get_node e não player.hurt_box: este _ready roda antes dos @onready do player
	(player.get_node("HurtBox") as HurtBox).parry_handler = _try_deflect

func _make_timer(node_name: String) -> Timer:
	var t := Timer.new()
	t.name = node_name
	t.one_shot = true
	add_child(t)
	return t

## Começa o parry (chamado pelo player.gd no U / LB). true se começou.
func try_start() -> bool:
	if is_active or not player.can_attack or player.is_dashing or not player.is_on_floor():
		return false
	if player.mercy.is_active or player.current_stamina < stamina_cost:
		return false
	player._set_stamina(player.current_stamina - stamina_cost)
	is_active = true
	is_guarding = true
	_window_timer.start(window)
	started.emit()
	return true

## A HurtBox pergunta (HurtBox.try_parry): este golpe foi aparado?
func _try_deflect(attacker: Node2D) -> bool:
	if not is_guarding or player.is_dead or attacker == null:
		return false
	if (attacker.global_position.x - player.global_position.x) * player.facing_direction < -behind_tolerance:
		return false # veio de trás
	var first := not _window_timer.is_stopped()
	_window_timer.stop()
	if first:
		player._set_stamina(minf(player.current_stamina + stamina_cost * success_refund, player.max_stamina))
		_strong_parry(attacker)
		if not attacker is EcoShade: # Promessa do Parry; a Sombra não dá mana
			player.gain_mana(roundi(player.memories.strongest(&"parry_mana")))
	_recovery_timer.start(deflect_time) # desvio: ainda apara; depois volta a agir
	GameFeel.hitstop(0.11)
	GameFeel.shake(4.0, 0.18)
	GameFeel.punch_zoom(0.045, 0.20)
	succeeded.emit(attacker)
	return true

## Arma de parry forte (WeaponData.parry_posture_multiplier > 1, o Machado): o atacante perde postura a mais.
## Arma de parry fraco (< 1, as Lâminas Gêmeas): no fim do quadro, se a postura não quebrou, o atacante
## recupera a diferença (quebra menos). O resto do parry (a postura de sempre, o recuo) o próprio inimigo
## aplica em EnemyBase.receive_parry, logo depois desta função.
func _strong_parry(attacker: Node2D) -> void:
	var enemy := attacker as EnemyBase
	if enemy == null or enemy.posture == null:
		return
	var extra := CombatCalculator.calculate_parry_bonus_posture(enemy.posture.max_posture,
		enemy.parry_posture_ratio, player.weapons.current)
	if extra > 0.0:
		enemy.posture.take(extra)
	var refund := CombatCalculator.calculate_parry_posture_refund(enemy.posture.max_posture,
		enemy.parry_posture_ratio, player.weapons.current)
	if refund > 0.0:
		_refund_posture.call_deferred(enemy.posture, refund)

func _refund_posture(posture: PostureComponent, amount: float) -> void:
	if not is_instance_valid(posture) or posture.is_stunned:
		return
	posture.current = minf(posture.current + amount, posture.max_posture)
	posture.posture_changed.emit(posture.current, posture.max_posture)

func _on_window_timeout() -> void:
	is_guarding = false
	_recovery_timer.start(whiff_recovery)
	whiffed.emit()

## Apanhou (golpe que não dá para aparar, ou na recuperação do erro): o parry acaba na hora.
func interrupt() -> void:
	if is_active:
		_window_timer.stop()
		_recovery_timer.stop()
		_finish()

func _finish() -> void:
	is_active = false
	is_guarding = false
	finished.emit()
