extends Node

signal eco_lost(amount: int, position: Vector2)
signal eco_recovered(amount: int)
signal player_respawned(player: Player)
## Player descansou num checkpoint: a fase deve trazer os inimigos de volta (EnemyRespawner).
signal player_rested(player: Player)

const ECO_SHADE_SCENE = preload("res://scenes/enemy/eco_shade.tscn")
## A Sombra flutua com o fim do pano um pouco acima dos pés do player (a origem dele fica 28 px acima dos pés).
const SHADE_FLOAT_OFFSET := Vector2(0, 22)
const SCREEN_FADE_SCENE = preload("res://scenes/ui/screen_fade.tscn")

## Tempo entre a morte e o renascimento (segundos).
const RESPAWN_DELAY: float = 2.1
## Escurecer / clarear a tela ao trocar de sala (segundos).
const ROOM_FADE_OUT_TIME: float = 0.3
const ROOM_FADE_IN_TIME: float = 0.4
## Ao sair por uma porta, o player anda sozinho este tempo antes de a tela começar a
## escurecer (ele sai da vista primeiro).
const ROOM_EXIT_FADE_DELAY: float = 0.15
## Separa a cena do caminho do nó nas chaves de lit_checkpoints e collected_items.
const KEY_SEPARATOR: String = "::"
## A porta da arena do Guardião no save (para dar a marca "guardiao_vencido" a saves antigos).
const GUARDIAN_GATE_KEY: String = "res://scenes/world/ruinas/ruinas_08_arena.tscn::BossGate"
## Marco de destino no mapa (deixado por uma visão): story flag "destino::<cena>"; some ao entrar na sala.
const DESTINATION_PREFIX: String = "destino::"

## Como o player chega na próxima fase carregada (begin_level).
enum Arrival { NONE, ENTRY, RESPAWN }

var lost_eco: int = 0
var eco_lost_position: Vector2 = Vector2.ZERO
## Sala (arquivo de cena) onde a sombra de eco ficou.
var eco_lost_scene: String = ""
var has_lost_eco: bool = false

## Onde o player renasce: a sala (respawn_scene) e a posição nela.
## A primeira fase de um jogo novo usa o PlayerSpawn dela; descansar numa Âncora troca o ponto (rest_at).
## Entrar em outra sala NÃO muda: morrer lá leva de volta à última Âncora.
var respawn_position: Vector2 = Vector2.ZERO
var respawn_scene: String = ""
var has_respawn_point: bool = false

## Altares já acesos, como "cena::caminho do nó" (o mesmo nome pode existir em salas diferentes).
var lit_checkpoints: Array[String] = []
## Itens já coletados (Veios de Âmbar, memórias), mesmo formato: não voltam.
var collected_items: Array[String] = []
## Salas por onde o player já passou (arquivo da cena): o rascunho da tela de mapa.
var visited_rooms: Array[String] = []
## Salas já "passadas a limpo" no mapa: as visitadas entram aqui quando o player descansa numa Âncora
## (até lá o mapa mostra só o rascunho fraco). Decisão do dev de 16/12.
var mapped_rooms: Array[String] = []
## Marcos da história e das missões (ex.: "calamo_met"). Vão para o save.
var story_flags: Array[String] = []
## Contagem dos objetivos dos Vestígios: { memory_id: quantos } (FallenMemories). Vai para o save.
var enemy_counts: Dictionary = {}
## Tempo por sala, mortes e lutas de chefe (medir a duração do jogo). Vai para o save.
var play_log: PlayLog

var _eco_shadow_instance: Node = null
## Fase e player atuais (registrados por begin_level).
var _level: Node = null
var _player: Player = null
## Save lido por continue_game(), aplicado quando a fase chamar begin_level().
var _pending_save: Dictionary = {}
var _player_to_respawn: Player = null
var _respawn_timer: Timer

