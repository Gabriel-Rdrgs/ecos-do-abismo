extends Camera2D
class_name GameCamera
## Câmera que segue o player com suavização e "olha à frente" na direção em que ele está virado.
## Os limites (limit_left, limit_right, limit_top, limit_bottom) são definidos na cena de cada fase.
## Na morte, a câmera para onde está (o jogador vê a morte); no renascer, salta direto para o player.

@export var look_ahead_distance: float = 56.0 ## quanto a câmera adianta na direção do olhar (px)
@export var look_ahead_speed: float = 120.0 ## velocidade com que o adiantamento muda de lado (px/s)
@export var vertical_offset: float = -24.0 ## mira um pouco acima do centro do player

var _target: Player
var _look_ahead_goal: float = 0.0
## Não usamos a propriedade `offset` da Camera2D: ela ignora os limites e mostraria fora da fase.
var _look_ahead: float = 0.0


func follow(player: Player) -> void:
	_target = player
	player.facing_changed.connect(_on_facing_changed)
	player.respawned.connect(_on_respawned)
	_on_facing_changed(player.facing_direction)
	_snap_to_target()


func _process(delta: float) -> void:
	if _target == null or _target.is_dead:
		return # morto: a câmera fica parada onde ele morreu
	_look_ahead = move_toward(_look_ahead, _look_ahead_goal, look_ahead_speed * delta)
	global_position = _target.global_position + Vector2(_look_ahead, vertical_offset)


func _snap_to_target() -> void:
	_look_ahead = _look_ahead_goal
	global_position = _target.global_position + Vector2(_look_ahead, vertical_offset)
	reset_smoothing()


func _on_facing_changed(direction: int) -> void:
	_look_ahead_goal = look_ahead_distance * direction


func _on_respawned() -> void:
	_snap_to_target()
