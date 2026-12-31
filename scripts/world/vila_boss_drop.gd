extends Node
class_name VilaBossDrop

## O que o Carrasco deixa ao cair (Vila Cerrada, V4): a Chave do Elevador (AbilityPickup já posto na sala
## pelo gerador). Enquanto o chefe está vivo, a chave fica escondida e desligada; quando ele cai, ela aparece
## onde ele morreu (no chão). Se o player sai sem pegar, ela continua na sala (no lugar de sempre) até ser
## pega: nunca some sem ter sido pega. Pegar marca `owned_flag` (o item aparece em Objetos no Inventário).

@export var boss: EnemyBase
@export var pickup: Area2D
@export var owned_flag: String = "chave_elevador"
## Espera depois da morte antes de a chave aparecer (o corpo cai primeiro).
@export var appear_delay: float = 1.2
## Cena da morte (CarrascoFarewell): com ela, a espera só começa no `finished`.
@export var farewell: Node

var _timer: Timer

func _ready() -> void:
	if pickup == null:
		return
	pickup.body_entered.connect(_on_pickup_body_entered)
	_heal_flag()
	if boss == null or boss.is_dead:
		return # chefe vencido antes: a chave fica no lugar de sempre
	_set_shown(false)
	if boss.has_signal(&"test_passed"):
		boss.connect(&"test_passed", _on_boss_died)
	else:
		boss.died.connect(_on_boss_died)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_set_shown.bind(true))
	add_child(_timer)

func _on_boss_died() -> void:
	if not is_instance_valid(pickup):
		return
	pickup.global_position = Vector2(boss.global_position.x, pickup.global_position.y)
	if farewell != null:
		farewell.connect(&"finished", _timer.start.bind(appear_delay), CONNECT_ONE_SHOT)
	else:
		_timer.start(appear_delay)

func _set_shown(shown: bool) -> void:
	if not is_instance_valid(pickup):
		return
	pickup.visible = shown
	pickup.set_deferred("monitoring", shown)
	if shown:
		AudioManager.play(&"pickup", pickup.global_position)

func _on_pickup_body_entered(body: Node2D) -> void:
	if body is Player:
		GameManager.set_flag(owned_flag)

## Já tem a chave (habilidade) mas não a marca (save de antes da marca existir): marca agora.
func _heal_flag() -> void:
	var player := GameManager.current_player()
	if player != null and player.abilities.has(StringName(owned_flag)):
		GameManager.set_flag(owned_flag)
