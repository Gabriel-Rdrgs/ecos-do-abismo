extends Node
class_name DemoEnding

## Fim da demonstração: depois da visão `vision_path` (Cavernas, K7), o letreiro e os créditos passam por cima do
## jogo parado e o jogador volta ao mesmo lugar, para explorar o que faltou. Como a visão, só acontece uma vez por
## jogo. Quando o Pântano abrir, apague este nó da sala (e a linha dele em tools/levels/build_cavernas.gd).

@export var vision_path: NodePath = ^"../Visao"
## Tempo de volta ao jogo entre o fim da visão e o letreiro (s).
@export var delay: float = 1.2

var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_open)
	add_child(_timer)
	var vision := get_node_or_null(vision_path) as VisionTrigger
	if vision != null:
		vision.vision_finished.connect(func() -> void: _timer.start(delay))

func _open() -> void:
	var player := GameManager.current_player()
	if player == null or player.is_dead:
		return
	if get_tree().paused: # um menu aberto: espera fechar
		_timer.start(0.3)
		return
	GameManager.save_progress()
	CreditsScreen.open_over_game(get_tree().current_scene)