# --- Troca de sala ---
var _screen_fade: ScreenFade
var _death_screen: DeathScreen
var _loading_screen: LoadingScreen
var _exit_delay_timer: Timer
## true do começo do escurecimento até a próxima sala chamar begin_level().
var _is_traveling: bool = false
var _travel_scene: String = ""
var _arrival: Arrival = Arrival.NONE
## RoomEntry onde o player aparece (quando _arrival == ENTRY).
var _pending_entry: StringName = &""
## Dados do player levados para a próxima sala (o player de lá é uma instância nova).
var _carried_player: Dictionary = {}

func _ready() -> void:
    play_log = PlayLog.new()
    play_log.name = "PlayLog"
    add_child(play_log)

    _respawn_timer = Timer.new()
    _respawn_timer.one_shot = true
    _respawn_timer.wait_time = RESPAWN_DELAY
    add_child(_respawn_timer)
    _respawn_timer.timeout.connect(_on_respawn_timer_timeout)

    _screen_fade = SCREEN_FADE_SCENE.instantiate()
    add_child(_screen_fade)
    _screen_fade.faded_out.connect(_on_travel_faded_out)

    _death_screen = DeathScreen.new()
    _death_screen.name = "DeathScreen"
    add_child(_death_screen)

    _loading_screen = LoadingScreen.new()
    _loading_screen.name = "LoadingScreen"
    add_child(_loading_screen)

    _exit_delay_timer = Timer.new()
    _exit_delay_timer.one_shot = true
    _exit_delay_timer.wait_time = ROOM_EXIT_FADE_DELAY
    add_child(_exit_delay_timer)
    _exit_delay_timer.timeout.connect(_start_travel_fade)

## Salva também ao fechar a janela, para não perder o eco ganho desde o último descanso.
## (A posição continua sendo a do último altar: ao continuar você volta para lá.)
func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(_level) and is_instance_valid(_player):
        _save(_player)

## Salva agora (menu de pausa: antes de voltar ao título ou sair do jogo).
func save_progress() -> void:
    if is_instance_valid(_level) and is_instance_valid(_player):
        _save(_player)

## Há um save à espera da sala dele (entre "Continuar" e o começo da sala).
func is_loading_save() -> bool:
    return not _pending_save.is_empty()

## "Novo jogo": zera o estado. O save antigo só é sobrescrito no primeiro descanso/morte.
func new_game() -> void:
    _reset_state()

## "Continuar": lê o save do slot escolhido (ou do último slot válido) e troca para a fase salva.
func continue_game(slot: int = -1) -> bool:
    var target_slot := slot if slot >= 1 else SaveManager.best_continue_slot()
    if target_slot < 1:
        return false
    SaveManager.set_slot(target_slot)
    var data := SaveManager.load_game(target_slot)
    if data.is_empty():
        return false
    _reset_state()
    _pending_save = data
    var scene := str(data["scene"])
    _loading_screen.show_loading(LoadingScreen.area_label_for_scene(scene), 0.0)
    get_tree().change_scene_to_file(scene)
    return true

## Toda fase/sala chama isto no _ready (antes da câmera seguir o player):
## registra fase e player, aplica o save pendente ou os dados trazidos da sala anterior,
## põe o player no lugar certo (entrada, Âncora ou PlayerSpawn) e arruma a sala
## (altares acesos, itens já pegos, sombra de eco).
func begin_level(level: Node, player: Player, default_spawn: Vector2) -> void:
    _level = level
    _player = player
    if not _pending_save.is_empty() and str(_pending_save.get("scene")) == level.scene_file_path:
        _load_save_state(_pending_save)
        _arrival = Arrival.RESPAWN
    _pending_save = {}
    if not has_respawn_point:
        set_respawn_point(default_spawn) # primeira fase de um jogo novo

    # Sombra do Eco viva: mana máxima em 2/3 (antes de pôr a mana trazida, que é cortada no máximo novo)
    player.set_mana_capped(has_lost_eco)
    if not _carried_player.is_empty():
        _apply_player_data(player, _carried_player)
        _carried_player = {}

    match _arrival:
        Arrival.ENTRY:
            _place_at_entry(level, player, _pending_entry, default_spawn)
        Arrival.RESPAWN:
            player.move_to_spawn(respawn_position)
    _arrival = Arrival.NONE
    _pending_entry = &""

    _apply_room_state(level)
    if not level.scene_file_path.is_empty() and not visited_rooms.has(level.scene_file_path):
        visited_rooms.append(level.scene_file_path)
    play_log.enter_room(level.scene_file_path)
    CalamoRoute.on_room_entered() # o Cálamo vai para a área nova
    RiteOfRelief.on_room_entered(level.scene_file_path) # a área nova abre a oferta do rito da Liriel
    story_flags.erase(DESTINATION_PREFIX + level.scene_file_path) # chegou ao destino
    _is_traveling = false
    _death_screen.clear()
    _loading_screen.hide_loading(ROOM_FADE_IN_TIME)
    _screen_fade.fade_in(ROOM_FADE_IN_TIME)

