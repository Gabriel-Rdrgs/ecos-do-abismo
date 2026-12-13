extends Area2D
class_name HurtBox

## Área que RECEBE dano. Não guarda HP nem decide nada:
## só avisa o dono (via sinal) que levou um golpe.
## Quem ataca (AttackArea, projéteis) chama take_damage() nesta área.

signal hurt(amount: int)

func take_damage(amount: int) -> void:
	hurt.emit(amount)
