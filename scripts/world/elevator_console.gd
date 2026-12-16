extends Area2D
class_name ElevatorConsole

## Painel de um elevador (MovingPlatform), numa das paradas. Area2D Mask 1: a zona cobre o chão do
## painel e a plataforma parada ali. Avisos (WorldPrompt), conforme o estado:
##   - falta o requisito (`required_ability`, ex.: a chave da Vila) → `missing_text`, sem tecla;
##   - preso pela trava (ElevatorLock): `can_unlock` → "[E] Destravar"; senão `locked_text`;
##   - plataforma aqui → "[E] Subir/Descer" (manda para a outra parada; quem está em cima vai junto);
##   - plataforma longe → "[E] Chamar" (traz para esta parada).
## Tudo por sinais (entrar/sair da zona, plataforma partiu/chegou, trava solta): nada de polling.
## Visual provisório: poste de pedra com alavanca, desenhado em código (arte A1 depois).

@export var platform_path: NodePath
## Qual parada da plataforma é esta (0 = onde ela foi posta, 1 = a outra).
@export var stop: int = 0
@export var lock_path: NodePath
@export var can_unlock: bool = false
@export var required_ability: StringName = &""
@export var missing_text: String = "Trancado"
@export var locked_text: String = "Preso lá em cima"
## Texto do "usar" (a outra parada fica acima ou abaixo).
@export var ride_text: String = "Subir"

const PROMPT_SCENE: PackedScene = preload("res://scenes/world/world_prompt.tscn")
const STONE := Color(0.46, 0.46, 0.47)
const IRON := Color(0.2, 0.2, 0.22)
const GOLD := Color(0.62, 0.52, 0.3)

var platform: MovingPlatform
var lock: ElevatorLock
var prompt: WorldPrompt
var _player: Player = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	platform = get_node_or_null(platform_path) as MovingPlatform
	lock = get_node_or_null(lock_path) as ElevatorLock
	prompt = PROMPT_SCENE.instantiate()
	prompt.position = Vector2(0, -84)
	add_child(prompt)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if platform != null:
		platform.departed.connect(_refresh.unbind(1))
		platform.arrived.connect(_refresh.unbind(1))
	if lock != null:
		lock.released.connect(_refresh)
		lock.tree_exited.connect(_on_lock_gone)

func _on_lock_gone() -> void:
	lock = null
	_refresh()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_refresh()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player = null
		_refresh()

func _is_locked() -> bool:
	return lock != null and not lock.is_releasing()

func _lacks_requirement() -> bool:
	return required_ability != &"" and (_player == null or not _player.abilities.has(required_ability))

func _refresh() -> void:
	if _player == null or platform == null or platform.is_moving:
		prompt.visible = false
	elif _lacks_requirement():
		prompt.show_text(missing_text, false)
	elif _is_locked():
		prompt.show_text("Destravar" if can_unlock else locked_text, can_unlock)
	elif platform.stop == stop:
		prompt.show_text(ride_text, true)
	else:
		prompt.show_text("Chamar", true)

func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not event.is_action_pressed("interact") or not _player.can_rest():
		return
	if use():
		get_viewport().set_input_as_handled()

## O que o E faz agora (também usado pelos testes). Devolve se fez algo.
func use() -> bool:
	if platform == null or platform.is_moving or _lacks_requirement():
		return false
	if _is_locked():
		if not can_unlock:
			return false
		lock.release()
		return true
	platform.go_to(1 - stop if platform.stop == stop else stop)
	return true

func _draw() -> void:
	draw_rect(Rect2(-8, -40, 16, 40), STONE)
	draw_rect(Rect2(-8, -40, 16, 40), Color(0.1, 0.1, 0.11), false, 2.0)
	draw_line(Vector2(0, -36), Vector2(10, -52), IRON, 4.0)
	draw_circle(Vector2(10, -52), 4.0, GOLD)
