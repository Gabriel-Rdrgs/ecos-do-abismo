extends EnemyMoth
class_name ValeGralha

## Gralha de Cal (Vale dos Colossos): pássaro de pedra que faz ninho nos Colossos (inimigos_vale.md, seção 1).
## O mergulho é o da Mariposa (EnemyMoth), com três diferenças:
## - fica POUSADA (`starts_perched`) até ver o jogador, e volta a pousar no mesmo lugar;
## - duas nunca mergulham juntas: `flock_gap` s entre um aviso e outro, no bando inteiro;
## - percebe a Passada: quando uma pegada é pisada, levanta voo 1 s antes de o gigante passar. É o aviso que se aprende a ler.
## Frágil e sem postura: aparar só a empurra.

signal perch_changed

@export var starts_perched: bool = true
@export var flock_gap: float = 0.6
## A Passada: quanto sobe e por quanto tempo fica no ar.
@export var alarm_height: float = 84.0
@export var alarm_time: float = 4.2

static var _last_warning_msec: int = -100000

var perched: bool = false:
	set(value):
		if value != perched:
			perched = value
			perch_changed.emit()
var _perch: Vector2
var _alarm: Timer

## Sem postura: o nó da Mariposa sai antes de a barra procurar por ele.
func _enter_tree() -> void:
	var node := get_node_or_null("Posture")
	if node != null:
		node.free()

func _ready() -> void:
	perched = starts_perched
	super._ready()
	_perch = global_position
	_alarm = Timer.new()
	_alarm.one_shot = true
	_alarm.timeout.connect(_on_alarm_timeout)
	add_child(_alarm)
	if starts_perched:
		_listen_to_footprints.call_deferred()

func _listen_to_footprints() -> void:
	for footprint: Node in get_tree().get_nodes_in_group(&"vale_pegada"):
		if footprint is ValeFootprint:
			(footprint as ValeFootprint).called.connect(startle)

## A terra tremeu: todas para o ar.
func startle() -> void:
	if is_dead or not perched:
		return
	perched = false
	_home = _perch - Vector2(0, alarm_height)
	_alarm.start(alarm_time)
	AudioManager.play(&"gralha_voz", global_position)

func _on_alarm_timeout() -> void:
	_home = _perch
	if ai_state == AiState.HOVER and target == null:
		_set_ai_state(AiState.RETURN)

func _hover(delta: float) -> void:
	if perched:
		velocity = Vector2.ZERO
		return
	super._hover(delta)
	velocity.y = clampf(velocity.y, -190.0, 190.0) # levanta voo, não teleporta

func _set_ai_state(state: AiState) -> void:
	if state == AiState.HOVER:
		perched = starts_perched and _alarm.is_stopped()
		if perched:
			global_position = _perch
	elif state != AiState.HOVER:
		perched = false
	super._set_ai_state(state)

func _start_windup() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_warning_msec < int(flock_gap * 1000.0):
		return # outra do bando acabou de avisar: espera a vez
	_last_warning_msec = now
	super._start_windup()
