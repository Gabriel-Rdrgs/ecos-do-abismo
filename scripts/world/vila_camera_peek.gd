extends Area2D
class_name VilaCameraPeek

## Zona que faz a câmera olhar mais longe para um lado (Vila Cerrada, V5: na quebra da Ponte Partida a câmera
## adianta para a esquerda e mostra o outro lado, a estrada do Vale que só a Investida alcança).
## Usa o adiantamento da própria GameCamera (look_ahead_distance) enquanto o player está dentro; ao sair, volta
## ao de antes. Layer 0 / Mask 1: só detecta o player.

## Quanto a câmera adianta (px) dentro da zona, na direção em que o player olha.
@export var look_ahead: float = 260.0

var _camera: Camera2D = null
var _saved: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_camera = get_viewport().get_camera_2d()
	if _camera == null or not "look_ahead_distance" in _camera:
		_camera = null
		return
	_saved = _camera.get("look_ahead_distance")
	_set_look(look_ahead, (body as Player).facing_direction)

func _on_body_exited(body: Node2D) -> void:
	if body is Player and _camera != null and is_instance_valid(_camera):
		_set_look(_saved, (body as Player).facing_direction)
		_camera = null

func _set_look(distance: float, facing: int) -> void:
	_camera.set("look_ahead_distance", distance)
	if _camera.has_method("_on_facing_changed"):
		_camera.call("_on_facing_changed", facing) # recalcula o alvo do adiantamento

func is_peeking() -> bool:
	return _camera != null
