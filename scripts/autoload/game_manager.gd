extends Node

signal eco_lost(amount: int, position: Vector2)
signal eco_recovered(amount: int)
signal player_respawned(player: Player)
## Player descansou num checkpoint: a fase deve trazer os inimigos de volta (EnemyRespawner).
signal player_rested(player: Player)

const ECO_SHADOW_SCENE = preload("res://scenes/world/eco_shadow.tscn")

## Tempo entre a morte e o renascimento (segundos).
const RESPAWN_DELAY: float = 1.5

var lost_eco: int = 0
var eco_lost_position: Vector2 = Vector2.ZERO
var has_lost_eco: bool = false

## Onde o player renasce. Cada fase define o seu com set_respawn_point();
## descansar num checkpoint troca o ponto (rest_at).
var respawn_position: Vector2 = Vector2.ZERO
var has_respawn_point: bool = false

var _eco_shadow_instance: Node = null
var _player_to_respawn: Player = null
var _respawn_timer: Timer

func _ready() -> void:
    _respawn_timer = Timer.new()
    _respawn_timer.one_shot = true
    _respawn_timer.wait_time = RESPAWN_DELAY
    add_child(_respawn_timer)
    _respawn_timer.timeout.connect(_on_respawn_timer_timeout)

func set_respawn_point(position: Vector2) -> void:
    respawn_position = position
    has_respawn_point = true

## Descanso no checkpoint: cura o player, vira o novo ponto de renascimento
## e avisa a fase (sinal player_rested) para trazer os inimigos de volta.
func rest_at(player: Player, spawn_position: Vector2) -> void:
    set_respawn_point(spawn_position)
    player.rest()
    player_rested.emit(player)

func on_player_death(player: Player) -> void:
    # Se morrer com 0 de eco, a sombra anterior (se existir) continua onde está,
    # com o valor dela intacto.
    if player.current_eco > 0:
        lost_eco = player.current_eco
        eco_lost_position = player.last_grounded_position
        has_lost_eco = true
        eco_lost.emit(lost_eco, eco_lost_position)
        _spawn_eco_shadow()
        player._set_eco(0)

    var spawn_position := respawn_position
    if not has_respawn_point:
        push_warning("[GameManager] Nenhum respawn point definido — renascendo no último chão firme.")
        spawn_position = player.last_grounded_position
    player.move_to_spawn(spawn_position)

    _player_to_respawn = player
    _respawn_timer.start()

func try_recover_eco(player: Player) -> void:
    if not has_lost_eco:
        return

    has_lost_eco = false
    var recovered := lost_eco
    lost_eco = 0
    eco_lost_position = Vector2.ZERO
    _eco_shadow_instance = null

    player._set_eco(player.current_eco + recovered)
    eco_recovered.emit(recovered)

func _on_respawn_timer_timeout() -> void:
    if not is_instance_valid(_player_to_respawn):
        return

    _player_to_respawn.respawn()
    player_respawned.emit(_player_to_respawn)
    _player_to_respawn = null

func _spawn_eco_shadow() -> void:
    if is_instance_valid(_eco_shadow_instance):
        _eco_shadow_instance.queue_free()

    _eco_shadow_instance = ECO_SHADOW_SCENE.instantiate()
    _eco_shadow_instance.global_position = eco_lost_position
    get_tree().current_scene.add_child.call_deferred(_eco_shadow_instance)
