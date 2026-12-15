extends Area2D
class_name DemoEnd

## Fim do level 1 (passagem escura à direita da sala 9): o player sai andando, o progresso é salvo,
## a tela escurece e rolam os créditos com o letreiro "Fim da demonstração"; depois volta ao título.
## Layer 0 / Mask 1 (só enxerga o player).

signal demo_ended

@export_file("*.tscn") var credits_scene: String = "res://scenes/ui/credits_ending.tscn"
@export var walk_time: float = 0.5
@export var fade_time: float = 1.6

var _started: bool = false
var _black: ColorRect
var _walk_timer: Timer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_walk_timer = Timer.new()
	_walk_timer.one_shot = true
	_walk_timer.wait_time = walk_time
	_walk_timer.timeout.connect(_fade_out)
	add_child(_walk_timer)

func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if _started or player == null or player.is_dead or player.transition.is_active:
		return
	_started = true
	GameManager.save_progress() # "Continuar" depois volta do último descanso, com tudo que pegou
	player.transition.exit(1) # continua andando para a escuridão
	demo_ended.emit()
	_walk_timer.start()

func _fade_out() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_black = ColorRect.new()
	_black.color = Color(0, 0, 0, 0)
	_black.size = Vector2(1152, 648)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_black)
	var tween := create_tween()
	tween.tween_property(_black, "color:a", 1.0, fade_time)
	tween.tween_callback(_open_credits)

func _open_credits() -> void:
	get_tree().change_scene_to_file(credits_scene)

func has_started() -> bool:
	return _started
