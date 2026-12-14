extends Node
class_name PlayerRest

## Descanso na Âncora de Eco, do lado do player: ajoelhar, ficar ajoelhado e levantar.
## Quem decide o tempo de cada parte é a Âncora (checkpoint.gd); aqui só fica o estado.
## Enquanto descansa: sem input, parado e sem levar dano (o ritual protege o Eco-Vagante).
## Nó: StandTimer (duração da animação de levantar).

signal rest_started
signal stand_started
signal rest_ended

@export var stand_time: float = 0.35

@onready var stand_timer: Timer = $StandTimer

var player: Player
var is_resting: bool = false
var is_standing_up: bool = false

func setup(owner_player: Player) -> void:
	player = owner_player
	stand_timer.wait_time = stand_time
	stand_timer.one_shot = true
	stand_timer.timeout.connect(_on_stand_timer_timeout)

## Começa a ajoelhar, virado para a Âncora (x do altar).
func begin(face_x: float) -> void:
	is_resting = true
	is_standing_up = false
	player.velocity.x = 0.0
	player.face(int(signf(face_x - player.global_position.x)))
	rest_started.emit()

## Levanta; o controle volta quando o StandTimer acabar.
func stand_up() -> void:
	if not is_resting or is_standing_up:
		return
	is_standing_up = true
	stand_timer.start()
	stand_started.emit()

## Cancela na hora (morte, troca de fase).
func cancel() -> void:
	stand_timer.stop()
	var was_resting := is_resting
	is_resting = false
	is_standing_up = false
	if was_resting:
		rest_ended.emit()

func _on_stand_timer_timeout() -> void:
	is_resting = false
	is_standing_up = false
	rest_ended.emit()
