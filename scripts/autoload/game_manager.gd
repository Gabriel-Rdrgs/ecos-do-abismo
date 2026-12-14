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

## Caminhos (relativos à raiz da fase) dos altares já acesos, para o save.
var lit_checkpoints: Array[String] = []
## Caminhos dos itens já coletados (Veios de Âmbar etc.): não voltam ao continuar.
var collected_items: Array[String] = []

var _eco_shadow_instance: Node = null
## Fase e player atuais (registrados por begin_level).
var _level: Node = null
var _player: Player = null
## Save lido por continue_game(), aplicado quando a fase chamar begin_level().
var _pending_save: Dictionary = {}
var _player_to_respawn: Player = null
var _respawn_timer: Timer

func _ready() -> void:
    _respawn_timer = Timer.new()
    _respawn_timer.one_shot = true
    _respawn_timer.wait_time = RESPAWN_DELAY
    add_child(_respawn_timer)
    _respawn_timer.timeout.connect(_on_respawn_timer_timeout)

## Salva também ao fechar a janela, para não perder o eco ganho desde o último descanso.
## (A posição continua sendo a do último altar: ao continuar você volta para lá.)
func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(_level) and is_instance_valid(_player):
        _save(_player)

## Salva agora (menu de pausa: antes de voltar ao título ou sair do jogo).
func save_progress() -> void:
    if is_instance_valid(_level) and is_instance_valid(_player):
        _save(_player)

## "Novo jogo": zera o estado. O save antigo só é sobrescrito no primeiro descanso/morte.
func new_game() -> void:
    _reset_state()

## "Continuar": lê o save e troca para a fase salva. Devolve false se não houver save válido.
func continue_game() -> bool:
    var data := SaveManager.load_game()
    if data.is_empty():
        return false
    _reset_state()
    _pending_save = data
    get_tree().change_scene_to_file(str(data["scene"]))
    return true

## Toda fase chama isto no _ready (antes da câmera seguir o player):
## registra fase e player, define o renascimento padrão e aplica o save pendente.
func begin_level(level: Node, player: Player, default_spawn: Vector2) -> void:
    _level = level
    _player = player
    set_respawn_point(default_spawn)
    if not _pending_save.is_empty() and str(_pending_save.get("scene")) == level.scene_file_path:
        _apply_save(_pending_save, level, player)
    _pending_save = {}

func set_respawn_point(position: Vector2) -> void:
    respawn_position = position
    has_respawn_point = true

## Descanso no checkpoint: cura o player, vira o novo ponto de renascimento
## e avisa a fase (sinal player_rested) para trazer os inimigos de volta.
## checkpoint é o altar onde descansou (fica aceso ao continuar o jogo).
func rest_at(player: Player, spawn_position: Vector2, checkpoint: Node = null) -> void:
    set_respawn_point(spawn_position)
    if checkpoint != null and is_instance_valid(_level):
        var path := str(_level.get_path_to(checkpoint))
        if not lit_checkpoints.has(path):
            lit_checkpoints.append(path)
    player.rest()
    player_rested.emit(player)
    _save(player)

func on_player_death(player: Player) -> void:
    # Se morrer com 0 de eco, a sombra anterior (se existir) continua onde está,
    # com o valor dela intacto.
    if player.eco > 0:
        lost_eco = player.eco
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
    _save(player) # já com o eco perdido marcado: fechar o jogo não devolve o eco

func try_recover_eco(player: Player) -> void:
    if not has_lost_eco:
        return

    has_lost_eco = false
    var recovered := lost_eco
    lost_eco = 0
    eco_lost_position = Vector2.ZERO
    _eco_shadow_instance = null

    player.add_eco(recovered)
    eco_recovered.emit(recovered)
    _save(player)

## Item pego uma vez só (ex.: AmberVein): guarda o caminho e salva na hora.
func register_collected(item: Node, player: Player) -> void:
    if is_instance_valid(_level):
        var path := str(_level.get_path_to(item))
        if not collected_items.has(path):
            collected_items.append(path)
    _save(player)