## O player da sala atual (null se não houver sala ativa).
func current_player() -> Player:
    return _player if is_instance_valid(_player) else null

## Há uma sala ativa, com player (não é o título nem a troca de sala).
func is_playing() -> bool:
    return is_instance_valid(_level) and is_instance_valid(_player)

## O ponto de renascimento passa a ser `position` na sala atual.
func set_respawn_point(position: Vector2) -> void:
    respawn_position = position
    respawn_scene = _level.scene_file_path if is_instance_valid(_level) else ""
    has_respawn_point = true

## Chamado pela RoomExit: o player sai andando para `direction` enquanto a tela escurece;
## depois troca para target_scene e põe o player na RoomEntry target_entry (de onde ele
## entra andando), com a vida, stamina, mana, lascas e eco que ele tinha.
func change_room(target_scene: String, target_entry: StringName, direction: int = 1) -> void:
    if _is_traveling or not is_instance_valid(_player) or _player.is_dead:
        return
    if not ResourceLoader.exists(target_scene):
        push_warning("[GameManager] Sala não encontrada: %s" % target_scene)
        return
    _player.transition.exit(direction)
    _pending_entry = target_entry
    _travel(target_scene, Arrival.ENTRY, _player_data(_player, true), true)

## Descanso no checkpoint: cura o player, vira o novo ponto de renascimento
## e avisa a fase (sinal player_rested) para trazer os inimigos de volta.
## checkpoint é o altar onde descansou (fica aceso ao continuar o jogo).
func rest_at(player: Player, spawn_position: Vector2, checkpoint: Node = null) -> void:
    set_respawn_point(spawn_position)
    if checkpoint != null and is_instance_valid(_level):
        var key := _node_key(checkpoint)
        if not lit_checkpoints.has(key):
            lit_checkpoints.append(key)
    for room: String in visited_rooms:
        if not mapped_rooms.has(room):
            mapped_rooms.append(room)
    CalamoRoute.on_rest() # mapa comprado ou área adiantada: o Cálamo volta para o Santuário
    player.rest()
    player_rested.emit(player)
    _save(player)

## Morte (diretrizes HK, seção 6): nasce SEMPRE uma Sombra do Eco no último chão seguro, com todo o Eco do
## jogador (0 também: a mana máxima cai do mesmo jeito). Uma Sombra antiga some com o Eco dela (perdido de vez).
## Com o Rito do Alívio (RiteOfRelief) o Eco não cai, mas a Sombra nasce assim mesmo, vazia, para cobrar a mana.
func on_player_death(player: Player) -> void:
    play_log.player_died(player.last_grounded_position)
    var relieved := RiteOfRelief.on_death()
    lost_eco = 0 if relieved else player.eco
    eco_lost_position = player.last_grounded_position + SHADE_FLOAT_OFFSET
    eco_lost_scene = _level.scene_file_path if is_instance_valid(_level) else ""
    has_lost_eco = true
    eco_lost.emit(lost_eco, eco_lost_position)
    _spawn_eco_shade()
    if not relieved:
        player._set_eco(0)
    player.set_mana_capped(true)

    var death_sub := "Sua Sombra espera onde você caiu."
    if relieved:
        death_sub = "O Rito do Alívio guardou seu Eco. Sua Sombra espera assim mesmo."
    elif lost_eco > 0:
        death_sub = "Sua Sombra guarda o seu Eco onde você caiu."
    _death_screen.show_death(death_sub)

    if not has_respawn_point:
        push_warning("[GameManager] Nenhum respawn point definido — renascendo no último chão firme.")
        set_respawn_point(player.last_grounded_position)
    if _is_respawn_in_this_room():
        player.move_to_spawn(respawn_position)
    # Senão a Âncora fica em outra sala: ao fim do timer a sala é trocada.

    _player_to_respawn = player
    _respawn_timer.start()
    _save(player) # já com o eco perdido marcado: fechar o jogo não devolve o eco

