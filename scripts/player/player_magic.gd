extends Node

var player: CharacterBody2D
var spell_spawn_point: Marker2D
var spell_cooldown_timer: Timer

## Posição do SpellSpawnPoint na cena (lado direito). Espelhada quando o player olha para a esquerda.
var _spawn_offset: Vector2

func setup(
    p_player: CharacterBody2D,
    p_spell_spawn_point: Marker2D,
    p_spell_cooldown_timer: Timer
) -> void:
    player = p_player
    spell_spawn_point = p_spell_spawn_point
    spell_cooldown_timer = p_spell_cooldown_timer
    _spawn_offset = spell_spawn_point.position

    if not spell_cooldown_timer.timeout.is_connected(_on_spell_cooldown_timeout):
        spell_cooldown_timer.timeout.connect(_on_spell_cooldown_timeout)

## Conjura a magia ativa (Memórias equipadas; a tecla R troca). Custos vêm da MemoryData; mana e stamina passam pelo
## desconto das relíquias (PlayerMemories.mana_cost e stamina_cost).
func try_cast_spell() -> void:
    if not player.can_cast_spell or player.is_dashing:
        return
    var spell: MemoryData = player.memories.active_spell()
    if spell == null or (spell.spell_scene == null and spell.self_effect == &""):
        return # nenhuma magia equipada
    if player.current_mana < player.memories.mana_cost(spell):
        return
    if player.current_stamina < player.memories.stamina_cost(spell):
        return

    if spell.self_effect != &"":
        _cast_on_self(spell)
        return

    var first := spell.spell_scene.instantiate() as EcoProjectile
    if first == null:
        push_warning("[PlayerMagic] a cena de %s não é um EcoProjectile — cast cancelado" % spell.id)
        return

    player.can_cast_spell = false
    player._set_mana(player.current_mana - player.memories.mana_cost(spell))
    player._set_stamina(player.current_stamina - player.memories.stamina_cost(spell))

    update_spawn_point_direction()
    # Leque: os projéteis saem abertos por igual dentro de spread_degrees (um só: reto).
    var count := spell.projectile_count
    for i in count:
        var projectile := first if i == 0 else spell.spell_scene.instantiate() as EcoProjectile
        projectile.caster_stats = player.stats
        projectile.damage_multiplier = player.memories.modifier(&"spell_damage")
        projectile.scale *= player.memories.modifier(&"spell_size")
        projectile.damage_dealt.connect(_on_spell_damage_dealt)
        projectile.direction = player.facing_direction
        if count > 1:
            projectile.angle = lerpf(-spell.spread_degrees / 2.0, spell.spread_degrees / 2.0, float(i) / (count - 1))
        projectile.global_position = spell_spawn_point.global_position
        player.get_tree().current_scene.add_child(projectile)

    spell_cooldown_timer.start()

## Magia acertou: se foi num inimigo, enche a lasca de âmbar (só uma parte do dano conta).
func _on_spell_damage_dealt(amount: int, target: Area2D) -> void:
    if is_instance_valid(player) and PlayerAmber.is_charge_target(target):
        player.amber.add_magic_charge(amount)

## Rito / encantamento: o efeito é no próprio player (PlayerBuffs), sem projétil.
func _cast_on_self(spell: MemoryData) -> void:
    if not player.buffs.apply_spell(spell):
        return
    player.can_cast_spell = false
    player._set_mana(player.current_mana - player.memories.mana_cost(spell))
    player._set_stamina(player.current_stamina - player.memories.stamina_cost(spell))
    AudioManager.play(&"rito_cura" if spell.self_effect == &"regen" else &"rito_lamina", player.global_position)
    spell_cooldown_timer.start()

func update_spawn_point_direction() -> void:
    spell_spawn_point.position = Vector2(_spawn_offset.x * player.facing_direction, _spawn_offset.y)

func _on_spell_cooldown_timeout() -> void:
    player.can_cast_spell = true
