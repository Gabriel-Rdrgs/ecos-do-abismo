extends Area2D
class_name VisionTrigger

## Visão (sala 9, depois do chefe): na primeira vez que o player entra na área, ele para e se ajoelha,
## a tela clareia em branco e a cutscene `cutscene` toca com o jogo pausado. No fim a tela volta,
## ele se levanta e o controle volta. Guarda-se como "coletada" (salva): não repete.
## Roteiro: docs/01_game_design/roteiro_cutscenes.md.
## A visão mostra para onde ir: `destination_scene` ganha o marco de destino no mapa (estrela dourada),
## que some quando o player entra na sala.

signal vision_started
signal vision_finished

@export var cutscene: CutsceneData
## Sala que a visão marca no mapa (vazio = nenhuma).
@export_file("*.tscn") var destination_scene: String = ""
## Tempo ajoelhado antes do clarão (s).
@export var kneel_time: float = 1.1
@export var white_time: float = 0.9
## Falso: tocar a área não faz nada; quem dispara é outro nó, com play() (ex.: o altar da sala 9,
## depois que o player pega o Dash).
@export var starts_on_touch: bool = true

## Cena na sala antes do clarão (ex.: ColossusWatch). Precisa de `play(player)`, `settle()` e do sinal `finished`.
## Vazio: só o tempo ajoelhado (`kneel_time`).
@export var prelude_path: NodePath

const STAND_TIME := 0.4

var _player: Player
var _visuals: PlayerVisuals
var _started: bool = false
## Visão sem música: o ambiente da sala se cala e volta depois (a cena tem silêncios).
var _muted_ambience: StringName = &""
var _white: ColorRect
var _overlay: CanvasLayer
var _kneel_timer: Timer
var _stand_timer: Timer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_kneel_timer = _make_timer(kneel_time, _flash_white)
	_stand_timer = _make_timer(STAND_TIME, _release)

func _make_timer(time: float, callback: Callable) -> Timer:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = time
	t.process_mode = Node.PROCESS_MODE_ALWAYS
	t.timeout.connect(callback)
	add_child(t)
	return t

func _on_body_entered(body: Node2D) -> void:
	if starts_on_touch:
		play(body as Player)

## Começa a visão (uma vez só).
func play(player: Player) -> void:
	if _started or player == null or player.is_dead or cutscene == null:
		return
	_started = true
	_player = player
	_visuals = player.get_node("Visuals") as PlayerVisuals
	if not destination_scene.is_empty() and not GameManager.visited_rooms.has(destination_scene):
		GameManager.set_flag(GameManager.DESTINATION_PREFIX + destination_scene)
	GameManager.register_collected(self, player) # salva (o marco junto)
	player.transition.hold()
	_visuals.play_scripted(&"rest", &"rest_loop") # ajoelha e respira
	vision_started.emit()
	var prelude := get_node_or_null(prelude_path)
	if prelude == null:
		_kneel_timer.start()
		return
	_mute_ambience()
	prelude.connect(&"finished", _flash_white, CONNECT_ONE_SHOT)
	prelude.call(&"play", player)

## O ambiente da sala se cala: a visão tem os sons dela.
func _mute_ambience() -> void:
	if _muted_ambience == &"":
		_muted_ambience = AudioManager.ambience_id()
	AudioManager.play_ambience(&"", 0.8)

## A tela clareia em branco; com ela toda branca, a visão começa por baixo.
func _flash_white() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 96 # acima da cutscene (95)
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_overlay)
	_white = ColorRect.new()
	_white.color = Color(1.0, 0.98, 0.93, 0.0)
	_white.size = Vector2(1152, 648)
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_white)
	AudioManager.play(&"cine_whoosh")
	var tween := create_tween()
	tween.tween_property(_white, "color:a", 1.0, white_time).set_ease(Tween.EASE_IN)
	tween.tween_callback(_open_vision)

func _open_vision() -> void:
	get_tree().paused = true
	_mute_ambience()
	var prelude := get_node_or_null(prelude_path)
	if prelude != null:
		prelude.call(&"settle") # com a tela branca, a sala volta à luz de antes
	var player := CutscenePlayer.open(get_tree().current_scene, cutscene, true)
	player.finished.connect(_on_vision_black)
	player.closed.connect(_on_vision_closed)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_white, "color:a", 0.0, 1.2)
	tween.tween_callback(_overlay.queue_free)

## A visão acabou e a tela está preta: o jogo volta a rodar por baixo.
func _on_vision_black() -> void:
	get_tree().paused = false
	if cutscene.music != &"":
		AudioManager.resume_area_music(3.0) # a música da visão acabou (ou foi pulada): volta a da área
	if _muted_ambience != &"":
		AudioManager.play_ambience(_muted_ambience, 3.0)

## A tela clareou: ele se levanta.
func _on_vision_closed() -> void:
	_visuals.end_scripted(&"rest_stand")
	_stand_timer.start()

func _release() -> void:
	_player.transition.release()
	vision_finished.emit()

## Já vista (save): o GameManager apaga a área ao carregar a sala.
func has_started() -> bool:
	return _started