## A Sombra do Eco foi vencida (EcoShade._on_died): devolve o Eco e a mana máxima (a mana atual não enche).
func on_shade_defeated(_shade: Node) -> void:
    var player := current_player()
    if player != null and not player.is_dead:
        try_recover_eco(player)

func try_recover_eco(player: Player) -> void:
    if not has_lost_eco:
        return

    has_lost_eco = false
    var recovered := lost_eco
    lost_eco = 0
    eco_lost_position = Vector2.ZERO
    eco_lost_scene = ""
    _eco_shadow_instance = null

    player.add_eco(recovered)
    player.set_mana_capped(false)
    AudioManager.play(&"eco_recover", player.global_position)
    eco_recovered.emit(recovered)
    _save(player)

func has_flag(flag: String) -> bool:
    return story_flags.has(flag)

## Marca um ponto da história (salva junto no próximo descanso / morte / troca de save).
func set_flag(flag: String) -> void:
    if not story_flags.has(flag):
        story_flags.append(flag)

## Desfaz uma marca (ex.: o rito ativo foi usado; um NPC esquecido voltou a conhecer o jogador).
func clear_flag(flag: String) -> void:
    story_flags.erase(flag)

## Cenas marcadas como destino no mapa.
func destinations() -> Array[String]:
    var list: Array[String] = []
    for flag: String in story_flags:
        if flag.begins_with(DESTINATION_PREFIX):
            list.append(flag.trim_prefix(DESTINATION_PREFIX))
    return list

## Item pego uma vez só (ex.: AmberVein): guarda o caminho e salva na hora.
func register_collected(item: Node, player: Player) -> void:
    mark_collected(item)
    _save(player)

## Como register_collected, mas sem salvar (ex.: o despertar da sala 0 no começo de um jogo novo,
## que não pode sobrescrever o save antigo antes do primeiro descanso/morte).
## Ao voltar para a sala, o nó é apagado (_apply_room_state): a cena não se repete.
func mark_collected(item: Node) -> void:
    if is_instance_valid(_level):
        var key := _node_key(item)
        if not collected_items.has(key):
            collected_items.append(key)

func is_collected(item: Node) -> bool:
    return is_instance_valid(_level) and collected_items.has(_node_key(item))

## Chamado pelo EnemyBase ao morrer: o player ganha o eco do inimigo.
func on_enemy_killed(enemy: EnemyBase) -> void:
    if enemy.eco_reward > 0 and is_instance_valid(_player) and not _player.is_dead:
        _player.add_eco(roundi(enemy.eco_reward * _player.memories.modifier(&"eco_gain")))

func _on_respawn_timer_timeout() -> void:
    if not is_instance_valid(_player_to_respawn):
        return
    var player := _player_to_respawn
    _player_to_respawn = null

    if not _is_respawn_in_this_room():
        # A Âncora fica em outra sala: carrega a sala dela. O player de lá já nasce
        # com tudo cheio; levamos só o que é permanente (atributos, memórias, eco = 0).
        _travel(respawn_scene, Arrival.RESPAWN, _player_data(player, false))
        return

    _death_screen.hide_death(0.45)
    player.respawn()
    player_respawned.emit(player)

