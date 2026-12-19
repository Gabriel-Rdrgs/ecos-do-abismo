extends Area2D
class_name CavernasMirror

## Superfície de cristal que DEVOLVE a magia do player (Prisma Vigia, corpo do Cristal Vivo).
## Fica um pouco maior que a HurtBox do dono: o projétil (EcoProjectile, Layer 2) entra aqui antes
## de tocar a HurtBox, some e no lugar dele sai um CavernasReflectedShot voltando pelo mesmo caminho,
## com o dano da magia, que agora acerta o player. Golpe físico (AttackArea) não é projétil: passa.
## Layer 0 / Mask 2 (só enxerga o que o player lança). Desligue `active` para deixar a magia entrar
## (o núcleo aberto do Cristal Vivo).

## Disparado a cada magia devolvida (o dono pode piscar/tocar som).
signal reflected(shot: Node2D)

var active: bool = true

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	var spell := area as EcoProjectile
	if not active or spell == null or spell.is_queued_for_deletion():
		return
	var amount := CombatCalculator.calculate_spell_damage(spell.caster_stats, spell.base_damage,
		spell.intelligence_scaling, spell.faith_scaling)
	var shot := CavernasReflectedShot.new()
	shot.heading = -spell.heading.normalized() if spell.heading != Vector2.ZERO else Vector2(-spell.direction, 0)
	shot.damage = amount
	shot.speed = spell.speed
	shot.global_position = spell.global_position
	spell.get_parent().add_child.call_deferred(shot)
	spell.set_deferred("monitoring", false) # não chega a tocar a HurtBox do dono
	spell.queue_free()
	AudioManager.play(&"afinidade_imune", global_position)
	reflected.emit(shot)
