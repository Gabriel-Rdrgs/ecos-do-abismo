extends Area2D
class_name HurtBox

## Área que RECEBE dano (player ou inimigo). Não guarda HP nem decide nada:
## só avisa o dono (via sinal) que levou um golpe e de onde ele veio.
## Quem ataca (AttackArea, projéteis, ataques inimigos) chama take_damage() nesta área.

## source_position = posição global de quem bateu (usada para knockback).
## Vector2.INF quando a origem não importa/não é conhecida.
signal hurt(amount: int, source_position: Vector2)

func take_damage(amount: int, source_position: Vector2 = Vector2.INF) -> void:
	hurt.emit(amount, source_position)
