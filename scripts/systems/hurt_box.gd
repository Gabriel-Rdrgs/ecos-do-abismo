extends Area2D
class_name HurtBox

## Área que RECEBE dano (player ou inimigo). Não guarda HP nem decide nada:
## só avisa o dono (via sinal) que levou um golpe e de onde ele veio.
## Quem ataca (AttackArea, projéteis, ataques inimigos) chama take_damage() nesta área.

## source_position = posição global de quem bateu (usada para knockback).
## Vector2.INF quando a origem não importa/não é conhecida.
signal hurt(amount: int, source_position: Vector2)
## O mesmo golpe com os detalhes de postura (só os inimigos escutam este; sai antes do "hurt").
## posture_damage = quanto tira da postura; heavy = golpe pesado (vira golpe de misericórdia
## em inimigo atordoado).
signal hit(amount: int, source_position: Vector2, posture_damage: float, heavy: bool)

## Parry: quem pode aparar (o PlayerParry do player) põe aqui uma função (atacante) -> bool que
## devolve true se o golpe foi aparado. Vazio = esta área nunca apara (inimigos).
var parry_handler: Callable

## Chamado por quem ataca ANTES de take_damage, só em golpes que podem ser aparados
## (EnemyBase.strike). true = aparado: o atacante não aplica o dano.
func try_parry(attacker: Node2D) -> bool:
	return parry_handler.is_valid() and bool(parry_handler.call(attacker))

func take_damage(amount: int, source_position: Vector2 = Vector2.INF, posture_damage: float = 0.0, heavy: bool = false) -> void:
	hit.emit(amount, source_position, posture_damage, heavy)
	hurt.emit(amount, source_position)