## Chamado pelo EnemyBase ao morrer: o player ganha o eco do inimigo.
func on_enemy_killed(enemy: EnemyBase) -> void:
    if enemy.eco_reward > 0 and is_instance_valid(_player) and not _player.is_dead:
        _player.add_eco(roundi(enemy.eco_reward * _player.memories.modifier(&"eco_gain")))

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
    var parent: Node = _level if is_instance_valid(_level) else get_tree().current_scene
    parent.add_child.call_deferred(_eco_shadow_instance)

func _reset_state() -> void:
    lost_eco = 0
    eco_lost_position = Vector2.ZERO
    has_lost_eco = false
    respawn_position = Vector2.ZERO
    has_respawn_point = false
    lit_checkpoints.clear()
    collected_items.clear()
    _eco_shadow_instance = null
    _player_to_respawn = null
    _respawn_timer.stop()
    _pending_save = {}

# --- Save em disco -----------------------------------------------------------
# O SaveManager só grava/lê o arquivo; aqui decidimos o que entra no save.

func _save(player: Player) -> void:
    if not is_instance_valid(_level) or _level.scene_file_path.is_empty():
        return # fase sem arquivo de cena (ex.: cena montada por código): nada a salvar
    SaveManager.save_game(_build_save_data(player))

func _build_save_data(player: Player) -> Dictionary:
    var data := {
        "scene": _level.scene_file_path,
        "respawn_position": [respawn_position.x, respawn_position.y],
        "has_respawn_point": has_respawn_point,
        "player": {"eco": player.eco, "amber_upgrades": player.amber.upgrades, "stats": player.stats.to_dict(), "memories": player.memories.to_dict()},
        "lost_eco": null,
        "lit_checkpoints": lit_checkpoints.duplicate(),
        "collected_items": collected_items.duplicate(),
    }
    if has_lost_eco:
        data["lost_eco"] = {
            "amount": lost_eco,
            "position": [eco_lost_position.x, eco_lost_position.y],
        }
    return data

## Continuar: o player acorda no último altar, com HP, stamina e mana cheios,
## o eco que carregava, os altares acesos e a sombra de eco (se havia uma).
func _apply_save(data: Dictionary, level: Node, player: Player) -> void:
    if bool(data.get("has_respawn_point", false)):
        set_respawn_point(_to_vector(data.get("respawn_position")))
    player.move_to_spawn(respawn_position)

    var player_data: Variant = data.get("player")
    if player_data is Dictionary:
        player._set_eco(int((player_data as Dictionary).get("eco", 0)))
        var pd := player_data as Dictionary
        if pd.get("stats") is Dictionary:
            player.stats.from_dict(pd["stats"])
            player.apply_stats()
        if pd.get("memories") is Dictionary:
            player.memories.from_dict(pd["memories"])
        # "flask_upgrades": nome antigo (antes do Âmbar dos Colossos)
        player.amber.set_upgrades(int(pd.get("amber_upgrades", pd.get("flask_upgrades", 0))))

    for path: Variant in data.get("collected_items", []):
        var item := level.get_node_or_null(NodePath(str(path)))
        if item != null:
            item.queue_free()
        collected_items.append(str(path))

    for path: Variant in data.get("lit_checkpoints", []):
        var checkpoint := level.get_node_or_null(NodePath(str(path))) as Checkpoint
        if checkpoint != null:
            checkpoint.light()
            lit_checkpoints.append(str(path))

    var lost: Variant = data.get("lost_eco")
    if lost is Dictionary and int((lost as Dictionary).get("amount", 0)) > 0:
        lost_eco = int((lost as Dictionary)["amount"])
        eco_lost_position = _to_vector((lost as Dictionary).get("position"))
        has_lost_eco = true
        _spawn_eco_shadow()
        eco_lost.emit(lost_eco, eco_lost_position) # a HUD apaga o cristal

func _to_vector(value: Variant) -> Vector2:
    if value is Array and (value as Array).size() == 2:
        return Vector2(float(value[0]), float(value[1]))
    return Vector2.ZERO
