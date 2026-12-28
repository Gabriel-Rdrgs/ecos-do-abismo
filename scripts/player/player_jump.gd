extends Node
class_name PlayerJump

## Pulo do player, com três ajudas de resposta ao comando:
## - **altura variável:** soltar o pulo enquanto ainda sobe corta a subida (toque = pulo curto,
##   segurar = pulo inteiro, que continua com a mesma altura de antes);
## - **tempo de coiote:** ainda dá para pular um instante depois de sair da beirada;
## - **buffer:** apertar o pulo um pouco antes de tocar o chão pula assim que tocar.

## Ao soltar o pulo na subida, a velocidade para cima é multiplicada por este valor.
## 1 = sem pulo curto. Com 0,5, um toque rápido sobe ~1,2 tile; segurando, ~3,4 tiles.
@export_range(0.0, 1.0) var jump_cut_factor: float = 0.5
## Tempo (s) em que ainda pode pular depois de sair de uma beirada andando.
@export var coyote_time: float = 0.1
## Tempo (s) em que um aperto de pulo "fica guardado" esperando tocar o chão.
@export var buffer_time: float = 0.12

var player: Player
## A subida atual veio de um pulo (e não de pogo, dano etc.): só ela pode ser cortada.
var _rising_from_jump: bool = false
var _was_on_floor: bool = true

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var buffer_timer: Timer = $BufferTimer

func setup(p_player: Player) -> void:
	player = p_player
	coyote_timer.wait_time = coyote_time
	buffer_timer.wait_time = buffer_time

## Chamado pelo player a cada quadro de física, antes do move_and_slide.
## can_act = false enquanto cura, descansa ou passa por porta (o pulo não começa).
func update(can_act: bool) -> bool:
	var on_floor := player.is_on_floor()
	if _was_on_floor and not on_floor and not _rising_from_jump:
		coyote_timer.start() # saiu da beirada sem pular
	_was_on_floor = on_floor

	var jumped_now := false
	if can_act and Input.is_action_just_pressed("jump"):
		buffer_timer.start()
	if can_act and not buffer_timer.is_stopped() and (on_floor or not coyote_timer.is_stopped()):
		jumped_now = _try_jump()

	if _rising_from_jump:
		if player.velocity.y >= 0.0:
			_rising_from_jump = false # chegou no alto
		elif not Input.is_action_pressed("jump"):
			_cut()
	return jumped_now

func _try_jump() -> bool:
	if player.current_stamina < player.jump_stamina_cost:
		return false
	# Estilo Hollow Knight: apertar pulo no meio do dash cancela o dash na hora
	if player.is_dashing:
		player.dash.cancel(Input.get_axis("move_left", "move_right"))
	buffer_timer.stop()
	coyote_timer.stop()
	player.velocity.y = player.jump_velocity
	player._set_stamina(player.current_stamina - player.jump_stamina_cost)
	_rising_from_jump = true
	_was_on_floor = false
	return true

## Soltou o pulo na subida: corta a velocidade (uma vez só).
func _cut() -> void:
	player.velocity.y *= jump_cut_factor
	_rising_from_jump = false

## Outro pulo começou (o da parede, PlayerClaw): soltar o botão corta a subida como no pulo normal.
func began_rising() -> void:
	buffer_timer.stop()
	coyote_timer.stop()
	_rising_from_jump = true
	_was_on_floor = false

## Outra coisa assumiu o movimento vertical (pogo, dash, dano): soltar o pulo não corta mais.
func end_jump() -> void:
	_rising_from_jump = false