func _is_respawn_in_this_room() -> bool:
    return respawn_scene.is_empty() or not is_instance_valid(_level) \
        or respawn_scene == _level.scene_file_path

## Escurece a tela e, quando estiver preta, troca para `scene` (_on_travel_faded_out).
## delay_fade: espera ROOM_EXIT_FADE_DELAY antes (o player sai andando da vista).
func _travel(scene: String, arrival: Arrival, carried_player: Dictionary, delay_fade: bool = false) -> void:
    _is_traveling = true
    _travel_scene = scene
    _arrival = arrival
    _carried_player = carried_player
    if delay_fade:
        _exit_delay_timer.start()
    else:
        _start_travel_fade()

func _start_travel_fade() -> void:
    var from_area := LoadingScreen.area_label_for_scene(_level.scene_file_path) if is_instance_valid(_level) else ""
    var to_area := LoadingScreen.area_label_for_scene(_travel_scene)
    if _arrival == Arrival.RESPAWN or (not to_area.is_empty() and to_area != from_area):
        _loading_screen.show_loading(to_area, ROOM_FADE_OUT_TIME)
    _screen_fade.fade_out(ROOM_FADE_OUT_TIME)

func _on_travel_faded_out() -> void:
    if _is_traveling:
        get_tree().change_scene_to_file(_travel_scene)

## Põe o player na RoomEntry `entry_id` da sala (ou no PlayerSpawn, se ela não existir).
func _place_at_entry(level: Node, player: Player, entry_id: StringName, fallback: Vector2) -> void:
    for node: Node in get_tree().get_nodes_in_group(RoomEntry.GROUP):
        var entry := node as RoomEntry
        if entry != null and level.is_ancestor_of(entry) and entry.entry_id == entry_id:
            player.move_to_spawn(entry.global_position)
            player.face(entry.facing)
            player.transition.enter(entry.facing, entry.walk_in_time)
            if entry.launch_speed > 0.0:
                player.velocity.y = -entry.launch_speed # chegou por um poço de baixo: sai pulando
            return
    push_warning("[GameManager] Entrada '%s' não existe em %s." % [entry_id, level.scene_file_path])
    player.move_to_spawn(fallback)

## Arruma a sala que acabou de carregar: tira os itens já pegos, acende os altares
## já acesos e recoloca a sombra de eco, se ela ficou nesta sala.
func _apply_room_state(level: Node) -> void:
    for node: Node in _nodes_in_room(level, collected_items):
        if node.has_method("apply_collected"):
            node.call("apply_collected") # ex.: parede rachada apaga os tiles dela
        node.queue_free()
    for node: Node in _nodes_in_room(level, lit_checkpoints):
        if node is Checkpoint:
            (node as Checkpoint).light()
    if has_lost_eco and eco_lost_scene == level.scene_file_path:
        _spawn_eco_shade()

## Os nós desta sala cujas chaves ("cena::caminho") estão na lista.
func _nodes_in_room(level: Node, keys: Array[String]) -> Array[Node]:
    var prefix := level.scene_file_path + KEY_SEPARATOR
    var nodes: Array[Node] = []
    for key: String in keys:
        if key.begins_with(prefix):
            var node := level.get_node_or_null(NodePath(key.substr(prefix.length())))
            if node != null:
                nodes.append(node)
    return nodes

## "res://.../sala.tscn::Caminho/Do/No": identifica um nó entre todas as salas.
func _node_key(node: Node) -> String:
    return _level.scene_file_path + KEY_SEPARATOR + str(_level.get_path_to(node))

func _spawn_eco_shade() -> void:
    if is_instance_valid(_eco_shadow_instance):
        _eco_shadow_instance.queue_free()

    _eco_shadow_instance = ECO_SHADE_SCENE.instantiate()
    _eco_shadow_instance.global_position = eco_lost_position
    var parent: Node = _level if is_instance_valid(_level) else get_tree().current_scene
    parent.add_child.call_deferred(_eco_shadow_instance)

