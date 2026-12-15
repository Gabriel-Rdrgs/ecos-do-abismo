extends RefCounted
class_name HazardKill

## Regra única de "inimigo encostou em perigo do cenário" (abismo, espinhos).
## Recebe a Area2D que entrou: se for a HurtBox de um EnemyBase, ele morre na hora.
## Qualquer outra área (ex.: a PogoBox dos próprios espinhos, também na Layer 8) é ignorada.
static func try_kill(area: Area2D) -> void:
	if not area is HurtBox:
		return
	var enemy := area.get_parent() as EnemyBase
	if enemy != null:
		enemy.die_by_hazard()
