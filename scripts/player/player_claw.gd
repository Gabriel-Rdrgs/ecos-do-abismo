extends Node
class_name PlayerClaw

## Garra (habilidade "garra", ganha do Cristal Vivo nas Cavernas): agarrar as paredes LISAS (grupo
## `parede_lisa`, CavernasTileArt.is_smooth), escorregar devagar e pular delas.
## - Agarra: no ar, encostado numa parede lisa e segurando a direção dela. Vira de costas para a parede.
## - Agarrado: escorrega a `slide_speed` (a subida que já vinha continua); soltar para o outro lado larga.
## - Pulo da parede: sobe como o pulo normal (mesma stamina, soltar corta) e é empurrado para longe da
##   parede por `kick_time` s. Segurando para a parede, volta e agarra de novo mais acima ("sobe" a parede);
##   segurando para o outro lado, vai para a parede da frente (chaminé).
## - Largou sem pular: ainda dá para pular da parede por `coyote_time` s.
## Sem stamina para o pulo, só escorrega: as pedras salientes das subidas longas são o descanso.
## Parede comum (não lisa): nada muda. O player chama `update()` a cada quadro de física.

const ABILITY: StringName = &"garra"
const SMOOTH_GROUP: StringName = &"parede_lisa"

## Velocidade máxima de queda agarrado (px/s).
@export var slide_speed: float = 60.0
## Empurrão para longe da parede no pulo (px/s) e quanto tempo ele manda no movimento.
@export var kick_speed: float = 210.0
@export var kick_time: float = 0.12
## Tempo (s) em que ainda pode pular da parede depois de largar.
@export var coyote_time: float = 0.1

signal clung(wall_dir: int)
## Largou a parede (soltou, pulou dela, caiu no chão, apanhou...).
signal released
signal wall_jumped(direction: int)

var player: Player
var is_clinging: bool = false
## Lado da parede agarrada (1 = direita, -1 = esquerda).
var wall_dir: int = 0
var _kick_timer: Timer
var _coyote_timer: Timer
var _kick_dir: int = 0

func setup(p_player: Player) -> void:
	player = p_player
	_kick_timer = _make_timer("KickTimer", kick_time)
	_coyote_timer = _make_timer("WallCoyoteTimer", coyote_time)

func _make_timer(timer_name: String, time: float) -> Timer:
	var t := Timer.new()
	t.name = timer_name
	t.one_shot = true
	t.wait_time = time
	add_child(t)
	return t

## O empurrão do pulo da parede está mandando no movimento horizontal.
func is_kicking() -> bool:
	return _kick_timer != null and not _kick_timer.is_stopped()

func kick_velocity() -> float:
	return _kick_dir * kick_speed

## Chamado pelo player depois de calcular a velocidade e antes do pulo normal.
## direction = o eixo esquerda/direita; can_act = false quando outra coisa trava as ações.
## Devolve true se pulou da parede neste quadro (o pulo normal não roda).
func update(direction: float, can_act: bool) -> bool:
	if not player.abilities.has(ABILITY) or player.is_on_floor() \
			or player.is_knocked_back or player.is_dead or not can_act:
		_release(false)
		return false
	var dir := int(signf(direction))
	if is_clinging:
		if not (player.is_on_wall() and _touches_smooth(wall_dir)) or dir == -wall_dir:
			_release(true)
		elif Input.is_action_just_pressed("jump"):
			return _wall_jump(wall_dir)
		else:
			player.velocity.y = minf(player.velocity.y, slide_speed)
			player.velocity.x = wall_dir * 30.0 # encostado: continua tocando a parede
			return false
	if Input.is_action_just_pressed("jump") and not _coyote_timer.is_stopped():
		if player.is_dashing:
			player.dash.cancel(direction)
		return _wall_jump(wall_dir)
	if not is_kicking() and dir != 0 and player.is_on_wall() \
			and int(-signf(player.get_wall_normal().x)) == dir and _touches_smooth(dir):
		if player.is_dashing:
			player.dash.cancel(direction)
		_grab(dir)
	return false

func _grab(dir: int) -> void:
	is_clinging = true
	wall_dir = dir
	_coyote_timer.stop()
	player.velocity.y = minf(player.velocity.y, slide_speed)
	player.face(-dir)
	player.jump.end_jump()
	clung.emit(dir)

## coyote: largou sem pular (ainda dá para pular da parede um instante).
func _release(coyote: bool) -> void:
	if not is_clinging:
		return
	is_clinging = false
	if coyote:
		_coyote_timer.start()
	released.emit()

func _wall_jump(from_dir: int) -> bool:
	if player.current_stamina < player.jump_stamina_cost:
		return false
	var was_clinging := is_clinging
	is_clinging = false
	_coyote_timer.stop()
	_kick_dir = -from_dir
	_kick_timer.start()
	player._set_stamina(player.current_stamina - player.jump_stamina_cost)
	player.velocity.y = player.jump_velocity
	player.velocity.x = kick_velocity()
	player.face(_kick_dir)
	player.jump.began_rising()
	if was_clinging:
		released.emit()
	wall_jumped.emit(_kick_dir)
	return true

## Algum pedaço do lado `dir` do corpo (cabeça, meio, pés) encosta numa parede lisa?
func _touches_smooth(dir: int) -> bool:
	var x := player.global_position.x + dir * 13.0
	for dy: float in [-20.0, 0.0, 20.0]:
		var point := Vector2(x, player.global_position.y + dy)
		for wall: Node in player.get_tree().get_nodes_in_group(SMOOTH_GROUP):
			if wall.has_method("is_smooth") and wall.call("is_smooth", point):
				return true
	return false