func _reset_state() -> void:
    lost_eco = 0
    eco_lost_position = Vector2.ZERO
    eco_lost_scene = ""
    has_lost_eco = false
    respawn_position = Vector2.ZERO
    respawn_scene = ""
    has_respawn_point = false
    lit_checkpoints.clear()
    collected_items.clear()
    visited_rooms.clear()
    mapped_rooms.clear()
    story_flags.clear()
    enemy_counts.clear()
    play_log.reset()
    _eco_shadow_instance = null
    _player_to_respawn = null
    _respawn_timer.stop()
    _pending_save = {}
    _is_traveling = false
    _exit_delay_timer.stop()
    _arrival = Arrival.NONE
    _pending_entry = &""
    _carried_player = {}
    _screen_fade.clear()
    _death_screen.clear()
    _loading_screen.clear()
    Inventory.reset()

# --- Save em disco -----------------------------------------------------------
# O SaveManager só grava/lê o arquivo; aqui decidimos o que entra no save.

func _save(player: Player) -> void:
    if not is_instance_valid(_level) or _level.scene_file_path.is_empty():
        return # fase sem arquivo de cena (ex.: cena montada por código): nada a salvar
    if SaveManager.save_game(_build_save_data(player)):
        SaveManager.save_report(play_log.report())

## "scene" é a sala da Âncora (onde o player acorda ao continuar), não a sala atual.
func _build_save_data(player: Player) -> Dictionary:
    var data := {
        "scene": respawn_scene if not respawn_scene.is_empty() else _level.scene_file_path,
        "respawn_position": [respawn_position.x, respawn_position.y],
        "has_respawn_point": has_respawn_point,
        "player": _player_data(player, false),
        "lost_eco": null,
        "lit_checkpoints": lit_checkpoints.duplicate(),
        "collected_items": collected_items.duplicate(),
        "visited_rooms": visited_rooms.duplicate(),
        "mapped_rooms": mapped_rooms.duplicate(),
        "story_flags": story_flags.duplicate(),
        "enemy_counts": enemy_counts.duplicate(),
        "play_log": play_log.to_dict(),
        "inventory": Inventory.to_dict(), # consumíveis e materiais (desde o save versão 3)
    }
    if has_lost_eco:
        data["lost_eco"] = {
            "amount": lost_eco,
            "position": [eco_lost_position.x, eco_lost_position.y],
            "scene": eco_lost_scene,
        }
    return data

## O que o player leva para o save ou para a próxima sala.
## with_vitals: vida, stamina, mana, lascas e direção atuais (só na troca de sala;
## no save e no renascimento o player começa com tudo cheio).
func _player_data(player: Player, with_vitals: bool) -> Dictionary:
    var data := {
        "eco": player.eco,
        "amber_upgrades": player.amber.upgrades,
        "stats": player.stats.to_dict(),
        "memories": player.memories.to_dict(),
        "abilities": player.abilities.to_list(),
        "belt": player.belt.to_dict(), # só o item escolhido; as quantidades estão no Inventory
        "weapons": player.weapons.to_dict(), # armas conhecidas e a equipada
    }
    if with_vitals:
        data["vitals"] = {
            "hp": player.current_hp,
            "stamina": player.current_stamina,
            "mana": player.current_mana,
            "amber": player.amber.current_shards,
            "amber_charge": player.amber.charge, # carga da próxima lasca (recarga lutando)
            "facing": player.facing_direction,
        }
        data["buffs"] = player.buffs.to_dict() # cura e lâmina encantada continuam na sala nova
    return data

## Aplica _player_data() num player recém-criado (continuar o jogo ou chegar de outra sala).
func _apply_player_data(player: Player, pd: Dictionary) -> void:
    player._set_eco(int(pd.get("eco", 0)))
    if pd.get("stats") is Dictionary:
        player.stats.from_dict(pd["stats"])
        player.apply_stats()
    if pd.get("memories") is Dictionary:
        player.memories.from_dict(pd["memories"])
    if pd.get("belt") is Dictionary:
        player.belt.from_dict(pd["belt"])
    if pd.get("abilities") is Array:
        player.abilities.from_list(pd["abilities"])
    # saves antigos não têm "weapons": a espada
    player.weapons.from_dict(pd["weapons"] if pd.get("weapons") is Dictionary else {})
    # "flask_upgrades": nome antigo (antes do Âmbar dos Colossos)
    player.amber.set_upgrades(int(pd.get("amber_upgrades", pd.get("flask_upgrades", 0))))

    var vitals: Variant = pd.get("vitals")
    if vitals is Dictionary:
        var v := vitals as Dictionary
        player.restore_vitals(int(v.get("hp", player.max_hp)), float(v.get("stamina", player.max_stamina)), int(v.get("mana", player.max_mana)))
        player.amber.set_current_shards(int(v.get("amber", player.amber.max_shards)))
        player.amber.set_charge(float(v.get("amber_charge", 0.0)))
        player.face(int(v.get("facing", 1)))
    if pd.get("buffs") is Dictionary:
        player.buffs.from_dict(pd["buffs"])

## Continuar: lê o save para o estado do GameManager. O begin_level() depois põe o player
## na Âncora (com HP, stamina e mana cheios), aplica os dados dele e arruma a sala.
func _load_save_state(data: Dictionary) -> void:
    var scene := str(data.get("scene"))
    if bool(data.get("has_respawn_point", false)):
        respawn_position = _to_vector(data.get("respawn_position"))
        respawn_scene = scene
        has_respawn_point = true

    if data.get("player") is Dictionary:
        _carried_player = data["player"]
    if data.get("inventory") is Dictionary:
        Inventory.from_dict(data["inventory"])
    elif data.get("player") is Dictionary:
        Inventory.migrate_v2(data["player"]) # save v2: as quantidades ficavam no player

    for key: Variant in data.get("collected_items", []):
        collected_items.append(_saved_key(str(key), scene))
    for key: Variant in data.get("lit_checkpoints", []):
        lit_checkpoints.append(_saved_key(str(key), scene))
    for room: Variant in data.get("visited_rooms", []): # saves antigos: começa só com a sala atual
        visited_rooms.append(str(room))
    for room: Variant in data.get("mapped_rooms", []):
        mapped_rooms.append(str(room))
    for flag: Variant in data.get("story_flags", []):
        story_flags.append(str(flag))
    if data.get("enemy_counts") is Dictionary: # saves antigos: começa do zero
        for id: Variant in data["enemy_counts"]:
            enemy_counts[str(id)] = int(data["enemy_counts"][id])
    play_log.from_dict(data["play_log"] if data.get("play_log") is Dictionary else {})
    # saves de antes da marca: o Guardião vencido ficava só como a porta da arena "coletada"
    if collected_items.has(GUARDIAN_GATE_KEY) and not story_flags.has(BossGuardiao.DEFEATED_FLAG):
        story_flags.append(BossGuardiao.DEFEATED_FLAG)

    var lost: Variant = data.get("lost_eco")
    if lost is Dictionary: # a Sombra pode guardar 0 de Eco (ela existe e trava a mana assim mesmo)
        lost_eco = int((lost as Dictionary)["amount"])
        eco_lost_position = _to_vector((lost as Dictionary).get("position"))
        eco_lost_scene = str((lost as Dictionary).get("scene", scene)) # saves antigos: sala do save
        has_lost_eco = true
        eco_lost.emit(lost_eco, eco_lost_position) # a HUD apaga o cristal

## Saves de antes das salas guardavam só o caminho do nó: era sempre a sala do save.
func _saved_key(key: String, scene: String) -> String:
    return key if key.contains(KEY_SEPARATOR) else scene + KEY_SEPARATOR + key

func _to_vector(value: Variant) -> Vector2:
    if value is Array and (value as Array).size() == 2:
        return Vector2(float(value[0]), float(value[1]))
    return Vector2.ZERO
